# Test 12 · HippoRAG 2 (official code), G52 and BM25 on FactConsolidation

Asked 2026-11-27 (user), approved the same day: a fair comparison of the official HippoRAG 2 against G52, with BM25 as a
third system, under MemoryAgentBench's FactConsolidation setup, all on Qwen, no API calls, mean of 3. Target: results
within 2 hours.

## Systems

| System | Code | Memory built from | Embedder | Configs |
|---|---|---|---|---|
| HippoRAG 2 | OSU-NLP-Group/HippoRAG at d5c8329 (2.0.0a5, MIT), cloned 2026-11-27, through GRAFT's wrapper (baselines/hipporag/agent.py, source "official") | OpenIE by Qwen over the benchmark's chunks | NV-Embed-v2 (its default, CC BY-NC 4.0, in-process on the job's GPU) | configs/runs/exp/t12/hippo_r{0,1,2}.yaml |
| G52 | GRAFT, test 10's G52 settings | GRAFT's writer with Qwen over the same chunks (graph rebuilt for this test; test 10 used a Haiku-built graph) | bge-small-en-v1.5 (its GNN was trained on bge-small vectors, so it cannot switch without retraining) | configs/runs/exp/t12/g52q_r{0,1,2}.yaml |
| BM25 | the benchmark's BM25 path (baselines/bm25/agent.py, LangChain BM25Retriever) | the same chunks | none | configs/runs/exp/t12/bm25_r{0,1,2}.yaml |

## MemoryAgentBench's FactConsolidation setup and where it is matched

| Setting | MemoryAgentBench | Test 12 | Matched |
|---|---|---|---|
| Data | FactConsolidation MH 262k, 100 questions | same | yes |
| Chunks | 512 tokens (paper, Appendix F.3); the released data config says 4096 | 512 tokens in the benchmark's memorize template, the same 537 chunks for all three | yes (paper setting; GRAFT has always used it) |
| Retrieved passages | BM25 10; HippoRAG retrieves 10 and its QA reads the top 5 (qa_top_k default) | the same | yes |
| G52's retrieval | not in the benchmark | fact lines up to 4,096 tokens (G52's design) | n/a |
| Prompts | rag_agent system and query templates; HippoRAG's own QA prompt | the same (G52 and BM25 through eval.benchmark.get_template; HippoRAG's rag_qa unchanged) | yes |
| Scoring | substring exact match | the same scorer for all three | yes |
| Answer model | GPT-4o-mini | Qwen3.8-27B W4A16 on our vLLM | no (user: no API calls) |
| Extraction model | GPT-4o-mini (HippoRAG OpenIE) | Qwen for HippoRAG's OpenIE and for GRAFT's writer | no (same reason); now the same model for both |
| HippoRAG embedder | NV-Embed-v2 | NV-Embed-v2 | yes |
| G52 embedder | n/a | bge-small (GNN trained on it) | n/a |
| Answer length | generation_max_length 10 for BM25; HippoRAG uncapped (2,048) | 4,096 for every answer call | no (user: 4,096 is the standard Qwen cap) |
| Temperature | 0.7 in the agent configs; HippoRAG's internal calls 0 | 0 everywhere (the gateway is greedy, as in every GRAFT Qwen run) | no; repeats differ only by vLLM batching and seed |
| OpenIE JSON | GPT-4o-mini with response_format json | Qwen with HippoRAG's prompts; the local gateway does not force JSON | partly |
| HippoRAG LLM cache | keyed on messages and seed | seed 20261119+k per repeat (VLLM_SEED), so repeats are not served from repeat 0's cache | n/a |
| OpenIE workers | 8 | 32 (speed only; greedy) | n/a |
| No phrases found in the graph | AssertionError stops the run | that question falls back to HippoRAG's dense passage retrieval and is counted | n/a |

## Jobs (one cluster's full set; full H100s; vLLM at 0.70 of GPU memory in every job so NV-Embed-v2 fits)

| Job | Waits for | Time limit | Expected |
|---|---|---|---|
| HippoRAG r0: index (OpenIE, NV-Embed-v2, graph), then the 100 answers | nothing | 4 h | about 1 to 1.5 h |
| G52 r0: Qwen graph build, then the 100 answers | nothing | 6 h | about 2.5 to 3 h (the writer handles chunks one at a time: 1,066 calls; Haiku took 87 min) |
| BM25 r0, r1, r2 | nothing | 1:30 each | about 0.5 h each |
| HippoRAG r1, r2 | HippoRAG r0 | 2 h | about 0.5 h each |
| G52 r1, r2 | G52 r0 | 2 h | about 0.5 h each |

9 GPU jobs, about 7 to 9 H100 GPU-hours. CPU, beside them: a BM25 fake-answer check of retrieval and the scorer (Fir
CPU 6732612). Submitted on Trillium, Nibi and Fir at once (scripts/t12_submit.sh); the first cluster to start any job
keeps the whole set and the other copies are cancelled.

## Time

The G52 graph build is the critical path: about 2.5 to 3 hours after the job starts, then about 0.5 hour for repeats 1
and 2, so results about 3 to 3.5 hours after the first job starts, plus queue time. The 2-hour target is not reachable
with a Qwen-built G52 graph: GRAFT's writer is sequential by design (each chunk links against the graph so far), so it
cannot be split across GPUs without changing the method. HippoRAG and BM25 should land in about 1.5 to 2 hours.
