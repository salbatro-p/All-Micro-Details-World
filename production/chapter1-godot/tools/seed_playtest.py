"""Isolated native-input routes across the five shipped seeds; no human/art certification."""
import argparse
import datetime as dt
import hashlib
import json
import os
from pathlib import Path
import secrets
import shutil
import subprocess
import tempfile

import anfa_review as review
from native_qa import invoke, verdict

ROOT = Path(__file__).resolve().parents[1]
SEEDS = [54321, 100579, 29764, 8063, 29774]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--godot', default=os.environ.get('GODOT_EXE', 'godot'))
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--asset', type=Path, help='Exact private v0.7 GLB, stored outside the repository')
    mode.add_argument('--baseline', action='store_true', help='Use the normal default avatar for comparison')
    parser.add_argument('--seed', type=int, choices=SEEDS, action='append')
    parser.add_argument('--headless', action='store_true', help='Accelerated functional checks only; no GPU performance evidence')
    parser.add_argument('--evidence-dir', type=Path)
    args = parser.parse_args()
    exe = shutil.which(args.godot) or (str(args_path.resolve()) if (args_path := Path(args.godot)).is_file() else None)
    if not exe:
        parser.error('Installed Godot executable required')
    asset = args.asset.resolve() if args.asset else None
    if asset is not None and not review.verified_asset(asset):
        parser.error('Exact verified private v0.7 GLB required')
    stamp = dt.datetime.now(dt.timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
    out = (args.evidence_dir or ROOT / '.godot' / 'qa-reports' / ('seeds-' + stamp)).resolve()
    out.mkdir(parents=True, exist_ok=True)
    seeds = list(dict.fromkeys(args.seed or SEEDS))
    # Reject reuse of a measured run, including its immutable screenshots.
    profile = 'baseline' if args.baseline else 'candidate'
    if (out / 'report.json').exists() or any((out / f'{seed}-{profile}.json').exists() for seed in seeds):
        parser.error('Evidence directory already contains a run; choose a new directory')
    token = secrets.token_hex(8)
    revision = subprocess.run(['git', '-C', str(ROOT), 'rev-parse', 'HEAD'], capture_output=True, text=True)
    source_hashes = {str(p.relative_to(ROOT)).replace('\\', '/'): hashlib.sha256(p.read_bytes()).hexdigest()
                     for p in sorted(ROOT.rglob('*')) if p.is_file() and '.godot' not in p.parts
                     and not any(part in p.parts for part in ('build', 'builds', '__pycache__'))
                     and p.suffix in ('.gd', '.gdshader', '.tscn', '.godot', '.py')}
    report = {'utc': stamp, 'revision': revision.stdout.strip() if revision.returncode == 0 else None,
              'source_sha256': source_hashes, 'asset_sha256': review.SHA if asset else None,
              'scope': 'native scripted first-tool/camp and continuous lower/ridge coastal routes; not unaided player acceptance',
              'renderer': 'headless functional only' if args.headless else 'real GPU, 1920x1080, vsync disabled',
              'profile': profile, 'isolated_profile': review.PREFIX + token, 'results': []}
    with tempfile.TemporaryDirectory(prefix='wildhaven-seed-playtest-') as temp:
        project = Path(temp) / 'project'
        shutil.copytree(ROOT, project, ignore=shutil.ignore_patterns('.godot', 'build', 'builds', '__pycache__', 'export_credentials.cfg'))
        cfg = project / 'project.godot'
        cfg.write_text(review.isolated_config(cfg.read_text(encoding='utf-8'), token), encoding='utf-8')
        code, output = invoke([exe, '--headless', '--path', str(project), '--editor', '--import', '--quit'], 240)
        (out / 'import.log').write_text(output, encoding='utf-8')
        imported, reason, _ = verdict(code, output, False)
        report['import'] = {'passed': imported, 'exit': code, 'reason': reason}
        if imported:
            for seed in seeds:
                command = [exe] + (['--headless', '--fixed-fps', '60'] if args.headless else [])
                command += ['--path', str(project), '--script', 'res://tests/seed_playtest.gd', '--',
                            '--qa-fresh', '--qa-campaign', '--anfa-review-test', '--seed=' + str(seed),
                            '--seed-evidence=' + str(out)]
                command += ['--anfa-review-asset=' + str(asset)] if asset else ['--baseline-avatar']
                code, output = invoke(command, 360)
                (out / f'{seed}.log').write_text(output, encoding='utf-8')
                passed, reason, checks = verdict(code, output)
                result_path = out / f'{seed}-{profile}.json'
                result = json.loads(result_path.read_text(encoding='utf-8')) if result_path.exists() else {}
                passed = passed and result.get('seed') == seed and result.get('failures') == 0 and result.get('checks') == checks
                report['results'].append({'seed': seed, 'passed': passed, 'reason': reason, 'exit': code, 'checks': checks})
                print(('PASS' if passed else 'FAIL'), seed, output[-2400:], flush=True)
    report['passed'] = imported and len(report['results']) == len(seeds) and all(row['passed'] for row in report['results'])
    (out / 'report.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    print('Evidence:', out, flush=True)
    return 0 if report['passed'] else 1


if __name__ == '__main__':
    raise SystemExit(main())
