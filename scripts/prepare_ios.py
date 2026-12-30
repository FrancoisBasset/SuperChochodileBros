#!/usr/bin/env python3
"""Prepare a Godot project for Xcode without setting a distributor's Team ID."""
from __future__ import annotations

import plistlib
import sys
import xml.etree.ElementTree as ET
from pathlib import Path


def prepare(root: Path) -> None:
    name = "SuperChochodileBros"
    project = root / (name + ".xcodeproj") / "project.pbxproj"
    text = project.read_text(encoding="utf-8")
    # Bare build-setting expressions are not valid OpenStep identifiers.
    # Signing & Capabilities in Xcode can populate the empty team at signing time.
    text = text.replace("= $(SCB_TEAM_ID);", '= "";')
    if "$(SCB_TEAM_ID)" in text:
        raise ValueError("Unresolved signing team in pbxproj")
    project.write_text(text, encoding="utf-8")
    export = root / name / "export_options.plist"
    options = plistlib.loads(export.read_bytes())
    if options.get("teamID") == "$(SCB_TEAM_ID)":
        del options["teamID"]
        export.write_bytes(plistlib.dumps(options, sort_keys=False))
    for pattern in ("*.plist", "*.entitlements", "*.xcprivacy"):
        for path in root.rglob(pattern):
            plistlib.loads(path.read_bytes())
    for pattern in ("*.storyboard", "*.xcscheme"):
        for path in root.rglob(pattern):
            ET.parse(path)
    info = plistlib.loads((root / name / (name + "-Info.plist")).read_bytes())
    expected = {"UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight"}
    if set(info["UISupportedInterfaceOrientations"]) != expected:
        raise ValueError("Missing or unexpected iOS orientations")
    package = root / (name + ".pck")
    if not package.is_file() or package.stat().st_size < 1_000_000:
        raise ValueError("Missing game data")
    framework = root / (name + ".xcframework")
    metadata = plistlib.loads((framework / "Info.plist").read_bytes())
    variants = set()
    for lib in metadata["AvailableLibraries"]:
        if lib["SupportedPlatform"] == "ios":
            variants.add(lib.get("SupportedPlatformVariant", "device"))
            path = framework / lib["LibraryIdentifier"] / lib["LibraryPath"]
            if not path.is_file() or path.stat().st_size < 1_000_000:
                raise ValueError(f"Incomplete framework {path}")
    if not {"device", "simulator"}.issubset(variants):
        raise ValueError("Missing simulator or iPhone runtime")
    print("XCODE OK • Projet iPhone et iPad prêt pour la signature")


if __name__ == "__main__":
    prepare(Path(sys.argv[1] if len(sys.argv) > 1 else "build/ios"))
