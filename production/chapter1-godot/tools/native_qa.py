"""Run a fail-closed native regression gate; never launch a normal save."""
import argparse
import datetime as dt
import json
import os
from pathlib import Path
import re
import secrets
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[1]
SUITES = {
    'chapter_test': False, 'interaction_test': False, 'physics_test': False,
    'recovery_test': False, 'player_pass_v24_test': False,
    'expedition_focus_test': False, 'first_expedition_test': True,
    'clear_controls_test': True, 'field_kit_layout_test': True,
    'fieldcraft_v16_test': False, 'axe_contact_test': True,
    'quartz_lookout_test': True, 'shore_span_test': True, 'wind_survey_test': False,
    'wildlife_test': False, 'ocean_test': False, 'camera_feel_test': False,
    'anfa_quality_test': False, 'environment_visual_test': False,
}
EXTENDED_SUITES = {
    'contact_route_test': False, 'object_collision_test': False,
    'presentation_test': False, 'spatial_integrity_test': False,
    'coastal_flow_test': False, 'mesh_fidelity_test': False,
    'async_terrain_test': True, 'stone_relay_test': True,
    'relay_chart_test': True, 'lantern_headland_test': True,
    'shore_replay_test': True, 'calibration_v15_test': False,
    'contact_v17_test': False, 'first_light_v14_test': False,
    'foundation_v12_test': False, 'modular_v13_test': False,
    'p00_legacy_crate_test': False, 'p01_asset_test': False,
}
SUMMARY = re.compile(r'\b(\d+)\s+checks,\s*(\d+)\s+failures\b', re.I)
ERROR = re.compile(r'(?im)^\s*(?:SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL(?:\s|:)|Parse Error:)')

def verdict(code, output, needs_summary=True):
    matches = SUMMARY.findall(output)
    if code != 0 or ERROR.search(output):
        return False, 'exit or engine error', 0
    if not needs_summary:
        return True, 'command completed', 0
    if len(matches) != 1 or int(matches[0][0]) < 1 or int(matches[0][1]) != 0:
        return False, 'missing, ambiguous or failed assertions', 0
    return True, 'assertions reported', int(matches[0][0])

def command(exe, project, name, campaign=False):
    common = [exe, '--headless', '--path', str(project)]
    if name == 'import':
        return common + ['--editor', '--import', '--quit']
    return common + ['--script', 'res://tests/' + name + '.gd', '--', '--qa-fresh'] + (['--qa-campaign'] if campaign else [])

def campaign_commands(exe, project, slot):
    if not re.fullmatch(r'[0-9a-f]{12}', slot):
        raise ValueError('Expected a unique 12-digit hexadecimal QA slot')
    writer = command(exe, project, 'campaign_integration', True) + ['--campaign-slot=' + slot]
    return [('campaign_write', writer), ('campaign_read', writer + ['--campaign-read'])]

def invoke(args, timeout):
    try:
        p = subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           text=True, encoding='utf-8', errors='replace', timeout=timeout)
        return p.returncode, p.stdout
    except subprocess.TimeoutExpired as e:
        output = e.stdout or b''
        if isinstance(output, bytes):
            output = output.decode('utf-8', errors='replace')
        return 124, output + '\nTIMEOUT\n'
    except OSError as e:
        return 127, str(e)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--godot', default=os.environ.get('GODOT_EXE', 'godot'))
    parser.add_argument('--timeout', type=int, default=240)
    parser.add_argument('--suite', choices={**SUITES, **EXTENDED_SUITES}, action='append')
    parser.add_argument('--self-test', action='store_true')
    parser.add_argument('--ui-capture', action='store_true', help='Additionally run graphical Field Kit fixture on the isolated copy and preserve real screenshots; requires a display')
    parser.add_argument('--campaign', action='store_true', help='Also run fresh save and independent Continue processes in the same isolated QA slot')
    parser.add_argument('--extended', action='store_true', help='Include 16 additional current-main collision, terrain, coastal and progression suites')
    args = parser.parse_args()
    if args.self_test:
        return 0 if unittest.TextTestRunner(verbosity=2).run(unittest.defaultTestLoader.loadTestsFromTestCase(RunnerTests)).wasSuccessful() else 1
    if args.timeout < 1:
        parser.error('timeout must be positive')
    exe = shutil.which(args.godot) or (str(Path(args.godot).resolve()) if Path(args.godot).is_file() else None)
    if not exe:
        print('Godot executable unavailable; native gate NOT RUN.', file=sys.stderr)
        return 2
    if not (ROOT / 'project.godot').is_file():
        print('Canonical project not found.', file=sys.stderr)
        return 2
    stamp = dt.datetime.now(dt.timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
    report_dir = ROOT / '.godot' / 'qa-reports' / stamp
    report_dir.mkdir(parents=True, exist_ok=False)
    code, version = invoke([exe, '--version'], 20)
    revision_code, revision = invoke(['git', '-C', str(ROOT), 'rev-parse', 'HEAD'], 10)
    dirty_code, dirty = invoke(['git', '-C', str(ROOT), 'status', '--porcelain'], 10)
    report = {'utc': stamp, 'engine': version.strip(), 'revision': revision.strip() if revision_code == 0 else None,
              'working_tree_clean': not bool(dirty.strip()) if dirty_code == 0 else None,
              'mode': 'headless only; no visual, performance or human certification', 'results': []}
    available = {**SUITES, **EXTENDED_SUITES}
    selected = list(dict.fromkeys(args.suite or (available if args.extended else SUITES)))
    report['scope'] = 'selected' if args.suite else ('extended current-main regression' if args.extended else 'first-expedition regression')
    report['campaign_requested'] = args.campaign
    report['full_gate_requested'] = args.campaign and not args.suite
    report['campaign_slot'] = secrets.token_hex(6) if args.campaign else None
    # Copy project source, exclude editor cache/build outputs; unique user:// project name.
    with tempfile.TemporaryDirectory(prefix='wildhaven-qa-') as tmp:
        project = Path(tmp) / 'project'
        shutil.copytree(ROOT, project, ignore=shutil.ignore_patterns('.godot', 'build', 'builds', '__pycache__', 'export_credentials.cfg'))
        cfg = project / 'project.godot'
        source = cfg.read_text(encoding='utf-8')
        source, count = re.subn(r'(?m)^config/name=.*$', 'config/name="WILDHAVEN-QA-' + stamp + '"', source)
        if count != 1 or 'config/custom_user_dir_name' in source or 'config/use_custom_user_dir=true' in source:
            print('Cannot establish isolated user data namespace; aborted.', file=sys.stderr)
            return 2
        cfg.write_text(source, encoding='utf-8')
        (project / 'build').mkdir(exist_ok=True)
        jobs = [(name, command(exe, project, name, available.get(name, False))) for name in ['import'] + selected]
        if args.campaign:
            jobs += campaign_commands(exe, project, report['campaign_slot'])
        if args.ui_capture:
            graphical = command(exe, project, 'field_kit_layout_test', True)
            graphical.remove('--headless')
            jobs.append(('ui_capture', graphical))
        report['mode'] = 'headless plus graphical Field Kit capture; no human or AAA certification' if args.ui_capture else report['mode']
        for name, cmd in jobs:
            # A failed writer must never be treated as a valid Continue checkpoint.
            if name == 'campaign_read' and not report['results'][-1]['passed']:
                print('SKIP campaign_read: writer failed', flush=True)
                break
            start = time.monotonic()
            status, output = invoke(cmd, args.timeout)
            passed, reason, checks = verdict(status, output, name != 'import')
            if name == 'ui_capture':
                expected = ('title-art.jpg', 'opening-art.jpg', 'pause-art.jpg', 'survival-hud.jpg', 'settings-art.jpg', 'kit-art.jpg', 'kit-locked.jpg', 'kit-scrolled.jpg', 'kit-ready.jpg', 'technology-art.jpg', 'asag-art.jpg')
                captured = []
                for filename in expected:
                    source = project / 'build' / filename
                    if source.is_file() and source.stat().st_size > 0:
                        shutil.copy2(source, report_dir / filename)
                        captured.append(filename)
                report['ui_screenshots'] = captured
                if len(captured) != len(expected):
                    passed, reason = False, 'missing graphical screenshots'
            (report_dir / (name + '.log')).write_text(output, encoding='utf-8')
            report['results'].append({'name': name, 'passed': passed, 'reason': reason, 'exit': status,
                                      'checks': checks, 'seconds': round(time.monotonic()-start, 2)})
            print(('PASS' if passed else 'FAIL') + ' ' + name + ' ' + reason, flush=True)
            if not passed and name == 'import':
                break
    report['passed'] = code == 0 and len(report['results']) == len(jobs) and all(row['passed'] for row in report['results'])
    report['checks'] = sum(row['checks'] for row in report['results'])
    (report_dir / 'report.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    print('Evidence:', report_dir / 'report.json')
    return 0 if report['passed'] else 1

class RunnerTests(unittest.TestCase):
    def test_pass(self): self.assertEqual(verdict(0, 'WILDHAVEN: 12 checks, 0 failures'), (True, 'assertions reported', 12))
    def test_nonzero(self): self.assertFalse(verdict(1, '12 checks, 0 failures')[0])
    def test_script_error(self): self.assertFalse(verdict(0, 'SCRIPT ERROR: broken\n12 checks, 0 failures')[0])
    def test_missing(self): self.assertFalse(verdict(0, 'Godot started')[0])
    def test_failure(self): self.assertFalse(verdict(0, '12 checks, 1 failures')[0])
    def test_zero(self): self.assertFalse(verdict(0, '0 checks, 0 failures')[0])
    def test_ambiguous(self): self.assertFalse(verdict(0, '1 checks, 0 failures\n2 checks, 0 failures')[0])
    def test_import(self): self.assertTrue(verdict(0, 'import complete', False)[0]); self.assertFalse(verdict(0, 'SHADER ERROR: invalid', False)[0])
    def test_flags(self): self.assertEqual(command('godot', Path('game'), 'first_expedition_test', True)[-2:], ['--qa-fresh', '--qa-campaign']); self.assertEqual(command('godot', Path('game'), 'player_pass_v24_test')[-1], '--qa-fresh')
    def test_campaign_pair(self):
        jobs = campaign_commands('godot', Path('game'), '012345abcdef')
        self.assertEqual([name for name, _ in jobs], ['campaign_write', 'campaign_read'])
        self.assertEqual(jobs[0][1][-3:], ['--qa-fresh', '--qa-campaign', '--campaign-slot=012345abcdef'])
        self.assertEqual(jobs[1][1], jobs[0][1] + ['--campaign-read'])
    def test_anfa_default_gate(self):
        self.assertIn('anfa_quality_test', SUITES)
        self.assertEqual(command('godot', Path('game'), 'anfa_quality_test')[-3:], ['res://tests/anfa_quality_test.gd', '--', '--qa-fresh'])
    def test_campaign_bad_slot(self):
        with self.assertRaises(ValueError): campaign_commands('godot', Path('game'), '../profile')
    def test_campaign_fail_marker(self):
        self.assertFalse(verdict(0, 'FAIL save rejected\n12 checks, 0 failures')[0])
    def test_invoke_timeout(self): self.assertEqual(invoke([sys.executable, '-c', 'import time;time.sleep(2)'], .05)[0], 124)

if __name__ == '__main__':
    raise SystemExit(main())
