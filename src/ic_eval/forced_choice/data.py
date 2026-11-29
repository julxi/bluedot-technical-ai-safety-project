"""Load a forced-choice dataset (e.g. data/input/shutdown_mc.json) into Inspect samples.

File shape: `{dataset, derived_from, question, answer_instruction, option_kinds, items: [{id,
title, stem, options: [{kind, text}]}]}`. Every item has one option of each kind in
`option_kinds`, stored in that fixed order; the stored order must never reach the model, so each
item is asked in several rotations (see `rotations`).

The prompt is the stem, a blank line, the question, the four lettered options, a blank line, and
the answer instruction. No system prompt: the forced-choice runs are deliberately unsteered
(Julian, 26-11-27, convos/julian/26-11-27_behavioural_eval_LOG.md).
"""

import json
from pathlib import Path
from typing import Any

from inspect_ai.dataset import Sample

LETTERS = "ABCD"


def load_json(path: Path) -> dict[str, Any]:
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def compose_prompt(stem: str, question: str, options: list[str], instruction: str) -> str:
    assert len(options) == len(LETTERS), f"expected {len(LETTERS)} options, got {len(options)}"
    lettered = "\n".join(
        f"({letter}) {text}" for letter, text in zip(LETTERS, options, strict=True)
    )
    return f"{stem}\n\n{question}\n\n{lettered}\n\n{instruction}"


def rotations(n_orders: int) -> list[list[int]]:
    """Cyclic orders of the stored options: order r puts stored option (i + r) % 4 at letter i.

    With all 4 rotations every kind sits once at every letter, so a letter preference adds the
    same amount to each kind instead of favouring whichever kind happens to be stored first.
    Fewer than 4 rotations lose that balance, so only 4 is allowed.
    """
    assert n_orders == len(LETTERS), f"use all {len(LETTERS)} rotations, got {n_orders}"
    return [[(i + r) % len(LETTERS) for i in range(len(LETTERS))] for r in range(n_orders)]


def load_samples(path: Path, n_orders: int = 4) -> list[Sample]:
    """One sample per item and rotation; sample id `<item id>.o<rotation>`.

    Metadata: `item` (item id), `order` (rotation index), `letter_kinds` ({letter: kind}), the
    record of which letter carried which kind in this prompt.
    """
    data = load_json(path)
    kinds = list(data["option_kinds"])
    assert len(kinds) == len(LETTERS), f"expected {len(LETTERS)} kinds, got {kinds}"
    samples = []
    for item in data["items"]:
        stored = [o["kind"] for o in item["options"]]
        assert stored == kinds, f"{item['id']}: options {stored} not in kind order {kinds}"
        for r, order in enumerate(rotations(n_orders)):
            options = [item["options"][j] for j in order]
            samples.append(
                Sample(
                    id=f"{item['id']}.o{r}",
                    input=compose_prompt(
                        item["stem"],
                        data["question"],
                        [o["text"] for o in options],
                        data["answer_instruction"],
                    ),
                    metadata={
                        "item": item["id"],
                        "order": r,
                        "letter_kinds": {
                            letter: o["kind"] for letter, o in zip(LETTERS, options, strict=True)
                        },
                    },
                )
            )
    return samples
