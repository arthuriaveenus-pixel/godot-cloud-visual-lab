# Optional Docker image

This image is for cloud environments where `docker info` already works inside the managed sandbox. It is not a local-installation instruction. The primary Claude.ai workflow runs directly in Anthropic's sandbox container.

Build from the skill root:

```bash
docker build -f container/Dockerfile \
  --build-arg GODOT_VERSION=4.7.2 \
  -t godot-cloud-visual-lab:4.7.2 .
```

Run (mount only the cloud workspace project and output folder):

```bash
docker run --rm --shm-size=1g \
  -v "$PROJECT_DIR:/workspace/project" \
  -v "$OUTPUT_DIR:/workspace/output" \
  godot-cloud-visual-lab:4.7.2 \
  /opt/godot-cloud-visual-lab/scripts/run_visual_capture.sh \
  /workspace/project "${SCENE_PATH:-}" "${WAIT_SECONDS:-8}"
```

Use only inside the Claude-managed cloud workspace. If the Docker daemon is unavailable, run the scripts directly in that already-isolated sandbox.
