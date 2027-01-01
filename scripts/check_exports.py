#!/usr/bin/env python3
"""Compare the game data shipped by Godot 4.7.2 on all four native targets."""
from __future__ import annotations

import hashlib
import io
import struct
import zipfile
from pathlib import Path
from typing import BinaryIO

BUILD = Path(__file__).resolve().parents[1] / "build"
NAME = "SuperChochodileBros"
ANDROID_FILES = {"_cl_", "assets.sparsepck", "dexopt/baseline.prof", "dexopt/baseline.profm"}


def read(stream: BinaryIO, size: int) -> bytes:
    data = stream.read(size)
    if len(data) != size:
        raise ValueError(f"Lecture incomplète à {stream.tell()}")
    return data


def string(stream: BinaryIO) -> bytes:
    size, = struct.unpack("<I", read(stream, 4))
    return read(stream, size)


def packed(path: Path, *, embedded: bool = False) -> dict[str, bytes]:
    """Read the plain directory of a PCK v4. Linux appends it to the executable."""
    files = {}
    with path.open("rb") as stream:
        start = 0
        if embedded:
            stream.seek(-12, io.SEEK_END)
            length, magic = struct.unpack("<Q4s", read(stream, 12))
            start = stream.tell() - 12 - length
            if magic != b"GDPC" or start < 0:
                raise ValueError("Paquet Linux absent")
            stream.seek(start)
        header = struct.unpack("<4s5I2Q", read(stream, 40))
        if header[:6] != (b"GDPC", 4, 4, 7, 2, 2):
            raise ValueError(f"Format PCK ou moteur inattendu dans {path}")
        base, directory = header[6:]
        stream.seek(start + directory)
        count, = struct.unpack("<I", read(stream, 4))
        for _ in range(count):
            name = string(stream).rstrip(b"\0").decode()
            offset, length, flags = struct.unpack("<QQ16xI", read(stream, 36))
            if flags or not name or name in files or base + offset + length > directory:
                raise ValueError(f"Entrée PCK incorrecte dans {path} pour {name}")
            pos = stream.tell()
            stream.seek(start + base + offset)
            files[name] = read(stream, length)
            stream.seek(pos)
    return files


def android(path: Path) -> dict[str, bytes]:
    with zipfile.ZipFile(path) as archive:
        files = {}
        for item in archive.infolist():
            if item.is_dir() or not item.filename.startswith("assets/"):
                continue
            name = item.filename.removeprefix("assets/")
            if name in ANDROID_FILES:
                continue
            if name in files:
                raise ValueError(f"Ressource Android en double dans {path} pour {name}")
            files[name] = archive.read(item)
        return files


def settings(data: bytes) -> dict[bytes, bytes]:
    """ECFG stores a count, then pairs of byte strings prefixed by their size."""
    stream = io.BytesIO(data)
    magic, count = struct.unpack("<4sI", read(stream, 8))
    result = {string(stream): string(stream) for _ in range(count)}
    if magic != b"ECFG" or len(result) != count or stream.read(1):
        raise ValueError("Fichier project.binary incorrect")
    return result


def compare(target: str, reference: dict[str, bytes], game: dict[str, bytes]) -> None:
    if target == "iOS":
        # Godot adds one launch screen setting to iOS. All other fields must match.
        options = settings(game["project.binary"])
        mode = b"scaleAspectFill"
        expected = struct.pack("<II", 4, len(mode)) + mode + b"\0"
        if (options.pop(b"ios/launch_screen_image_mode", None) != expected
                or options != settings(reference["project.binary"])):
            raise ValueError("Réglages iOS différents du projet")
        game = {**game, "project.binary": reference["project.binary"]}
    different = [name for name in reference.keys() | game.keys() if reference.get(name) != game.get(name)]
    if different:
        raise ValueError(f"{target} • Fichiers différents ({len(different)}) • {sorted(different)[:8]}")


def verify() -> None:
    reference = packed(BUILD / "linux" / f"{NAME}.x86_64", embedded=True)
    compare("Windows", reference, packed(BUILD / "windows" / f"{NAME}.pck"))
    compare("iOS", reference, packed(BUILD / "ios" / f"{NAME}.pck"))
    compare("Android", reference, android(BUILD / "android" / f"{NAME}.apk"))
    digest = hashlib.sha256()
    for name, data in sorted(reference.items()):
        digest.update(name.encode() + b"\0" + hashlib.sha256(data).digest())
    print(f"EXPORTS OK • {len(reference)} ressources • 4 plateformes • SHA-256 {digest.hexdigest()}")


if __name__ == "__main__":
    verify()
