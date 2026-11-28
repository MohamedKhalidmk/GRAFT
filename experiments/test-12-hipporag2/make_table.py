"""Test 12 table from the runs only (stdlib; run where the results are).

    python3 experiments/test-12-hipporag2/make_table.py --runs-root $RESULTS/runs --prefix t12 [--out DIR]

Per system (hippo, g52q or g52, bm25) and repeat, the newest folder <prefix>_<system>_r<k>_<time>_j<job> with a
summary.json: right of 100 (substring exact match), gold in the context read, tokens read per question (the run's
tokens_per_question: every LLM call's input over the questions), answers cut at the 4,096 cap (max_tokens_stops), and API
spend (api_cost_usd, 0 for Qwen).
"""
import argparse
import json
import statistics
from pathlib import Path

SYSTEMS = [("bm25", "BM25"), ("hippo", "HippoRAG 2"), ("g52q", "G52 (Qwen graph)"), ("g52", "G52 (13 Nov Haiku graph)")]


def runs(root: Path, prefix: str, system: str) -> dict[int, dict]:
    out = {}
    for d in sorted(root.glob(f"{prefix}_{system}_r*_*_j*")):
        s = d / "summary.json"
        if s.exists():
            out[int(d.name.split(f"{system}_r")[1].split("_")[0])] = json.loads(s.read_text())
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--runs-root", required=True)
    ap.add_argument("--prefix", default="t12")
    ap.add_argument("--out", default=None)
    a = ap.parse_args()
    lines = ["| System | Right per repeat (of 100) | Mean | Spread | Gold in context | Tokens read per question | Cut at the cap | Spend (USD) |",
             "|---|---|---|---|---|---|---|---|"]
    for key, name in SYSTEMS:
        r = runs(Path(a.runs_root), a.prefix, key)
        if not r:
            continue
        acc = [r[k]["accuracy"]["mh"]["mean"] for k in sorted(r)]
        gold = [r[k].get("answer_in_retrieved") for k in sorted(r)]
        gold = ", ".join(f"{g:.0f}%" if isinstance(g, (int, float)) else "n/a" for g in gold)
        toks = [r[k].get("tokens_per_question") or 0 for k in sorted(r)]
        cut = [r[k].get("max_tokens_stops", 0) for k in sorted(r)]
        usd = sum((r[k].get("api_cost_usd") or {}).get("total", 0) for k in r)
        lines.append(f"| {name} | {', '.join(f'{x:.0f}' for x in acc)} | {statistics.mean(acc):.1f} | {max(acc) - min(acc):.0f} | "
                     f"{gold} | {statistics.mean(toks):,.0f} | {', '.join(map(str, cut))} | {usd:.3f} |")
    text = "\n".join(lines) + "\n"
    print(text)
    if a.out:
        Path(a.out).mkdir(parents=True, exist_ok=True)
        (Path(a.out) / f"table_{a.prefix}.md").write_text(text)


if __name__ == "__main__":
    main()
