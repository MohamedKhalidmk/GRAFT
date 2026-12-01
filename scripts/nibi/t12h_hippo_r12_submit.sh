#!/bin/bash
# Submit t12h_hippo_r12.sbatch on three Nibi GPU types at once (the first to start is kept, the others cancelled).
# The API key is read from stdin into the environment; never written to disk.
set -euo pipefail
IFS= read -r ANTHROPIC_API_KEY; export ANTHROPIC_API_KEY
for g in ${@:-nvidia_h100_80gb_hbm3_3g.40gb:1 h100:1 a100:1}; do
  echo "hippo-r12-${g//:/x} $(sbatch --parsable --gres=gpu:$g --export=ALL scripts/nibi/t12h_hippo_r12.sbatch)"
done
unset ANTHROPIC_API_KEY
