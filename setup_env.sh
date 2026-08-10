#!/usr/bin/env bash
# Setup script for SharpaWave RL Lab environment
# Usage: bash setup_env.sh [env_name]

# Conda activation hooks from Isaac Sim are not compatible with nounset (-u).
set -eo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

ENV_NAME=${1:-env_isaaclab}

echo "=================================="
echo "Setting up environment: $ENV_NAME"
echo "=================================="

# Check if conda is available
if ! command -v conda &> /dev/null; then
    echo "ERROR: conda not found. Please install Miniconda/Anaconda first."
    echo "Visit: https://docs.conda.io/projects/miniconda/en/latest/miniconda-install.html"
    exit 1
fi

# Create environment from yaml file
echo "[1/3] Creating conda environment from environment.yml..."
if conda env list | awk '{print $1}' | grep -Fxq "$ENV_NAME"; then
    echo "Environment already exists; updating it in place."
    conda env update -f environment.yml --name "$ENV_NAME" --prune
else
    conda env create -f environment.yml --name "$ENV_NAME"
fi

# Activate environment
echo "[2/3] Activating environment..."
eval "$(conda shell.bash hook)"
conda activate "$ENV_NAME"

# Install this project in development mode
echo "[3/3] Installing project in development mode..."
pip install -e .

echo ""
echo "✓ Environment setup complete!"
echo ""
echo "To activate the environment, run:"
echo "  conda activate $ENV_NAME"
echo ""
echo "To start training:"
echo "  python rl_isaaclab/scripts/train.py --task Isaac-Inhand-Rotate-Sharpa-Wave-v0 --num_envs 128 --headless"
echo ""
