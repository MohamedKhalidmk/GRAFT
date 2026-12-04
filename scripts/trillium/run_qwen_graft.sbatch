#!/bin/bash
#SBATCH --account=def-sylu
#SBATCH --nodes=1
#SBATCH --gpus-per-node=h100:1
#SBATCH --time=08:00:00
#SBATCH --job-name=graft-qwen
#SBATCH --output=%x-%j.out
# Trillium twin of scripts/fir/run_qwen_graft.sbatch (2026-11-27): same vLLM server (Flotilla's Qwen3.8-27B W4A16,
# served name "qwen", same flags and VLLM_SEED), then the given configs one after another (eval.queue). Free, offline.
# Differences from the Fir script, all about paths and the cluster, none about the run:
#   - Flotilla's code and the model are at /project/def-sylu/khaledmk/flotilla and $SCRATCH/flotilla/quant (no ~/projects
#     or ~/scratch links on Trillium);
#   - one H100 per job (--gpus-per-node=h100:1, no -p, no --cpus-per-task/--mem: Trillium gives 24 cores and 187.5G with
#     each GPU); account def-sylu;
#   - compile caches on $SLURM_TMPDIR, else /dev/shm (home is read-only on compute nodes), CUDA_CACHE_PATH too;
#   - sources scripts/trillium/common.sh (scratch paths, node-local code and venv, no-internet proxy) instead of fir's.
# Submit from trig-login01 with --export=ALL (Trillium drops the environment otherwise), from $SCRATCH/sgar/SGAR:
#   cd $SCRATCH/sgar/SGAR && VLLM_SEED=$((20261119+k)) sbatch --export=ALL --time=02:30:00 -J t10s-g35-r0 \
#      scripts/trillium/run_qwen_graft.sbatch configs/runs/exp/passages/g35_r0.yaml
set -euo pipefail
FLO=/project/def-sylu/khaledmk/flotilla
MODEL=$SCRATCH/flotilla/quant/qwen3.8-27b-w4a16
C=${SLURM_TMPDIR:-/dev/shm/graft-$SLURM_JOB_ID}
mkdir -p "$C"
# A free port of this job's own (as on Fir: jobs sharing a node must not share a port).
PORT=${VLLM_PORT:-$(python3 -c "import socket; s = socket.socket(); s.bind(('127.0.0.1', 0)); print(s.getsockname()[1])")}
(
  source "$FLO/scripts/trillium/modules.sh"
  export HF_HUB_OFFLINE=1 VLLM_CACHE_ROOT="$C/vllm" TRITON_CACHE_DIR="$C/triton" TORCHINDUCTOR_CACHE_DIR="$C/inductor" \
         XDG_CACHE_HOME="$C" HUMMING_CACHE_DIR="$C/humming" HUMMING_TMP_DIR="$C/humming-tmp" FLASHINFER_WORKSPACE_BASE="$C" \
         CUDA_CACHE_PATH="$C/nv"
  exec "$FLO/envs/flotilla/bin/vllm" serve "$MODEL" --served-model-name qwen --port $PORT --seed ${VLLM_SEED:-20261119} \
       --max-model-len 65536 --gpu-memory-utilization ${VLLM_GPU_UTIL:-0.85} --max-num-seqs 64 --reasoning-parser qwen3
) > "vllm-$SLURM_JOB_ID.log" 2>&1 &
VLLM=$!
trap 'kill $VLLM 2>/dev/null || true' EXIT
for i in $(seq 1 120); do
  curl -sf http://127.0.0.1:$PORT/health >/dev/null && break
  kill -0 $VLLM 2>/dev/null || { echo "vLLM exited; see vllm-$SLURM_JOB_ID.log"; exit 2; }
  sleep 30
done
curl -sf http://127.0.0.1:$PORT/health >/dev/null || { echo "vLLM not healthy after 60 min"; exit 2; }
echo "[qwen] vLLM healthy $(date +%H:%M) on port $PORT (seed ${VLLM_SEED:-20261119})"
source "$SLURM_SUBMIT_DIR/scripts/trillium/common.sh"
export HF_HUB_OFFLINE=1 GRAFT_OPENAI_BASE_URL=http://127.0.0.1:$PORT/v1
.venv/bin/python -m eval.queue --name "slurm_${SLURM_JOB_ID}" "$@"
