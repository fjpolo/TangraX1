#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP_MODULE="${1:-tang_console_60k_top}"

"$ROOT_DIR/synthesize.sh" --docker "$TOP_MODULE"

