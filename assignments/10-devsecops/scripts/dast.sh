#!/usr/bin/env bash
set -euo pipefail
LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$LAB_DIR"
mkdir -p reports/dast
compose=(docker compose -p rzps-lab10 -f "$LAB_DIR/compose.yaml")
cleanup() {
  "${compose[@]}" logs --no-color > reports/dast/application.log 2>&1 || true
  "${compose[@]}" down --volumes --remove-orphans
}
trap cleanup EXIT
"${compose[@]}" up -d --build --wait --wait-timeout 120

# ZAP and web use the same Docker network. No host port is needed.
set +e
docker run --rm --network rzps-lab10_default \
  --user "$(id -u):$(id -g)" \
  --workdir /tmp \
  -e HOME=/tmp \
  -e JAVA_TOOL_OPTIONS=-Duser.home=/tmp \
  -v "$LAB_DIR/reports/dast:/zap/wrk:rw" \
  ghcr.io/zaproxy/zaproxy:stable \
  zap-full-scan.py -t http://web:8080/ -m 1 \
  -J zap.json -r zap.html \
  -z "-config ascan.maxScanDurationInMins=5"
scan_status=$?
set -e
# 0 = no findings, 1 = FAIL findings, 2 = WARN findings, 3 = tool error.
printf '%s\n' "$scan_status" > reports/dast/exit-code.txt
if [[ "$scan_status" -gt 2 ]]; then
  exit "$scan_status"
fi
test -s reports/dast/zap.json
test -s reports/dast/zap.html
echo "ZAP completed (exit $scan_status). See reports/dast."
