#!/usr/bin/env python3
"""Run selected Godot checks in isolated save profiles and retain reviewable logs."""
from pathlib import Path
import argparse
import json
import os
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SUITES = ["animation_check", "reaction_animation_check", "reaction_ui_check",
          "reaction_check", "campaign_check", "heroes_menu_check", "gameplay_check", "crystal_check",
          "travel_response_check", "reaction_presentation_check", "response_effects_v19_check", "boss_presentation_v20_check", "boss_effects_v21_check", "wolf_presentation_v23_check", "wolf_awakening_v23_check", "campaign_reactions_v24_check", "inferno_v25_check", "sky_ruins_v26_check", "frostfall_check", "frostfall_motion_check", "frostfall_world_check", "v27_compatibility_check", "sunken_reach_v30_check", "audio_v30_check"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=shutil.which("godot") or "godot")
    parser.add_argument("--suite", action="append", choices=SUITES,
                        help="Repeat to select suites; omitted runs the complete suite list.")
    release = (ROOT / "VERSION.txt").read_text().strip()
    parser.add_argument("--output", type=Path, default=ROOT / "docs/qa" / f"v{release.split('.')[0]}")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    engine = subprocess.check_output([args.godot, "--version"], text=True).strip()
    report = {"version": (ROOT / "VERSION.txt").read_text().strip(),
              "engine": engine, "save_profiles": "isolated temporary XDG directories",
              "checks": [], "assertions": 0}
    with tempfile.TemporaryDirectory(prefix="bonekeep-checks-") as temporary:
        profile = Path(temporary)
        for suite in (args.suite or SUITES):
            env = dict(os.environ)
            env.update({"GODOT_SILENCE_ROOT_WARNING": "1",
                        "XDG_DATA_HOME": str(profile / suite / "data"),
                        "XDG_CONFIG_HOME": str(profile / suite / "config"),
                        "XDG_CACHE_HOME": str(profile / suite / "cache")})
            command = [args.godot, "--headless", "--path", str(ROOT),
                       "--script", f"res://tools/{suite}.gd"]
            try:
                completed = subprocess.run(command, env=env, text=True,
                                           stdout=subprocess.PIPE,
                                           stderr=subprocess.STDOUT, timeout=120)
            except subprocess.TimeoutExpired as error:
                output = error.stdout or ""
                if isinstance(output, bytes):
                    output = output.decode("utf-8", errors="replace")
                completed = subprocess.CompletedProcess(command, 124, output + "\nFAIL: suite timed out after 120 seconds\n")
            (args.output / f"{suite}.log").write_text(completed.stdout)
            match = re.search(r"PASS \((\d+) assertions\)", completed.stdout)
            passed = completed.returncode == 0 and match is not None and not re.search(
                r"(^|\n)(SCRIPT ERROR:|ERROR:|FAIL:)", completed.stdout)
            assertions = int(match[1]) if match else 0
            report["checks"].append({"suite": suite, "exit_code": completed.returncode,
                                     "passed": passed, "assertions": assertions})
            report["assertions"] += assertions
            print(f"{suite}: {'PASS' if passed else 'FAIL'} ({assertions} assertions)", flush=True)
    report["passed"] = all(check["passed"] for check in report["checks"])
    (args.output / "test_results.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"TOTAL: {report['assertions']} assertions; {'PASS' if report['passed'] else 'FAIL'}")
    return 0 if report["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
