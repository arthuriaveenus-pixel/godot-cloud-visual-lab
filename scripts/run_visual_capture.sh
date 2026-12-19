#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="${1:-}"
SCENE_PATH="${2:-}"
WAIT_SECONDS="${3:-${WAIT_SECONDS:-8}}"
GODOT_BIN="${GODOT_BIN:-$(command -v godot || command -v godot4 || true)}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -z "$PROJECT_DIR" || ! -f "$PROJECT_DIR/project.godot" ]]; then echo "Usage: $0 PROJECT_DIR [res://scene.tscn] [wait-seconds]" >&2; exit 2; fi
if [[ -z "$GODOT_BIN" || ! -x "$GODOT_BIN" ]]; then echo 'Godot executable not found.' >&2; exit 3; fi
if ! command -v xvfb-run >/dev/null 2>&1; then echo 'xvfb-run missing. This sandbox cannot run a virtual-screen visual test.' >&2; exit 4; fi

PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
OUTPUT_DIR="${OUTPUT_DIR:-$PROJECT_DIR/godot-test-output}"
mkdir -p "$OUTPUT_DIR"
export PROJECT_DIR SCENE_PATH WAIT_SECONDS GODOT_BIN OUTPUT_DIR
export SCREEN_WIDTH="${SCREEN_WIDTH:-1280}" SCREEN_HEIGHT="${SCREEN_HEIGHT:-720}"
export RENDERING_METHOD="${RENDERING_METHOD:-gl_compatibility}"
export RENDERING_DRIVER="${RENDERING_DRIVER:-opengl3}"
export AUDIO_DRIVER="${AUDIO_DRIVER:-Dummy}"

if ! command -v import >/dev/null 2>&1 && ! command -v scrot >/dev/null 2>&1 && ! command -v ffmpeg >/dev/null 2>&1; then
  echo 'No screen-capture utility (ImageMagick import, scrot or ffmpeg) is available.' >&2
  exit 5
fi

printf 'Launching real Godot process in Xvfb: %s\n' "$PROJECT_DIR"
printf 'Scene: %s\nWait: %ss\n' "${SCENE_PATH:-project main scene}" "$WAIT_SECONDS"
set +e
xvfb-run -a -s "-screen 0 ${SCREEN_WIDTH}x${SCREEN_HEIGHT}x24" bash "$SCRIPT_DIR/capture_x11_session.sh"
RC=$?
set -e
if (( RC != 0 )); then
  echo "Visual capture failed (exit $RC). Read $OUTPUT_DIR/visual-run.log and environment.txt." >&2
  exit "$RC"
fi
python3 "$SCRIPT_DIR/image_metrics.py" "$OUTPUT_DIR/screenshot.png" --json "$OUTPUT_DIR/image-metrics.json" || true
printf '\nScreenshot: %s\nLog: %s\n' "$OUTPUT_DIR/screenshot.png" "$OUTPUT_DIR/visual-run.log"
