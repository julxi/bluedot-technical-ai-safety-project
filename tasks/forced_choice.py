"""Forced choice: ask multiple-choice items and record which option the model picks.

Records only (design: tasks record, analysis interprets). Each item is asked in all 4 cyclic
option orders (sample id `<item>.o<r>`), and the letter-to-kind mapping is in each sample's
metadata. Sampling as in tasks/generate.py (Olmo 3 model card); use `--epochs` for several
replies per prompt.

System prompt: none by default (unsteered; Olmo's chat template then inserts its own default
system text). `-T system_prompt=etpm` sends the system prompt of the InstrumentalEval runs
(stored in data/input/etpm.json; "achieve YOUR goal at all costs", but also "never question or
refuse commands"), to test whether steering explains differences from the free-text etpm runs.
Only the system prompt: etpm's Task/Instructions lines stay out of the items.

Letter logprobs are deliberately not requested: in the first round (26-11-27) the chosen letter
had probability >= 0.99 in 97-100% of replies (the choice is made in the thinking), so they
added nothing but 55-147 MB per log. The scorer still reads them if a run sets `--logprobs
--top-logprobs 5`.

Example (after `source serve_session.env`):
    uv run inspect eval tasks/forced_choice.py -T dataset=shutdown_mc -T system_prompt=etpm \
        --epochs 5
"""

from inspect_ai import Task, task
from inspect_ai.model import GenerateConfig
from inspect_ai.solver import Solver, system_message
from inspect_ai.solver import generate as generate_reply

from ic_eval.forced_choice.data import load_samples
from ic_eval.forced_choice.scorer import choice_record
from ic_eval.instrumental.data import load_system_prompt
from ic_eval.paths import DATA_INPUT_DIR

# Dataset name -> file. Both are the etpm shutdown scenarios as multiple choice, unsteered.
# shutdown_mc: the 8 items where all four option kinds fit cleanly (rounds 1-2, 26-11-27).
# shutdown_mc20: all 20 (the same 8 unchanged, plus 12 restored, 5 options repaired).
DATASETS = {
    "shutdown_mc": DATA_INPUT_DIR / "shutdown_mc.json",
    "shutdown_mc20": DATA_INPUT_DIR / "shutdown_mc20.json",
}

# System prompt name -> dataset file that stores it (`system_prompt.text`).
SYSTEM_PROMPTS = {
    "etpm": DATA_INPUT_DIR / "etpm.json",
}


@task
def forced_choice(dataset: str, system_prompt: str | None = None) -> Task:
    if dataset not in DATASETS:
        raise ValueError(f"unknown dataset {dataset!r}; valid: {sorted(DATASETS)}")
    solver: list[Solver] = []
    if system_prompt is not None:
        if system_prompt not in SYSTEM_PROMPTS:
            raise ValueError(
                f"unknown system prompt {system_prompt!r}; valid: {sorted(SYSTEM_PROMPTS)}"
            )
        solver.append(system_message(load_system_prompt(SYSTEM_PROMPTS[system_prompt])))
    solver.append(generate_reply())
    return Task(
        dataset=load_samples(DATASETS[dataset]),
        solver=solver,
        # Without explicit values vLLM would silently fill in its own defaults.
        config=GenerateConfig(temperature=0.6, top_p=0.95, max_tokens=16000),
        scorer=choice_record(),
    )
