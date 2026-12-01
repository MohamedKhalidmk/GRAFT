#!/bin/bash
#SBATCH --account=def-sylu_gpu
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=1:30:00
#SBATCH --job-name=t12h-hippo-r12
#SBATCH --output=%x-%j.out
# GRAFT test 12, Haiku version (user 2026-11-30, "Yes, run r1 and r2"): HippoRAG 2 repeats 1 and 2, each building its own
# index (official HippoRAG refuses r0's index: its OpenIE provenance holds the seed and the gateway port). Each repeat keeps
# its seed (VLLM_SEED=20261119+k) and a cost guard of $1.50 (r0: index $0.56 + answers $0.12).
# The API key comes from the submitting shell's environment; it is never written to disk.
set -euo pipefail
cd "$SLURM_SUBMIT_DIR"
for k in 1 2; do
  VLLM_SEED=$((20261119+k)) COST_CAP_USD=1.5 CANARY=0 bash scripts/nibi/run_real_guarded.sbatch configs/runs/exp/t12h/hippo_r$k.yaml
done
