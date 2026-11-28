#!/bin/bash
# Submit t12h_hippo_all.sbatch on Fir GPU types at once (the first to start is kept, the others cancelled).
# The API key is read from stdin into the environment; never written to disk.
set -euo pipefail
IFS= read -r ANTHROPIC_API_KEY; export ANTHROPIC_API_KEY
for g in ${@:-nvidia_h100_80gb_hbm3_3g.40gb:1 h100:1 a100:1}; do
  echo "hippo-all-${g//:/x} $(sbatch --parsable --gres=gpu:$g --exclude=fc10713,fc11013 --export=ALL scripts/fir/t12h_hippo_all.sbatch)"
done
unset ANTHROPIC_API_KEY
