#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT_DIR="${1:-}"
SCENE_PATH="${2:-}"
WAIT_SECONDS="${3:-8}"
if [[ -z "$PROJECT_DIR" || ! -f "$PROJECT_DIR/project.godot" ]]; then echo "Usage: $0 PROJECT_DIR [SCENE_PATH] [WAIT_SECONDS]" >&2; exit 2; fi
CONTAINER_CLI="${CONTAINER_CLI:-}"
if [[ -z "$CONTAINER_CLI" ]]; then
  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    CONTAINER_CLI=docker
  elif command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1; then
    CONTAINER_CLI=podman
  else
    echo 'Docker/Podman runtime is not available inside this Claude sandbox. Use the existing sandbox container directly; do not install a container engine or use the user computer.' >&2
    exit 42
  fi
fi
case "$CONTAINER_CLI" in
  docker) command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1 || { echo 'Docker daemon is not responding.' >&2; exit 42; } ;;
  podman) command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1 || { echo 'Podman runtime is not responding.' >&2; exit 42; } ;;
  *) echo 'CONTAINER_CLI must be docker or podman.' >&2; exit 42 ;;
esac
SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
OUT_DIR="$PROJECT_DIR/godot-test-output"
mkdir -p "$OUT_DIR"
VERSION="${GODOT_VERSION:-4.7.2}"
IMAGE="godot-cloud-visual-lab:$VERSION"
"$CONTAINER_CLI" build -f "$SKILL_ROOT/container/Dockerfile" --build-arg "GODOT_VERSION=$VERSION" -t "$IMAGE" "$SKILL_ROOT"
"$CONTAINER_CLI" run --rm --shm-size=1g \
  -e SCREEN_WIDTH="${SCREEN_WIDTH:-1280}" -e SCREEN_HEIGHT="${SCREEN_HEIGHT:-720}" -e OUTPUT_DIR=/workspace/output \
  -v "$PROJECT_DIR:/workspace/project" -v "$OUT_DIR:/workspace/output" \
  "$IMAGE" /opt/godot-cloud-visual-lab/scripts/run_visual_capture.sh \
  /workspace/project "$SCENE_PATH" "$WAIT_SECONDS"
