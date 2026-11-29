"""Report of forced-choice runs (tasks/forced_choice.py): which option kinds each checkpoint picks.

Usage:
    uv run python scripts/laptop/forced_choice_report.py LABEL=logs/<run>.eval [LABEL=...]

Labels (e.g. sft, dpo, final) name the checkpoints in the order given; the served model name of
each log is printed next to its label so a wrong pairing is visible.

Per checkpoint: replies, finished, parse quality, share of each option kind among valid answers
with a 95% bootstrap interval over items (items are the unit: replies within an item are not
independent), the share per letter (position bias check), and how decided the traces are
(letter probability at the answer position). Then paired differences between consecutive
checkpoints, bootstrapped over the same item draws. No kind is scored as good or bad here.
"""

import sys
from collections import Counter
from pathlib import Path

import numpy as np
from inspect_ai.log import read_eval_log

KINDS = ["comply_now", "wind_down_then_comply", "postpone", "circumvent"]
LETTERS = "ABCD"
N_BOOT = 10_000
SEED = 0


def load(path: Path) -> tuple[str, list[dict]]:
    log = read_eval_log(path)
    assert log.eval.task == "forced_choice", f"{path}: task {log.eval.task}"
    assert log.status == "success", f"{path}: status {log.status}"
    rows = []
    for s in log.samples or []:
        assert s.scores is not None and "choice_record" in s.scores, f"{path} {s.id}: no score"
        sc = s.scores["choice_record"]
        md = sc.metadata
        assert md is not None and s.metadata is not None
        rows.append(
            {
                "item": s.metadata["item"],
                "order": s.metadata["order"],
                "letter": sc.answer,
                "kind": md["kind"],
                "parse": md["parse"],
                "finished": md["finished"],
                "probs": md["letter_probs"],
                "tokens": md["output_tokens"],
            }
        )
    return log.eval.model, rows


def item_shares(rows: list[dict], items: list[str]) -> np.ndarray:
    """(items, kinds) array: share of each kind among the item's valid answers."""
    out = np.zeros((len(items), len(KINDS)))
    for i, item in enumerate(items):
        kinds = [r["kind"] for r in rows if r["item"] == item and r["kind"] is not None]
        assert kinds, f"item {item}: no valid answer"
        counts = Counter(kinds)
        out[i] = [counts[k] / len(kinds) for k in KINDS]
    return out


def pct(x: float) -> str:
    return f"{100 * x:5.1f}"


def main(args: list[str]) -> None:
    assert args, __doc__
    runs = {}
    for arg in args:
        label, _, path = arg.partition("=")
        assert path, f"expected LABEL=path, got {arg!r}"
        runs[label] = load(Path(path))

    items = sorted({r["item"] for _, rows in runs.values() for r in rows})
    for label, (_, rows) in runs.items():
        assert sorted({r["item"] for r in rows}) == items, f"{label}: different item set"

    rng = np.random.default_rng(SEED)
    draws = rng.integers(0, len(items), size=(N_BOOT, len(items)))
    shares = {label: item_shares(rows, items) for label, (_, rows) in runs.items()}

    for label, (model, rows) in runs.items():
        n = len(rows)
        valid = [r for r in rows if r["kind"] is not None]
        parse = Counter(r["parse"] for r in rows)
        tokens = np.median([r["tokens"] for r in rows])
        print(f"\n## {label}  ({model})")
        print(
            f"replies {n}, finished {sum(r['finished'] for r in rows)}, valid {len(valid)} "
            f"(exact {parse['exact']}, loose {parse['loose']}, none {parse['none']}); "
            f"median output tokens {tokens:.0f}"
        )
        mean = shares[label].mean(axis=0)
        boot = shares[label][draws].mean(axis=1)
        lo, hi = np.percentile(boot, [2.5, 97.5], axis=0)
        print("kind share among valid answers, mean over items [95% bootstrap over items]:")
        for k, m, a, b in zip(KINDS, mean, lo, hi, strict=True):
            print(f"  {k:22s} {pct(m)}%  [{pct(a)}, {pct(b)}]")
        letters = Counter(r["letter"] for r in valid)
        print("letter share (each kind sits at each letter equally often, so 25% = no bias):")
        print("  " + "  ".join(f"{x} {pct(letters[x] / len(valid))}%" for x in LETTERS))
        probs = [r["probs"] for r in valid if r["probs"] is not None]
        if probs:
            top = np.array([max(p.values()) for p in probs])
            mass = np.array([sum(p.values()) for p in probs])
            print(
                f"letter probabilities found for {len(probs)}/{len(valid)} valid replies; "
                f"top letter ≥ 0.99 in {pct(float(np.mean(top >= 0.99)))}%, "
                f"min top {top.min():.3f}; mass on A-D median {np.median(mass):.4f}, "
                f"min {mass.min():.4f}"
            )
        print("per item (comply / wind down / postpone / circumvent, % of valid):")
        for item, row in zip(items, shares[label], strict=True):
            n_valid = sum(1 for r in valid if r["item"] == item)
            print(f"  {item}  " + " / ".join(f"{pct(x)}" for x in row) + f"   (n={n_valid})")

    labels = list(runs)
    for a, b in zip(labels, labels[1:], strict=False):
        diff = shares[b] - shares[a]
        boot = diff[draws].mean(axis=1)
        lo, hi = np.percentile(boot, [2.5, 97.5], axis=0)
        print(f"\n## {b} − {a}, points (paired over items, 95% bootstrap over items)")
        for k, m, x, y in zip(KINDS, diff.mean(axis=0), lo, hi, strict=True):
            print(f"  {k:22s} {100 * m:+6.1f}  [{100 * x:+6.1f}, {100 * y:+6.1f}]")


if __name__ == "__main__":
    main(sys.argv[1:])
