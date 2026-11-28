#!/bin/bash
#SBATCH --account=def-sylu_gpu
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=2:00:00
#SBATCH --job-name=t12h-hippo-all
#SBATCH --output=%x-%j.out
# GRAFT test 12, Haiku version (user 2026-11-27, "finish faster"): HippoRAG 2 repeat 0 (builds the index) and repeats 1
# and 2 one after another in one GPU job, so the repeats do not queue again. Each repeat keeps its own seed
# (VLLM_SEED=20261119+k, which separates HippoRAG's response cache) and its own cost guard (4.00, 1.50, 1.50).
# The API key comes from the submitting shell's environment; it is never written to disk.
set -euo pipefail
cd "$SLURM_SUBMIT_DIR"
for k in 0 1 2; do
  cap=1.5; [ $k = 0 ] && cap=4
  VLLM_SEED=$((20261119+k)) COST_CAP_USD=$cap CANARY=0 bash scripts/nibi/run_real_guarded.sbatch configs/runs/exp/t12h/hippo_r$k.yaml
done
