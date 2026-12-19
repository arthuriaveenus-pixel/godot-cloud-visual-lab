# Optional nested container. Build only if Docker is already available INSIDE
# the managed Claude sandbox. It is not needed for the sandbox-first workflow.
FROM ubuntu:24.04
ARG DEBIAN_FRONTEND=noninteractive
ARG GODOT_VERSION=4.7.2
ENV GODOT_VERSION=${GODOT_VERSION}
ENV LIBGL_ALWAYS_SOFTWARE=1
ENV SCREEN_WIDTH=1280
ENV SCREEN_HEIGHT=720

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl unzip bash file git python3 python3-pil \
    xvfb xauth x11-utils imagemagick scrot ffmpeg \
    libgl1 libglx-mesa0 libegl1 libgbm1 libdrm2 mesa-vulkan-drivers \
    libx11-6 libxext6 libxrender1 libxrandr2 libxcursor1 libxinerama1 libxi6 libxfixes3 \
    libasound2t64 libfontconfig1 libfreetype6 \
    && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    ASSET="Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip"; \
    curl --fail --location --retry 2 "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/${ASSET}" -o "/tmp/${ASSET}"; \
    curl --fail --location --retry 2 "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/SHA512-SUMS.txt" -o /tmp/SHA512-SUMS.txt; \
    grep -F "$ASSET" /tmp/SHA512-SUMS.txt | (cd /tmp && sha512sum --check --status -); \
    unzip -q "/tmp/${ASSET}" -d /usr/local/bin; \
    EXE="$(find /usr/local/bin -maxdepth 1 -type f -name 'Godot_v*linux*x86_64' -print -quit)"; \
    test -n "$EXE"; mv "$EXE" /usr/local/bin/godot; chmod +x /usr/local/bin/godot; \
    rm -f "/tmp/${ASSET}" /tmp/SHA512-SUMS.txt; godot --version

WORKDIR /workspace
COPY scripts/ /opt/godot-cloud-visual-lab/scripts/
ENTRYPOINT ["/bin/bash"]
