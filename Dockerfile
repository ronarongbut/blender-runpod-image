FROM nvidia/cuda:12.4.1-runtime-ubuntu22.04

LABEL org.opencontainers.image.source="https://github.com/ronarongbut/blender-runpod-image"
LABEL org.opencontainers.image.description="Headless Blender 5.2.5 LTS + rclone + ffmpeg for RunPod GPU rendering"

ENV DEBIAN_FRONTEND=noninteractive
ENV BLENDER_VERSION=5.2.5

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    python3 \
    unzip \
    xz-utils \
    ffmpeg \
    libxi6 \
    libxxf86vm1 \
    libxfixes3 \
    libxrender1 \
    libgl1 \
    libxkbcommon0 \
    libsm6 \
    libx11-6 \
    libxext6 \
    libglib2.0-0 \
 && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://rclone.org/install.sh | bash \
 && rclone --version

RUN set -eu; \
    TAR_PATH="/tmp/blender-${BLENDER_VERSION}-linux-x64.tar.xz"; \
    URLS="https://ftp.halifax.rwth-aachen.de/blender/release/Blender5.2/blender-${BLENDER_VERSION}-linux-x64.tar.xz https://ftp.nluug.nl/pub/graphics/blender/release/Blender5.2/blender-${BLENDER_VERSION}-linux-x64.tar.xz https://download.blender.org/release/Blender5.2/blender-${BLENDER_VERSION}-linux-x64.tar.xz"; \
    OK=0; \
    for U in $URLS; do \
      echo "Trying $U"; \
      if curl -fSL --retry 2 --connect-timeout 15 --max-time 300 -A "Mozilla/5.0" -o "$TAR_PATH" "$U"; then \
        mkdir -p /root/blender; \
        if tar -xf "$TAR_PATH" -C /root/blender --strip-components=1; then \
          OK=1; \
          break; \
        fi; \
        rm -rf /root/blender; \
      fi; \
    done; \
    rm -f "$TAR_PATH"; \
    test "$OK" -eq 1; \
    /root/blender/blender --version

WORKDIR /root
ENTRYPOINT []
CMD ["sleep", "infinity"]
