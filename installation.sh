#!/bin/bash

# Exit on error
set -e

echo "Starting installation process..."

# All tools are installed inside this project: Environment/
cd "$(dirname "$0")"
ENV_DIR="$PWD/Environment"
export MAMBA_ROOT_PREFIX="$ENV_DIR/mamba"   # package cache stays in project
mkdir -p "$ENV_DIR"

# 1. Get micromamba (single binary, no system conda needed)
[ -x "$ENV_DIR/bin/micromamba" ] || \
    curl -Ls https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xvj -C "$ENV_DIR" bin/micromamba

# 2. Create environment and install all tools
# snippy pinned to 4.6.0 + python 3.11
# samtools pinned to 1.20
"$ENV_DIR/bin/micromamba" create -y -p "$ENV_DIR/snippy_env" \
    --override-channels -c conda-forge -c bioconda --strict-channel-priority \
    snippy=4.6.0 python=3.11 multiqc bcftools samtools=1.20

# 3. Check dependencies and record exact versions
"$ENV_DIR/bin/micromamba" run -p "$ENV_DIR/snippy_env" snippy --check
"$ENV_DIR/bin/micromamba" env export -p "$ENV_DIR/snippy_env" --explicit > "$ENV_DIR/snippy_env.explicit.txt"

echo "Installation complete."
# Environment is activated inside analysis.sh
