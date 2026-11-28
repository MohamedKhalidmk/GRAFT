#!/bin/bash
# Submit t12h_hippo_all.sbatch on three Nibi GPU types at once (the first to start is kept, the others cancelled).
# The API key is read from stdin into the environment; never written to disk.
set -euo pipefail
IFS= read -r ANTHROPIC_API_KEY; export ANTHROPIC_API_KEY
for g in nvidia_h100_80gb_hbm3_3g.40gb h100 a100; do
  echo "hippo-all-$g $(sbatch --parsable --gres=gpu:$g:1 --export=ALL scripts/nibi/t12h_hippo_all.sbatch)"
done
unset ANTHROPIC_API_KEY
