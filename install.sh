#!/usr/bin/env bash
# Install exclusively in the dedicated NeuroImage Conda environment.
set -euo pipefail
ATLAS_PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'USAGE'
NeuroImage Atlas installer

bash install.sh --data-root /path/to/data --state-root /path/to/ssd/state [options]
bash install.sh --install-only [--wheel /path/to/neuroimage_atlas-VERSION-py3-none-any.whl]

Options:
  --recipe NAME          Source to acquire and build (default: cerebra)
  --storage-policy FILE  Reviewed JSON storage policy (default: config/storage-portable.json)
  --workers N            Construction workers, 1 to 8 (default: 2)
  --port N               Local browser port (default: 8765)
  --no-start             Finish installation and construction without starting the viewer
  --no-browser           Print the local URL without opening a browser
  --install-only         Install software and check dependencies; acquire no anatomy
  --wheel FILE           Install a supplied wheel; Node is unnecessary
  --node DIR             Existing Node installation root (otherwise obtain the pinned runtime)

Linux x86_64 uses the named NeuroImage Conda environment and requires explicit
data and state paths. macOS on Apple silicon uses Micromamba (or Conda) and
keeps its environment, default data and default state beside this script.
Existing source files and completed construction checkpoints are reused.
USAGE
  exit 0
fi

case "$(uname -s):$(uname -m)" in
  Darwin:arm64)
    ATLAS_PREFIX="$ATLAS_PROJECT_DIR/.venv/NeuroImage"
    ATLAS_MAMBA="${MAMBA_EXE:-$(command -v micromamba || true)}"
    ATLAS_CONDA="${CONDA_EXE:-$(command -v conda || true)}"
    if [[ -z "$ATLAS_MAMBA" && -x "$HOME/.local/bin/micromamba" ]]; then
      ATLAS_MAMBA="$HOME/.local/bin/micromamba"
    fi
    mkdir -p "$ATLAS_PROJECT_DIR/cache/tmp"
    export TMPDIR="$ATLAS_PROJECT_DIR/cache/tmp"
    export PIP_CACHE_DIR="$ATLAS_PROJECT_DIR/cache/pip"
    export npm_config_cache="$ATLAS_PROJECT_DIR/cache/npm"
    if [[ ! -x "$ATLAS_PREFIX/bin/python" ]]; then
      if [[ -x "$ATLAS_MAMBA" ]]; then
        MAMBA_ROOT_PREFIX="$ATLAS_PROJECT_DIR/tools/mamba" "$ATLAS_MAMBA" create \
          --prefix "$ATLAS_PREFIX" --override-channels --channel conda-forge python=3.12 pip --yes
      elif [[ -x "$ATLAS_CONDA" ]]; then
        CONDA_PKGS_DIRS="$ATLAS_PROJECT_DIR/tools/conda-pkgs" "$ATLAS_CONDA" create \
          --prefix "$ATLAS_PREFIX" --override-channels --channel conda-forge python=3.12 pip --yes
      else
        echo "Install Micromamba or Conda, then put it on PATH or set MAMBA_EXE or CONDA_EXE." >&2
        exit 1
      fi
    fi
    export PATH="$ATLAS_PREFIX/bin:$ATLAS_PROJECT_DIR/tools/blender/Blender.app/Contents/MacOS:$PATH"
    exec "$ATLAS_PREFIX/bin/python" -I "$ATLAS_PROJECT_DIR/scripts/install.py" "$@"
    ;;
  Linux:x86_64)
    ATLAS_CONDA="${CONDA_EXE:-$(command -v conda || true)}"
    if [[ ! -x "$ATLAS_CONDA" ]]; then
      echo "Install Conda from https://conda-forge.org/download/, then repeat this command." >&2
      exit 1
    fi
    if ! "$ATLAS_CONDA" list --name NeuroImage --json >/dev/null 2>&1; then
      "$ATLAS_CONDA" create --name NeuroImage --override-channels --channel conda-forge python=3.12 pip --yes
    fi
    exec "$ATLAS_CONDA" run --no-capture-output --name NeuroImage python -I "$ATLAS_PROJECT_DIR/scripts/install.py" "$@"
    ;;
  *)
    echo "Use an arm64 shell on Apple silicon or Linux x86_64." >&2
    exit 1
    ;;
esac
