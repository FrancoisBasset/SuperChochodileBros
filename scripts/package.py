#!/usr/bin/env python3
"""Build a native release from the four validated exports, without any signing credentials."""
from __future__ import annotations

import hashlib
import os
import re
import shutil
import stat
import subprocess
import sys
import tarfile
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NAME = "SuperChochodileBros"
BUILD = ROOT / "build"
DIST = ROOT / "dist"


def run(*args: str | Path) -> str:
    return subprocess.check_output(args, cwd=ROOT, text=True)


def checksum(path: Path) -> str:
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def common() -> dict[str, Path]:
    files = {"LIRE-MOI.txt": ROOT / "docs" / "LIRE-MOI.txt"}
    for folder in ("assets/fonts", "notices"):
        for file in sorted((ROOT / folder).glob("*.txt")):
            files["notices/" + file.name] = file
    return files


def check_files(files: dict[str, Path]) -> None:
    for name, path in files.items():
        if not path.is_file() or path.is_symlink() or ".." in Path(name).parts or Path(name).is_absolute():
            raise ValueError(f"Chemin de distribution invalide {path}")
        if path.suffix.lower() in {".pem", ".key", ".p12", ".jks", ".keystore", ".mobileprovision"}:
            raise ValueError(f"Élément privé exclu de la distribution {path}")


def zip_bundle(dest: Path, folder: str, files: dict[str, Path]) -> None:
    check_files(files)
    with zipfile.ZipFile(dest, "x", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as archive:
        for name, path in sorted(files.items()):
            info = zipfile.ZipInfo.from_file(path, f"{folder}/{name}")
            info.external_attr = (stat.S_IFREG | 0o644) << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            with path.open("rb") as src, archive.open(info, "w") as out:
                shutil.copyfileobj(src, out, length=1_048_576)
    with zipfile.ZipFile(dest) as archive:
        if archive.testzip() is not None or len(files) != len(archive.namelist()):
            raise ValueError(f"Archive endommagée {dest.name}")


def linux_bundle(dest: Path, executable: Path) -> None:
    files = {executable.name: executable, **common()}
    check_files(files)
    with tarfile.open(dest, "x:gz", compresslevel=6) as archive:
        for name, path in sorted(files.items()):
            info = archive.gettarinfo(str(path), f"{NAME}/{name}")
            info.mode = 0o755 if name == executable.name else 0o644
            info.uid = info.gid = 0
            info.uname = info.gname = "root"
            with path.open("rb") as src:
                archive.addfile(info, src)
    with tarfile.open(dest, "r:gz") as archive:
        entry = archive.getmember(f"{NAME}/{executable.name}")
        if entry.mode != 0o755 or entry.size != executable.stat().st_size:
            raise ValueError("Exécutable Linux incomplet")


def assemble(folder: Path) -> None:
    print(run(sys.executable, "scripts/check_exports.py").strip(), flush=True)
    version = re.search(r'^config/version="(\d+\.\d+\.\d+)"$', (ROOT / "project.godot").read_text(), re.M)
    if version is None:
        raise ValueError("Version absente dans project.godot")
    start = NAME + "-" + version[1]
    android = BUILD / "android" / (NAME + ".apk")
    sdk = os.getenv("ANDROID_HOME") or os.getenv("ANDROID_SDK_ROOT")
    if sdk:
        tools = Path(sdk) / "build-tools" / os.getenv("SCB_BUILD_TOOLS", "36.0.0")
        os.environ["PATH"] = str(tools) + os.pathsep + os.environ["PATH"]
    certificate = run("apksigner", "verify", "--print-certs", android)
    if "O=Test" in certificate or "Android Debug" in certificate:
        raise ValueError("Le certificat de test ne convient pas à une version publique")
    digest = re.search(r"certificate SHA-256 digest: ([0-9a-f]{64})", certificate)
    if not digest:
        raise ValueError("Certificat APK manquant")
    expected = os.getenv("SCB_CERT_SHA256", "").replace(":", "").lower()
    if expected and expected != digest[1]:
        raise ValueError("Signature Android inattendue")
    print("Certificat Android", digest[1], flush=True)
    run("zipalign", "-c", "-P", "16", "4", android)
    print(run(sys.executable, "scripts/check_android.py", android).strip(), flush=True)
    shutil.copyfile(android, folder / (start + "-Android.apk"))
    linux_bundle(folder / (start + "-Linux-x86_64.tar.gz"), BUILD / "linux" / (NAME + ".x86_64"))
    windows = {NAME + ext: BUILD / "windows" / (NAME + ext) for ext in (".exe", ".pck")}
    zip_bundle(folder / (start + "-Windows-x86_64.zip"), NAME, {**windows, **common()})
    ios = BUILD / "ios"
    # Include exactly the export, never a developer's DerivedData, local Xcode
    # state, Apple certificates, provisioning profiles or previous projects.
    roots = {NAME + ext for ext in (".pck", ".xcodeproj", ".xcframework", "")}
    roots.update({"PrivacyInfo.xcprivacy", "MoltenVK.xcframework",
                  "libgodot_camera.visionos.debug.xcframework", "libgodot_camera.visionos.release.xcframework"})
    if not (ios / (NAME + ".xcodeproj") / "project.pbxproj").is_file() or not (ios / (NAME + ".pck")).is_file():
        raise ValueError("Export Xcode manquant")
    files = common()
    for path in ios.rglob("*"):
        rel = path.relative_to(ios)
        if not path.is_file() or rel.parts[0] not in roots:
            continue
        if any(s.startswith(".") or s in ("xcuserdata", "DerivedData") for s in rel.parts):
            continue
        files[rel.as_posix()] = path
    files["Instructions-iOS.md"] = ROOT / "docs" / "iOS.md"
    zip_bundle(folder / (start + "-iOS-Xcode.zip"), NAME + "-iOS", files)
    manifest = "".join(f"{checksum(f)}  {f.name}\n" for f in sorted(folder.iterdir()))
    (folder / "SHA256SUMS.txt").write_text(manifest, encoding="utf-8")
    print(manifest, end="")


def main() -> None:
    DIST.mkdir(exist_ok=True)
    (DIST / ".gdignore").touch()
    with tempfile.TemporaryDirectory(dir=DIST) as tmp:
        staging = Path(tmp)
        assemble(staging)
        for file in sorted(staging.iterdir(), key=lambda p: p.name == "SHA256SUMS.txt"):
            file.chmod(0o644)
            file.replace(DIST / file.name)


if __name__ == "__main__":
    main()
