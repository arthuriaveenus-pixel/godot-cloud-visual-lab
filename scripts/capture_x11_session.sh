#!/usr/bin/env bash
set -Eeuo pipefail
export LIBGL_ALWAYS_SOFTWARE=1
export MESA_LOADER_DRIVER_OVERRIDE="${MESA_LOADER_DRIVER_OVERRIDE:-llvmpipe}"
SHOT="$OUTPUT_DIR/screenshot.png"
LOG="$OUTPUT_DIR/visual-run.log"
GODOT_ARGS=(--path "$PROJECT_DIR" --rendering-method "$RENDERING_METHOD" --rendering-driver "$RENDERING_DRIVER" --audio-driver "$AUDIO_DRIVER" --log-file "$OUTPUT_DIR/godot-runtime.log")
if [[ -n "$SCENE_PATH" ]]; then GODOT_ARGS+=("$SCENE_PATH"); fi

"$GODOT_BIN" "${GODOT_ARGS[@]}" >"$LOG" 2>&1 &
PID=$!
cleanup() {
  if kill -0 "$PID" 2>/dev/null; then
    kill -TERM "$PID" 2>/dev/null || true
    sleep 1
    kill -KILL "$PID" 2>/dev/null || true
  fi
  wait "$PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

sleep "$WAIT_SECONDS"
if ! kill -0 "$PID" 2>/dev/null; then
  echo 'Godot process exited before screenshot capture.' >&2
  cat "$LOG" >&2 || true
  exit 10
fi

CAPTURED=0
if command -v scrot >/dev/null 2>&1 && scrot "$SHOT" >/dev/null 2>&1; then CAPTURED=1; fi
if [[ "$CAPTURED" != '1' ]] && command -v ffmpeg >/dev/null 2>&1; then
  ffmpeg -y -loglevel error -f x11grab -video_size "${SCREEN_WIDTH}x${SCREEN_HEIGHT}" -i "$DISPLAY" -frames:v 1 "$SHOT" >/dev/null 2>&1 && CAPTURED=1 || true
fi
if [[ "$CAPTURED" != '1' ]] && command -v import >/dev/null 2>&1; then
  import -window root "$SHOT" >/dev/null 2>&1 && CAPTURED=1 || true
fi
if [[ "$CAPTURED" != '1' || ! -s "$SHOT" ]]; then echo 'Screenshot capture failed with all available X11 capture tools.' >&2; exit 11; fi
file "$SHOT" 2>/dev/null || true
echo "Captured screenshot: $SHOT"
