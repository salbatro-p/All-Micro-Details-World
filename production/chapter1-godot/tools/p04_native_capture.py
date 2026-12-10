"""Run actual isolated P04 native import, policy tests and continuous graphical capture.
Movie Maker output is not real-time performance evidence. Do not overwrite existing evidence.
"""
import argparse, json, os, shutil, subprocess, tempfile, secrets
from pathlib import Path
import play_unified as unified

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--godot",required=True)
    p.add_argument("--asset-zip",required=True,type=Path)
    p.add_argument("--evidence-dir",required=True,type=Path)
    args=p.parse_args()
    exe=shutil.which(args.godot) or str(Path(args.godot).resolve())
    if not Path(exe).is_file():p.error("Godot executable not found")
    evidence=args.evidence_dir.resolve()
    evidence.mkdir(parents=True,exist_ok=False)
    with tempfile.TemporaryDirectory(prefix="wildhaven-p04-") as d:
        temp=Path(d)
        asset=unified.unpack(args.asset_zip.resolve(),temp/unified.MODEL)
        project=temp/"project"
        shutil.copytree(unified.PROJECT,project,ignore=shutil.ignore_patterns(".godot","build","builds","__pycache__","export_credentials.cfg"))
        cfg=project/"project.godot"
        cfg.write_text(unified.isolated(cfg.read_text(encoding="utf-8"),secrets.token_hex(8)),encoding="utf-8")
        common=[exe,"--path",str(project)]
        jobs=[("import",common+["--headless","--editor","--import","--quit"],240)]
        for test in ["p04_contact_policy_test","p04_motion_policy_test","p04_mountain_contact_policy_test","mountain_climb_test","p04_exhaustion_test","p04_ledge_policy_test","camera_feel_test","axe_contact_test","fieldcraft_v16_test"]:
            jobs.append((test,common+["--headless","--script","res://tests/"+test+".gd","--","--qa-fresh","--qa-campaign"],360))
        flags=["--qa-fresh","--qa-campaign","--anfa-review-test",unified.FLAG,"--anfa-review-test-asset="+str(asset)]
        jobs.append(("grip",common+["--headless","--script","res://tests/anfa_p03_grip_gate.gd","--"]+flags,360))
        mountain_flags=["--qa-fresh","--qa-campaign",unified.FLAG,"--p04-climb-review","--anfa-review-asset="+str(asset)]
        jobs.append(("mountain-avatar",common+["--headless","--script","res://tests/p04_mountain_avatar_test.gd","--"]+mountain_flags,360))
        results={}
        for name,cmd,timeout in jobs:
            print("P04",name,flush=True)
            try:
                r=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,encoding="utf-8",errors="replace",timeout=timeout)
                code,log=r.returncode,r.stdout
            except subprocess.TimeoutExpired as e:
                code,log=124,e.stdout or b""
                if isinstance(log,bytes):log=log.decode("utf-8","replace")
            (evidence/(name+".log")).write_text(log,encoding="utf-8")
            results[name]={"exit":code,"passed":unified.passed(code,log,73 if name=="grip" else None)}
            if name=="import" and not results[name]["passed"]:break
        if results.get("import",{}).get("passed"):
            video=evidence/"p04-native.avi"
            report=evidence/"route.json"
            cmd=common+["--resolution","1280x720","--write-movie",str(video),"--fixed-fps","30","--script","res://tests/p04_native_playthrough.gd","--","--qa-fresh","--qa-campaign",unified.FLAG,"--anfa-review-asset="+str(asset),"--p04-report="+str(report)]
            try:
                r=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,encoding="utf-8",errors="replace",timeout=1800)
                code,log=r.returncode,r.stdout
            except subprocess.TimeoutExpired as e:
                code,log=124,e.stdout or b""
                if isinstance(log,bytes):log=log.decode("utf-8","replace")
            (evidence/"movie.log").write_text(log,encoding="utf-8")
            data=json.loads(report.read_text(encoding="utf-8")) if report.is_file() else {}
            results["route"]={"exit":code,"passed":unified.passed(code,log) and data.get("failures")==0 and video.is_file() and video.stat().st_size>10000,"movie_bytes":video.stat().st_size if video.is_file() else 0}
        (evidence/"summary.json").write_text(json.dumps(results,indent=2),encoding="utf-8")
        return 0 if results and all(r["passed"] for r in results.values()) and "route" in results else 1
if __name__=="__main__":raise SystemExit(main())
