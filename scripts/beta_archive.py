#!/usr/bin/env python3
"""Create or extract the private Beta source archive using encrypted 7z headers."""
from getpass import getpass
from pathlib import Path, PurePosixPath
import argparse
import sys

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "beta" / "private-src"
ARCHIVE = ROOT / "beta" / "room-mute-hide-beta.7z"
DEST = ROOT / "beta" / "unpacked"


def load_library():
    try:
        import py7zr
        return py7zr
    except ImportError:
        raise SystemExit("Missing dependency. Run: python -m pip install -r requirements-beta.txt")


def pack():
    py7zr = load_library()
    files = [p for p in SOURCE.rglob("*") if p.is_file() and not p.is_symlink()]
    if not files:
        raise SystemExit(f"No Beta source files found in {SOURCE}")
    password = getpass("Set private Beta archive password: ")
    if len(password) < 14:
        raise SystemExit("Use a password of at least 14 characters.")
    confirm = getpass("Repeat password: ")
    if password != confirm:
        raise SystemExit("Passwords do not match.")
    ARCHIVE.parent.mkdir(parents=True, exist_ok=True)
    with py7zr.SevenZipFile(ARCHIVE, "w", password=password, header_encryption=True) as z:
        for path in files:
            z.write(path, path.relative_to(SOURCE).as_posix())
    print(f"Encrypted archive created: {ARCHIVE}")
    print("File names and contents are encrypted. The password was not written to disk.")


def unpack():
    py7zr = load_library()
    if not ARCHIVE.is_file():
        raise SystemExit(f"Archive not found: {ARCHIVE}")
    password = getpass("Private Beta archive password: ")
    with py7zr.SevenZipFile(ARCHIVE, "r", password=password) as z:
        for name in z.getnames():
            p = PurePosixPath(name)
            if p.is_absolute() or ".." in p.parts:
                raise SystemExit(f"Unsafe archive path rejected: {name}")
        DEST.mkdir(parents=True, exist_ok=True)
        z.extractall(path=DEST)
    print(f"Private Beta source extracted to: {DEST}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("pack", "unpack"))
    action = parser.parse_args().action
    pack() if action == "pack" else unpack()


if __name__ == "__main__":
    main()
