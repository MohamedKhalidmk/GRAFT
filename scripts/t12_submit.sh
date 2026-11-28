#!/bin/bash
# GRAFT test 12 (user 2026-11-27): submit the whole batch on this cluster at once, from the SGAR checkout.
#   bash scripts/t12_submit.sh <job script> <sbatch resource args...>
# 9 GPU jobs, all on one full H100 each: HippoRAG 2 r0 (builds the index, then answers) and G52 r0 (builds the Qwen
# graph, then answers) start together; their r1 and r2 wait for them (afterok); BM25 r0 to r2 need no index and start
# at once. vLLM seed 20261119+k per repeat; vLLM at 0.70 of GPU memory in every job so NV-Embed-v2 fits beside it.
set -euo pipefail
S=$1; shift
sub(){ local name=$1 t=$2 dep=$3 cfg=$4 k=$5; shift 5
  VLLM_SEED=$((20261119+k)) VLLM_GPU_UTIL=0.70 sbatch --parsable --time=$t -J $name $dep "$@" --export=ALL "$S" "$cfg"; }
C=configs/runs/exp/t12
h0=$(sub t12-hippo-r0 4:00:00 "" $C/hippo_r0.yaml 0 "$@"); echo "hippo-r0 $h0"
g0=$(sub t12-g52q-r0 6:00:00 "" $C/g52q_r0.yaml 0 "$@"); echo "g52q-r0 $g0"
for k in 0 1 2; do echo "bm25-r$k $(sub t12-bm25-r$k 1:30:00 "" $C/bm25_r$k.yaml $k "$@")"; done
for k in 1 2; do echo "hippo-r$k $(sub t12-hippo-r$k 2:00:00 --dependency=afterok:$h0 $C/hippo_r$k.yaml $k "$@")"; done
for k in 1 2; do echo "g52q-r$k $(sub t12-g52q-r$k 2:00:00 --dependency=afterok:$g0 $C/g52q_r$k.yaml $k "$@")"; done
