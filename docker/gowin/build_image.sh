#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

TARBALL=$(ls -1 *.tar.gz *.tgz 2>/dev/null | head -n 1 || true)
if [ -z "$TARBALL" ]; then
    echo "[DOCKER] ERROR: No Gowin Linux x86_64 .tar.gz found in $SCRIPT_DIR"
    echo "[DOCKER] Download Gowin EDA (Linux x86_64, >= v1.9.10.03) from:"
    echo "         https://www.gowinsemi.com/en/support/download_eda/"
    echo "         and place the .tar.gz file in docker/gowin/ before running this script."
    exit 1
fi

if ! docker info >/dev/null 2>&1; then
    echo "[DOCKER] ERROR: Docker daemon is not running. Start Docker Desktop first (open -a Docker)."
    exit 1
fi

echo "[DOCKER] Building negrax1-gowin:latest from $TARBALL..."
docker build --platform linux/amd64 --build-arg GOWIN_TARBALL="$TARBALL" -t negrax1-gowin:latest .
echo "[DOCKER] Image negrax1-gowin:latest ready."
