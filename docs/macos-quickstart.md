# NeuroImage Atlas on macOS

Use an Apple silicon Mac and a browser with WebGL2. The installer uses an existing [Micromamba](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html) or [Conda](https://conda-forge.org/download/) executable to create a dedicated Python 3.12 environment. It also recognizes the Research setup's Micromamba at `~/.local/bin/micromamba`. Use an arm64 Terminal session.

## Install and open

Extract `NeuroImage-1.1.0-macOS-arm64.zip`. Open Terminal in the extracted folder and run:

```bash
bash install.sh --wheel neuroimage_atlas-1.1.0-py3-none-any.whl
```

The wheel includes the browser application. From a source checkout, run `bash install.sh` to build the viewer with the pinned Node runtime. The installer places its environment in `.venv/NeuroImage`, tool downloads in `tools/`, and installation caches in `cache/`. The default `data/` contains originals and built atlases. `state/` holds the workspace's local records. The data and state roots can be set using `--data-root` and `--state-root`. Use separate, non-nested physical directories.

The first run acquires and validates CerebrA and opens `http://127.0.0.1:8765`. Use `--install-only` for software alone or `--no-start` to finish atlas construction before opening the browser. After installation, double-click `NeuroImage.command` in Finder or run `bash NeuroImage.command` in Terminal. Keep the Terminal session open while using the viewer. Stop it with Ctrl+C.

The portable profile reserves 10 GiB for data and 2 GiB for workspace state, in addition to the estimated download and construction space. Use `bash install.sh --help` for all options. If the default port is already in use, run `bash NeuroImage.command --port 8766`. Use the same port and browser profile to reopen existing bookmarks and browser records.

## Add an atlas

From the software folder, inspect the source terms and run the shared acquisition and construction workflow:

```bash
.venv/NeuroImage/bin/neuroimage recipes
.venv/NeuroImage/bin/neuroimage quickstart spl_nac \
  --data-root data --state-root state \
  --storage-policy config/storage-portable.json --no-start
```

Add `--dry-run` to inspect the expected transfers, capacity and manual files before downloading. Obtain MIDA through its official access page and place `MIDA.zip` in `data/downloads/mida/`. NeuroImage checks the original archive before extraction. See the [dataset installation table](dataset-installation.md).

To construct Z-Anatomy, use the recipe's recorded Blender release. Place `Blender.app` in `tools/blender/` in the project and add its executable directory to `PATH` for direct CLI calls:

```bash
export PATH="$PWD/tools/blender/Blender.app/Contents/MacOS:$PATH"
```

NeuroImage also finds `Blender.app` in `/Applications` and `~/Applications`. Viewing an existing Z-Anatomy package needs only the browser. To migrate a library, point the workspace at the existing `data` directory and use a new state directory if the path has changed. Keep the exact atlas packages referenced by old scene files.

## Diagnose installation

```bash
.venv/NeuroImage/bin/neuroimage doctor --data-root data --state-root state \
  --storage-policy config/storage-portable.json
bash NeuroImage.command --no-browser
```

`doctor` checks the active platform and Python version, installed dependencies and bundled viewer. Add `--recipe z_anatomy` to check Blender. Repeating acquisition and construction reuses verified inputs and completed checkpoints. Public software archives contain the viewer and recipes. Each source retains its own acquisition and license terms.
