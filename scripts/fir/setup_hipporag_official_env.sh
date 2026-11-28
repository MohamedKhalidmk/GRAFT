#!/usr/bin/env bash
# LOGIN node, once per cluster (test 12): the environment for the official HippoRAG 2 (OSU-NLP-Group/HippoRAG at
# d5c8329, package 2.0.0a5) in envs/hipporag-official. torch from the cluster's own wheels (--no-index), pyarrow from
# the arrow module (common.sh, seen through --system-site-packages), the rest from PyPI with the repo's own pins
# (requirements.txt), the clone itself installed without dependencies. vllm is not installed (the agent stubs it:
# OpenIE runs online against our vLLM server). NV-Embed-v2 runs in this env on the job's GPU.
#   bash scripts/fir/setup_hipporag_official_env.sh
set -euo pipefail
source "$(dirname "$0")/common.sh"
ENV=envs/hipporag-official
SRC="$REPO/$ENV/src/HippoRAG"
[ -x "$ENV/bin/python" ] || virtualenv --no-download --system-site-packages "$ENV"
"$ENV/bin/pip" install -q --no-index --upgrade pip
"$ENV/bin/pip" install -q --no-index torch
if [ ! -d "$SRC/.git" ]; then mkdir -p "$(dirname "$SRC")"; git clone -q https://github.com/OSU-NLP-Group/HippoRAG.git "$SRC"; fi
git -C "$SRC" checkout -q d5c8329
grep -v -E "^\s*(#|$)|^torch" "$SRC/requirements.txt" > "$REPO/$ENV/requirements.notorch.txt"
"$ENV/bin/pip" install -q -r "$REPO/$ENV/requirements.notorch.txt" accelerate "huggingface-hub>=0.23.2,<1.0" "datasets>=2.20,<4"  # NV-Embed-v2's model code imports datasets
"$ENV/bin/pip" install -q --no-deps -e "$SRC"
"$ENV/bin/python" -c 'import hipporag, os; print("hipporag (official)", os.path.realpath(hipporag.__path__[0]))'
"$ENV/bin/python" -c 'import torch, transformers, openai, igraph, pyarrow; print("torch", torch.__version__, "| transformers", transformers.__version__, "| openai", openai.__version__)'
