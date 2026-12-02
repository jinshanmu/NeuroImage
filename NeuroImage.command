#!/bin/bash
# Open the project-local workspace from Finder or Terminal.
set -euo pipefail
ATLAS_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
ATLAS_PREFIX="$ATLAS_DIR/.venv/NeuroImage"
if [[ ! -x "$ATLAS_PREFIX/bin/python" ]] || ! "$ATLAS_PREFIX/bin/python" -I -m neuroimage.cli --version >/dev/null 2>&1; then
  echo "In this folder, run bash install.sh as described in the macOS quickstart." >&2
  exit 1
fi
mkdir -p "$ATLAS_DIR/data" "$ATLAS_DIR/cache/tmp"
export TMPDIR="$ATLAS_DIR/cache/tmp"
export PATH="$ATLAS_PREFIX/bin:$ATLAS_DIR/tools/blender/Blender.app/Contents/MacOS:$PATH"
exec "$ATLAS_PREFIX/bin/python" -I -m neuroimage.cli workspace \
  --data-root "$ATLAS_DIR/data" --state-root "$ATLAS_DIR/state" \
  --storage-policy "$ATLAS_DIR/config/storage-portable.json" "$@"
