#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ERRORS=0
for f in "$ROOT"/scripts/*.sh; do
  if bash -n "$f"; then echo "PASS bash syntax: ${f#$ROOT/}"; else ERRORS=$((ERRORS+1)); fi
done
for f in "$ROOT"/scripts/*.py; do
  if python3 -m py_compile "$f"; then echo "PASS python syntax: ${f#$ROOT/}"; else ERRORS=$((ERRORS+1)); fi
done
for f in SKILL.md README.md references/ODATT_STYLE_AND_CONTEXT.md references/OPEN_SOURCE_REFERENCES.md container/Dockerfile container/README.md scripts/doctor.sh scripts/get_godot_bin.sh scripts/provision_runtime.sh scripts/run_headless_check.sh scripts/run_project_tests.sh scripts/run_visual_capture.sh scripts/capture_x11_session.sh scripts/image_metrics.py scripts/compare_images.py scripts/show_image.py scripts/run_in_docker.sh scripts/odatt_validate.sh scripts/odatt_retest.sh references/ODATT_EXECUTION_PROFILE.md references/ODATT_CHANGE_PROTOCOL.md references/ODATT_START_PROMPT.md tests/test_odatt_validate.sh; do
  if [[ -s "$ROOT/$f" ]]; then echo "PASS file: $f"; else echo "FAIL missing/empty: $f"; ERRORS=$((ERRORS+1)); fi
done
if grep --exclude=validate_bundle.sh -E '/mnt/c|/mnt/[a-z]/|powershell|cmd\.exe' "$ROOT/scripts"/*.sh >/dev/null 2>&1 || grep --exclude=validate_bundle.sh -E '^[[:space:]]*sudo[[:space:]]' "$ROOT/scripts"/*.sh >/dev/null 2>&1; then
  echo 'FAIL: local-host / privileged local command pattern found in runtime scripts.' >&2
  ERRORS=$((ERRORS+1))
else
  echo 'PASS no local-host or sudo command usage in runtime scripts'
fi
if (( ERRORS > 0 )); then echo "VALIDATION FAILED: $ERRORS issue(s)"; exit 1; fi
bash "$ROOT/tests/test_odatt_validate.sh"
echo 'VALIDATION PASSED'
