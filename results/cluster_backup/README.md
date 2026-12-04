# Cluster-only results: small files (backup of 2026-12-03)

Copied unchanged on 2026-12-03 from GRAFT results on Nibi (`/home/khaledmk/scratch/sgar/results`) and Trillium (`/scratch/khaledmk/sgar/SGAR/results`): the result folders that existed on only one of the two clusters
(STATUS row 59; list in Flotilla reports/cluster_vs_github_2026-12-03.md). Fir is not included yet.

`<cluster>/<path>` keeps each file's path under its cluster root. Only small files are here: summaries, tables,
configs, `run.json` / `meta.json` and similar, each at most 200 KB; no `.jsonl`, traces, answers or items, and nothing
from the 13 run folders that mention GPQA. Every file was checked before the push for GPQA question text (against the
private GPQA-Diamond copy), GPQA, MIMIC, EHRNoteQA and MedMemoryBench, and secrets: none found.

The large raw outputs of the same folders are in the private Hugging Face dataset
`mohamedkhaledmk7/graft-results`, under the same paths.
