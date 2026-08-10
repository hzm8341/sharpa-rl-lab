#!/usr/bin/env bash
# Quick training script for SharpaWave RL Lab
# Usage: bash train.sh [num_envs] [max_iterations]

# Isaac Sim's setup_conda_env.sh probes optional shell variables without
# defaults, so nounset (-u) is intentionally not enabled here.
set -eo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

# Configuration
NUM_ENVS=${1:-128}
MAX_STEPS=${2:-}
ENV_NAME="${CONDA_ENV_NAME:-env_isaaclab}"
HEADLESS=${HEADLESS:-true}

# Determine IsaacLab path
if [ -z "${ISAACLAB_PATH:-}" ]; then
    # Try common locations
    if [ -d "$PROJECT_ROOT/vendor/IsaacLab" ]; then
        ISAACLAB_PATH="$PROJECT_ROOT/vendor/IsaacLab"
    elif [ -d "$PROJECT_ROOT/../IsaacLab" ]; then
        ISAACLAB_PATH="$(cd "$PROJECT_ROOT/../IsaacLab" && pwd)"
    elif [ -d "$HOME/IsaacLab" ]; then
        ISAACLAB_PATH="$HOME/IsaacLab"
    else
        echo "ERROR: IsaacLab directory not found!"
        echo "Please set ISAACLAB_PATH environment variable:"
        echo "  export ISAACLAB_PATH=/path/to/IsaacLab"
        exit 1
    fi
fi

echo "=========================================="
echo "SharpaWave RL Lab - Training Script"
echo "=========================================="
echo "IsaacLab Path: $ISAACLAB_PATH"
echo "Environment Name: $ENV_NAME"
echo "Number of Environments: $NUM_ENVS"
echo "Headless Mode: $HEADLESS"
echo "=========================================="

# Activate environment
if ! command -v conda >/dev/null 2>&1; then
    for conda_init in "$HOME/miniforge3/etc/profile.d/conda.sh" "$HOME/miniconda3/etc/profile.d/conda.sh" "$HOME/anaconda3/etc/profile.d/conda.sh"; do
        if [ -f "$conda_init" ]; then
            # shellcheck disable=SC1090
            source "$conda_init"
            break
        fi
    done
fi
command -v conda >/dev/null 2>&1 || { echo "ERROR: conda not found."; exit 1; }
eval "$(conda shell.bash hook)"
conda activate "$ENV_NAME"

# Set Python path for IsaacLab
export PYTHONPATH="$ISAACLAB_PATH/source/isaaclab${PYTHONPATH:+:$PYTHONPATH}"

# Build command
CMD=(python rl_isaaclab/scripts/train.py
    --task Isaac-Inhand-Rotate-Sharpa-Wave-v0
    --num_envs "$NUM_ENVS")

if [ "$HEADLESS" = "true" ]; then
    CMD+=(--headless)
fi

if [ -n "$MAX_STEPS" ]; then
    CMD+=(--max_agent_steps "$MAX_STEPS")
fi

echo ""
echo "Starting training with command:"
printf '  %q' "${CMD[@]}"
echo
echo ""

# Check if cache exists
if [ ! -f "cache/sharpa_grasp_linspace_0.4-0.6-8.npy" ]; then
    echo "WARNING: Grasp cache not found. Generating..."
    python rl_isaaclab/scripts/gen_grasp.py --task Isaac-Inhand-Rotate-Grasp-Sharpa-Wave-v0 --headless
fi

# Run training
"${CMD[@]}"
