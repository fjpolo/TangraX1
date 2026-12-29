#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [ ! -d "/Applications/Utilities/XQuartz.app" ]; then
    echo "[IDE] ERROR: XQuartz is not installed."
    echo "      Run in Terminal: brew install --cask xquartz"
    exit 1
fi

if ! docker info >/dev/null 2>&1; then
    echo "[IDE] ERROR: Docker daemon is not running (open -a Docker)."
    exit 1
fi

# Ensure XQuartz is running and allows network clients
defaults write org.xquartz.X11 nolisten_tcp -bool false
open -a XQuartz
sleep 2
/opt/X11/bin/xhost +localhost >/dev/null 2>&1 || /opt/X11/bin/xhost +127.0.0.1 >/dev/null 2>&1 || true

echo "[IDE] Launching Gowin IDE (gw_ide) via XQuartz..."
docker run --rm --platform linux/amd64 \
    -e DISPLAY=host.docker.internal:0 \
    -e LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libfreetype.so.6 \
    -v "$ROOT_DIR:/workspace" \
    -w /workspace \
    negrax1-gowin:latest \
    gw_ide
