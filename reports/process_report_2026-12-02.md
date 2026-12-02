# GRAFT and Flotilla: process report, start to 2026-12-02

Written 2026-12-02. Every number comes from the recorded files of the two repos (STATUS, IDEAS, REGISTRY, the test READMEs,
the run log, PROJECT_HISTORY, TESTS, the design docs and the compute reports). Each number carries its source in brackets.
Where a number is not in those files, the text says "not recorded". Sums marked "computed here" are additions of recorded
numbers, not recorded totals.

- GRAFT repo: GRAFT, branch `graft-linking-hybrid` (docs/session, docs/reference, experiments/).
- Flotilla repo: Flotilla, branch `restructure` (docs/session, docs/reference, experiments/, reports/compute/).
- STATUS.md, IDEAS.md and PROJECT_HISTORY.md are the same file in both repos (kept in sync by `scripts/sync_session_docs.py`).

## Report start: IDEAS rows changed

| # | Idea | Change |
|---|---|---|
| 20 | Passage index on FactConsolidation (test 10) | the same-day rerun is now recorded as done (2026-11-27, Trillium): G35 51.7, G52 55.0, G52 at an 8,192 cap 57.3; G52 kept by the rule (STATUS 47). It used to read "not started" |
| 41 | Test 12 on Haiku | running to **answered**: G52 46.3 (spread 1), BM25 4.3 (spread 2), HippoRAG 2 9.5 over r0 and r1 (8, 11; spread 3); r2 left out because Haiku refused all 100 answer calls (your call, 2026-12-02); about $2.62 of the $18 stop |

## Report start: STATUS rows changed

| Row | Item | State | Change |
|---|---|---|---|
| 56 | Test 12, Haiku version | done | reported over r0 and r1 (your call, 2026-12-02): HippoRAG 2 9.5 (spread 3), r2 left out. r1 11 of 100 ($0.685); r2 crashed on a refusal; the r2 rerun (refusal scored as wrong, saved index reused) gave 0 of 100 because every answer call was refused; spend about $2.62 of $18. The row no longer calls the Qwen test 12 (row 54) "the main result": row 54 was dropped |
| 57 | GPU pause | waiting on me | records the exception you gave on 2026-11-30: the test 12 HippoRAG Haiku jobs ran on Nibi (28913637, 29160431, 29176485). Every other held job is still held |

## Report start: RL router start

| Step | State | Estimate |
|---|---|---|
| 1. G41 rebuild | done | done 2026-11-24 |
| 2. Writer v2 decision | queued | needs the retrieval judge and the supersede rerun, both behind the GPU pause |
| 3. F36 and the pilots | done | done 2026-11-26 |
| 4. Retrieval comparison | held | r1 and r2 behind the GPU pause |
| 5. Full relabel | queued | pre-build 129 of 424 done, 294 held |
| 6. F30, F31 retrain | waiting on your yes | can run on Colab now on the regraded run-03 labels (STATUS 58) |
| RL | queued | no date: the last estimate (2026-12-01 at the earliest, checked 2026-11-27) has passed under the GPU pause. RL is not next |

No change since the last report except that the 2026-12-01 estimate has lapsed.

---

# Part A. At a glance

**GRAFT** is a graph memory that keeps every version of a fact with its source and time. A newer fact supersedes an older
one instead of overwriting it. It is read with Personalized PageRank, a small GNN and the GOAt explainer, plus a "structure
guide" learned from T-REx relation names (PH intro, PH 9).

**Main GRAFT results, FactConsolidation multi-hop (100 questions, 262k tokens)**

| Setting | Result | Source |
|---|---|---|
| Test 01 (13 Nov, Haiku, one run): mode C / BM25 / HippoRAG 2 | 38 / 4 / 15 | T01, exp.md |
| Test 06 (21 Nov, Haiku, 3 repeats): guide G35 vs mode C | 45.7 and 46.0 vs 34.7 and 34.0 | T06 |
| Test 08 (Qwen answers): guide vs mode C | 47.0 vs 39.3 (run-01); 48.3 vs 44.0 (run-02, 1,024 cap) | T08 |
| Test 10 run-02 (Qwen, 4,096 cap, 3 repeats) | G52 56.7 (spread 4), G35 51.3, G53 47.7, G49 46.7, G50 24.0, G51 18.3 | STATUS 42 |
| Test 10 run-03, same day (Qwen) | G52 55.0 (spread 2), G35 51.7 (1), G52 at an 8,192 cap 57.3 (1) | STATUS 47 |
| Test 12, Haiku for every call, 3 repeats | G52 46.3 (spread 1), HippoRAG 2 9.5 over r0 and r1 (spread 3; r2 all refused, left out), BM25 4.3 (spread 2) | STATUS 56 |

So with the same answering model (Haiku), G52 is about 37 points above the official HippoRAG 2 and 42 above BM25 on this
benchmark (computed here from STATUS 56). The 56.7 is a Qwen-answer number and is not comparable with the Haiku row.

**Flotilla** is a router over one open model, Qwen3.8-27B in 4 bits, with six base routes (Fast, Tools, Deep, Deep+Tools,
Vote, Vote+Tools) and four Memory routes that answer from a GRAFT graph built from the user's own history (PH intro, REG).

| Flotilla result | Value | Source |
|---|---|---|
| Best fixed route, pool of 1,450 (Vote) | 0.967, regraded 0.950 | T04, STATUS 51 |
| Kept routers on dev (run-04-lme, old grader) | F30 0.959 at 72% of Vote's GPU time; F31 0.963 at 91%; Vote 0.966 | T04 |
| LongMemEval, base routes reading the whole history | 80.8% to 90.0% | maj3 |
| LongMemEval, Memory routes (old writer) | 42.4% to 44.6% | maj3 |
| Writer v2 (G41), gold answer in the graph, 76 dev histories | 44 of 65 (old writer 28) | STATUS 1 |

Inside Flotilla, GRAFT has not yet paid off: the Memory routes are about half as accurate as reading the whole history and
cost about 252 GPU-seconds per question, mostly the graph build (log 2026-11-21). Writer v2 fixes most of the build
misses; its Memory accuracy is not measured yet (the judge and the retrieval repeats are behind the GPU pause).

**Spend.** Anthropic API: $11.23 to 2026-11-21 (PH 8) plus about $2.62 for test 12 on Haiku (STATUS 56), plus the Flotilla
judge costs recorded per row (about $0.89 computed here; the 2026-11-21 part may already be inside the $11.23, see Part C 7.4).
A single all-dates total is not recorded. GPU: about 350 H100-equivalent hours from 1 Oct to 27 Nov on the three
clusters (compute). Colab and Modal: nothing spent.

**Biggest blockers now.** The GPU pause (STATUS 57), set 2026-11-27 until Dr. Lu replies. It holds the writer v2
decision, the LongMemEval relabel and RL. Your open calls: the F30/F31 retrain (STATUS 51),
G52 at an 8,192 cap (STATUS 47), test 11 on Hetionet (STATUS 48), forced routes on 500 questions (STATUS 53), F36
(STATUS 28).
# Part B. GRAFT

Repo: GRAFT (`/Users/mk/SGAR`, branch `graft-linking-hybrid`). Written 2026-12-02, read only.

Every number below comes from one of these files, marked compactly:

| Tag | File |
|---|---|
| STATUS rN | docs/session/STATUS.md, Open experiments row N |
| STATUS RL | docs/session/STATUS.md, "RL router start" table |
| PH | docs/session/PROJECT_HISTORY.md (section number) |
| IDEAS N | docs/session/IDEAS.md, row N |
| REG | docs/reference/REGISTRY.md (candidate or setup ID) |
| TESTS | docs/reference/TESTS.md |
| exp.md | docs/reference/experiments.md |
| INDEX | experiments/INDEX.md |
| T01 to T10 | experiments/test-NN-*/README.md |
| design: X | docs/design/graft_X_design.md |

Where a number is not in these files, the text says "not recorded". Tests 11 and 12 have no README, so they come from STATUS and REG only.

### Abbreviations

| Short | Meaning |
|---|---|
| FC | FactConsolidation, a split of MemoryAgentBench (MAB). GRAFT uses the multi-hop (MH) split at 262K tokens: 100 questions, 537 chunks of 512 tokens (PH 2, exp.md). SH is the single-hop split |
| LME | LongMemEval, 500 questions over long chat histories (PH 3.6). "Dev" is its 76-question dev split |
| PPR | Personalized PageRank, a random walk that restarts at the question's entities |
| GNN | graph neural network (here a 3-layer GCN trained on synthetic graphs) |
| GOAt, EiG | two ways to explain which edges drove the GNN's score (GOAt is the default; EiG-Search is faster) |
| Mode A, B, C | read orders: A = PPR then GNN + GOAt; B = GNN + GOAt then PPR; C = PPR, GNN + GOAt, short PPR (`ppr_goat_ppr`) |
| The guide | the T-REx structure guide (G35): relation labels, types and chain counts from T-REx, never a T-REx fact |
| Haiku | Claude Haiku 5.5, the API model |
| Qwen | Qwen3.8-27B in our 4-bit W4A16 build, served locally with vLLM |
| MIG slice, 3g.40gb | a partition of one H100 GPU |
| Cap | the answer token cap |
| SD | standard deviation over repeats (used in the test READMEs) |
| Spread | max minus min over repeats (used in STATUS) |
| Gold in facts / context | the gold answer appears in what the model was shown (`answer_in_retrieved`) |
| Fir, Nibi, Trillium | the three Alliance clusters |
| RL | live reinforcement-learning router (Flotilla) |

Scoring for all FC results is the benchmark's substring exact match (REG section 3; PH 2).

---

### 1. Tests 01 to 12

#### 1.1 Summary table

| Test | Question | Benchmark, model, cap, repeats | Main result | Decision | Source |
|---|---|---|---|---|---|
| 01 | Which read order (A, B, C) and starting graph (empty vs D, synthetic start)? | FC MH 262K; Haiku writes and answers; 16 then 256 tokens; 1 run each | at 256 tokens: A 37, B 37, C 38, D 37, BM25 4, HippoRAG 2 15 | Mode C (G08) default, cap 256 | T01, exp.md |
| 02 | Does anything added to mode C bring more gold and more right answers? | same graph; Haiku 256; free check first, paid 3 repeats only for winners | no variant beats mode C (question graph 37.0, top-10 hybrid 31.0, 50/50 hybrid 32.0) | Mode C with GOAt stays; G10-G23 not kept | T02 |
| 03 | Does a RoG Freebase base graph help? | FC MH; Haiku; 256; 1 run | 21 vs mode C 38 | Not adopted (hub noise) | T03 |
| 04 | Does a full T-REx base graph help? | FC MH; Haiku; 256; 3 repeats per pass | EiG 17.7, GOAt 19.0, question layer 17.0 vs mode C 34.7 | Not adopted | T04 |
| 05 | Working memory in the graph? | FC MH; Haiku; 256; 3 repeats; two rounds | C 35.3 and 35.7 vs A 34.7 and 34.7 | Not kept on Haiku | T05 |
| 06 | T-REx as guide, bridge or background? | FC MH; Haiku; 256; 3 repeats; 3 runs | guide 45.7 then 46.0 (same day) vs mode C 34.7 and 34.0 | Guide (G35) is the default; bridge, background dropped; arm E parked | T06 |
| 07 | Did our side or Haiku change between 13 and 21 Nov? | FC MH; Haiku; 256; 3 repeats | 13 Nov commit 36.0, today's code 34.7, replay 34.3, vs 38 on 13 Nov | Compare within one day; Haiku check opens every paid batch | T07 |
| 08 | Do Haiku results carry over to Qwen? | FC MH; Qwen; 256 (run-01), 1,024 (run-02); 3 repeats | run-01 guide 47.0 vs mode C 39.3; run-02 guide 48.3 vs mode C 44.0 | Guide stays the default on Qwen; G38 stays parked | T08, STATUS r6 |
| 09 | Fewer facts (G39) or ask for more (G40) without losing accuracy? | FC MH; Qwen; 1,024; 3 repeats same day | G35 48.3, G39 47.3, G40 47.7 | Both undecided; sent to the LME retrieval comparison | T09, STATUS r5 |
| 10 | Passage index (G49) vs guided facts (G35), HippoRAG 2-style (G50), BM25 (G51), budget control (G52), reading (G53) | FC MH; Qwen; 4,096 (run-02); 3 repeats | G52 56.7, G35 51.3, G53 47.7, G49 46.7, G50 24.0, G51 18.3; same-day rerun G52 55.0 vs G35 51.7 | G49 not kept; G52 kept by the rule; your call on the 8,192 cap | STATUS r42, r47 |
| 11 | Multi-graph (guided, mixed, layered, wrong base) built on G52 | plan only | nothing run | waiting on your yes (Hetionet download, job count) | STATUS r48 |
| 12 | Official HippoRAG 2 vs G52 vs BM25 under MAB's FC setup | Qwen version dropped; Haiku version: FC MH, Haiku for every call, 3 repeats | G52 46.3, HippoRAG 2 8 and 11 (r2 0, all refused), BM25 4.3 | waiting on your call (report r0, r1 only, or dump r2's prompts) | STATUS r54, r56 |

#### 1.2 Test 01: read order and starting graph (2026-11-13)

- **Asked.** Which read order (A, B, C) and which starting graph (empty, or D extending a synthetic graph) answer FC MH best (T01).
- **Setup.** Haiku writes the graph once from the 537 chunks (empty start; D extends a synthetic graph of 150 entities and 400 facts). 100 MH questions, 50 facts per answer. BM25 and HippoRAG 2 (the benchmark's bundled copy) as baselines. One run each; first at a 16-token cap (the paper's setting), then re-answered at 256 (exp.md). Fir jobs 3787840 (16 tokens) and 3845944 (256) (exp.md).
- **Graph.** A, B, C share one Haiku graph: 10,839 entities, 18,088 facts, 5,994 SUPERSEDES edges; D's graph 10,869 entities, 18,022 facts, 5,930 SUPERSEDES edges (exp.md).
- **Result** (exp.md, T01):

| Variant | 16 tokens | 256 tokens | Strict (final line), 256 | Gold reached the model | Cut off at 16 / 256 |
|---|---|---|---|---|---|
| A (G04) | 15 | 37 | 36 | 51 | 65 / 0 |
| B (G07) | 13 | 37 | 33 | 51 | 66 / 0 |
| C (G08) | 17 | **38** | 36 | 51 | 58 / 1 |
| D (G09) | 22 | 37 | 36 | 44 | 49 / 0 |
| BM25 | 1 | 4 | 4 | 32 | 84 / 4 |
| HippoRAG 2 (bundled) | 0 | 15 (strict 14) | | not recorded | 97 / 49 |

HippoRAG 2 at a 2,048-token cap scored 14 (exp.md). One run of 100 questions is about plus or minus 4 (exp.md).
- **Repeat spread.** Single runs; no spread. A week later six repeats of mode C gave 34.7 (PH 2.1 note, T03).
- **Fake-mode check before** (free, rule writer, Fir 3782158): gold reached the model on MH: A 57, B 58, C 60 (exp.md).
- **Cost.** $2.27 (16 tokens, incl. $1.04 per graph build), $0.21 (256), HippoRAG $1.30, 2,048 run $0.07; total $3.84 (exp.md).
- **Decision and reason.** Mode C is the default with a 256-token cap. A to D tie once answers are not cut off; the 16-token gaps came from cut-off answers; retrieval is the limit (gold reaches the model on 51 of 100) (T01, exp.md).

#### 1.3 Test 02: retrieval variants on mode C (2026-11-19/20)

- **Asked.** Does anything added to mode C bring more gold facts and more right answers (T02)?
- **Setup.** Same graph and questions as test 01, Haiku, 256 tokens. Free check (gold in subgraph and in final 50, fake LLM) first; paid repeats only for variants that beat the baseline on the free check (T02).
- **Result** (T02):

| Variant | Result | Decision |
|---|---|---|
| EiG instead of GOAt (G10) | 36 vs 37, one run, 2.6 times faster | GOAt stays (rule 4.3 needed 37 and faster, or 40) |
| Embedding entity linking k=5 (G18-G21) | gold present 51% to 22-25% (free) | rejected |
| 50/50 hybrid with embedding search (G12, G13) | 3 repeats, mean 32.0 vs 38; per repeat not recorded | not adopted |
| Top-10 hybrid (G16) | 33 / 31 / 29 vs 38 | not adopted |
| Question graph (G23) | 39 / 37 / 35, mean 37.0 vs 38 | not adopted |
| 800 and 1,600-node subgraphs, 1,600-node GNN (G14, G15, G22) | gold in final 48% vs 51% (free), 10 times slower | not adopted |

- **Note.** The hybrids raised gold present from 51 to 54-55% and still lost accuracy (PH 2.2).
- **Bugs.** 3 of 6 first paid jobs died (same-second run folders); question-graph crash after 100 parse calls (embedding before fork). Both fixed (PH 2.2).
- **Cost.** $0.391 (PH 8).
- **Decision.** Mode C with GOAt stays; none of G10-G23 kept (T02).

#### 1.4 Test 03: base graph from RoG, Freebase (2026-11-20)

- **Asked.** Does a base knowledge graph under the documents help (T03)?
- **Setup.** 20,000 leakage-checked RoG-WebQSP/CWQ facts (leakage drops: 5,577 touching a question's topic entity, 487 identical to a document fact; PH 2.3). Haiku writes the documents onto it and links each new name (10 nearest by embedding, Haiku picks one or "new"). Haiku, 256 tokens, one run (T03).
- **Result.** Haiku matched 21.9% of document names to a base entity (13.3% by exact name); 79% of document facts touch a base entity, mostly through hubs. Gold in final facts 42% (free), 41% (paid). Accuracy 21 vs mode C 38 (one run each) (T03). Exact-name build G24 stopped at chunk 51 ($0.168) (REG G24).
- **Spread.** One run, none.
- **Cost.** $1.815 for the RoG builds (PH 8).
- **Decision.** Not adopted: a small off-domain base adds hub noise to PageRank (T03).

#### 1.5 Test 04: base graph from full T-REx, Wikidata (2026-11-20/21)

- **Asked.** Does a large general base (all T-REx triples on its 45 most common properties) help (T04)?
- **Setup.** Base 1,215,416 facts, 344,996 entities; Haiku-linking build of the 537 chunks matched 62.8% of names (55.8% by exact name); 1,230,691 facts in the built graph. Haiku answer passes, mode C with EiG, GOAt, question layer + EiG, 3 repeats each; Qwen passes cancelled before start ($0) (T04).
- **Run-01.** All 9 repeats scored 0.0 (PageRank stop-rule bug and the "THE" link bug). Marked invalid (T04, REG section 5).
- **Run-02 result** (original, uncleaned graph; Fir 4762064, 4751804, 4742454) (T04):

| Pass | Per repeat | Mean (SD) | Gold in final facts | Cost / 100 q |
|---|---|---|---|---|
| EiG (G27) | 18 / 15 / 20 | 17.7 (2.5) | 33.3 | $0.066 |
| GOAt (G28) | 17 / 21 / - | 19.0 (2 repeats; third hit the 2 h limit) | 34.0 | $0.067 |
| Question layer + EiG (G29) | 18 / 16 / 17 | 17.0 (1.0) | 28.0 | $0.081 |
| Reference: mode C, empty start (test 05 arm A) | 35 / 34 / 35 | 34.7 (0.6) | 50.7 | $0.027 |

- **Why.** In 10 checked failures, 7 were crowding out (T-REx sentences took about two thirds of the 50 slots), 2 were a T-REx fact contradicting the gold, 1 was Haiku's prior (PH 2.4).
- **Cost.** $2.370 (builds and the 0.0 passes) plus $0.574 (fixed passes) (PH 8). The Haiku-linking build itself $1.76; a first attempt cancelled at chunk 55 ($0.52) (PH 2.4).
- **Decision.** Not adopted; GRAFT keeps the empty-start graph (T04).

#### 1.6 Test 05: working memory in the graph (2026-11-20/21)

- **Asked.** Does answering in steps, with the work written into the graph, beat one-shot GRAFT, and does writing to the graph matter (T05)?
- **Setup.** Haiku, 256 tokens, 3 repeats, empty-start graph. Arms A (mode C, G08), B (question layer, G30), C (working memory in graph, G31 then G33), C- (same steps in the prompt only, G32 then G34). Keep rule: C must beat A by more than its spread, and beat C- (PH 2.5).
- **Result, run-01** (T05):

| Arm | Per repeat | Mean (SD) | Gold in final facts | Calls / q | Cost / 100 q |
|---|---|---|---|---|---|
| A, mode C (G08) | 35 / 34 / 35 | 34.7 (0.6) | 50.7 | 1.0 | $0.027 |
| B, question layer (G30) | 34 / 33 / 34 | 33.7 (0.6) | 49.0 | 2.0 | $0.037 |
| C, WM in graph v1 (G31) | 34 / 36 / 36 | 35.3 (1.2) | 43.0 | 4.5 | $0.077 |
| C-, prompt only v1 (G32) | 34 / 32 / 32 | 32.7 (1.2) | 41.7 | 4.5 | $0.078 |

- **Result, run-02** (step prompt v2, newer fact wins; Fir 4827601, 4827603, 4826810) (T05):

| Arm | Per repeat | Mean (SD) | Gold in final facts | Cost / 100 q |
|---|---|---|---|---|
| A, same-day rerun | 36 / 33 / 35 | 34.7 (1.5) | 50.3 | $0.027 |
| C v2 (G33) | 38 / 34 / 35 | 35.7 (2.1) | 45.3 | $0.080 |
| C- v2 (G34) | 33 / 33 / 33 | 33.0 (0.0) | 41.3 | $0.081 |

- **Cost.** $0.66 (run-01; PH 8 says $0.657), $0.49 (run-02; PH 8 says $0.483) (T05).
- **Decision.** Not kept on Haiku: about 1 point over A, inside the spread, at about 3 times the cost. Writing to the graph beats prompt-only by 2.6 to 2.7 in both rounds (T05).

#### 1.7 Test 06: T-REx as a structure guide, bridge or background (2026-11-21)

- **Asked.** Does T-REx help when no T-REx fact reaches the answering model: as a guide (B), a walk-only bridge (C), or labelled background (D) (T06)?
- **Setup.** Same 100 FC MH questions, Haiku, 256 tokens, 3 repeats, mode C. Guide from the raw T-REx parquet: 1.46M triples, 248 properties (T06). Keep rule: B or C kept if it beats A by more than the spread (design: trex_structure_guide).
- **Free steps.** The guide maps 244 of 253 question relations (the 45-property base covered 144) and 17,820 of 18,088 document facts. Linking added 1,012 missed revisions and merged 9 name variants. Label join threshold raised from 0.91 to 0.92. The planned chain holds the gold for 44 of 100 (T06).
- **Run-01** (Fir 4834168, 4832786, 4834224) (T06):

| Arm | Per repeat | Mean (SD) | Gold in final facts | Cost / 100 q |
|---|---|---|---|---|
| A, mode C (G08) | 36 / 33 / 35 | 34.7 (1.5) | 50.3 | $0.027 |
| B, guide (G35) | 47 / 46 / 44 | **45.7** (1.5) | 60.3 | $0.037 |
| C, bridge (G36) | 18 / 16 / 18 | 17.3 (1.2) | 32.0 | $0.022 |
| D, background (G37) | 19 / 16 / 18 | 17.7 (1.5) | 33.0 | $0.029 |

- **Run-02, same-day confirmation** (Fir 4868000, 4868003; Haiku check 36) (T06): A 34 / 34 / 34 = 34.0 (0.0), gold 50.7; B 46 / 43 / 49 = 46.0 (3.0), gold 60.0.
- **Run-03, arm E** (guide + working memory v2; Fir 4874611, 4874613; Haiku check 35) (T06): B alone 48 / 47 / 45 = 46.7 (1.5), gold 60.7, $0.036 / 100 q; E (G38) 50 / 45 / 45 = 46.7 (2.9), gold 55.7, $0.079 / 100 q.
- **Cost.** Run-01 $0.263 (T06; PH 8 says $0.273), run-02 $0.217, run-03 $0.373 (T06).
- **Decision.** B (the guide, G35) is GRAFT's default (+11 and +12 points). C and D not adopted. E parked, not dropped (user): a tie on Haiku, and graph-written steps beat prompt-only by about 2.6 in test 05 (T06). Still open: which part of the guide carries the gain (linking only, planning only; about $0.10 each) (T06).

#### 1.8 Test 07: Haiku drift and the fixed check (2026-11-21)

- **Asked.** Mode C scored 38 on 13 Nov and 34.7 a week later. Did our side change, or Haiku (T07)?
- **Setup.** Same day, Haiku, 3 repeats each: the 13 Nov commit (28d4fd5), today's code, and a replay of the exact 13 Nov facts with no retrieval (T07).
- **Result** (T07): 13 Nov run 38; 13 Nov commit today 36 / 36 / 36 = 36.0; today's code 36 / 33 / 35 = 34.7; replay 34 / 36 / 33 = 34.3. Identical input token counts on 100 of 100 questions; only Haiku's answers differ, on about 13 coin-flip questions. Four 13 Nov modes averaged 37.3; today's mode C runs average 35.0, about 2 standard errors (T07).
- **Cost.** Haiku baseline check $0.244 (PH 8).
- **Decision.** Compare only within one day. A fixed Haiku check (the replay, 1 repeat, about $0.027) opens every paid Haiku batch; the gateway logs request hash, message ID, API request ID and reply hash (T07).

#### 1.9 Test 08: GRAFT on Qwen (2026-11-21, run-02 2026-11-22)

- **Asked.** Do the Haiku results carry over to Qwen (T08)?
- **Setup.** Same 100 FC MH questions, empty-start document graph, mode C with GOAt, same prompts, 3 repeats, Qwen on one 3g.40gb slice (Nibi), free. Run-01 at 256 tokens (Nibi 28263641); run-02 at 1,024 (T08).
- **Run-01** (T08):

| Arm | Per repeat | Mean (SD) | Gold in final facts | Answers cut at 256 |
|---|---|---|---|---|
| A, mode C (G08) | 42 / 38 / 38 | 39.3 (2.3) | 50.7 | 35.3% |
| B, guide (G35) | 48 / 46 / 47 | **47.0** (1.0) | 59.0 | 26.3% |
| C v2 (G33) | 33 / 34 / 33 | 33.3 (0.6) | 40.3 | 0% |
| C- v2 (G34) | 32 / 34 / 33 | 33.0 (1.0) | 39.0 | 0% |

- **Run-02, 1,024-token cap** (STATUS r6, T08): G08 44.0, G35 48.3, G33 34.0, G34 32.7, G38 46.7 (2.3 times the calls). 15 of 15 scored, same day. Per-repeat values and spreads: not recorded in these files (T08 points to runs/run-02/table.md).
- **Why the rerun.** The 256-token cap cut 35% of mode C answers (STATUS r19).
- **Decision.** The guide stays the default on Qwen; G38 stays parked (T08, STATUS r6).

#### 1.10 Test 09: adaptive retrieval (2026-11-22)

- **Asked.** Can GRAFT show fewer facts (G39, drop cutoff) or let Qwen ask for more (G40) without losing accuracy against G35's fixed 50 (T09)?
- **Setup.** FC MH 262K, 100 questions, Haiku-built graph (13 Nov), Qwen on a 3g.40gb slice (Nibi), 1,024-token cap, 3 repeats, one repeat per job, all on 2026-11-22 (T09).
- **Keep rule** (user, before results): beat G35 by more than the spread, or match within the spread with at least 30% fewer facts. The 30% bar was proposed, not confirmed (T09).
- **Result** (STATUS r5, INDEX): G35 48.3; G39 47.3 with 33.1 facts (34% fewer), lost by 1 in every same-day pair, gold in facts 56% vs 59%; G40 47.7 with 67.9 facts (36% more) and 2.8 calls. Per-repeat values: not recorded in these files.
- **Decision** (user): both undecided; both go into the LME retrieval comparison (T09, STATUS r5).

#### 1.11 Test 10: passage index on FC (2026-11-22 to 2026-11-27)

- **Asked.** Does the guided graph plus passage index (G49) beat G35's guided fact lines, and passage retrieval without the guide (G50, HippoRAG 2-style) or BM25 (G51)? Added by the user: G52 (G35's fact lines up to 4,096 tokens, the budget control) and G53 (G49 with reading, at most 3 asks) (T10).
- **Keep rule** (user, before results): keep G49 only if it beats G35 by more than the spread (T10).
- **Setup.** FC MH 262K, 100 questions, 13 Nov Haiku-built graph; Qwen; 3 repeats, seeds 20261119+k. A passage is a slice of a chunk of at most 256 tokens: 1,588 passages, all 18,088 facts linked (17,374 exactly). Passage arms show about 19-21 passages against G35's 50 fact lines (about 1,200 tokens) (T10). Run-01 used a 1,024 cap; on 2026-11-23 you changed it to 4,096 for all six arms (run-02) (STATUS r42).
- **Checks before.** Smoke run (Fir 5357744, fake answers): gold in context G35 53, G49 59, G50 47, G51 35 of 100. G53 toy check on real Qwen passed (Fir 5364165); fixed: stop asking when an ask opens nothing new (STATUS r42).
- **Run-02** (Fir 5706487-5706504, 3g.40gb; G35 on 25 Nov, the other arms 26 Nov, so not the same day) (STATUS r42):

| Arm | Per repeat | Mean | Spread | Gold in context |
|---|---|---|---|---|
| G52, budget control | 56 / 55 / 59 | **56.7** | 4 | 62% |
| G35, guided facts | 51 / 52 / 51 | 51.3 | 1 | 59% |
| G53, index + reading | 48 / 47 / 48 | 47.7 | 1 | 61-62% |
| G49, index | 46 / 47 / 47 | 46.7 | 1 | 62-63% |
| G50, HippoRAG 2-style | 24 / 22 / 26 | 24.0 | 4 | 47% |
| G51, BM25 passages | 17 / 20 / 18 | 18.3 | 3 | 35% |

- **Run-01** (1,024 cap, all arms on Nibi the night of 23 Nov; pulled 2026-11-27): G52 52.0 (spread 3), G35 49.7 (4), G49 44.7 (1), G50 21.0 (2), G51 15.3 (1), G53 cancelled (STATUS r42). Per-repeat values not recorded here.
- **Run-03, same-day rerun** (STATUS r47; Trillium full H100s, 1429661-1429669, 2026-11-27):

| Arm | Per repeat | Mean | Spread | Answers cut at the cap |
|---|---|---|---|---|
| G35 | 52 / 51 / 52 | 51.7 | 1 | 4-13 |
| G52, 4,096 cap | 54 / 56 / 55 | 55.0 | 2 | 21-23 |
| G52, 8,192 answer cap | 57 / 57 / 58 | 57.3 | 1 | 2-5 |

- **Decision.** G49 not kept: 4.6 below G35 (STATUS r42). G52 beats G35 by 3.3, more than the larger spread, so G52 is kept by the rule. G35 is not ahead, so the multi-graph arms are not blocked (STATUS r47). Open: your call on the 8,192 cap for G52 (STATUS r47) and on G52 as the FC setting (STATUS r42). IDEAS 20 records "G49 drop (by your rule); G52 more testing".

#### 1.12 Test 11: multi-graph (planned, not run)

- **Asked.** Multi-graph arms: guided (domain guide), mixed base, layered base (user facts win), wrong base, against G35 (STATUS r48).
- **Setup (plan).** MedMemoryBench as the domain set, FC as the no-harm set; arms build on G52; G35 and G52 as same-day baselines, seeds 20261119+k, 4,096 cap; approved for the Qwen step only (2026-11-26). Licence: CC BY-NC-SA 4.0 (not CC BY 4.0 as first proposed); approved for thesis research, with results tagged NC-SA and kept out of the Flotilla model card. English data downloaded on Fir (714 MB). 100 questions selected (seed 20261126). Estimate 59 jobs (79 if the writer cannot snapshot), about 58 to 72 slice GPU-hours (STATUS r48).
- **Result.** None; nothing run.
- **Decision.** Waiting on your yes to download Hetionet (CC0, 16.1 MB) and on the job count. Arms run only after row 47 shows G52 not behind G35, and row 47 has since shown that (STATUS r47, r48).

#### 1.13 Test 12: official HippoRAG 2 vs G52 vs BM25

**Qwen version (STATUS r54): dropped.**

- **Setup.** Official HippoRAG (OSU-NLP-Group/HippoRAG d5c8329, 2.0.0a5) against G52 on FC. MAB's FC setup was matched where possible: 512-token chunks, retrieve 10 with HippoRAG's QA reading its top 5, rag_agent prompts, substring exact match. Not matched: Qwen instead of GPT-4o-mini, 4,096 cap instead of 10 (BM25) or 2,048 (HippoRAG), temperature 0 instead of 0.7, OpenIE JSON not forced. G52's graph was to be rebuilt by Qwen's writer; HippoRAG on NV-Embed-v2 (15 GB per cluster, CC BY-NC 4.0); BM25 added. 9 full-H100 jobs per cluster, submitted on Trillium, Fir and Nibi (STATUS r54).
- **What happened.** Started 2026-11-27 17:51 Mountain on Trillium. HippoRAG r0 failed after 6.5 min (NV-Embed-v2 imports `datasets`); fixed and resubmitted. The second try failed when vLLM's engine died on a GPU allocation next to NV-Embed-v2 at 0.70 memory. G52's Qwen build ran at about 1.7 chunks a minute (about 5 hours for the graph) and stopped at chunk 101 of 537. BM25 r2 had finished. All cancelled on your word ("we dont need qwen on this anymore") (STATUS r54). No Qwen result recorded.

**Haiku version (STATUS r56): done.**

- **Setup.** BM25, official HippoRAG 2 (NV-Embed-v2) and G52, with Haiku for every LLM call, 3 repeats, otherwise as the Qwen version. Budget: $20 of credit, hard stop $18. Estimate about $1.65, up to about $3.5. G52 reuses the 13 Nov Haiku graph (no build). Submitted on Nibi (its compute nodes reach the API; Trillium's do not). Not matched to the Qwen run: Claude's default sampling (no temperature sent) and the json_openie schema for HippoRAG's OpenIE (STATUS r56).
- **Result** (STATUS r56):

| System | Per repeat | Mean | Spread | Tokens read / q | Gold in context | Cost |
|---|---|---|---|---|---|---|
| G52 (13 Nov Haiku graph) | 46 / 47 / 46 | **46.3** | 1 | 8,029 | 64 / 64 / 64 | $0.260 |
| HippoRAG 2 (official) | r0 8, r1 11, r2 0 (all 100 refused, left out) | 9.5 on r0 and r1 | 3 | 10,750 (r0), 10,748 (r1) | not logged | r0 $0.685, r1 $0.685, r2 index $0.56 + rerun $0.108 |
| BM25 | 3 / 5 / 5 | 4.3 | 2 | 9,441 | 32 / 32 / 32 | $0.294 |

Drift check $0.02. None cut at the cap. Total spend about $2.62 of the $18 stop (STATUS r56).
- **The r2 refusal.** r1 and r2 could not reuse r0's index (HippoRAG's OpenIE provenance includes the seed and the gateway port), so each built its own (about $0.69 and 25 min each). r2's index built ($0.56), then crashed on question 0: Haiku stopped with a refusal and HippoRAG raises on an empty reply. The rerun scored a refusal as an empty, wrong answer (Nibi 29176485, 10 min, $0.108) and got 0 of 100. Haiku refused all 100 answer calls (stop_reason refusal, 0 output tokens), while the 99 fact-filter calls answered normally. The refusal is repeatable (same request hash as the crash). r0 and r1 had no refusals. The r1 and r2 indexes look alike (537 passages, 18,329 vs 18,332 triples). Cause not known; the QA prompts are not logged (STATUS r56).
- **Context from earlier runs.** In MAB's paper (Table 3, FC-MH, GPT-4o-mini), HippoRAG 2 gets 5 and BM25 gets 3 (exp.md). Test 01's bundled HippoRAG 2 scored 15 at 256 tokens (exp.md).
- **Not comparable.** G52's 56.7 is test 10 run-02 with Qwen answers, not Haiku (STATUS r42 vs r56).
- **Decision.** Reported over r0 and r1, with r2 left out as all-refused (your call, 2026-12-02; STATUS r56). The cause of the refusals was not investigated.

---

### 2. Candidates G01 to G53

All 53 IDs are in REG. "Spread" is given as per-repeat values where recorded. Status words follow REG; the decision column adds the later state from STATUS where REG is stale.

| ID | What it is | Result (with spread where recorded) | Decision and reason | Source |
|---|---|---|---|---|
| G01 | read order A (GNN + GOAt), 300 facts | free check only | dropped: replaced by the 50-fact budget (G04) before any paid run | REG |
| G02 | GNN top-k, 300 facts | free check only | dropped: superseded by GOAt explanations | REG |
| G03 | PageRank only, 300 facts | free check only | dropped: a code-path check; PageRank went into B and C | REG |
| G04 | mode A, 50 facts | 15 (16 tok), 37 (256 tok), one run | not adopted: level with C, C chosen | REG, T01 |
| G05 | GNN top-k, 50 facts | free check only | dropped, as G02 | REG |
| G06 | PageRank only, 50 facts | free check only | dropped, as G03 | REG |
| G07 | mode B | 13 (16 tok), 37 (256 tok), one run | not the default | REG, T01 |
| G08 | mode C | 38 (one run, 13 Nov); Haiku 35/34/35 = 34.7 and 34/34/34 = 34.0; Qwen 256: 42/38/38 = 39.3; Qwen 1,024: 44.0 | kept: default read order since test 01; every later candidate builds on it | REG, T05, T06, T08, STATUS r6 |
| G09 | G04 on a synthetic start graph (D) | 22 (16 tok), 37 (256 tok), gold 44 | not adopted | REG, T01 |
| G10 | G04 with EiG | 36 vs 37, one run, 3 times faster (REG) or 2.6 times (T02) | not adopted: rule 4.3 needed 37 and faster, or 40 | REG, T02 |
| G11 | G08 with EiG | free check only | base for EiG variants | REG |
| G12 | G11 + interleaved embedding search | 3 repeats, mean 32.0 (with G13; not split per candidate) | not adopted: no gain over mode C | REG, T02 |
| G13 | G08 + interleaved embedding search | as G12 | not adopted | REG, T02 |
| G14 | G12, 800-node subgraph | free check only (gold in final 48% vs 51%, with G15/G22) | not paid for once the hybrid brought no gain | REG, T02 |
| G15 | G12, 1,600-node subgraph | free check only | as G14 | REG |
| G16 | G11 + top-10 embedding facts | 33 / 31 / 29 (mean 31.0) vs 38 | not adopted | REG, T02 |
| G17 | G11 + top-5 embedding facts | free check only | top-10 was the one paid for | REG |
| G18 | G11 + embedding entity linking k=5 | free: gold present 51% to 22-25% | rejected; only 1 of 100 questions hit the no-link fallback (user's bar "more than a few") | REG, T02 |
| G19 | G08 + embedding linking k=5 | free check only | as G18 | REG |
| G20 | G11 + linking + interleaved search | free check only | as G18 | REG |
| G21 | G08 + linking + interleaved search | free check only | as G18 | REG |
| G22 | G11 with a 1,600-node GNN | free check only | rejected in the free check | REG |
| G23 | G11 + question layer (embedding matching) | 39 / 37 / 35, mean 37 | not adopted: no gain | REG, T02 |
| G24 | G11 on a RoG base, exact-name linking | cancelled at chunk 51 ($0.168); exact names matched 13% | replaced by Haiku linking (G25) | REG |
| G25 | G11 on a RoG base, Haiku linking | 21 vs 38, one run; gold 41% | not adopted: hub noise | REG, T03 |
| G26 | G11 on T-REx dense core | cancelled; core matched 11.6% of entities | replaced by full T-REx | REG |
| G27 | G11 on full T-REx, Haiku linking | 18 / 15 / 20 = 17.7 (SD 2.5) | not adopted: base crowds out the documents' edited facts | REG, T04 |
| G28 | G08 on full T-REx | 17 / 21 = 19.0 (2 repeats) | not adopted, as G27 | REG, T04 |
| G29 | G27 + question layer | 18 / 16 / 17 = 17.0 (SD 1.0) | not adopted, as G27 | REG, T04 |
| G30 | G08 + question layer | 34 / 33 / 34 = 33.7 (SD 0.6) | not adopted | REG, T05 |
| G31 | G08 + working memory in graph, v1 | 34 / 36 / 36 = 35.3 (SD 1.2) | replaced by v2 (G33): inside the spread at 3 times the cost | REG, T05 |
| G32 | G08 + same steps, prompt only, v1 | 34 / 32 / 32 = 32.7 (SD 1.2) | control for G31 | REG, T05 |
| G33 | G08 + working memory in graph, v2 | Haiku 38 / 34 / 35 = 35.7 (SD 2.1); Qwen 256: 33 / 34 / 33 = 33.3; Qwen 1,024: 34.0 | not kept: inside the spread, 3 times the cost | REG, T05, T08, STATUS r6 |
| G34 | G08 + same steps, prompt only, v2 | Haiku 33 / 33 / 33 = 33.0; Qwen 256: 32 / 34 / 33 = 33.0; Qwen 1,024: 32.7 | control for G33 | REG, T05, T08, STATUS r6 |
| G35 | G08 + T-REx structure guide (linking + planning) | Haiku 47/46/44 = 45.7, 46/43/49 = 46.0, 48/47/45 = 46.7; Qwen 256: 48/46/47 = 47.0; Qwen 1,024: 48.3; Qwen 4,096: 51/52/51 = 51.3 and 52/51/52 = 51.7 | **kept: GRAFT default** (user, 2026-11-21) | REG, T06, T08, STATUS r6, r42, r47 |
| G36 | G08 on full T-REx, T-REx edges walk-only at 0.2 (bridge) | 18 / 16 / 18 = 17.3 (SD 1.2) | not adopted: T-REx hurts even walk-only | REG, T06 |
| G37 | G36 + 5 labelled background facts | 19 / 16 / 18 = 17.7 (SD 1.5) | not adopted | REG, T06 |
| G38 | G35 + working memory v2 (arm E) | Haiku 50 / 45 / 45 = 46.7 (SD 2.9); Qwen 1,024: 46.7 at 2.3 times the calls | **parked, not dropped** (user): level with the guide at 2 times the cost | REG, T06, STATUS r6, r7 |
| G39 | G35 with a drop cutoff (k 10-100, pool 200) | FC: 47.3 vs 48.3 with 33.1 facts; gold in facts 56% vs 59%. LME dev r0 free substring check: 30 of 76 | undecided (30% bar not confirmed); in the LME retrieval comparison | REG, STATUS r5, r24 |
| G40 | G39 + Qwen may ask for 50 more (3 asks, cap 200) | FC: 47.7 with 67.9 facts and 2.8 calls. LME r0: 30 of 76 | undecided; in the LME retrieval comparison | REG, STATUS r5, r24 |
| G41 | G35 on writer v2 graphs (chat prompt, reply log, salvage), thinking off | free counts in section 4; LME r0 at 50 facts (f50) 33 of 76 (substring, not judged) | running: the writer v2 decision waits on the judge, the supersede toy rerun and your yes | REG, STATUS r1, r24, RL step 2 |
| G42 | G41 with thinking on, writer cap 16,384 | 336 of 358 extraction calls hit the cap with an empty reply; no graph finished (Fir 5133097-5133100 cancelled after 1 h 49 min) | dropped (user, 2026-11-22) | REG, STATUS r1 |
| G43 | user node: first-person questions link "user" | free linking check: embedding fallback 34% to 0% on dev questions | queued: build on the writer v2 graphs | REG, STATUS r3 |
| G44 | G43 with a chat guide (Dialogue NLI) | leakage check: 106 of 98,229 units dropped (Fir 5133851); guide 7,081 triples, 59 relations (Fir 5133880) | queued: same-day comparison with G43 and G45 | REG, STATUS r4 |
| G45 | G43 without any guide | not run | queued: no-guide control | REG, STATUS r4 |
| G46 | bitemporal facts (said time, event time) | not run; design written | queued: build on the writer v2 winner | REG, STATUS r8 |
| G47 | G35 with 100 facts | LME r0: 36 of 76 (substring) | running in the LME retrieval comparison (REG still says "designed") | REG, STATUS r24 |
| G48 | G35 with 200 facts | LME r0: 38 of 76 (substring) | running in the LME retrieval comparison (REG still says "designed") | REG, STATUS r24 |
| G49 | guided graph + passage index | run-02: 46 / 47 / 47 = 46.7 (spread 1); run-01: 44.7 | not kept: 4.6 below G35, by the rule set before results | REG, STATUS r42, IDEAS 20 |
| G50 | HippoRAG 2-style passages on GRAFT's graph, no guide | run-02: 24 / 22 / 26 = 24.0 (spread 4); run-01: 21.0 | comparison arm; no keep decision recorded | REG, STATUS r42 |
| G51 | BM25 over the same passages | run-02: 17 / 20 / 18 = 18.3 (spread 3); run-01: 15.3 | comparison arm; no keep decision recorded | REG, STATUS r42 |
| G52 | G35 fact lines up to 4,096 tokens (budget control) | Qwen run-02: 56 / 55 / 59 = 56.7 (spread 4); run-03: 54 / 56 / 55 = 55.0 (2); at an 8,192 cap 57 / 57 / 58 = 57.3 (1); run-01: 52.0. Haiku (test 12): 46 / 47 / 46 = 46.3 (1) | **kept by the rule** (beats G35 by 3.3, more than the spread); your call on the 8,192 cap | REG, STATUS r42, r47, r56 |
| G53 | G49 + reading (OPEN lines, at most 3 asks) | run-02: 48 / 47 / 48 = 47.7 (spread 1); run-01 cancelled at about 55 of 100 | no keep decision recorded; below G35 | REG, STATUS r42 |

No G ID from G01 to G53 is missing from the records. Next free IDs: G54, S186 (REG).

Outside systems (not candidates): BM25, Embedding RAG (bge-small, free check only), HippoRAG 2 (bundled, upstream, and official in test 12), Mem0, Letta, Knowl, Total Agent Memory, Long context (REG). Only BM25 and HippoRAG 2 have paid results.

---

### 3. Write method and read pipeline

#### 3.1 As they stand now (2026-12-02)

**Write method** (PH 9, REG, design: longmemeval_plan, STATUS r1):

1. An LLM writer reads the history chunk by chunk (FC: 512-token chunks; LME: one chunk per session) and extracts facts as (subject, relation, object) with the source sentence (span) and chunk id.
2. Each new fact is added, merged with an equal one, marked as superseding an older version (a SUPERSEDES edge), or ignored. Old versions stay. On FC, a larger serial number is newer (PH 2).
3. Empty start: no base graph (tests 03, 04, 06).
4. The guide's linking post-pass, with no LLM: each writer relation label is mapped to one Wikidata property by embedding similarity (join only at cosine 0.92 or above) and confirmed by type signatures. Revisions are recomputed on (subject, property). Names merge only when their types agree (T06, design: trex_structure_guide).
5. A single stopword, article or question word is never linked (PH 7).
6. Writer v2 for LME chat histories (G41) has a chat prompt: keep dates, exact numbers, links and titles, and the user's own statements, and extract from the assistant's turns too. Every raw reply is saved; a parse failure is retried once; a reply cut at the cap is salvaged (complete facts before the cut kept); a bare JSON list of facts is read as facts. Qwen thinking is off and the writer cap is 8,192 (design: longmemeval_plan, TESTS test_writer_v2). The writer v2 decision is still open (STATUS RL step 2).
7. Builds checkpoint every 75 chunks and resume after a cut-off (PH 2.4, TESTS).
8. Writers in use: Haiku for the FC graph (13 Nov, reused by tests 09, 10 and 12 Haiku); Qwen for LME graphs (REG section 3, T09, T10, STATUS r56).

**Read pipeline (G35 / G52 today)** (PH 9, T06, design: trex_structure_guide, STATUS r42, r47):

1. Parse the question (one LLM call) into a relation chain; map its relations to properties through the guide.
2. Planning: follow the chain from the question entity through the document graph, taking the newest fact at each hop and bridging one hop when the documents spell a relation differently. These facts go first (at most 10).
3. Mode C fills the rest. Link the question's entities by exact name. PPR from them over the whole graph picks 400 nodes. The GNN scores them and GOAt names the edges that matter. A short second PPR (damping 0.5) runs from GOAt's picks inside the 400.
4. Every fact is swapped for its newest version (follow SUPERSEDES) before the budget cut.
5. Budget: G35 shows 50 fact lines (about 1,200 tokens on FC); G52 shows fact lines in the same order until their source text reaches 4,096 tokens (T10, REG G52).
6. Answer: Qwen at a 4,096-token cap (standard since 2026-11-26, STATUS r52), or Haiku in the test 12 Haiku version. G52 at an 8,192 answer cap is awaiting your call (STATUS r47).
7. Guard: a run stops if most questions get no facts (PH 7).

#### 3.2 How each changed, in order

| Date | Part | Change | Driven by | Source |
|---|---|---|---|---|
| 2026-10-30 | read | GNN's 400 nodes chosen by PPR instead of nearest by hops (answer inside the 400: 42 of 100 nearest vs 99 of 100 with no limit) | pre-test design fix | PH 2.0 |
| before test 01 | read | 300 facts cut to a 50-fact budget (G01 to G04) | free checks | REG G01 |
| 2026-11-13 | read | Mode C (G08) chosen over A and B; answer cap 16 to 256 | test 01 | T01 |
| 2026-11-13 | write | empty start kept; synthetic start (D, G09) not adopted | test 01 | T01 |
| 2026-11-19/20 | read | EiG-Search added as an option; GOAt stays default; hybrids, embedding linking, question graph, bigger subgraphs all rejected | test 02 (G10-G23) | T02 |
| 2026-11-20 | write | Haiku entity linking to a base graph built (used only for base graphs) | test 03 (G24 to G25) | PH 4, REG |
| 2026-11-20 | write | checkpoints every 75 chunks | test 04 (cancelled build at chunk 55) | PH 2.4 |
| 2026-11-20 | read | PageRank stop bound min(N x 1e-6, 0.1); a run stops when most questions get no facts | test 04 run-01 bug | PH 7 |
| 2026-11-20 | write/read | never link a single stopword (user: fix it at extraction) | test 04 "THE" bug | PH 4, PH 7 |
| 2026-11-21 | write | base graphs not adopted; empty start stays | tests 03, 04, 06 (G25, G27-G29, G36, G37) | T04, T06 |
| 2026-11-21 | read | working memory not kept on Haiku (G31, G33); G38 parked | tests 05, 06 | T05, T06 |
| 2026-11-21 | write + read | the T-REx structure guide becomes the default (linking post-pass on write, planning on read); label join threshold 0.92 | test 06 (G35) | T06 |
| 2026-11-21 | method | compare only within one day; fixed Haiku check opens every paid batch; request IDs logged | test 07 | T07 |
| 2026-11-21 | read | guide stays default on Qwen | test 08 run-01 | T08 |
| 2026-11-22 | read | answer cap 256 to 1,024 on Qwen (256 cut 35% of mode C answers) | STATUS r19, test 08 run-02 | STATUS r19, r6 |
| 2026-11-22 | read | drop cutoff (G39) and ask-for-more (G40) built; undecided | test 09 | T09 |
| 2026-11-22 | write | writer v2 designed and built: reply log, retry, salvage, chat prompt; thinking-on arm (G42) dropped for hitting its cap | LME diagnosis (STATUS r15), G41/G42 | design: writer_fix, design: longmemeval_plan, STATUS r1 |
| 2026-11-22 | write | bare JSON list of facts now read (GRAFT 34eaffa); G41 rebuilt with the fixed writer; 39 pre-fix graphs kept out | supersede toy check (STATUS r23) | STATUS r1, r23 |
| 2026-11-22 | read | ask loop added to the Memory route (G40 needed it); per-question plan saved for the relation check | LME retrieval comparison, row 25 | STATUS r24, r25 |
| 2026-11-22 | read | passage index (G49-G51, then G52, G53) designed and built (GRAFT c885c2c); G53 stops when an ask opens nothing new | test 10 | STATUS r41, r42 |
| 2026-11-23 | read | answer cap 4,096 for all test 10 arms | your change | STATUS r42 |
| 2026-11-26 | read | 4,096 tokens is the standard Qwen cap | your rule | STATUS r52 |
| 2026-11-26/27 | read | G52 (fact lines to 4,096 tokens) kept by the rule over G35; G49 not kept | test 10 run-02 and run-03 | STATUS r42, r47 |
| designed only | write | user node linking (G43), chat guide (G44), bitemporal facts with said and event time (G46) | LME plan | STATUS r3, r4, r8 |

Not recorded: whether Part A step 3 of the writer fix design (split a failing chunk at a turn boundary) was built. The LME plan design and the writer v2 tests list save, retry and salvage only.

---

### 4. LongMemEval writer v2

**Why.** The Memory-route diagnosis on LME dev found the gold string in the built graph for 51% and in the 50 facts shown for 36% (100 facts 44%, 200 facts 45%). 14 of 20 hand-read failures were build misses (design: longmemeval_plan, STATUS r15). Across all 500 old builds the writer's reply failed to parse on 2,691 of 27,014 calls (about 10%); 504 stopped at the 8,192 cap; 15% of dev evidence sessions had zero facts (design: writer_fix). Of 20 Memory misses with evidence shown, 10 needed facts were never written and 7 were written but not in the 50 shown (STATUS r36).

**Arms.** G41 (thinking off) and G42 (thinking on, cap 16,384). G42 dropped: 336 of 358 extraction calls hit the cap (STATUS r1).

**G41 rebuild.** 16 Fir jobs plus 16 Nibi twins; G41 run first on Nibi (Fir copies cancelled). All 76 dev graphs done 2026-11-24 04:07 Eastern (71 on Fir, 5 on Nibi, copied into Fir's `cache_g41_fix`) (STATUS r1, r40, RL step 1).

**Before and after, the same 76 dev histories** (STATUS r1, file lme/devv2/g41_counts.json):

| Count | Old writer | G41 (writer v2) |
|---|---|---|
| Gold answer in the graph (where the rule applies, of 65) | 28 | 44 |
| Answer session with at least one fact (of 76) | 63 | 76 |
| Sessions with no facts (of 3,612) | 936 | 80 |
| Facts | 61,289 | 111,597 |
| Parse failures | 390 in 71 histories | 72 in 46 histories |
| Kept from user turns: numbers with a unit | 69% | 87% |
| Kept from user turns: names | 58% | 74% |
| Kept from user turns: written dates | 72% | 28% (likely because G41 rewrites dates as 2023/05/13; to check) |

**Diagnosis of the 72 failures** (STATUS r1): all were extraction replies: 48 broken JSON, 21 cut at the token cap, 3 prose. 69 were salvaged, so only 3 chunks lost all their facts. Of the 21 questions without the gold in the graph, about 16 have every needed fact (the answer needs counting, adding, date arithmetic or several facts); about 5 lost a detail in writing.

**Supersede toy check** (STATUS r23): books and episodes (same and reworded) pass all three steps; country reworded passes. Country with the same wording failed at extract (bare JSON list dropped; writer bug fixed in GRAFT 34eaffa). The rerun with the fixed writer is pending.

**Memory accuracy.** Not yet measured: it comes from the LME retrieval comparison (STATUS r24) and needs the Haiku judge. Free substring check on r0, before the judge (preference questions always miss here): f50 33, f100 36, f200 38, g39 30, g40 30 of 76. "Memory does not hold it" answers: f50 19, f100 19, f200 12, g39 24, g40 23. g39 and g40 show about 21 facts on average (10 to 92) and about 2,400 tokens, against 4,800 for f50 and 18,500 for f200 (STATUS r24).

**Pre-build of the other 424 histories** (approved): started 2026-11-26 01:24. At 2026-11-27 17:05: 129 done, 1 failed (g41full-128, vLLM server not healthy after 1,200 s), 294 queued, none started since 26 Nov 08:42 (STATUS RL step 5, r43). Now held by the GPU pause (STATUS r57).

**Decision.** The writer v2 decision is queued. It needs Memory accuracy from the retrieval runs (judge approved at about $0.09, hard stop $0.15), the supersede toy rerun, then your yes; the last estimate gave 2026-11-28 at the earliest (STATUS RL step 2, r24). After it come the rebuild of all 500, the relabel, rejudging and the router retrain (STATUS r2).

---

### 5. Latest results

#### 5.1 Test 12 on Haiku (STATUS r56)

- G52 (13 Nov Haiku graph): 46, 47, 46, mean 46.3, spread 1; gold in context 64 each repeat; 8,029 tokens read per question; $0.260.
- HippoRAG 2 (official, NV-Embed-v2): r0 8, r1 11; the r2 rerun scored 0 because Haiku refused all 100 answer calls (cause unknown, QA prompts not logged). Valid repeats mean 9.5. Gold in context not logged.
- BM25: 3, 5, 5, mean 4.3, spread 2; gold in context 32 each repeat; 9,441 tokens; $0.294.
- Spend about $2.62 of the $18 hard stop.
- Reported over r0 and r1 (your call, 2026-12-02): HippoRAG 2 9.5, spread 3; r2 left out.
- G52's 56.7 is test 10 run-02 with Qwen answers; it is not comparable to these Haiku numbers.

#### 5.2 Test 10 on Qwen (STATUS r42, r47)

- Run-02 (4,096 cap): G52 56.7 (spread 4), G35 51.3 (1), G53 47.7 (1), G49 46.7 (1), G50 24.0 (4), G51 18.3 (3). G35 ran a day before the others.
- Run-03, same-day rerun (Trillium, 2026-11-27): G35 51.7 (1), G52 55.0 (2), G52 at an 8,192 answer cap 57.3 (1).
- Run-01 (1,024 cap, Nibi, 23 Nov): G52 52.0, G35 49.7, G49 44.7, G50 21.0, G51 15.3; G53 cancelled.
- Decisions: G49 not kept; G52 kept by the rule; your call on the 8,192 cap.

---

### 6. Open, queued and blocked items; bugs, crashes and spend

#### 6.1 GRAFT-side open items (STATUS)

| Row | Item | State | Waiting on |
|---|---|---|---|
| 1 | Writer v2 (G41) on 76 dev histories | running | Memory accuracy (row 24 judge), then report against the old writer |
| 2 | Decision after writer v2: rebuild 500, relabel, rejudge, retrain | queued | row 1 and your yes |
| 3 | User node (G43) | queued | writer v2 graphs |
| 4 | Chat guide (G44, G45 vs G43) | queued | writer v2 graphs, same-day run |
| 7 | Arm E (G38) | parked | your word to unpark |
| 8 | Bitemporal facts (G46) | queued | writer v2 winner |
| 10 | GRAFT past the context window (FC 6k to 262k, LME M pilot) | queued | writer v2 decision |
| 14 | FC retest of every GRAFT change, same day as G35 | queued | runs with each candidate |
| 21 | Session docs refresh (HANDOFF) | queued | not done since the restructure |
| 23 | Supersede check on chat histories | running | toy rerun with the fixed writer; the Crash Course item on the new G41 build |
| 24 | LME retrieval comparison (f50, f100, f200, G39, G40) | running | r1 and r2 runs, then the Haiku judge (approved about $0.09, stop $0.15) |
| 25 | Relation-name mismatch check | queued | row 24's retrievals |
| 41 | Passage index on LME (G49-G51) | queued | real runs after the G41 rebuild |
| 42 | Test 10 | done | your call on G52 as the FC setting |
| 47 | Same-day G35 vs G52 | done | your call on the 8,192 cap |
| 48 | Test 11 multi-graph | waiting on me | your yes on Hetionet (16.1 MB) and the job count |
| 55 | Submit each batch on all three clusters | running | report where each batch started |
| 56 | Test 12 Haiku | done | none (reported over r0 and r1, 2026-12-02) |
| 57 | GPU pause | waiting on me | release only on your word after Dr. Lu replies |
| 43 / RL | RL router start (Flotilla, depends on GRAFT steps) | queued | steps 2 to 6; earliest RL start 2026-12-01 at the last check (2026-11-27 17:05). RL is not next: 4 steps remain |

Other open GRAFT items:

- Which part of the guide carries the gain (linking only, planning only, about $0.10 each) (T06, PH 12).
- Repacking GRAFT's venv with `openai` (PH 7).
- Gaps with no test: supersede on real chat histories, writer v2 on real Qwen replies, bitemporal facts, Haiku drift, registry IDs across documents (TESTS Gaps).
- REG still lists G47, G48 as "designed", G49-G51 as "running" and G52, G53 as "queued". S179-S185 still show a 1,024 cap. REG was not updated after test 10.

#### 6.2 Blocked by the GPU pause (STATUS r57)

You set the pause on 2026-11-27 evening, after the compute breakdown. Every queued job was held, none cancelled: Fir 294 pre-build jobs, 2 oldwriter-shapes jobs, HippoRAG Haiku 6757743-6757744; Nibi HippoRAG Haiku 28913636-28913637; Trillium none. Release only on your word after Dr. Lu replies (STATUS r57).

- The HippoRAG Haiku runs went ahead on 2026-11-30 on your word ("run it"; then r1, r2 and the r2 rerun) (STATUS r56).
- Still held: the LME pre-build (the full relabel and RL wait on it) (STATUS RL step 5).
- The LME retrieval r1 and r2 jobs were resubmitted on 2026-11-27 (STATUS r55) but are not in row 57's held list. Not recorded whether they ran.
- Everything that needs new Qwen GPU work waits too: G43-G46 builds, test 11 arms, the long-history study and row 41's real runs. Their rows say they need GPU builds or Qwen runs (STATUS r3, r4, r8, r10, r41, r48).

#### 6.3 Bugs and crashes

Up to 2026-11-21 (PH 7):

| Bug | Symptom | Fix |
|---|---|---|
| Nearest-400 subgraph | answer inside the subgraph for 42 of 100 | choose the 400 by PPR |
| 16-token answers (test 01) | scores 13-22 | 256-token cap |
| Same-second run folders | 3 of 6 jobs died; two Haiku checks collided | job id and owner file in the folder name |
| Question graph crash | crash after 100 parse calls | embed in the parent before forking |
| T-REx column order | wrong triples | rebuilt with labels |
| PageRank stop rule | every T-REx answer pass 0.0, 95 of 100 empty | bound min(N x 1e-6, 0.1); halt check |
| "THE" link | 89 of 100 questions linked "e:the" | never link a single stopword |
| Cleaning rule too wide | would drop 130,033 real facts | narrowed, then not used |
| Fir filesystem slowdown | gateway did not start in 30 min | copy code and venv to node-local disk |
| Twin watcher | cancelled the wrong twin (zsh word splitting) | bash script per pair |
| Cost guard, first and second | runs not counted; then $0.46 read for a $0 job | count only the job's own run names |
| git archive submodule miss | old-commit rerun failed at import | link the submodules in |
| OOM | bridge job killed at 64 GB | 200 GB |
| tar "file changed" | guide job died before start | skip `*.out`, accept exit 1 |
| Missing `openai` | Qwen jobs on Nibi ended in 10 min | install from the wheelhouse when missing; repack still open |
| Run folder reuse | Qwen rerun wrote into the failed job's folders | resume only the same Slurm job's folder |
| Haiku drift | 38 then about 34 on identical prompts | same-day comparisons, fixed check, request IDs |

From 2026-11-22 on (STATUS, TESTS):

| Date | Bug or crash | Effect | Fix or state | Source |
|---|---|---|---|---|
| 2026-11-22 | Queue reported success when a run died; two jobs could share one vLLM port | a missing repeat could go unnoticed; a run could die when another job ended | queue fails the job; per-job free port; tests added | TESTS test_queue |
| 2026-11-22 | G42 thinking used the 16,384 budget | 336 of 358 calls empty; no graph | G42 dropped | STATUS r1 |
| 2026-11-22 | Writer dropped facts given as a bare JSON list | supersede toy "country, same wording" failed | fixed, GRAFT 34eaffa; 39 pre-fix G41 graphs excluded | STATUS r1, r23 |
| 2026-11-22 | G53 toy check: Qwen repeated OPEN P1 AROUND | loop could repeat | stop when an ask opens nothing new | STATUS r42 |
| 2026-11-22 | GRAFT's fake writer extracts no facts from chat text | G49 end-to-end only checked by unit tests | open | STATUS r41 |
| 2026-11-24 to 26 | Fir login down, Duo needed; Nibi maintenance 24 Nov 07:50 to 26 Nov 16:00 Eastern (extended); SSH refusals first misread as a per-source penalty | delays; test 10 moved to Fir; 18 Nibi copies held | Nibi open by 2026-11-27; copies cancelled | STATUS r42, r43 |
| 2026-11-26 | Six row-47 jobs submitted without VLLM_SEED | every repeat would use one seed | cancelled before start; nine resubmitted with seeds | STATUS r47 |
| 2026-11-26 | Pre-build job g41full-128 failed | vLLM server not healthy after 1,200 s on fc10715 | resubmit at the end of the batch | STATUS r43 |
| 2026-11-26 to 27 | Fir GPU fair share 0.14 | none of our GPU jobs started on Fir after 26 Nov 08:42 | led to multi-cluster submission (row 55) | STATUS RL, r55 |
| 2026-11-27 | Race watcher used bash associative arrays (Mac bash 3.2 lacks them) | when Trillium won test 12 it also cancelled the held rerun and retrieval copies on Fir and Nibi | resubmitted on all three; watcher rewritten | STATUS r55 |
| 2026-11-27 | Test 12 Qwen: NV-Embed-v2 needs `datasets` | HippoRAG r0 failed after 6.5 min | datasets 3.6.0, huggingface-hub below 1.0 | STATUS r54 |
| 2026-11-27 | Test 12 Qwen: vLLM engine died on GPU allocation next to NV-Embed-v2 at 0.70 | second HippoRAG try failed | test 12 Qwen stopped | STATUS r54 |
| 2026-11-27 | Test 12 Qwen: G52 Qwen build about 1.7 chunks a minute (sequential writer) | about 5 hours for the graph | resume job added; then cancelled at chunk 101 of 537 | STATUS r54 |
| 2026-11-30 | Official HippoRAG refuses to reuse r0's index (provenance includes seed and gateway port) | r1, r2 failed at start | each repeat builds its own index | STATUS r56 |
| 2026-11-30 | Haiku refusal on HippoRAG's QA call; HippoRAG raises on an empty reply | r2 crashed on question 0 | refusal scored as empty, wrong; rerun gave 0 of 100 (all refused); cause unknown | STATUS r56 |
| 2026-11-30 | HippoRAG adapter keeps only the answer and passage count | gold in context not logged for HippoRAG | open | STATUS r56 |

#### 6.4 Spend (API, Anthropic; Qwen runs are free)

| Date | What | Cost | Source |
|---|---|---|---|
| 2026-11-13 | test 01 real runs (A to D, BM25, HippoRAG 2 at 16, 256, 2,048) | $3.84 | PH 8, exp.md |
| 2026-11-19/20 | test 02 (EiG, hybrids, top-10, question graph) | $0.391 | PH 8 |
| 2026-11-20 | test 03 RoG builds | $1.815 | PH 8 |
| 2026-11-20 | test 04 T-REx builds and 0.0 passes | $2.370 | PH 8 |
| 2026-11-20 | test 05 run-01 | $0.657 | PH 8 |
| 2026-11-21 | test 04 fixed passes | $0.574 | PH 8 |
| 2026-11-21 | test 07 Haiku baseline check | $0.244 | PH 8 |
| 2026-11-21 | test 05 run-02 | $0.483 | PH 8 |
| 2026-11-21 | test 06 B, C, D | $0.273 | PH 8 |
| 2026-11-21 | test 06 same-day confirmation | $0.217 | PH 8 |
| 2026-11-21 | test 06 arm E and guide rerun, Haiku check | $0.373 | PH 8 |
| | Total to 2026-11-21 | $11.23 | PH 8 |
| 2026-11-27 to 30 | test 12 Haiku (BM25 $0.294, G52 $0.260, drift $0.02, HippoRAG r0 $0.685, r1 $0.685, r2 index $0.56, r2 rerun $0.108) | about $2.62 | STATUS r56 |
| 2026-11-22 to now | tests 08 to 10, writer v2, G41 rebuild, test 12 Qwen | $0 (local Qwen) | STATUS r6, r42, r54 |
| pending | LME retrieval judge | approved about $0.09, hard stop $0.15; not yet spent | STATUS r24 |

Recorded GRAFT API spend so far: about $13.85 ($11.23 + about $2.62). This sum is computed here from the two recorded totals.

---

### 7. Done on GRAFT since 2026-11-13 (last supervisor meeting)

- **2026-11-13.** Test 01 real runs on Haiku: mode C 38 at 256 tokens; BM25 4; HippoRAG 2 15 (14 at 2,048). $3.84 (exp.md).
- **2026-11-15.** SGAR renamed to GRAFT, MIT licence (PH 1).
- **2026-11-19.** EiG-Search added as a second explainer; test 02 starts (PH 1, T02).
- **2026-11-20.** Test 02 paid repeats (none kept); test 03 RoG base (21, not adopted); test 04 T-REx builds, with the PageRank and "THE" bugs found and fixed; test 05 run-01; relicensed to Apache-2.0; test folders created (PH 1, PH 4, T02-T05).
- **2026-11-21.** Test 04 run-02 (17-19, not adopted); test 05 run-02; test 06 runs 01-03: the guide (G35) becomes the default (45.7, 46.0, 46.7 vs 34.7, 34.0); arm E parked; test 07 Haiku drift and the fixed check; test 08 run-01 on Qwen (guide 47.0 vs 39.3); registry IDs frozen; restyle merged to main (PR #6) (PH 1, T04-T08, REG).
- **2026-11-22.**
- Test 08 run-02 at 1,024 (G35 48.3 vs G08 44.0) and test 09 (G39 47.3, G40 47.7 vs G35 48.3) (T08, T09).
- LME diagnosis. Designs written: writer fix, LME plan, adaptive retrieval, bitemporal, long history, passage index.
- Writer v2 built; G41 and G42 builds (G42 dropped); writer bare-list bug fixed (34eaffa); supersede toy check (STATUS r1, r23).
- G43 free linking check (34% to 0%) and the chat guide built (7,081 triples) (STATUS r3, r4).
- Passage index code (c885c2c) and its fake run (Fir 5233979). Test 10 built, smoke run (Fir 5357744), G52 and G53 added, G53 toy check (Fir 5364165) (STATUS r41, r42).
- Relation check script; REFERENCES.md (GRAFT c90bf50) (STATUS r25, r34).
- G41 rebuild with the fixed writer submitted on Fir and Nibi (STATUS r40).
- **2026-11-23.** G41 run first on Nibi; test 10 cap changed to 4,096, run-01 superseded, run-02 resubmitted; test 10 run-01 runs on Nibi that night (STATUS r40, r42).
- **2026-11-24.** G41 rebuild done (76 graphs) with free counts and the writer diagnosis; LME retrieval comparison submitted on Fir (GRAFT 2d61f81); test 10 run-02 moved to Fir; Nibi maintenance begins (STATUS r1, r24, r42, RL).
- **2026-11-25.** Test 10 G35 run-02 finished; LME retrieval r0 runs finished between 25 Nov 21:45 and 26 Nov 00:27 (STATUS r24, r42).
- **2026-11-26.** Test 10 run-02 done (G52 56.7, G49 not kept); pre-build of the other 424 LME histories started; same-day G35 vs G52 rerun submitted (seed fix, G52 at 8,192 added); retrieval judge approved; 4,096 becomes the standard Qwen cap; IDEAS.md created; test 11 plan approved for the Qwen step, licence checked and data downloaded on Fir (STATUS r24, r42, r47, r48, r49, r52, RL).
- **2026-11-27.** Nibi open again: 18 held copies cancelled and run-01 results pulled; row 47 rerun done on Trillium (G52 55.0 vs G35 51.7; G52 kept by the rule); multi-cluster submission rule and the watcher incident; test 12 on Qwen submitted, started and stopped; test 12 on Haiku submitted on Nibi (BM25 and G52 done); GPU pause set that evening (STATUS r42, r47, r54-r57).
- **2026-11-30.** Test 12 Haiku HippoRAG: r0 8, r1 11, r2 crashed on a refusal (STATUS r56).
- **2026-12-01.** HippoRAG r2 rerun with refusals scored as wrong: 0 of 100, every answer call refused; spend about $2.62 in all (STATUS r56).

No GRAFT entries are recorded for 2026-11-14, 11-16 to 11-18, 11-28 or 11-29 in these files. On 2026-12-02 the stale lines listed in Part E were fixed.

# Part C. Flotilla (an application of GRAFT)

Repo: Flotilla, branch `restructure`. Every number below comes from one of these files, cited in brackets:

| Short tag | File |
|---|---|
| STATUS n | docs/session/STATUS.md, Open experiments row n ("RL table" = its RL router start table) |
| IDEAS n | docs/session/IDEAS.md, row n |
| PH §n | docs/session/PROJECT_HISTORY.md, section n (it stops at 2026-11-21) |
| REG | docs/reference/REGISTRY.md (F = candidate, S = setup) |
| TESTS | docs/reference/TESTS.md |
| log date | docs/reference/run_log.md, entry of that date |
| PROT §n | docs/reference/PROTOCOL.md, section n |
| INDEX | experiments/INDEX.md |
| T01..T06, LEG | experiments/test-0n-*/README.md, experiments/legacy/README.md |
| maj3 | experiments/test-04-strategy-router/runs/run-04/maj3/README.md |
| compute | reports/compute/compute_breakdown_2026-11-27.md |
| offA | reports/compute/off_alliance_plan_inputs_2026-11-28.md |

Abbreviations, defined once: LME = LongMemEval (500 questions over long chat histories). FC = FactConsolidation (MemoryAgentBench, multi-hop, 262k tokens, 100 questions). GPU-s = GPU-seconds. Slice = a 3g.40gb MIG slice of an H100 (about 3/7 of a full H100). GPU-h = GPU-hours. Dev, train, held-out = the 70/15/15 router split. Oracle = "some route right" on a question (a ceiling, not a system). Maj3 = majority of 3 Haiku judge verdicts. USC = universal self-consistency (a model picks the answer the others agree with). IFEval = instruction-following eval. RLVR-IFeval = the instruction-following training set whose ground-truth rules the pilot grader uses. Qwen = Qwen3.8-27B, our W4A16 GPTQ build unless stated. Haiku and Sonnet = Claude Haiku 5.5 and Claude Sonnet 5.5.

---

### 1. What Flotilla is, and how GRAFT sits inside it

**Flotilla** is a compound system built on one open model, Qwen3.8-27B in 4 bits. A router picks a route for each question: answer fast, think long, use tools, vote, or recall facts from GRAFT (PH intro). It started with several models (Qwen, Phi-4-reasoning-plus, gpt-oss-20b, Command A+). Tests 01 to 03 cut it down to Qwen alone (protocol-v10) (T01, T02, T03, PROT changelog). Every route runs the same loop: solver prompt v1, verifier v2 with one retry, up to 3 native tool rounds when tools are on, 32,768 output tokens, and one sample at temperature 0 (REG §2 note). The goal is to run the published reference benchmarks once at the end, with the final system and with the best single route (GSM8K, MATH-500, AIME 2025 and 2026, GPQA-Diamond, IFEval, MMMU, OCRBench, RULER, LiveCodeBench) (PH §3.0, T04 Decision). Those final runs have not happened yet (log 2026-11-20, "Full benchmark runs paused").

**GRAFT** is the thesis project: a graph memory that tracks revisions. Facts keep their source and time, and a newer fact supersedes an older one (PH intro). Inside Flotilla only the four Memory routes use it.

#### 1.1 The Memory routes

| Route | ID | What it is | Base route it wraps |
|---|---|---|---|
| Memory | F20 | Fast + GRAFT facts | Fast (F15): thinking off, no tools, 1 sample |
| Memory+Deep | F21 | Deep + GRAFT facts | Deep (F17): thinking on |
| Vote+Memory | F22 | Vote + GRAFT facts | Vote (F18): 5 samples at 0.6, majority |
| Deep+Tools+Memory | F23 | Deep+Tools + GRAFT facts | Deep+Tools (F06): thinking on, tools |

(REG §1, §2.) All four use GRAFT candidate G35, the T-REx structure guide (preset `guide_b`) (REG F20-F23, T04 Setup). They are offered only on items that have their own history (LME). On pool questions (math, science, code, instruction) they are "unavailable" and are never scored as wrong (T04 Setup, log 2026-11-21). There is no base graph: each history's graph starts empty (T05 Decision). Qwen writes the graph, one chunk per session, splitting at turn boundaries above 4,096 tokens. Retrieval uses mode C with GOAt and returns 50 facts (REG S138, log 2026-11-21).

#### 1.2 The GRAFT bridge (code under flotilla/memory/)

Three files do the work. This part is described from the code, not from a results file.

- `flotilla/memory/memory_route.py` (Flotilla side).
  - It defines the four routes as "base route + memory".
  - It turns an LME item's sessions into chunks: sessions in date order, session id and date on top, split at 4,096 tokens.
  - It picks a named GRAFT preset: `plain_c` = G08, `guide_b` = G35, `guide_passages` = G49, `hippo_passages` = G50, `bm25_passages` = G51. Then it writes a job file for the bridge.
  - It caches one graph per history, shared by all four routes. The cache key hashes the item, its sessions, the GRAFT settings, the schema and the LLM. Retrievals are cached too.
  - It builds the "MEMORY" block. Each fact is shown as `[Mn] date | subject | relation | object | "source sentence"`, with `OUTDATED` on superseded facts, under the rule "when two facts disagree, the later session is current". The question and a short-answer rule follow. The base route's normal loop (solver, vote, verifier, retry) then answers.
  - For G40 it adds an ask loop. If the reply ends with "NEED MORE MEMORIES", the next 50 facts from the pool are added, up to 3 asks and 200 facts.
  - The build cost (calls, tokens, seconds) goes into the trace separately from answering, so labels count it once per history.
  - The same file holds the LME judge (Haiku), `combine-verdicts`, `tiebreak` (Sonnet) and `apply-overrides`.
- `flotilla/memory/graft_bridge.py` (GRAFT side). It runs with GRAFT's own Python, so Flotilla never imports torch or GRAFT, and GRAFT's files are not changed. It does three things:
  1. It starts GRAFT's gateway on a free local port, pointed at the vLLM server that serves Qwen (mode `local`) or at a fake backend for tests. Any other mode (a paid API) is refused.
  2. For each history, it loads the cached graph or builds it with `GraftAgent.memorize` (LLMWriter on an empty start graph), in parallel threads, and saves the build cost next to the graph.
  3. For each question, it runs GRAFT's retriever, with guide planning when the preset asks for it. It writes one JSON line per job: the facts, the rest of the ranked pool (for G40 asks), linked entities, the fallback flag, the subgraph size, the guide's plan, and (for G49-G51) a passage block.

  It also wraps the agent's LLM client to count each build's own calls and tokens, and memoises the embedder so all jobs share one.
- `flotilla/memory/supersede_check.py` checks three steps on a built graph: both facts were extracted, there is a SUPERSEDES edge from the new fact to the old one, and the newer fact is retrieved first (log 2026-11-22).

---

### 2. Every route, with recorded accuracy and cost

#### 2.1 Pool, 1,450 questions (test 04 run-03, full H100, fixed graders, old regex instruction grader)

| Route | ID | Thinking / tools / samples | Accuracy | Output tokens per question | GPU-s per question | Cheapest correct | GPU-min per 100 |
|---|---|---|---|---|---|---|---|
| Fast | F15 | off / none / 1 | 0.903 | 2,047 | 2.6 | 1,310 | 4.3 |
| Tools | F16 | off / sympy, python_exec, constraint_check / 1 | 0.925 | 1,969 | 4.0 | 75 | 6.7 |
| Deep | F17 | on / none / 1 | 0.952 | 4,791 | 7.5 | 42 | 12.5 |
| Deep+Tools | F06 | on / tools / 1 | 0.943 | 5,278 | 12.1 | 5 | 20.2 |
| Vote | F18 | on / none / 5 at 0.6 | 0.967 | 20,373 | 16.4 | 0 | 27.3 |
| Vote+Tools | F19 | on / tools / 5 | 0.963 | 21,541 | 20.0 | 1 | 33.4 |
| Oracle | | | 0.988 | | | | |

(T04 Result table; GPU-min per 100 from offA §4.)
- GPU-s include the rerun of 263 questions, so they are about 18% high for every route (T04).
- Prompt tokens per question (all 1,450): Fast 506, Tools 5,009, Deep 405, Deep+Tools 3,791, Vote 1,893, Vote+Tools 17,637 (offA §4).
- 17 questions are wrong on every route: 10 wrong gold, 6 Qwen errors, 1 grader bug (T04).
- Questions only one route got right: Fast 5, Tools 2, Deep 1, Deep+Tools 1, Vote 0, Vote+Tools 1 (log 2026-11-20).
- Before the grader fixes (run-02), the same routes scored 0.825 to 0.899, oracle 0.952 (log 2026-11-20, T04).

**Regraded 2026-11-28** with RLVR-IFeval ground truth for the instruction rows (CPU, free; old files kept) (STATUS 51):

| Route | Old | Regraded |
|---|---|---|
| Fast | 0.903 | 0.856 |
| Tools | 0.926 | 0.884 |
| Deep | 0.952 | 0.932 |
| Deep+Tools | 0.943 | 0.910 |
| Vote | 0.967 | 0.950 |
| Vote+Tools | 0.963 | 0.926 |
| Oracle | 0.988 | 0.977 |

Labels after the regrade: Fast 1,310 to 1,241, none 17 to 34 (STATUS 51).

#### 2.2 LME, 500 questions, all ten routes (run-04-lme-maj3, slices, Haiku maj3 judge)

| Route | Right before maj3 (run-04-lme) | Right after maj3 |
|---|---|---|
| Fast | 404/500 (80.8%) | 404/500 (80.8%) |
| Tools | 415/500 (83.0%) | 417/500 (83.4%) |
| Deep | 440/500 (88.0%) | 441/500 (88.2%) |
| Deep+Tools | 440/500 (88.0%) | 441/500 (88.2%) |
| Vote | 451/500 (90.2%) | 450/500 (90.0%) |
| Vote+Tools | 433/500 (86.6%) | 434/500 (86.8%) |
| Memory | 212/500 (42.4%) | 212/500 (42.4%) |
| Memory+Deep | 216/500 (43.2%) | 217/500 (43.4%) |
| Deep+Tools+Memory | 221/500 (44.2%) | 223/500 (44.6%) |
| Vote+Memory | 220/500 (44.0%) | 220/500 (44.0%) |

(maj3.)
- Base routes read the whole history (103,555 to 114,968 Qwen tokens) in a 163,840-token window (PH §3.6).
- Cost: Memory routes take about 252 GPU-s per question, almost all of it the GRAFT build (about 250 GPU-s per history) (log 2026-11-21).
- Per-route GPU-s for the base routes on LME alone: not recorded. They are only given combined with the pool (2.3).
- Wall time per 25-item shard on a slice: Fast did 24 of 25 in 14 min, Vote 41 min, Vote+Tools 38 min. Memory pilots took 7.2 to 9.6 min per shard job (log 2026-11-21).
- Cheapest-correct labels on the 500 after maj3: Fast 249, Tools 114, Deep 57, Deep+Tools 49, Vote 5, Vote+Tools 2, Memory 5, Memory+Deep 2, Deep+Tools+Memory 1, none 16 (maj3).

#### 2.3 All 1,950 rows (pool + LME, run-04-lme, before maj3)

Accuracy and GPU-s per question: Fast 0.879 / 9.8, Tools 0.901 / 11.9, Deep 0.934 / 17.5, Deep+Tools 0.927 / 19.7, Vote 0.950 / 36.2, Vote+Tools 0.938 / 33.4. Oracle 0.984 (log 2026-11-21). Split 1,365 / 293 / 292 (STATUS 17).

#### 2.4 Forced and self-check routes (F37-F40), pilot S170

The pilot used 153 non-memory pool questions plus 40 LME dev questions, one repeat, on slices (STATUS 32).

| Route | ID | Built on | Right of 153 (corrected) | First count (broken math grading) | Instructions of 36 | LME of 40 | Slice GPU-min per 100 | in / out tokens |
|---|---|---|---|---|---|---|---|---|
| Fast | F15 | | 124 | 116 | 17 | 35 | 9.1 | 653 / 2,083 |
| Tools | F16 | | 131 | 124 | 24 | 35 | 12.4 | 4,219 / 1,580 |
| Deep | F17 | | 141 | 131 | 32 | 36 | 17.5 | 456 / 4,162 |
| Deep+Tools | F06 | | 141 | 134 | 31 | 36 | 15.2 | 6,577 / 3,153 |
| Forced Code | F37 | Deep, python_exec forced first, 8 rounds | 142 | 135 | 29 | 37 | 30.4 | 19,913 / 5,547 |
| Forced Rules | F39 | Fast, constraint_check v2 forced | 138 | 130 | 25 | 35 | 5.4 | 6,104 / 1,044 |
| Forced Sympy | F38 | Fast, sympy forced | 129 | 122 | 21 | 34 | 4.5 | 5,775 / 963 |
| Self-Check | F40 | Fast, up to 3 code check-revise rounds | 132 | 124 | 22 | 28 | 9.0 | 2,177 / 3,407 |

(Right of 153 and the first count: STATUS 32. Instructions of 36 and LME of 40: STATUS 32, from the first count and not regraded. GPU and tokens: offA §4.)
- GPU-s per question: Forced Code 18.2, Forced Sympy 2.7, Forced Rules 3.3, Self-Check 5.4 (STATUS 53).
- LiveCodeBench of 12: Forced Code and Forced Sympy both 12 (STATUS 32).
- Unique wins: none for any forced route. Deep has 2 among the 8 pilot routes and 0 among the 14 columns (STATUS 32).
- Oracle of the 10 existing columns is 148. Adding Forced Code gives +2, Forced Sympy +1, Forced Rules +2, Self-Check +2, all four together +3 (STATUS 32).
- Toy gate S169: 15 of 16 right (log 2026-11-23).

#### 2.5 Other route results

- **Run-04 base routes on the same 153 questions** (STATUS 51):
  - Old grader: Fast 141, Tools 143, Deep 144, Deep+Tools 143, Vote 150, Vote+Tools 145, oracle 151.
  - Pilot grader on answers cut at 500 characters: 130, 126, 133, 130, 142, 129, oracle 145.
  - Pilot grader on full answers (the correct figures): Fast 133, Tools 133, Deep 139, Deep+Tools 136, Vote 146, Vote+Tools 135, oracle 148.
- **Test 06, LME dev 76, 3 repeats** (STATUS 11, T06): Fast 81.1% (spread 3.9) against Fast + LLM check (F33) 76.3%. Deep 92.5% (spread 2.6) against Deep + LLM check (F34) 84.2%. The check costs about twice the GPU time.
- **F36, Vote+Tools with the USC tie rule**: a replay on the 9 LME questions where Vote was right, Vote+Tools was wrong, and no two answers matched. The old pick (sample 0) was right on 0 of 9, the USC pick on 3 of 9, the best single sample on 5 of 9. 4 split votes. Cost $0.011 (STATUS 28).
- **First 50-question pilot** (log 2026-11-20): accuracy Fast 0.74, Tools 0.82, Deep 0.84, Deep+Tools 0.82, Vote 0.82, Vote+Tools 0.82. Output tokens 2,110 / 2,615 / 6,058 / 6,291 / 21,821 / 19,995. GPU-s per 50 questions 195 / 665 / 704 / 848 / 887 / 856.
- **F06 ("Qwen alone", the same as Deep+Tools)**: 0.877 on the 5% small test (362 questions, 11 benchmarks) (T02), and 0.895 on the router pool held-out set of 476 (T03).
- **Forced routes on 500 questions**: not run (STATUS 53, waiting).
- **Reasoning-graph route F35**: never run (REG F35, STATUS 9).

---

### 3. Every F ID in the registry

REGISTRY has every ID from F01 to F40, and the next free one is F41 (REG §6). So no F ID is "not recorded". Spreads appear only where there were repeats. Most results are single runs, and for those the spread is not recorded.

| ID | What | Result (spread) | Decision | Reason |
|---|---|---|---|---|
| F01 | Qwen W4A16 (ours), bare | MATH-500 0.984 (one run) | kept: the served build and the "plain Qwen" comparison | rule 4.1: equal to FP8, inside 1 point (T01) |
| F02 | Qwen FP8 (ours), bare | MATH-500 0.984 | not served | rule 4.1 chose 4 bits (T01) |
| F03 | Phi-4-reasoning-plus FP8, bare | MATH-500 0.820 | dropped (v9) | hit the 30,000-token cap; gpt-oss took its place (REG, T01) |
| F04 | Phi W4A16, bare | 0.786 | dropped (v9) | as F03 |
| F05 | F02 in the loop | never run | none | config only (REG) |
| F06 | Qwen W4A16 in the loop, thinking and tools on, 1 sample ("Qwen alone", route Deep+Tools) | small test 0.877; router held-out 0.895; pool 0.943 | kept | best model; F06 stays one candidate (STATUS 18) |
| F07 | gpt-oss-20b in the loop | small test 0.772 (9 text benchmarks); held-out 0.853 | dropped (v10) | router B gain +0.4, under 1 point (T03) |
| F08 | Command A+ FP8, 4 H100s | small test 0.773; minus Qwen -0.104, 95% CI [-0.143, -0.066] (REG) or [-0.143, -0.065] (T02) | dropped | rule 4.2: whole interval below 0, on 4 GPUs against 1 |
| F09 | Command A+ via Cohere API | cancelled | replaced by F08 (v8) | 422 tool-call errors; trial key ran out |
| F10 | Phi in the loop | never run | none | REG |
| F11 | Qwen + Phi in the loop | never run | superseded | Phi dropped |
| F12 | Router A (`vela3-fast` + table) | routing accuracy 0.744 on 500 items (math 260/276, science 73/98, instruction 28/90, code 11/36), 0.047 s per item | not used | Flotilla became one model (LEG) |
| F13 | Router B, ModernBERT, F06 vs F07 | held-out 0.899 (+0.004 over Qwen) | not used | under the 1-point bar (T03) |
| F14 | Router B lite, bge-small + LR | 0.887 (-0.8 points) | not used | worse than Qwen alone (T03) |
| F15 | Route Fast | pool 0.903 (regraded 0.856); LME 80.8% | kept as a route | |
| F16 | Route Tools | pool 0.925 (regraded 0.884); LME 83.4% | kept | |
| F17 | Route Deep | pool 0.952 (regraded 0.932); LME 88.2% | kept | |
| F18 | Route Vote | pool 0.967 (regraded 0.950); LME 90.0%; dev 0.966 | kept; the routers' reference | best fixed route (T04) |
| F19 | Route Vote+Tools | pool 0.963 (regraded 0.926); LME 86.8% | kept | user kept all six because hard benchmarks may need them (log 2026-11-20) |
| F20 | Memory | LME 42.4% | in the labels; relabel planned | writer v2 decision pending (STATUS 2) |
| F21 | Memory+Deep | LME 43.4% | as F20 | |
| F22 | Vote+Memory | LME 44.0% | as F20 | |
| F23 | Deep+Tools+Memory | LME 44.6% | as F20 | |
| F24-F27 | Routers i-iv on run-03 labels | free check only (dry run) | replaced by F29-F32 | real training used run-04-lme (REG) |
| F28 | Live RL router over route steps | free check only (fake model) | queued (STATUS 12) | held until the Memory decision and the router retrain |
| F29 | ModernBERT label classifier, run-04-lme | dev 0.904 (Vote 0.966) | dropped | keep rule (T04 run-04) |
| F30 | ModernBERT success predictor + dev threshold | dev 0.959 at 72% of Vote's GPU-s | kept | within 1 point at less compute (T04) |
| F31 | bge-small + LR | dev 0.963 at 91% of Vote's GPU-s; learning curve 100% 0.9625 vs 75% mean 0.9647, spread 0.0068 | kept; best dev accuracy | as F30; curve not climbing, so no more labels (T04) |
| F32 | kNN on bge-small | dev 0.952; the only router still climbing (0.941 to 0.952) | dropped | keep rule (T04, log 2026-11-22) |
| F33 | Fast + LLM check | 76.3% vs Fast 81.1% (spread 3.9) | dropped (user, 2026-11-22) | below baseline by more than the spread; retries turned 18 right answers wrong and fixed 6; about 2x GPU (T06) |
| F34 | Deep + LLM check | 84.2% vs Deep 92.5% (spread 2.6) | dropped | retries turned 21 right answers wrong and fixed 2 (T06) |
| F35 | Reasoning-graph route | never run | queued (STATUS 9) | keep rule set in advance: over 1 point better at compute within 25% of Deep's, or within 1 point at no more than 75% of Deep's compute (log 2026-11-22) |
| F36 | Vote+Tools with USC tie rule | 3 of 9 replayed losses right (old pick 0) | waiting on the user (IDEAS 28: "keep / drop / more testing") | next: cost of a wider run (STATUS 28) |
| F37 | Forced Code | 142 of 153; LME 37 of 40 | more testing (user, 2026-11-26); not in the relabel | no unique win; +2 to the oracle (STATUS 32) |
| F38 | Forced Sympy | 129 of 153; LME 34 | as F37 | +1 to the oracle |
| F39 | Forced Rules | 138 of 153; instructions 25 vs Deep 32 | as F37 | does not help instructions |
| F40 | Self-Check | 132 of 153; LME 28 of 40 | as F37 | clearly worse on memory |

The router dev numbers (F29-F32) and the dev oracle 0.983 are on the 293 dev questions of run-04-lme, graded with the old instruction grader. F30 and F31 are still trained on old-grader labels (STATUS 51, 58).

---

### 4. Labels and judges

#### 4.1 How the labels were made

| Label set | What | Source |
|---|---|---|
| test 03 run-01 | Router B labels from one call with tools offered but no tool loop; invalid | T03, REG §5 |
| test 03 run-02 | Qwen and gpt-oss through the real loop on 4,760 pool questions; "scored before the grader fixes, audited" | T03 |
| test 04 run-01 | 50-question pilot, 4 routes, then 6 | T04, log 2026-11-20 |
| test 04 run-02 | 6 routes on 1,450 pool questions; 263 questions invalid because of bugs | T04, REG §5 |
| test 04 run-03 | the 263 rerun on all six routes; all 1,450 regraded with the fixed verifier and graders; split 1,015 / 217 / 218 | log 2026-11-20 |
| run-04-lme | LME 500 x 10 routes merged with run-03's pool rows; 1,950 questions; Haiku judge; hand check 48 of 50 (96%, bar 90%) | log 2026-11-21 |
| run-04-lme.invalid-5124280 | the first merge, wrong: every pool row labelled "none" (oracle 0.25) | log 2026-11-21 |
| run-04-lme-maj3 | Haiku majority of 3; 56 of 5,008 answer groups split; 6 of 500 memory labels changed (0 on dev) | maj3, log 2026-11-22 |
| run-04-lme-maj3-hand | maj3 plus the lme-3c1045c8 override | STATUS 35 |
| run-04-lme-maj3-sonnet | Sonnet decides the 56 split groups: it differs on 22, and 7 labels change (1 dev, 1 held-out, 5 train) | STATUS 27, log 2026-11-22 |
| run-04-lme-maj3-sonnet-hand | the set chosen for the full relabel: Haiku maj3, then the Sonnet tiebreak, then 3 hand overrides | STATUS 37, PROT §12 |
| run-03 graded_pilot | run-03 regraded with RLVR-IFeval ground truth, 2026-11-28 | STATUS 51 |

Label rule: the label is the cheapest correct route for the question, where "cheapest" uses that row's measured GPU-s (log 2026-11-21).

#### 4.2 Judges

- **LME judge**: Haiku with LME's official judge prompts, thinking off, max_tokens 10. A verdict is right if "yes" appears in the reply. Qwen never grades its own answers (PROT §6, protocol-v10 addendum). Every batch starts with the fixed Haiku check, a replay of the 2026-11-13 facts. Each time it was logged for a Flotilla judge it read 34 of 100 (log 2026-11-21, maj3).
- **Majority of 3**: Haiku 5.5's API rejects a temperature setting (400 error), so a temperature-0 rejudge was not possible. Two more verdicts per answer were taken instead (log 2026-11-22).
- **Sonnet tiebreak**: a hand check of its 22 flipped verdicts found Sonnet right on 19, Haiku right on 1, and 2 unclear (STATUS 37).
- **Hand overrides** (PROT §12):
  - lme-3c1045c8 "2.5 years" judged right (Haiku had said no 13 of 15 times).
  - lme-5d3d2817 "marketing specialist" judged wrong (only part of the gold).
  - lme-80ec1f4f_abs "0" judged wrong (an abstention item).
- **Reasoning-error sub-types** (Haiku, 1,120 traces): other 342, abstention_error 290, calculation_error 202, partial_answer 146, misread 43, outdated 40, unparsed 57. Hand check 36 of 50 (72%), or 43 of 50 (86%) allowing undercounts (STATUS 39, log 2026-11-22).
- **Pool graders**: math-verify and sympy for math, option letters for MMLU-Pro, public tests for code, and an instruction grader (PH §7).
- **The pilot grader** grades instructions by RLVR-IFeval ground truth using open-instruct's checkers, with string options split (STATUS 32). The old regex grader found a rule in only 106 of 236 instruction questions (log 2026-11-22). Since 2026-11-26 every number uses the pilot grader (STATUS 51).
- **Grader sanity check** (added 2026-11-26): `label_loop.assert_grader_sane` grades 11 known right and wrong answers and stops if any is off. It is called by label_loop score, strategy_labels, failure_audit, model_audit, scoring and the RL router's grader. It has 3 tests (STATUS 51).

#### 4.3 Regrading of instruction rows

- Run-03 (1,450 questions) was regraded on 2026-11-28 on CPU. Ground truth came from Trillium's 2026-11-19 cache, and full answers from Fir's pool_traces (STATUS 51). Numbers are in 2.1.
- Not yet regraded: run-04's pool rows, STATUS rows 26, 29 and 31, and test 03 router B. Routers F30 and F31 need retraining on the regraded labels (STATUS 51).

#### 4.4 Known grader and judge bugs, with fixes

| Bug | Effect | Fix | Source |
|---|---|---|---|
| Label prompt without a tool loop | 22 of 34 checked Qwen labels ended at a tool line | label through the real loop | PH §7, T03 |
| Code fences not stripped | every fenced gpt-oss code answer failed (label test went from 0/4 to 3/4 after the fix) | strip fences | log 2026-11-20 |
| Verifier accepted only options A-D | MMLU-Pro answers E-J rejected; 21 always-wrong questions; 444 Qwen and 438 gpt-oss labels in test 03 affected | count lettered options; unit test | log 2026-11-20 |
| Instruction checker (keywords, P.S., "* * *", capital words, whole-output JSON) | 19 always-wrong questions | fixed, 19 unit tests | log 2026-11-20 |
| Float tolerance on code output; math formats | right answers marked wrong | tolerance and format matches | log 2026-11-20 |
| Login-node Python without sympy and math-verify (2026-11-20) | 12 false negatives per route on the combo pilot | grade in the Flotilla env | log 2026-11-20 |
| The same, again (2026-11-26) | the first pilot pool scores counted every math answer wrong | regraded in the job environment; sanity check added | STATUS 32, 51 |
| Pilot audit on answers cut at 500 characters (2026-11-26) | run-04 figures too low (oracle 145, not 148) | regraded from full answers on 2026-11-28 | STATUS 51 |
| Unit-vector sign left open by the question | 1 always-wrong question | not fixed (recorded) | T04 |
| Regex instruction grader | finds a rule in only 106 of 236 | ground-truth grader | log 2026-11-22 |
| Label merge: pool rows lacked the "available" field | all 1,450 pool rows labelled "none" | fixed with a test (3bdfc57), merged again | log 2026-11-21 |
| Judge: async `parse()` not awaited | first judge job failed | fixed with a test (3ebffba) | log 2026-11-21 |
| A timed-out partial attempt | 22 extra verdicts | dropped by the merge's verdict filter | log 2026-11-21 |
| Haiku consistently wrong on lme-3c1045c8 | wrong label | hand override | PROT §12 |
| constraint_check read old sessions' instructions in memory tasks | tool failures on Memory questions | reads only the question (b131501); new runs only, labels unchanged | STATUS 26, log 2026-11-22 |
| Disagreements in the judge hand check | 2 of 50, both where the judge was too strict | none (above the 90% bar) | log 2026-11-21 |

---

### 5. Every Flotilla test

| Test | Date | Setup | Result | Decision |
|---|---|---|---|---|
| 01 Quantization | 2026-11-19 | MATH-500 all 500, greedy, math-verify. Qwen BF16, FP8 ours, W4A16 ours, RedHat INT4; Phi BF16, FP8 (ours and NVIDIA), W4A16 (ours and AMD) | Qwen 0.978 / 0.984 / 0.984 (RedHat INT4 0.988). Phi 0.824 / 0.820 / 0.786, hit the cap on 379 to 398 of 500 | Qwen served as W4A16 (rule 4.1); Phi dropped later (v9) (T01) |
| 02 Model small test | 2026-11-20 | 362 dev questions, 11 benchmarks, full loop, 1 sample, 32,768 cap | Qwen 0.877, gpt-oss 0.772 (9 text benchmarks), Command A+ 0.773, perfect Qwen + gpt-oss router 0.910. gpt-oss led RULER 32K, 0.867 vs 0.697 | Command A+ dropped (rule 4.2); gpt-oss went on to test 03. Run-01 marked "scored before the grader fixes, audited" (T02) |
| 03 Router B | 2026-11-20 | Qwen and gpt-oss on 4,760 pool questions; ModernBERT and bge + LR trained on 4,284, tested once on 476 | Qwen 0.895, gpt-oss 0.853, router B 0.899, bge + LR 0.887, perfect router 0.941 | gpt-oss dropped (v10); Qwen alone (T03). Of gpt-oss's 827 wrong labels: verifier bug 124, grader bug 103, wrong gold 16, model wrong 584 (log 2026-11-20) |
| 04 Strategy router | 2026-11-20 onward | 1,500 pool questions drawn (910 math, 249 science MC, 249 instruction, 92 code; 1,450 used) on 6 routes, plus LME 500 x 10 routes; 4 supervised routers, then live RL | see 2.1 to 2.3 and section 3. Routers F30 (0.959) and F31 (0.963) kept against Vote 0.966 | Keep rule: within 1 point of the best fixed route at lower compute, or more than 1 point better. Held-out and small-test runs not done yet (T04) |
| 05 GRAFT base graph | 2026-11-20/21 | FC 100 questions, mode C, Haiku answers; base graph from RoG (Freebase) or full T-REx (Wikidata), Haiku-linked | no base 0.38 (one 11-13 run; about 0.34 to 0.347 later); RoG 0.21; T-REx 0.177 EiG, 0.190 GOAt, 0.170 question layer | no base graph; Memory routes build from each history (T05) |
| 06 LLM verifier | 2026-11-22 | LME dev 76; Fast and Deep with and without the LLM check; 3 repeats; Haiku maj3 | see F33, F34 | both dropped (user); the check stays off (T06) |
| 10 Forced tools | 2026-11-22 to 26 | toy gate S169 and pilot S170 (153 + 40 questions) | see 2.4 | more testing; the 500-question run waits (STATUS 32, 53). This test folder has no README, so its results come from STATUS |
| Legacy | 2026-11-19 | Router A on 500 pool items | 0.744 | superseded (LEG) |

Note: INDEX lists only tests 01 to 06. It still shows test 04 as "LongMemEval labels in progress" and test 06 as "running / pending", although both have moved on (T04 run-04, T06).

---

### 6. What GRAFT added, or did not add, inside Flotilla

**On LME, the Memory routes do far worse than reading the whole history.**
- Memory routes scored 42.4% to 44.6%. Base routes scored 80.8% to 90.0% (maj3).
- A Memory route was the cheapest correct route on 8 of 500 questions: Memory 5, Memory+Deep 2, Deep+Tools+Memory 1 (maj3).
- A Memory route costs about 252 GPU-s per question, nearly all of it the graph build (log 2026-11-21).

**Why** (diagnosis on dev, old writer):
- The gold string was in the built graph for 51% of questions, in the 50 facts shown for 36%, at 100 facts for 44%, and at 200 facts for 45% (log 2026-11-22, STATUS 15).
- 43% of questions linked no entity and fell back to embedding search. 15% of dev evidence sessions have no facts. The writer's reply failed to parse on 2,691 of 27,014 calls, 504 of them at the 8,192-token cap (log 2026-11-22).
- Of 20 hand-read failures, 14 were build misses (STATUS 15).
- Of another 20 Memory misses checked with evidence: 10 needed facts were never written, 7 were written but not among the 50 shown, 2 were preference answers cut short by the Memory rule, 1 was an outdated fact, and 1 took the session date as the event date. Qwen ignored a needed fact that was shown 0 times (STATUS 36).
- Error stages at fact level: each Memory route has 189 to 198 retrieval misses and 84 to 89 reasoning errors. The gold was in the facts on 165 of 440 (STATUS 33). Memory routes' reasoning errors are mostly abstention_error (STATUS 39).

**Writer v2 (G41), the fix in progress** (STATUS 1). On the 76 dev histories, against the old writer:
- gold answer in the graph: 44 of 65 (old 28)
- answer session with at least one fact: 76 of 76 (old 63)
- sessions with no facts: 80 of 3,612 (old 936)
- facts: 111,597 (old 61,289)
- parse failures: 72 in 46 histories (old 390 in 71)
- kept from user turns: numbers with a unit 87% (old 69%), names 74% (old 58%), written dates 28% (old 72%, to check)

G42 (thinking on) was dropped: 336 of 358 extraction calls hit the 16,384-token cap. Memory accuracy with G41: not recorded yet (it needs row 24's judge).

**Retrieval comparison on the G41 graphs** (STATUS 24). Only the first repeat has run. These are free substring checks before the judge, out of 76:

| Rule | Right of 76 | "Memory does not hold it" answers |
|---|---|---|
| fixed 50 | 33 | 19 |
| fixed 100 | 36 | 19 |
| fixed 200 | 38 | 12 |
| G39 | 30 | 24 |
| G40 | 30 | 23 |

Tokens shown: G39 and G40 about 2,400, f50 4,800, f200 18,500. Judged accuracy: not recorded (r1, r2 and the judge are held).

**Test 05 (base graph)**: a base graph did not help; it hurt. RoG scored 0.21 and T-REx 0.17 to 0.19, against about 0.347 with no base (T05). What GRAFT kept from T-REx is the structure guide G35, which the Memory routes use (T04).

**Supersede check (G41 writer, toy histories)**: the books and episodes cases pass all three steps, both with the same wording and reworded. The reworded country case passes. The same-wording country case failed at extraction because of the bare-JSON-list writer bug, fixed in GRAFT 34eaffa. The rerun is pending (STATUS 23).

**Test 06 side note**: with the whole history in the prompt, Fast scored 81.1% and Deep 92.5% on the 76 dev questions (T06). That is the bar the Memory routes have to reach.

---

### 7. Open, queued or blocked items; bugs, crashes and spend

#### 7.1 Open items

| Item | State | Waiting on | Source |
|---|---|---|---|
| GPU pause until the supervisor replies | waiting on the user | the user's word after Dr. Lu replies. Held jobs: Fir 294 pre-build, 2 old-writer-shapes, HippoRAG Haiku 6757743-6757744; Nibi HippoRAG Haiku 28913636-28913637. The HippoRAG Haiku jobs were released on the user's word for test 12 on 2026-11-30 (STATUS 56) | STATUS 57 |
| Retrain F30 and F31 on the regraded labels | waiting on the user's yes | then run-04's pool rows, STATUS rows 26, 29, 31 and test 03 router B | STATUS 51 |
| Regrade run-04's pool rows | not done | RLVR-IFeval ground truth for about 200 more instruction questions, which is not on Fir | STATUS 51, offA §2 |
| Forced routes on about 500 questions (153 + 347) | waiting on the user | a yes on 4 jobs, about 3.5 slice GPU-h; optionally 6 base-route jobs, about 8 slice GPU-h | STATUS 53 |
| Writer v2 decision | queued | the retrieval judge, the supersede toy rerun, then the user's yes | STATUS 2, RL table |
| Retrieval comparison r1 and r2, then the Haiku judge (approved at about $0.09, hard stop $0.15) | running / held | Fir priority and the GPU pause | STATUS 24 |
| Pre-build of the other 424 histories | held | 129 done, 1 failed, 294 queued | STATUS RL table step 5 |
| Single full relabel with the held fixes | queued | the steps above and the user's yes | STATUS 37 |
| Live RL (F28) | queued | steps 2 to 6. Earliest 2026-12-01 as estimated on 2026-11-27; that date has passed and the GPU pause blocks it | STATUS 12, RL table |
| F36 wider run | waiting | a cost estimate, then the user's call | STATUS 28 |
| Wrong-gold review, 20 questions | waiting on the user | MK's call in each file | STATUS 44 |
| Copy the reorganised package to the clusters | waiting on the user | every job done, then a yes | STATUS 46 |
| HANDOFF refresh | queued | not done since the restructure | STATUS 21 |
| Reasoning-graph route F35 | queued | after the Memory work | STATUS 9 |
| LiveCodeBench cross-check against lcb_runner | open | before the final benchmark row | STATUS 38 |
| Error sub-type prompt v2 | optional | the user | STATUS 39 |
| GRAFT items that feed the Memory routes: user node G43, chat guide G44/G45, bitemporal facts G46, long histories, relation-mismatch check, passage index G49-G51 on LME | queued | the writer v2 graphs | STATUS 3, 4, 8, 10, 25, 41 |
| Submit each batch on three clusters at once | running | report where each batch started | STATUS 55 |
| Colab and Modal plan | Colab package done 2026-11-28; Modal not started | see 7.2 | STATUS 58, offA |

**RL router start** (STATUS RL table, checked 2026-11-27 17:05 Mountain). RL is not next; 4 steps remain.

| Step | State | Estimate (as of 2026-11-27) |
|---|---|---|
| 1. G41 rebuild | done | done 2026-11-24 |
| 2. Writer v2 decision | queued | 2026-11-28 at the earliest |
| 3. F36 and the pilots | done | done 2026-11-26 |
| 4. Retrieval comparison | running | 2026-11-28 if r1 and r2 start |
| 5. Full relabel | queued | pre-build 2026-11-29, relabel 2026-11-30, at the earliest |
| 6. F30, F31 retrain | queued | half a day after step 5 |
| RL | queued | 2026-12-01 at the earliest |

All these dates have passed while the GPU pause (STATUS 57) was in force. A newer estimate is not recorded.

#### 7.2 Colab and Modal plan (offA, STATUS 58)

- **Colab package (done 2026-11-28)**, uploaded to private Hugging Face repos:
  - `flotilla-router-data` (2.3 MB): regraded run-03 labels, 8,700 full route answers, forced pilot answers.
  - `flotilla-pool` (265 MB): 1,450 pool questions with gold, the 500-question forced subset (seed 20261128), LiveCodeBench tests.
  - `flotilla-benchmarks` (0.7 MB).
  - `flotilla-routers` (600 MB): F30 and F31 as trained on run-04-lme, with the old grader.
  - `qwen3.8-27b-w4a16-flotilla` (19.4 GB).

  No MIMIC, EHRNoteQA or MedMemoryBench data is in them. Code on restructure (dde6588): `rl_router offline-train` and `offline-evaluate`, which replay stored route outcomes with no GPU (1 test), plus `scripts/colab` (STATUS 58).
- **Plan steps (offA)**:
  1. Regrade on CPU and package the data.
  2. Train the supervised routers on a free T4 or P100 (ModernBERT, max length 1,024, batch 16, 3 epochs).
  3. Run offline RL on CPU or a T4.
  4. Pick on dev, then one held-out run.
  5. Modal, once: one H100, vLLM 0.32.0, on GSM8K (1,319), GPQA-Diamond (198), and AIME 2025 and 2026 (4 x 30 each), at CQL's settings. Keep a 131,072 cap for AIME and GPQA, because a 4,096 or 8,192 cap would cut 30-65% of AIME answers with thinking on.

  Modal spend: not recorded (nothing has run).

#### 7.3 Bugs and crashes (Flotilla and Memory-route jobs, since 2026-11-19)

| Date | What broke | Effect | Fix | Source |
|---|---|---|---|---|
| 11-19/20 | Command A+ via Cohere: 422 on tool calls; trial key limited to 1,000 calls a month | screen discarded | local FP8 on 4 H100s (v8) | PROT changelog |
| 11-19 | Tool budget ran out with no answer | 32 of 113 Command A+ items | a final-round note (v7) | PROT changelog |
| 11-20 | Text TOOL lines failed (gpt-oss gave empty answers; Qwen used 77,546 tokens with no answer) | | native tool calls | PROT changelog |
| 11-20 | Port 8000 shared on one node | requests failed with 404 and were rerun | a free port per job | PROT changelog |
| 11-20 | Twin watcher (zsh does not split words) | cancelled the wrong twin | a bash script per pair | log 2026-11-20 |
| 11-20 | Trillium login node dropped the chunk export | not urgent | rerun later as a CPU job | log 2026-11-20 |
| 11-21 | Fir node fc10713 has a broken MIG slice | Tools shards 1, 2, 4 failed | `--exclude=fc10713` | log 2026-11-21 |
| 11-21 | 55 of 76 Memory-route jobs hung at vLLM warmup after starting together | no answers | starts spaced one minute apart | log 2026-11-21 |
| 11-21 | `submit_longmemeval.sh` read shards 08 and 09 as octal | those shards skipped | fixed | log 2026-11-21 |
| 11-21 | Memory-route server swap dropped request settings | lost the thinking-off setting | merge url and model only | PH §7 |
| 11-21/22 | bge + LR router not picklable under `-m` | 7 runs failed | fixed with a test (f6334b3) | log 2026-11-22 |
| 11-22 | Port clash on GRAFT Qwen jobs | 6 GRAFT runs lost; Flotilla traces had none | free port; the queue now exits with an error | log 2026-11-22 |
| 11-22 | G41 writer read bare JSON lists wrongly | 209 of the first 212 failures | GRAFT 34eaffa; all 76 rebuilt | log 2026-11-22 |
| 11-22 | G41 jobs hit the 3-hour limit | 39 of 76 built (pre-fix, kept out of results) | smaller jobs | log 2026-11-22 |
| 11-23 | Resubmits built from sacct's SubmitLine lost their quotes | jobs failed in 47 s | resubmitted with quoting | log 2026-11-23 |
| 11-23 | 33 G41 jobs hung at vLLM start (caches on shared scratch) | 1-hour timeouts | caches on node-local disk; 20-minute start limit | log 2026-11-23 |
| 11-23 | Fir nodes fc10713 and fc11013 broken | 4 G41 histories and a pilot part failed | nodes excluded, jobs resubmitted | log 2026-11-23 |
| 11-23/24 | Fir dropped twice; Nibi maintenance from 24 Nov 07:50 to 25 Nov 16:00, extended to 26 Nov | queues unwatched | Nibi copies; jobs moved to Fir | log 2026-11-23, STATUS 42 |
| 11-24 | Judges failed on low credit, then on an invalid key | $0 spent | a third key | log 2026-11-24 |
| 11-24 | Retrieval watcher got job ids in scientific notation (macOS seq) | never watched the real jobs | noted | log 2026-11-24 |
| 11-26 | Pre-build g41full-128 failed: vLLM not healthy after 1,200 s | 1 history | resubmit at the end of the batch | STATUS 43 |
| 11-26 | Rerun jobs submitted without VLLM_SEED | 6 jobs | cancelled before starting, resubmitted | STATUS 47 |
| 11-27 | Watcher used bash associative arrays, which the Mac's bash 3.2 lacks | cancelled the held rerun and retrieval copies on Fir and Nibi | resubmitted; watcher rewritten | STATUS 55 |

#### 7.4 Spend

**API spend on Flotilla judges** (Anthropic; run log spend table and STATUS):

| When | What | Cost | Source |
|---|---|---|---|
| 2026-11-21 | LME judge (two Haiku checks at $0.027 each, judge $0.128) | $0.182 | log spend table |
| 2026-11-22 | Haiku temperature probes | < $0.001 | log spend table |
| 2026-11-22 | Maj3 verdicts $0.256 + Haiku check $0.027 | $0.283 | log spend table |
| 2026-11-22 | Sonnet tiebreak and sub-types $0.263 + Haiku check $0.027 | $0.290 | log spend table |
| 2026-11-22 | Test 06 judge $0.075 + Haiku check $0.027 | $0.102 | log spend table |
| 2026-11-24 | F36 judge | $0.011 | STATUS 28 |
| 2026-11-24 | Forced pilot memory judge | $0.025 | STATUS 32 |
| 2026-11-24 | Two failed judge attempts (low credit, invalid key) | $0 | log 2026-11-24 |
| | Sum of the rows above (computed here, not recorded) | about $0.89 | |

- The run log's total for both repos up to 2026-11-22 is $8.24 (log spend table).
- PROJECT_HISTORY's total up to 2026-11-21, including the 2026-11-13 GRAFT runs, is $11.23 (PH §8).
- Later GRAFT spend (test 12 on Haiku, about $2.62 of an $18 stop) is in STATUS 56 and belongs to the GRAFT half.
- A total across all dates: not recorded.

**Compute** (compute: sacct from 1 Oct to 27 Nov, all three clusters). Totals: 159 full-H100 GPU-h plus 444 slice-h (about 190 H100-equivalent), so about 350 H100-equivalent hours in all. 648 CPU core-hours. 116 GPU-h ended FAILED, TIMEOUT or CANCELLED. Flotilla rows:

| Experiment | GPU type | GPU jobs | GPU-h |
|---|---|---|---|
| Strategy route labels, test 04 run-03/04 | full H100 | 164 | 71.5 |
| LME route labels, run-04-lme | slice | 286 | 120.0 |
| LME history pre-build (Flotilla/GRAFT) | slice | 130 | 113.7 |
| MATH-500 quantization check | full H100 | 24 | 26.3 |
| Router B labels, test 03 | full H100 | 9 | 24.0 |
| LLM verifier, test 06 | slice | 12 | 14.3 |
| Forced-route pilot | slice | 17 | 8.9 |
| Smoke tests, quantization, router train/eval, other | full H100 | 34 | 4.8 |

Reruns caused by bugs (compute):
- LME label timeouts and failures: 58 jobs, 23 slice-h.
- First-days failures: 62 jobs, 10.3 full GPU-h.
- G41 (GRAFT): 102 jobs, 74 slice-h.
- Duplicate race copies that completed: 2.5 GPU-h.
- Copies started and then cancelled: 0.2 GPU-h.

Allocations are free to the group (PH §8). Cloud spend (Colab, Modal): not recorded (none run).

---

### 8. Dated list of Flotilla work since 2026-11-13

Nothing on Flotilla is recorded between 2026-11-13 and 2026-11-18. 2026-11-13 was GRAFT test 01 (PH §1).

- **2026-11-19**: protocol written and frozen, v1 to v9 in one day (PH §1, PROT changelog). Test 01 quantization: Qwen W4A16 0.984 (T01). Router pool built: 4,856 questions, 96 dropped, 4,760 kept (PH §3.2). Router A scored 0.744 (LEG). Phi replaced by gpt-oss-20b (v9).
- **2026-11-20** (log 2026-11-20): test 02, Command A+ dropped. Test 03, gpt-oss dropped; protocol-v10; Qwen alone. Test 04 designed, then widened to ten routes. 50-question pilot, then six-route labels on 1,450 questions. 69 always-wrong questions checked by hand; grader and verifier bugs found and fixed; 263 questions rerun; run-03 regraded (routes 0.903 to 0.967, oracle 0.988). All six routes kept. Router training to wait for the Memory routes. Full benchmark runs paused.
- **2026-11-21** (log 2026-11-21): registry and IDs frozen (REG). LME downloaded and leakage-checked (0 of 280,124 pieces flagged), served at 163,840 tokens. Base routes and GRAFT builds moved to slices. Haiku chosen as the LME judge (protocol-v10 addendum). Trillium added as a third GPU pool. All 10 routes answered all 500 questions. Judge $0.128; hand check 96%. First merge wrong, merged again (1,950 rows). Routers and the learning curve submitted.
- **2026-11-22** (log 2026-11-22, STATUS 1-39): routers F29-F32 scored; F30 and F31 kept; the learning curve is flat. Memory diagnosis (gold in the graph 51%, in the facts shown 36%). Writer v2 G41/G42 submitted; G42 dropped; G41 rebuilt after the bare-list fix. Test 06: F33 and F34 dropped. Maj3 labels, Sonnet tiebreak, error stages, reasoning-error sub-types, hand overrides; label set chosen for the full relabel. F35, F36 and F37-F40 designed. constraint_check fixed for memory tasks. Supersede check built. Format tests added. GPQA text removed from the history (force-push with the user's approval). Docs restructure, the STATUS table and TESTS.md. Retrieval comparison planned.
- **2026-11-23** (log 2026-11-23): G41 rebuild moved to one-history jobs; the quoting bug and the vLLM cache hang fixed. F37-F40 toy gate passed (15 of 16); forced pilot submitted and completed. Pre-build of the other 424 histories approved and submitted.
- **2026-11-24** (log 2026-11-24, STATUS 44-46): all 76 G41 dev graphs built; free counts done. Retrieval comparison submitted on Fir. Judges failed on credit, then ran: F36 3 of 9; pilot memory, Forced Code 37 of 40. Wrong-gold review built (20 questions). Package split into core, routers, memory, data, research and legacy, then merged into restructure (126 passed, 1 skipped). Language-bar PR merged.
- **2026-11-26**: pilot pool scored, then corrected after the login-node grading bug (Forced Code 142 of 153); forced routes not dropped; 500-question plan written (STATUS 32, 53). Retrieval r0 done (f50 33 up to f200 38 of 76). Grader audit and sanity check (STATUS 51). Pre-build at 93, then 128-129, of 424. IDEAS.md started. 4,096 tokens set as the standard Qwen answer cap (STATUS 52). Flotilla-1 folder archived; the older-models audit restored without GPQA (STATUS 50).
- **2026-11-27**: three-cluster race rule (STATUS 55), and the bash 3.2 watcher incident. Fir GPU fair share 0.14; no job started since 26 Nov 08:42 (RL table). Compute breakdown written for the supervisor. GPU pause set: all queued jobs held, none cancelled (STATUS 57).
- **2026-11-28** (STATUS 51, 58, offA): run-03 regraded on CPU with ground truth (Fast 0.903 to 0.856, oracle 0.988 to 0.977); pilot figures corrected (oracle 148). Off-Alliance plan inputs written. Colab package uploaded to private Hugging Face repos; offline RL train and evaluate modes added.
- **2026-11-29 to 2026-12-02**: no Flotilla-specific entry recorded. GRAFT test 12 on Haiku ran from 2026-11-30 to 2026-12-01 (STATUS 56); that belongs to the GRAFT half.

---

### Numbers that disagree between Flotilla files

1. Tools pool accuracy: 0.925 (T04, REG F16, REG S127) vs 0.926 (STATUS 51, offA §4).
2. Command A+ CI upper bound: -0.066 (REG F08, run log, PROT v10) vs -0.065 (T02, which says it recomputed the bootstrap).
3. Phi cap hits: "377 of 500" (REG F03) vs "379 to 398 of 500" (T01, PH §3.1).
4. Fast vs Vote GPU time: "an eighth of Vote's GPU time" (T04 Result) vs "about a sixth (2.6 vs 16.4 GPU-seconds)" (PH §11). 2.6 / 16.4 is about a sixth.
5. Pilot oracle: "151 of 153 on the pilot slice (145 after the grader audit)" (compute) vs 148 from full answers (STATUS 51 correction, IDEAS 37).
6. Pre-build progress: 130 done (compute) vs 129 done and 1 failed (STATUS RL table, IDEAS 13).
7. Test 06 data: "pool subset" (compute) vs LME dev, 76 questions (T06, STATUS 11).
8. Strategy label GPU time: about 25.2 GPU-h (90,804 GPU-s, PH §8) vs 71.5 GPU-h over 164 jobs (compute). The scopes probably differ (graded runs vs every job), but neither file says so.
9. Memory-route cost: "Memory routes are cheap on LongMemEval" (PH §4 decision table) vs about 252 GPU-s per question, more than any base route's all-rows figure (log 2026-11-21).
10. Next free S ID: "S183" and "S179-S182 its test 10" (REG §6) vs S179-S185 used in test 10 and S183 assigned to G52 (STATUS 42, 54, 56).
11. Stale states: REG lists F20-F23 and S138-S141 as "running" or "judge next", S168 as "queued", S170 as "design", and F37-F40 as "built, toy gate running". INDEX shows test 04 as "LongMemEval labels in progress" and test 06 as "running / pending". STATUS, maj3 and T06 show all of these finished.

### Flotilla items marked "not recorded"

- Spread for single-run results. That covers most F results; only F31's learning curve and test 06 have spreads.
- Per-route GPU-s for the six base routes on LME alone.
- Memory accuracy with the G41 writer (judge pending).
- Judged accuracy of the retrieval comparison (only the free r0 substring check exists).
- Any RL start estimate newer than the 2026-11-27 check.
- Total API spend across all dates. The run log stops at 2026-11-22; later items appear only per row in STATUS.
- Cloud spend on Colab or Modal (nothing has run on Modal).
- Any Flotilla entry dated 2026-11-29 to 2026-12-02.
- A README for experiments/test-10-forced-tools. None exists; its results come from STATUS 32 and 53.

---

# Part E. Record consistency

Checked while writing this report. Fixed today (2026-12-02) and pushed with it:

- IDEAS 20 said the same-day G35 vs G52 rerun had "not started"; STATUS 47 has it done on 2026-11-27. IDEAS 20 updated.
- IDEAS 41 said test 12 on Haiku was "running". It is now answered, with HippoRAG 2 reported over r0 and r1 (your call, 2026-12-02).
- STATUS 56 called the Qwen test 12 (row 54) "still the main result", while row 54 says it was dropped. Row 56 now says
  the Haiku version is the result.
- STATUS 57 (GPU pause) did not mention the HippoRAG Haiku jobs you released on 2026-11-30. Now it does.

Still inconsistent in the records (not changed, listed so the numbers above can be read correctly):

- REGISTRY states are stale against STATUS. GRAFT: G33, G34, G38 shown as running (done); G47, G48 "designed" (running);
  G49-G51 "running" and G52, G53 "queued" (all done); S179-S185 show a 1,024 cap (run-02 used 4,096). Flotilla: F20-F23,
  S138-S141 "running" or "judge next", S168 "queued", S170 "design", F37-F40 "toy gate running" (all finished).
- experiments/INDEX.md in both repos is stale: GRAFT test 10 shown as "running, run-01"; Flotilla test 04 as "LongMemEval
  labels in progress" and test 06 as "running / pending". GRAFT's test 10 README lists only run-01. GRAFT tests 11 and 12
  and Flotilla test 10 have no README.
- Small number differences: Tools pool accuracy 0.925 (T04, REG) vs 0.926 (STATUS 51); Command A+ CI upper bound -0.066
  (REG) vs -0.065 (T02); Phi cap hits 377 (REG) vs 379 to 398 of 500 (T01); EiG speed-up 3x (REG G10) vs 2.6x (T02, PH);
  test 06 run-01 spend $0.263 (T06) vs $0.273 (PH 8); IDEAS 2 quotes test 02's best variant as 31.0, but 31.0 is the
  lowest (question graph 37.0).
- Fast vs Vote GPU time: "an eighth" (T04) vs 2.6 vs 16.4 GPU-seconds, about a sixth (PH 11).
- Pilot oracle 151 (compute report) vs 148 (STATUS 51, after the grader correction). Pre-build 130 done (compute report)
  vs 129 done and 1 failed (STATUS). The compute report calls test 06 a "pool subset"; it was LongMemEval dev 76.
- LongMemEval questions linking no entity: 43% (LME plan design) vs 34% (STATUS 3). Old writer gold-in-graph 51%
  (diagnosis) vs 28 of 65 (STATUS 1, a different denominator, not reconciled in the files).
- Strategy-label GPU time 25.2 GPU-h (PH 8) vs 71.5 GPU-h over 164 jobs (compute report); scopes probably differ.
- PH 4 calls the Memory routes "cheap on LongMemEval"; the run log measures about 252 GPU-seconds per question.
- REGISTRY gives S183 as the next free setup ID, but S183 is already G52's setup (STATUS 42, 54, 56).
