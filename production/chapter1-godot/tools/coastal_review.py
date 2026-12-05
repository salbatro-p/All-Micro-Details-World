"""Private coastal kit play/review; existing native seed routes, isolated saves."""
import argparse, hashlib, json, re, secrets, shutil, subprocess, sys, tempfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
KIT_SHA="4a5e7542099b541eb2436871ca2253775cc8ea4d18c7784f454c5bdbade27982"
KIT_SIZE=241556
SEEDS=(54321,100579,29764,8063,29774)
ERROR=re.compile(r"(?im)^\s*(?:SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL(?:\s|:)|Parse Error:)")
SUMMARY=re.compile(r"(?m)^WILDHAVEN SEED PLAYTEST: (\d+) checks, (\d+) failures\s*$")

MAP_SHA={
    "moss_albedo":"c1d24d7325cdceedfdd048d29117ef5c9b3abaab3fdc26227f0804ca26ab841e",
    "moss_normal":"77979cb184bb6b177c7e146085ac86db1c1b5ca00678a6ddec021ed27fb33530",
    "moss_roughness":"76dc635fa9e95bf456507ed30f44ca8bc55bbb96938a0d510845fd0f4cfa4cce",
    "soil_albedo":"2a09d3d36859936c8f1f0a13b9f55eae0d58ded9d0545ed4a07e808f6c434eb0",
    "soil_normal":"1eb8b90e7dc00c7b086ddba005bc4d516f0573234ecbee8677621073410d9117",
    "soil_roughness":"a942ff79930e6c269792afaca7ea5a50f6eefad89b4209fb5aede6df43680723",
    "stone_albedo":"cf99899e104b5f5aa067b12e4bb6be3bef5d77c527a4a1c1779f92a21c336173",
    "stone_normal":"b76e37be2c21b869b262bb05cdd58817de4647a5d504c9159817f50449552e61",
    "stone_roughness":"208738bebbf2877bf8bfb8a6b6b8f8571d00b0821bb94ff2b35ed4ebeab3520c",
}

def verify(path):
    if not path.is_file() or (path.stat().st_size,hashlib.sha256(path.read_bytes()).hexdigest()) not in ((KIT_SIZE,KIT_SHA),(708888,"dd04ec4de53ac7cd73e98a702f2a740817591c38441ab89a5343f25ae28565d5")):
        return False
    return all((p:=path.parent/(n+".png")).is_file() and hashlib.sha256(p.read_bytes()).hexdigest()==digest for n,digest in MAP_SHA.items())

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
    if not verify(asset):ap.error("Exact GLB and nine exact hashed sibling maps required")
    exe=shutil.which(args.godot) or (str(Path(args.godot).resolve()) if Path(args.godot).is_file() else None)
    if not exe:ap.error("Installed Godot executable required")
    if not scratch.is_dir() or shutil.disk_usage(scratch).free<1024**3:ap.error("Existing scratch directory with at least 1 GiB free required")
    if out.exists():ap.error("Evidence directory must not exist")
    out.mkdir(parents=True)
    token=secrets.token_hex(8)
    # Interactive owner preview has persistent private saves; test runs remain unique.
    name="WILDHAVEN-ENV-REVIEW-owner" if args.play and asset.stat().st_size==708888 else "WILDHAVEN-ENV-REVIEW-"+token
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
            pair={}
            for profile in ("baseline","review"):
                folder=out/profile
                folder.mkdir(exist_ok=True)
                # Each seed/profile has a unique user:// namespace, even if QA save behavior changes.
                cfg.write_text(re.sub(r"(?m)^config/name=.*$",f'config/name="{name}-{profile}-{seed}"',src),encoding="utf-8")
                cmd=[exe]+(["--headless","--fixed-fps","60"] if args.headless else [])+["--path",str(project),"--script","res://tests/seed_playtest.gd","--","--qa-fresh","--qa-campaign","--baseline-avatar","--seed="+str(seed),"--seed-evidence="+str(folder)]
                if profile=="review":cmd.append("--environment-review-asset="+str(asset))
                code,log=run(cmd,folder/(str(seed)+".log"),360)
                matches=SUMMARY.findall(log)
                data_path=folder/(str(seed)+"-baseline.json")
                try:data=json.loads(data_path.read_text(encoding="utf-8")) if data_path.is_file() else {}
                except (OSError,ValueError):data={}
                capture_names=[f"{seed}-baseline-{label}.png" for label in ("opening","axe","lookout","inlet","inlet-left")]
                captures=args.headless or all((folder/n).is_file() and (folder/n).stat().st_size>0 for n in capture_names)
                imported=(profile=="baseline" and "COAST ART REVIEW PAIRS: " not in log) or (profile=="review" and re.search(r"COAST ART REVIEW PAIRS: [1-9][0-9]*",log) is not None)
                passed=code==0 and not ERROR.search(log) and len(matches)==1 and int(matches[0][0])>=(40 if profile=="review" else 36) and int(matches[0][1])==0 and data.get("seed")==seed and data.get("failures")==0 and data.get("checks")==int(matches[0][0]) and imported and captures
                pair[profile]={"passed":bool(passed),"checks":data.get("checks"),"frame_ms":data.get("frame_ms"),"captures":bool(captures)}
                print("PASS" if passed else "FAIL",seed,profile,flush=True)
            base=pair["baseline"].get("frame_ms") or {}
            review=pair["review"].get("frame_ms") or {}
            ratio=review.get("p95",0)/base["p95"] if base.get("p95",0)>0 and review.get("p95",0)>0 and not args.headless else None
            pair["review_p95_over_baseline"]=ratio
            pair["target_60fps_p95_met"]=review.get("p95",float("inf"))<=1000/60 if not args.headless and review else None
            result["results"].append({"seed":seed,"passed":all(pair[p]["passed"] for p in ("baseline","review")),"comparison":pair})
        result["passed"]=len(result["results"])==len(SEEDS) and all(x["passed"] for x in result["results"])
        (out/"report.json").write_text(json.dumps(result,indent=2),encoding="utf-8")
        return 0 if result["passed"] else 1

if __name__=="__main__":raise SystemExit(main())
