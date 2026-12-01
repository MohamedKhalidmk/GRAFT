#!/bin/bash
#SBATCH --account=def-sylu_gpu
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=0:45:00
#SBATCH --job-name=t12h-hippo-r2b
#SBATCH --output=%x-%j.out
# PAID. Test 12 Haiku, HippoRAG r2 answers only (user 2026-11-30 "Yes, rerun r2"): job 29160431 built the r2 index,
# then stopped on a refusal at question 0. A refusal now scores as an empty, wrong answer (baselines/hipporag/agent.py).
# GATEWAY_PORT=40599 and the r2 seed match the index's stamped provenance, so the saved index is reused (no rebuild).
# Cost guard $0.50 (answers were about $0.12 per repeat). Key from the submit shell's environment, never on disk.
set -euo pipefail
cd "$SLURM_SUBMIT_DIR"
GATEWAY_PORT=40599 VLLM_SEED=20261121 COST_CAP_USD=0.5 CANARY=0 bash scripts/nibi/run_real_guarded.sbatch configs/runs/exp/t12h/hippo_r2.yaml
