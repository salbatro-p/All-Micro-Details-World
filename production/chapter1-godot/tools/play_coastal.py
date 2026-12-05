"""Launch the verified private coastal art kit in the canonical Godot game."""
import argparse
import hashlib
import os
from pathlib import Path
import shutil
import sys
import tempfile
import zipfile

import coastal_review

ZIP_NAME = "WILDHAVEN_Coastal_Art_Kit_v1.1.zip"
ZIP_SIZE = 6677283
ZIP_SHA = "7732c4fcf57d3da1a09b4e87e0bb42a60b4062eb9ba8e65b9508e453b3153075"
GLB_SHA = "dd04ec4de53ac7cd73e98a702f2a740817591c38441ab89a5343f25ae28565d5"
DRIVE_URL = "https://drive.google.com/file/d/16kwCWYl7H9FKekVrlhA9yiZ-N2kweduv/view"

def digest(data):
    return hashlib.sha256(data).hexdigest()

def unpack(archive, dest):
    raw = archive.read_bytes()
    if len(raw) != ZIP_SIZE or digest(raw) != ZIP_SHA:
        raise ValueError("Wrong ZIP size or SHA-256; download the exact v1.1 kit.")
    # Do not extract paths or execute any packaged scripts. Select only verified bytes.
    expected = {GLB_SHA: "Coastal.glb"}
    expected.update({sha: name + ".png" for name, sha in coastal_review.MAP_SHA.items()})
    found = set()
    with zipfile.ZipFile(archive) as z:
        for entry in z.infolist():
            if entry.is_dir() or Path(entry.filename).suffix.lower() not in (".glb", ".png"):
                continue
            if entry.file_size > 20_000_000:
                continue
            data = z.read(entry)
            sha = digest(data)
            if sha in expected and sha not in found:
                (dest / expected[sha]).write_bytes(data)
                found.add(sha)
    if found != set(expected) or not coastal_review.verify(dest / "Coastal.glb"):
        raise ValueError("Missing or invalid GLB/material files in kit.")
    return dest / "Coastal.glb"

def engine():
    options = [os.environ.get("GODOT_EXE"), r"D:\m\New folder\godot\Godot_v4.7.2-stable_win64.exe",
               shutil.which("godot.exe"), shutil.which("godot4.exe"), shutil.which("godot"), shutil.which("godot4")]
    return next((x for x in options if x and Path(x).is_file()), None)

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("kit", nargs="?", type=Path)
    ap.add_argument("--godot", default=engine())
    args = ap.parse_args()
    if args.kit is None:
        candidates = [Path.home() / "Downloads" / ZIP_NAME, Path(__file__).resolve().parents[3] / ZIP_NAME]
        args.kit = next((p for p in candidates if p.is_file()), None)
    if not args.kit or not args.kit.is_file():
        print("Download the private coastal kit first:", DRIVE_URL)
        print("Then drag the ZIP onto PLAY-WILDHAVEN.cmd.")
        return 2
    if not args.godot:
        print("Set GODOT_EXE to your installed Godot 4 executable.")
        return 2
    evidence = Path.home() / "WILDHAVEN-coastal-reviews"
    evidence.mkdir(exist_ok=True)
    try:
        with tempfile.TemporaryDirectory(prefix="wildhaven-kit-") as tmp:
            scratch = Path(tmp)
            asset = unpack(args.kit, scratch)
            report = evidence / scratch.name
            print("Verified v1.1 coastal GLB and 9 maps; opening private playable review.", flush=True)
            print("Private review progress is retained between launches; normal saves are unchanged. Import log:", report / "import.log", flush=True)
            # Run the existing isolated native launcher. No second permanent game project.
            original = sys.argv[:]
            try:
                sys.argv = [original[0], "--asset", str(asset), "--godot", args.godot,
                            "--scratch", str(scratch), "--evidence-dir", str(report), "--play"]
                return coastal_review.main()
            finally:
                sys.argv = original
    except (OSError, ValueError, zipfile.BadZipFile) as exc:
        print("Coastal launch failed:", exc, file=sys.stderr)
        return 1

if __name__ == "__main__":
    raise SystemExit(main())
