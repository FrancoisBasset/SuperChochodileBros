#!/usr/bin/env python3
"""Check manifest values, native libraries and the offline content in a signed APK."""
import json
import re
import subprocess
import sys
import zipfile
from pathlib import Path


def require(condition, label):
    if not condition:
        raise ValueError(label)


def aapt(*args):
    return subprocess.check_output(["aapt", "dump", *args], text=True)


apk = sys.argv[1]
manifest = aapt("badging", apk)
require("package: name='io.github.francoisbasset.superchochodilebros'" in manifest, "Application ID")
expected_code = re.search(r'^version/code=(\d+)$', Path("export_presets.cfg").read_text(), re.M).group(1)
expected_version = re.search(r'^config/version="([^"]+)"$', Path("project.godot").read_text(), re.M).group(1)
require(f"versionCode='{expected_code}'" in manifest and f"versionName='{expected_version}'" in manifest, "Version Android")
require("sdkVersion:'24'" in manifest and "targetSdkVersion:'36'" in manifest, "SDK")
permissions = set(re.findall(r"uses-permission[^:]*: name='([^']+)'", manifest))
require(permissions == {"android.permission.VIBRATE"}, str(permissions))
tree = aapt("xmltree", apk, "AndroidManifest.xml")
require(re.search(r"android:screenOrientation.*\)0xb\s", tree), "Paysage avec rotation")
require("android:debuggable" not in tree or re.search(r"android:debuggable.*\)0x0\s", tree), "APK de débogage")
with zipfile.ZipFile(apk) as archive:
    require(archive.testzip() is None, "Archive endommagée")
    names = set(archive.namelist())
    for abi in ("arm64-v8a", "armeabi-v7a", "x86_64"):
        require("lib/" + abi + "/libgodot_android.so" in names, abi)
    for path in ["project.binary", "game/main.gdc", "assets/hero/animations.json",
                 "assets/art/regions.json", "notices/Godot-COPYRIGHT.txt",
                 "notices/Godot-LICENSE.txt", "assets/fonts/Fredoka-OFL.txt",
                 "assets/fonts/Nunito-OFL.txt"]:
        require("assets/" + path in names, path)
    sheet = json.loads(archive.read("assets/assets/hero/animations.json"))
    require(sheet == json.loads(Path("assets/hero/animations.json").read_bytes()), "Animations")
    for image in (sheet["texture"].removeprefix("res://"), "assets/art/portraits.png",
                  "assets/hero/powers.png", "assets/art/title.png"):
        require("assets/" + image + ".import" in names, image)
    require("assets/assets/models/chochodile.res" not in names, "Ancien modèle encore présent")
    for path in Path("levels").rglob("*.json"):
        require(json.loads(archive.read("assets/" + path.as_posix())) == json.loads(path.read_bytes()), path)
    require(sum(bool(re.fullmatch(r"assets/levels/\d\d/\d\d.json", n)) for n in names) == 100, "Campagne")
    for path in Path("assets").rglob("*.ogg"):
        require("assets/" + path.as_posix() + ".import" in names, path)
    require(sum(n.endswith(".oggvorbisstr") for n in names) >= 49, "Données audio")
    models = {f"{prefix}{i}" for i in range(10) for prefix in ("zone", "lord")}
    models.update(("works", "signature"))
    for model in models:
        path = f"assets/assets/models/{model}.res"
        require(path in names and archive.getinfo(path).file_size > 0, path)
    for path in Path("game").rglob("*.gdshader"):
        require("assets/" + path.as_posix() in names, path)
    require(not any(n.startswith(("assets/tests/", "assets/scripts/", "assets/editor/", "assets/docs/"))
                    or n.lower().endswith((".keystore", ".p12", ".jks", ".pem")) for n in names),
            "Fichiers de développement inclus")
print("ANDROID OK • trois ABI, 100 niveaux, 22 banques 3D, ressources locales et vibration uniquement")
