#!/usr/bin/env bash
# Orchestration test for odatt_validate.sh using a fake Godot executable.
# This validates script flow only; it is not a Godot engine test.
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/project/scripts" "$TMP/bin"
printf 'config_version=5\n' > "$TMP/project/project.godot"
cat > "$TMP/project/scripts/main.gd" <<'GDS'
# fake fixture advertises the V1.5 command-line hooks
# --teste= --shot= --cena=nuvens --cena=santuario --cena=santuario_encontro --cena=santuario_acordada --cena=nuvens_canto
GDS
cat > "$TMP/bin/godot-mock" <<'MOCK'
#!/usr/bin/env bash
set -Eeuo pipefail
if [[ "${1:-}" == '--version' ]]; then echo '4.7.2.stable.official.mock'; exit 0; fi
for arg in "$@"; do
  if [[ "$arg" == --shot=* ]]; then
    target="${arg#--shot=}"
    mkdir -p "$(dirname "$target")"
    python3 - "$target" <<'PY'
import struct, sys, zlib
p=sys.argv[1]
def chunk(t,d):
    return struct.pack('!I',len(d))+t+d+struct.pack('!I',zlib.crc32(t+d)&0xffffffff)
raw=b'\x00'+bytes([174,121,189,174,121,189,255,240,215])
img=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('!2I5B',2,1,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b'')
open(p,'wb').write(img)
PY
    exit 0
  fi
done
exit 0
MOCK
chmod +x "$TMP/bin/godot-mock"
cat > "$TMP/bin/xvfb-run" <<'XVFB'
#!/usr/bin/env bash
set -Eeuo pipefail
while [[ "${1:-}" == '-a' || "${1:-}" == '-s' ]]; do
  if [[ "$1" == '-s' ]]; then shift 2; else shift; fi
done
exec "$@"
XVFB
chmod +x "$TMP/bin/xvfb-run"
PATH="$TMP/bin:$PATH" GODOT_BIN="$TMP/bin/godot-mock" \
  ODATT_IMPORT_TIMEOUT=5 ODATT_TEST_TIMEOUT=5 ODATT_CAPTURE_TIMEOUT=5 \
  bash "$ROOT/scripts/odatt_validate.sh" "$TMP/project" "$TMP/out" >/dev/null
[[ -s "$TMP/out/REPORT.md" ]]
[[ "$(find "$TMP/out/captures" -maxdepth 1 -name '*.png' | wc -l)" -eq 6 ]]
[[ "$(wc -l < "$TMP/out/test-results.tsv")" -eq 3 ]]
echo 'PASS odatt_validate.sh orchestration smoke test (mock engine; not real Godot).'
