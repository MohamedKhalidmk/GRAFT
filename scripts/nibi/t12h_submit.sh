#!/bin/bash
# GRAFT test 12, Haiku version (user 2026-11-27): submit all 9 paid runs on Nibi at once. The API key is read from
# stdin into the environment (sbatch passes it on); it is never written to disk by this script.
#   printf '%s\n' "$KEY" | ssh nibi 'cd ~/projects/def-sylu/khaledmk/SGAR && bash scripts/nibi/t12h_submit.sh'
# Cost caps per job (sum 14.50, under the user's 18 hard stop): HippoRAG r0 4.00 (index), r1 and r2 1.50; G52 1.50 each;
# BM25 1.00 each. The Haiku drift check runs once, in G52 r0's job.
set -euo pipefail
IFS= read -r ANTHROPIC_API_KEY; export ANTHROPIC_API_KEY
C=configs/runs/exp/t12h
GPU="--gres=gpu:nvidia_h100_80gb_hbm3_3g.40gb:1 --cpus-per-task=8 --mem=64G"
h0=$(VLLM_SEED=20261119 COST_CAP_USD=4 CANARY=0 sbatch --parsable --time=3:00:00 -J t12h-hippo-r0 $GPU --export=ALL scripts/nibi/run_real_guarded.sbatch $C/hippo_r0.yaml); echo "hippo-r0 $h0"
for k in 1 2; do echo "hippo-r$k $(VLLM_SEED=$((20261119+k)) COST_CAP_USD=1.5 CANARY=0 sbatch --parsable --time=2:00:00 -J t12h-hippo-r$k --dependency=afterok:$h0 $GPU --export=ALL scripts/nibi/run_real_guarded.sbatch $C/hippo_r$k.yaml)"; done
for k in 0 1 2; do c=0; [ $k = 0 ] && c=1; echo "g52-r$k $(COST_CAP_USD=1.5 CANARY=$c sbatch --parsable --time=2:00:00 -J t12h-g52-r$k --export=ALL scripts/nibi/run_real_guarded_cpu.sbatch $C/g52_r$k.yaml)"; done
for k in 0 1 2; do echo "bm25-r$k $(COST_CAP_USD=1 CANARY=0 sbatch --parsable --time=1:30:00 -J t12h-bm25-r$k --export=ALL scripts/nibi/run_real_guarded_cpu.sbatch $C/bm25_r$k.yaml)"; done
unset ANTHROPIC_API_KEY
