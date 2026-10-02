#!/usr/bin/env python3
"""Compare a complete baseline ZIP against this project; require exact artwork."""
from pathlib import Path
import argparse
import hashlib
import json
import zipfile

ROOT = Path(__file__).resolve().parents[1]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    missing, changed, art_changes = [], [], []
    artwork_count = 0
    baseline_count = 0
    with zipfile.ZipFile(args.baseline) as archive:
        for entry in archive.infolist():
            if entry.is_dir():
                continue
            relative = Path(entry.filename).relative_to("bonekeep")
            baseline_count += 1
            current = ROOT / relative
            if not current.is_file():
                missing.append(str(relative))
                continue
            original = archive.read(entry)
            different = hashlib.sha256(original).digest() != hashlib.sha256(current.read_bytes()).digest()
            if different:
                changed.append(str(relative))
            if relative.parts[0] in ("assets", "art_source"):
                artwork_count += 1
                if different:
                    art_changes.append(str(relative))
    report = {
        "baseline": args.baseline.name,
        "baseline_sha256": hashlib.sha256(args.baseline.read_bytes()).hexdigest(),
        "baseline_files": baseline_count,
        "missing_paths": missing,
        "artwork_files_verified": artwork_count,
        "artwork_changes": art_changes,
        "changed_baseline_paths": changed,
        "passed": not missing and not art_changes,
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
    return 0 if report["passed"] else 1

if __name__ == "__main__":
    raise SystemExit(main())
