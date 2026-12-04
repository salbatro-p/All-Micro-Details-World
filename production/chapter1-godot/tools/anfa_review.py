"""Private Anfa v0.7 review launcher; no normal profile or bundled asset."""
import argparse
import datetime as dt
import hashlib
import json
import os
from pathlib import Path
import re
import secrets
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SHA = "cc04807b8f5510e12af8b61355804a315a98d8aa02eef3f10cc965dcc721e985"
SIZE = 7026076
PREFIX = "WILDHAVEN-ANFA-REVIEW-"

def verified_asset(path):
    return path.is_file() and path.suffix.lower() == ".glb" and path.stat().st_size == SIZE and hashlib.sha256(path.read_bytes()).hexdigest() == SHA

def isolated_config(source, token):
    if not re.fullmatch(r"[a-f0-9]{16}", token):
        raise ValueError("invalid review token")
    if re.search(r"(?m)^config/(?:custom_user_dir_name|use_custom_user_dir)\s*=", source):
        raise ValueError("custom user directory; isolation not guaranteed")
    result, count = re.subn(r"(?m)^config/name=.*$", 'config/name="' + PREFIX + token + '"', source)
    if count != 1:
        raise ValueError("ambiguous project name")
    return result

def command(exe, project, asset, play):
    common = [exe, "--path", str(project)]
    if play:
        return common + ["--", "--anfa-review-asset=" + str(asset)]
    return common + ["--headless", "--script", "res://tests/anfa_production_review_test.gd", "--", "--qa-fresh", "--anfa-review-test", "--anfa-review-test-asset=" + str(asset)]

def test_pass(code, output):
    matches = re.findall(r"(?m)^ANFA PRODUCTION REVIEW: (\d+) checks, (\d+) failures\s*$", output)
    errors = re.search(r"(?im)^\s*(?:SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL(?:\s|:)|Parse Error:)", output)
    return code == 0 and not errors and len(matches) == 1 and int(matches[0][0]) >= 48 and int(matches[0][1]) == 0

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--asset", type=Path)
    parser.add_argument("--godot", default=os.environ.get("GODOT_EXE", "godot"))
    parser.add_argument("--play", action="store_true", help="Launch isolated private game; not certification")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        return 0 if unittest.TextTestRunner(verbosity=2).run(unittest.defaultTestLoader.loadTestsFromTestCase(Tests)).wasSuccessful() else 1
    if args.asset is None or not verified_asset(args.asset.resolve()):
        print("Exact private v0.7 GLB required; no import attempted.", file=sys.stderr)
        return 2
    asset = args.asset.resolve()
    exe = shutil.which(args.godot) or (str(Path(args.godot).resolve()) if Path(args.godot).is_file() else None)
    if not exe:
        print("Godot unavailable; native review NOT RUN.", file=sys.stderr)
        return 2
    token = secrets.token_hex(8)
    with tempfile.TemporaryDirectory(prefix="wildhaven-anfa-review-") as temp:
        project = Path(temp) / "project"
        shutil.copytree(ROOT, project, ignore=shutil.ignore_patterns(".godot", "build", "builds", "__pycache__", "export_credentials.cfg"))
        cfg = project / "project.godot"
        cfg.write_text(isolated_config(cfg.read_text(encoding="utf-8"), token), encoding="utf-8")
        args_list = command(exe, project, asset, args.play)
        print("Isolated user profile:", PREFIX + token, flush=True)
        if args.play:
            return subprocess.run(args_list, check=False).returncode
        stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
        folder = ROOT / ".godot" / "qa-reports" / ("anfa-" + stamp)
        folder.mkdir(parents=True, exist_ok=False)
        try:
            process = subprocess.run(args_list, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace", timeout=240)
            code, output = process.returncode, process.stdout
        except subprocess.TimeoutExpired as e:
            code, output = 124, e.stdout or b""
            if isinstance(output, bytes):
                output = output.decode("utf-8", errors="replace")
            output += "\nTIMEOUT\n"
        except OSError as e:
            code, output = 127, str(e)
        passed = test_pass(code, output)
        (folder / "native.log").write_text(output, encoding="utf-8")
        (folder / "report.json").write_text(json.dumps({"asset_sha256": SHA, "exit": code, "passed": passed, "scope": "private native fixture, not campaign, visual or performance approval", "isolated_profile": PREFIX + token}, indent=2), encoding="utf-8")
        print(output)
        print("Evidence:", folder)
        return 0 if passed else 1

class Tests(unittest.TestCase):
    def test_isolation(self):
        text = isolated_config('[application]\nconfig/name="Original"\n', "0123456789abcdef")
        self.assertIn(PREFIX + "0123456789abcdef", text)
        self.assertNotIn("Original", text)
    def test_custom_dir(self):
        with self.assertRaises(ValueError):
            isolated_config('config/name="Original"\nconfig/use_custom_user_dir=true', "0123456789abcdef")
    def test_duplicate_name(self):
        with self.assertRaises(ValueError):
            isolated_config("config/name=1\nconfig/name=2", "0123456789abcdef")
    def test_invalid_token(self):
        with self.assertRaises(ValueError):
            isolated_config("config/name=1", "../save")
    def test_cli(self):
        self.assertIn("--anfa-review-test", command("godot", Path("game"), Path("asset.glb"), False))
        self.assertNotIn("--headless", command("godot", Path("game"), Path("asset.glb"), True))
    def test_verdict(self):
        self.assertTrue(test_pass(0, "ANFA PRODUCTION REVIEW: 48 checks, 0 failures"))
        self.assertFalse(test_pass(0, "ANFA PRODUCTION REVIEW: 16 checks, 0 failures"))
        self.assertFalse(test_pass(0, "SCRIPT ERROR: broken\nANFA PRODUCTION REVIEW: 48 checks, 0 failures"))
        self.assertFalse(test_pass(1, "ANFA PRODUCTION REVIEW: 48 checks, 0 failures"))

if __name__ == "__main__":
    raise SystemExit(main())
