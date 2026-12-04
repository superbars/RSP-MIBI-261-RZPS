#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$LAB_DIR/reports/sast"
set +e
bandit -r "$LAB_DIR/../07-course-web/app" -f json -o "$LAB_DIR/reports/sast/bandit.json"
scan_status=$?
set -e
if [[ "$scan_status" -gt 1 ]]; then
  exit "$scan_status"
fi
python3 - "$LAB_DIR/reports/sast/bandit.json" <<'PY'
import json
import sys
from pathlib import Path
report_path = Path(sys.argv[1])
report = json.loads(report_path.read_text())
lines = ["# Bandit results", ""]
for issue in report["results"]:
    lines.append(f"- {Path(issue['filename']).name}:{issue['line_number']} "
                 f"{issue['test_id']} {issue['issue_severity']}: {issue['issue_text']}")
if not report["results"]:
    lines.append("No findings.")
report_path.with_suffix(".md").write_text("\n".join(lines) + "\n")
if report.get("errors"):
    raise SystemExit("Bandit could not scan some files; see JSON errors")
print(f"Bandit completed: {len(report['results'])} findings. See reports/sast.")
PY
