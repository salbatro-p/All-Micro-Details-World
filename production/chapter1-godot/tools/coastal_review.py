"""Private coastal kit play/review; existing native seed routes, isolated saves."""
import argparse, hashlib, json, re, secrets, shutil, subprocess, sys, tempfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
KIT_SHA="4a5e7542099b541eb2436871ca2253775cc8ea4d18c7784f454c5bdbade27982"
KIT_SIZE=241556
SEEDS=(54321,100579,29764,8063,29774)
ERROR=re.compile(r"(?im)^\s*(?:SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL(?:\s|:)|Parse Error:)")
SUMMARY=re.compile(r"(?m)^WILDHAVEN SEED PLAYTEST: (\d+) checks, (\d+) failures\s*$")

def verify(path):
    return path.is_file() and (path.stat().st_size,hashlib.sha256(path.read_bytes()).hexdigest()) in ((KIT_SIZE,KIT_SHA),(708888,"dd04ec4de53ac7cd73e98a702f2a740817591c38441ab89a5343f25ae28565d5")) and all((path.parent/(n+"_"+m+".png")).is_file() for n in ("moss","soil","stone") for m in ("albedo","normal","roughness"))

def run(cmd, log, timeout):
    try:
        p=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,encoding="utf-8",errors="replace",timeout=timeout)
        code,out=p.returncode,p.stdout
    except subprocess.TimeoutExpired as e:
        code,out=124,e.stdout or ""
        if isinstance(out,bytes):out=out.decode("utf-8","replace")
        out+="\nTIMEOUT"
    log.write_text(out,encoding="utf-8")
    return code,out

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--asset",type=Path,required=True)
    ap.add_argument("--godot",required=True)
    ap.add_argument("--scratch",type=Path,required=True,help="Existing directory on disk with sufficient free space")
    ap.add_argument("--evidence-dir",type=Path,required=True,help="New output directory")
    ap.add_argument("--play",action="store_true")
    ap.add_argument("--headless",action="store_true",help="Functional routes only")
    args=ap.parse_args()
    asset=args.asset.resolve();scratch=args.scratch.resolve();out=args.evidence_dir.resolve()
    if not verify(asset):ap.error("Exact GLB and all nine sibling maps required; native gate also verifies map hashes")
    exe=shutil.which(args.godot) or (str(Path(args.godot).resolve()) if Path(args.godot).is_file() else None)
    if not exe:ap.error("Installed Godot executable required")
    if not scratch.is_dir() or shutil.disk_usage(scratch).free<1024**3:ap.error("Existing scratch directory with at least 1 GiB free required")
    if out.exists():ap.error("Evidence directory must not exist")
    out.mkdir(parents=True)
    token=secrets.token_hex(8);name="WILDHAVEN-ENV-REVIEW-"+token
    result={"kit_sha256":hashlib.sha256(asset.read_bytes()).hexdigest(),"scope":"isolated scripted routes, not human/art/shipping approval","profile":name,"renderer":"headless" if args.headless else "real renderer","results":[]}
    with tempfile.TemporaryDirectory(prefix="wildhaven-env-",dir=scratch) as tmp:
        project=Path(tmp)/"project"
        shutil.copytree(ROOT,project,ignore=shutil.ignore_patterns(".godot","build","builds","__pycache__","export_credentials.cfg"))
        cfg=project/"project.godot";src=cfg.read_text(encoding="utf-8")
        if re.search(r"(?m)^config/(?:custom_user_dir_name|use_custom_user_dir)\s*=",src):raise ValueError("Cannot isolate save directory")
        src,count=re.subn(r"(?m)^config/name=.*$",f'config/name="{name}"',src)
        if count!=1:raise ValueError("Ambiguous project name")
        cfg.write_text(src,encoding="utf-8")
        code,log=run([exe,"--headless","--path",str(project),"--editor","--import","--quit"],out/"import.log",240)
        result["import_pass"]=code==0 and not ERROR.search(log)
        if not result["import_pass"]:
            (out/"report.json").write_text(json.dumps(result,indent=2),encoding="utf-8");return 1
        print("Isolated profile:",name,flush=True)
        if args.play:
            return subprocess.run([exe,"--path",str(project),"--","--environment-review-asset="+str(asset)],check=False).returncode
        for seed in SEEDS:
            cmd=[exe]+(["--headless","--fixed-fps","60"] if args.headless else [])+["--path",str(project),"--script","res://tests/seed_playtest.gd","--","--qa-fresh","--qa-campaign","--baseline-avatar","--seed="+str(seed),"--seed-evidence="+str(out),"--environment-review-asset="+str(asset)]
            code,log=run(cmd,out/(str(seed)+".log"),360);matches=SUMMARY.findall(log)
            data_path=out/(str(seed)+"-baseline.json");data=json.loads(data_path.read_text(encoding="utf-8")) if data_path.is_file() else {}
            passed=code==0 and not ERROR.search(log) and len(matches)==1 and int(matches[0][0])>=40 and int(matches[0][1])==0 and data.get("seed")==seed and data.get("failures")==0 and data.get("checks")==int(matches[0][0]) and "COAST ART REVIEW PAIRS: " in log
            result["results"].append({"seed":seed,"passed":bool(passed),"checks":data.get("checks"),"frame_ms":data.get("frame_ms")})
            print("PASS" if passed else "FAIL",seed,flush=True)
        result["passed"]=len(result["results"])==len(SEEDS) and all(x["passed"] for x in result["results"])
        (out/"report.json").write_text(json.dumps(result,indent=2),encoding="utf-8")
        return 0 if result["passed"] else 1

if __name__=="__main__":raise SystemExit(main())
