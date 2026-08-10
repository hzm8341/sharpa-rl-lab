#!/usr/bin/env bash
# Read-only migration and training readiness check.
set -uo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"
failures=0

ok() { echo "[OK]   $*"; }
fail() { echo "[FAIL] $*"; failures=$((failures + 1)); }
note() { echo "[INFO] $*"; }

if sha256sum --check --quiet assets.sha256; then
    ok "All project assets, caches, and checkpoints match assets.sha256"
else
    fail "An asset/cache/checkpoint is missing or corrupt"
fi

if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader; then
    ok "NVIDIA driver is available"
else
    fail "NVIDIA driver/GPU is unavailable"
fi

if [ -z "${ISAACLAB_PATH:-}" ]; then
    for candidate in "$PROJECT_ROOT/vendor/IsaacLab" "$PROJECT_ROOT/../IsaacLab" "$HOME/IsaacLab"; do
        if [ -d "$candidate/source/isaaclab/isaaclab" ]; then
            ISAACLAB_PATH="$(cd "$candidate" && pwd)"
            break
        fi
    done
fi
if [ -n "${ISAACLAB_PATH:-}" ] && [ -d "$ISAACLAB_PATH/source/isaaclab/isaaclab" ]; then
    ok "IsaacLab found: $ISAACLAB_PATH"
else
    fail "IsaacLab not found; set ISAACLAB_PATH or place it in vendor/IsaacLab"
fi

if ! command -v conda >/dev/null 2>&1; then
    for conda_init in "$HOME/miniforge3/etc/profile.d/conda.sh" "$HOME/miniconda3/etc/profile.d/conda.sh" "$HOME/anaconda3/etc/profile.d/conda.sh"; do
        if [ -f "$conda_init" ]; then
            # shellcheck disable=SC1090
            source "$conda_init"
            break
        fi
    done
fi

env_name="${CONDA_ENV_NAME:-env_isaaclab}"
if command -v conda >/dev/null 2>&1 && conda env list | awk '{print $1}' | grep -Fxq "$env_name"; then
    ok "Conda environment exists: $env_name"
    if [ -n "${ISAACLAB_PATH:-}" ]; then
        if PYTHONPATH="$ISAACLAB_PATH/source/isaaclab${PYTHONPATH:+:$PYTHONPATH}" conda run -n "$env_name" python -c 'import isaacsim, isaaclab, torch, rl_isaaclab'; then
            ok "Python imports succeeded: isaacsim, isaaclab, torch, rl_isaaclab"
        else
            fail "Required Python imports failed"
        fi
    fi
else
    fail "Conda environment not found: $env_name"
fi

note "Project payload size: $(du -sch assets cache ckpts pretrained 2>/dev/null | tail -1 | awk '{print $1}')"
if [ "$failures" -eq 0 ]; then
    echo "READY: preflight checks passed."
else
    echo "NOT READY: $failures check(s) failed."
fi
exit "$failures"
