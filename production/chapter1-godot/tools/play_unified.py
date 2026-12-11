"""One official WILDHAVEN launcher; private P03 is selected only after isolated native gates.
No normal-save mutation by preflight; no downloads, credentials or packaged code execution.
"""
import argparse
import hashlib
import os
from pathlib import Path
import re
import secrets
import shutil
import subprocess
import sys
import tempfile
import unittest
import zipfile

import play_coastal

PROJECT = Path(__file__).resolve().parents[1]
REPO = PROJECT.parents[1]
ZIP = "Anfa_P03_Facial_Geometry_Review.zip"
ZIP_SIZE = 57309436
ZIP_SHA = "21df102045d8ac7a546fddf3171b1f9999ceb51312331d6c8f6ad2885b6974fa"
MODEL = "anfa_face_review.glb"
MODEL_SIZE = 20501572
MODEL_SHA = "19c2533c6a3578f5e4a63ca588951a5241e54cbb5ab9c8f15125dd27982ab906"
URL = "https://drive.google.com/file/d/18dTn3L5IY8bIa-58QPFyAY8b8NyIkcf-/view"
FLAG = "--anfa-p03-owner-preview"
LOCOMOTION_FLAG = "--anfa-p03-locomotion-only"
ERROR = re.compile(r"(?im)^\s*(?:SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL(?:\s|:)|Parse Error:)")
SUMMARY = re.compile(r"(?m)^ANFA PRODUCTION REVIEW: (\d+) checks, (\d+) failures\s*$")

def sha(data):
    return hashlib.sha256(data).hexdigest()

def find(name):
    candidates = [Path.home()/"Downloads"/name, REPO/name, PROJECT/name]
    if name == ZIP:
        candidates.insert(0, REPO/"assets"/"external"/"01 - Character Assets"/"Anfa"/"P03-facial-geometry-review-20261210"/name)
        # Prefer exact bytes over a corrupt or stale duplicate in Downloads.
        for path in candidates:
            if path.is_file() and path.stat().st_size == ZIP_SIZE and sha(path.read_bytes()) == ZIP_SHA:
                return path
    return next((p for p in candidates if p.is_file()), None)

def bundled_model():
    folder = PROJECT/"art"/"p03"/"owner_payload"
    parts = [folder/f"anfa-{i:02d}.bin" for i in range(11)]
    try:
        if any(p.stat().st_size != (2000000 if i < 10 else 501572) for i,p in enumerate(parts)):
            return None
        raw = b"".join(p.read_bytes() for p in parts)
        return raw if len(raw) == MODEL_SIZE and sha(raw) == MODEL_SHA else None
    except OSError:
        return None


def unpack(path, target):
    raw = path.read_bytes()
    if len(raw) != ZIP_SIZE or sha(raw) != ZIP_SHA:
        raise ValueError("P03 ZIP size or SHA mismatch")
    with zipfile.ZipFile(path) as z:
        entries = [e for e in z.infolist() if e.filename == MODEL]
        if len(entries) != 1 or entries[0].file_size != MODEL_SIZE:
            raise ValueError("P03 exact GLB entry missing")
        data = z.read(entries[0])
    if len(data) != MODEL_SIZE or sha(data) != MODEL_SHA:
        raise ValueError("P03 GLB digest mismatch")
    target.write_bytes(data)
    return target

def isolated(text, token):
    if not re.fullmatch(r"[a-f0-9]{16}", token) or re.search(r"(?m)^config/(?:custom_user_dir_name|use_custom_user_dir)\s*=", text):
        raise ValueError("Cannot guarantee isolated preflight saves")
    result,n = re.subn(r"(?m)^config/name=.*$", 'config/name="WILDHAVEN-ANFA-REVIEW-'+token+'"', text)
    if n != 1:
        raise ValueError("Ambiguous project name")
    return result

def passed(code, log, minimum=None):
    matches=SUMMARY.findall(log)
    return code==0 and not ERROR.search(log) and (minimum is None or (len(matches)==1 and int(matches[0][0])>=minimum and int(matches[0][1])==0))

def preflight(exe, asset, work, report):
    project=work/"preflight"
    shutil.copytree(PROJECT, project, ignore=shutil.ignore_patterns(".godot","build","builds","__pycache__","export_credentials.cfg"))
    config=project/"project.godot"
    config.write_text(isolated(config.read_text(encoding="utf-8"),secrets.token_hex(8)),encoding="utf-8")
    common=[exe,"--headless","--path",str(project)]
    flags=["--qa-fresh","--anfa-review-test",FLAG,"--anfa-review-test-asset="+str(asset)]
    def job(name,args,minimum=None):
        print("P03 native gate:",name,flush=True)
        try:
            p=subprocess.run(args,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,encoding="utf-8",errors="replace",timeout=360)
            code,log=p.returncode,p.stdout
        except subprocess.TimeoutExpired as e:
            code,log=124,e.stdout or ""
            if isinstance(log,bytes):log=log.decode("utf-8","replace")
        (report/(name+".log")).write_text(log,encoding="utf-8")
        ok=passed(code,log,minimum)
        if not ok: print("P03 gate failed:",name,"See",report,flush=True)
        return ok
    if not job("import",common+["--editor","--import","--quit"]):
        return None
    if job("contacts",common+["--script","res://tests/anfa_production_review_test.gd","--"]+flags,70):
        if job("strict-grip",common+["--script","res://tests/anfa_p03_grip_gate.gd","--"]+flags,73):
            return "full-preview"
    # Do not waive failed grip checks. Independently prove the restricted mode,
    # including explicit fallback when tools are equipped.
    if job("locomotion-only",common+["--script","res://tests/anfa_p03_locomotion_gate.gd","--"]+flags+[LOCOMOTION_FLAG],45):
        return "locomotion-only"
    return None

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("input",nargs="?",type=Path)
    p.add_argument("--coastal",action="store_true")
    p.add_argument("--baseline",action="store_true",help="Use shipped art only; keep normal saves")
    p.add_argument("--godot",default=play_coastal.engine())
    p.add_argument("--self-test",action="store_true")
    args=p.parse_args()
    if args.self_test:
        return 0 if unittest.TextTestRunner(verbosity=2).run(unittest.defaultTestLoader.loadTestsFromTestCase(Tests)).wasSuccessful() else 1
    exe=args.godot
    if args.input and args.input.suffix.lower()==".exe":exe=str(args.input.resolve())
    if not exe or not Path(exe).is_file():
        print("Set GODOT_EXE to your installed Godot executable.")
        return 2
    coastal=find(play_coastal.ZIP_NAME)
    anfa=find(ZIP)
    if args.input and args.input.suffix.lower()==".zip":
        if args.input.name==ZIP:anfa=args.input.resolve()
        else:coastal=args.input.resolve()
    # Normal play uses the self-contained private main checkout; an explicit
    # ZIP argument still invokes the existing isolated native preflight.
    bundled = not args.baseline and not (args.input and args.input.name == ZIP) and bundled_model() is not None
    if bundled:anfa=None
    if args.baseline:coastal=anfa=None
    with tempfile.TemporaryDirectory(prefix="wildhaven-unified-") as temp:
        work=Path(temp)
        flags=["--anfa-baseline"] if args.baseline else []
        if coastal:
            try:
                folder=work/"coastal";folder.mkdir()
                asset=play_coastal.unpack(coastal,folder)
                flags.append("--environment-main-asset="+str(asset))
                print("Verified coastal art",flush=True)
            except (OSError,ValueError,zipfile.BadZipFile) as e:
                print("Coastal fallback:",e,flush=True)
        if anfa:
            try:
                asset=unpack(anfa,work/MODEL)
                report=PROJECT/".godot"/"qa-reports"/("p03-activation-"+secrets.token_hex(8))
                report.mkdir(parents=True,exist_ok=False)
                mode=preflight(exe,asset,work,report)
                if mode:
                    flags.extend([FLAG,"--anfa-review-asset="+str(asset)])
                    if mode=="locomotion-only":
                        flags.append(LOCOMOTION_FLAG)
                        print("P03 locomotion gate passed; tool use retains shipped avatar.",flush=True)
                    else: print("P03 contact and strict grip fixtures passed; enabling private conditional preview.",flush=True)
                else:
                    flags.append("--anfa-baseline")
                    print("P03 rejected; retaining shipped character.",flush=True)
            except (OSError,ValueError,zipfile.BadZipFile) as e:
                flags.append("--anfa-baseline")
                print("P03 fallback:",e,flush=True)
        elif bundled:
            print("Exact P03 bundled in official game. Godot will load it automatically.",flush=True)
        elif not args.baseline:
            print("Optional private P03 package:",URL,flush=True)
            print("Place exact ZIP in Downloads or beside PLAY-WILDHAVEN.cmd.",flush=True)
        print("Opening official game; normal save namespace unchanged.",flush=True)
        return subprocess.run([exe,"--path",str(PROJECT)]+(["--"]+flags if flags else []),check=False).returncode

class Tests(unittest.TestCase):
    def test_verdict(self):
        self.assertTrue(passed(0,"ANFA PRODUCTION REVIEW: 73 checks, 0 failures",73))
        self.assertFalse(passed(0,"ANFA PRODUCTION REVIEW: 72 checks, 0 failures",73))
        self.assertFalse(passed(0,"SCRIPT ERROR: broken\nANFA PRODUCTION REVIEW: 73 checks, 0 failures",73))
        self.assertFalse(passed(1,"ANFA PRODUCTION REVIEW: 73 checks, 0 failures",73))
    def test_isolated(self):
        self.assertIn("WILDHAVEN-ANFA-REVIEW-0123456789abcdef",isolated('config/name="Game"',"0123456789abcdef"))
        with self.assertRaises(ValueError):isolated('config/name="Game"\nconfig/use_custom_user_dir=true',"0123456789abcdef")
    def test_wrong_archive(self):
        with tempfile.TemporaryDirectory() as t:
            p=Path(t)/"wrong.zip";p.write_bytes(b"fake")
            with self.assertRaises(ValueError):unpack(p,Path(t)/MODEL)
            self.assertFalse((Path(t)/MODEL).exists())

if __name__=="__main__":raise SystemExit(main())
