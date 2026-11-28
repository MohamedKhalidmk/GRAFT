# Test 12 · HippoRAG 2 (official code) against G52 on FactConsolidation (plan, nothing submitted)

Asked 2026-11-27 (user): a fair comparison of the official HippoRAG 2 against G52, our strongest arm, under test 10's
conditions. No API calls. Waits for the user's yes before any job is submitted.

## Code

- HippoRAG: github.com/OSU-NLP-Group/HippoRAG, cloned 2026-11-27 at commit d5c8329 (package version 2.0.0a5, MIT).
  Run through GRAFT's existing wrapper (baselines/hipporag/agent.py) with a new source "official" pointing at that
  checkout; the 13 Nov run used the benchmark's bundled copy (2.0.0a3 era).
- G52: test 10's configs (configs/runs/exp/passages/g52_r{0,1,2}.yaml), unchanged.

## Fixed for both

FactConsolidation MH 262k, the same 100 questions; Qwen3.8-27B W4A16 on our vLLM (thinking off, temperature 0) for
every LLM call; bge-small-en-v1.5 embeddings on the job's GPU; answer cap 4,096 tokens; vLLM seed 20261119+k per repeat
(VLLM_SEED), 3 repeats; all jobs of the batch on one cluster and one GPU type, submitted together; graded by test 10's
scorer (substring exact match, MemoryAgentBench's metric), with a known-right and known-wrong check before grading.

## Changes from the HippoRAG repo defaults (and why)

| Setting | Repo default | Here | Why |
|---|---|---|---|
| LLM (OpenIE, fact filter, answer) | gpt-4o-mini | Qwen3.8-27B W4A16 on our vLLM, through GRAFT's gateway (thinking off, temperature 0) | user: no API calls, same model as G52 |
| Embedding model | nvidia/NV-Embed-v2 (7B) | BAAI/bge-small-en-v1.5, served by the gateway | the local embedder G52 uses |
| Answer length | max_new_tokens 2048 | answer call capped at 4,096; NER (2,048) and triples (4,096) unchanged | the standard Qwen cap |
| Passages given to the answer | qa_top_k 5 | 10 | MemoryAgentBench's HippoRAG setting (retrieve_num 10), as in the 13 Nov run |
| Chunking | none (caller passes documents) | the benchmark's 512-token chunks in its memorize template (537 chunks) | the same chunks G52's graph was built from |
| Question prompt | the bare question | the benchmark's rag_agent query; retrieval uses the question part only | the benchmark's protocol, as on 13 Nov |
| LLM response cache | keyed on messages and seed | seed set to 20261119+k per repeat | otherwise repeats 2 and 3 replay repeat 1's cached answers |
| OpenIE workers | 8 | 32 | speed only; greedy decoding, so answers do not change |
| No phrases found in the graph | AssertionError stops the run | that question falls back to HippoRAG's own dense passage retrieval, counted | the wrapper's existing guard |

One asymmetry stays and is the user's call: G52 reads the Haiku-built graph from 13 Nov (test 10), while HippoRAG's
OpenIE runs on Qwen. Option: also build GRAFT's FactConsolidation graph with Qwen and run G52 on it (one more build job,
about 1 to 2 slice GPU-hours).

## Jobs and GPU-hours (per cluster copy; copies on Nibi, Fir and Trillium, the first to start wins)

From the 13 Nov index: 1,109 LLM calls, 2.24M input and 0.71M output tokens for 537 chunks; test 10's G52 repeats took
42 to 45 minutes each on a 3g.40gb slice.

| Job | Count | Slice GPU-hours | On a full H100 (Trillium) |
|---|---|---|---|
| HippoRAG index (OpenIE, embeddings, graph) plus a 10-question check | 1 | about 1.25 | about 0.6 |
| HippoRAG answers, repeats 0 to 2 (after the index) | 3 | about 0.75 each | about 0.4 each |
| G52, repeats 0 to 2 | 3 | about 0.75 each | about 0.4 each |
| Total | 7 | about 6 (up to 8 with slack) | about 3 |

Before submitting (free, about 1 hour of my work): build the HippoRAG env from the clone on each cluster, add the
"official" source and the per-repeat seed to the wrapper, a fake-answer CPU smoke on 10 questions.

Time to results once a copy starts: about 2 hours on slices (index 1.25 h, then the answers 0.75 h), about 1 hour on
Trillium's H100s, plus the time the dependent answer jobs wait in the queue.
