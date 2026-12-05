"""Verify the sole canonical project in place, with process-isolated QA user data.

No cloned/renamed project, saved-game deletion, asset write, or branch mutation.
"""
import argparse
import json
import os
from pathlib import Path
import secrets
import subprocess
import time

import native_qa
import coastal_review

ROOT=Path(__file__).resolve().parents[1]
SEEDS=(54321,100579,29764,8063,29774)

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--godot',required=True)
    ap.add_argument('--evidence-dir',type=Path,required=True,help='New evidence directory outside the project')
    ap.add_argument('--asset',type=Path,help='Optional exact v1.1 GLB with the nine sibling maps')
    ap.add_argument('--regression',action='store_true',help='All native suites and independent save/Continue')
    ap.add_argument('--captures',action='store_true',help='Five fixed-camera views per shipped seed at 1080p')
    ap.add_argument('--routes',action='store_true',help='Actual native input routes for all shipped seeds')
    ap.add_argument('--headless-routes',action='store_true',help='Functional route coverage; never performance evidence')
    args=ap.parse_args()
    if not any((args.regression,args.captures,args.routes)):ap.error('Select --regression, --captures or --routes')
    if os.name!='nt':ap.error('This in-place runner requires verified Windows APPDATA isolation')
    output=args.evidence_dir.resolve()
    if output.exists():ap.error('Evidence directory must be new')
    if ROOT==output or ROOT in output.parents:ap.error('Evidence must remain outside the canonical project')
    if args.asset and (not args.asset.is_file() or args.asset.stat().st_size!=708888 or not coastal_review.verify(args.asset)):ap.error('Exact v1.1 kit and sibling maps required')
    output.mkdir(parents=True)
    env=os.environ.copy()
    # Godot Windows user-data isolation was verified in the actual engine.
    env['APPDATA']=str(output/'qa-userdata')
    report={'project':str(ROOT),'isolation':'per-process user-data environment, project unchanged','results':[]}
    jobs=[]
    if args.regression:
        for name,campaign in {**native_qa.SUITES,**native_qa.EXTENDED_SUITES}.items():
            jobs.append((name,native_qa.command(args.godot,ROOT,name,campaign),True))
        jobs += [(name,cmd,True) for name,cmd in native_qa.campaign_commands(args.godot,ROOT,secrets.token_hex(6))]
    for mode in ('captures','routes'):
        if not getattr(args,mode):continue
        for seed in SEEDS:
            dest=output/mode;dest.mkdir(exist_ok=True)
            cmd=[args.godot]
            if mode=='routes' and args.headless_routes:cmd+=['--headless','--fixed-fps','60']
            cmd+=['--path',str(ROOT),'--audio-driver','Dummy','--script','res://tests/'+('environment_capture.gd' if mode=='captures' else 'seed_playtest.gd'),'--','--qa-fresh','--qa-campaign','--baseline-avatar','--seed='+str(seed)]
            cmd += ['--evidence='+str(dest)] if mode=='captures' else ['--seed-evidence='+str(dest)]
            if args.asset:cmd+=['--environment-main-asset='+str(args.asset.resolve())]
            jobs.append((mode+'-'+str(seed),cmd,mode=='routes'))
    for name,cmd,needs_summary in jobs:
        start=time.monotonic()
        try:
            p=subprocess.run(cmd,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,encoding='utf-8',errors='replace',timeout=360)
            passed,reason,checks=native_qa.verdict(p.returncode,p.stdout,needs_summary)
            if name.startswith('captures-'):
                seed=name.split('-')[1]
                data=json.loads((output/'captures'/(seed+'-render.json')).read_text(encoding='utf-8'))
                passed=passed and len(data['views'])==5 and all(v['capture_ok'] for v in data['views'])
            (output/(name+'.log')).write_text(p.stdout,encoding='utf-8')
            row={'name':name,'passed':bool(passed),'checks':checks,'reason':reason,'exit':p.returncode,'seconds':round(time.monotonic()-start,2)}
        except (OSError,ValueError,subprocess.TimeoutExpired) as exc:
            row={'name':name,'passed':False,'checks':0,'reason':str(exc)}
        report['results'].append(row)
        (output/'report.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
        print('PASS' if row['passed'] else 'FAIL',name,flush=True)
        if name=='campaign_write' and not row['passed']:break
    report['passed']=len(report['results'])==len(jobs) and all(x['passed'] for x in report['results'])
    report['checks']=sum(x['checks'] for x in report['results'])
    (output/'report.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    return 0 if report['passed'] else 1

if __name__=='__main__':raise SystemExit(main())
