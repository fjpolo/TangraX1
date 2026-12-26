#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP_MODULE="${1:-top}"

"$ROOT_DIR/synthesize.sh" "$TOP_MODULE"
