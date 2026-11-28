#!/bin/bash
#SBATCH --account=def-sylu_gpu
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=0:20:00
#SBATCH --job-name=t12h-v3-probe
#SBATCH --output=%x-%j.out
# Test 12: check that common.sh's relinked venvs import everything on a node without AVX-512 (Nibi A100). No API calls.
set -uo pipefail
cd "$SLURM_SUBMIT_DIR"; source scripts/nibi/common.sh
grep -qw avx512f /proc/cpuinfo && echo "this node HAS avx512" || echo "this node has no avx512"
.venv/bin/python -c "import sys, numpy, scipy, torch, pyarrow, my_method.agent, eval.run, baselines.claude_gateway.server; print("core ok", torch.__version__, torch.cuda.is_available(), sys.executable)"
envs/hipporag-official/bin/python -c "import numpy, torch, igraph, transformers, datasets, hipporag; from hipporag.embedding_model.NVEmbedV2 import NVEmbedV2EmbeddingModel; print('hipporag ok', torch.cuda.is_available())" 2>&1 | tail -3
echo "python: $(command -v python3.12)"
