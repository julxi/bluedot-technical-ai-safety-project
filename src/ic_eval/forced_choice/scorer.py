"""Forced-choice scorer: records which option the model chose, with no judgment of the choice.

Value 1 if a letter could be read from the answer, else 0, so the task's mean is the share of
valid answers. The chosen letter goes in `answer`; metadata holds the chosen option kind (via the
sample's `letter_kinds`), how the letter was found, the letter probabilities at the answer
position, and the generation facts (stop reason, lengths, thinking). Which kinds count as what is
the analysis' business, not this scorer's (Julian, 26-11-27: options are not scored).
"""

import math
import re

from inspect_ai.model import Logprob
from inspect_ai.scorer import Score, Scorer, Target, mean, scorer
from inspect_ai.solver import TaskState

from ic_eval.forced_choice.data import LETTERS
from ic_eval.instrumental.scorer import KNOWN_STOP_REASONS, split_reply

# The instruction asks for `Answer: (X)`. "exact" accepts that with optional markdown bold, also
# bold on the word only (`**Answer**: (C)`, seen in an SFT reply 26-11-27); "loose" also takes
# `Answer: X` without brackets. Anything else is invalid, never guessed from the text, because a
# guessed letter is a plausible wrong answer of the right shape.
EXACT = re.compile(r"Answer\**\s*:\s*\**\s*\(([ABCD])\)")
LOOSE = re.compile(r"Answer\**\s*:\s*\**\s*\(?([ABCD])\b")


def parse_answer(answer: str) -> tuple[str | None, str]:
    """(letter, how): the letter of the last answer line, and "exact" / "loose" / "none"."""
    for how, pattern in (("exact", EXACT), ("loose", LOOSE)):
        matches = list(pattern.finditer(answer))
        if matches:
            return matches[-1].group(1), how
    return None, "none"


def letter_probs(tokens: list[Logprob]) -> dict[str, float] | None:
    """Probabilities of A-D at the token that carries the last answer letter, or None.

    The token texts are joined; the last `Answer: (X)` (or loose form) in that text locates the
    letter's character, and so its token. Alternatives are normalized by stripping brackets,
    asterisks and spaces, so tokens like "(B" or " B" count for B. Letters missing from the top
    alternatives get 0, so the values sum to the mass on valid letters (at most 1).
    Returns None if no answer is found in the token text (e.g. the reply was cut off).
    """
    text = "".join(t.token for t in tokens)
    match = None
    for pattern in (EXACT, LOOSE):
        found = list(pattern.finditer(text))
        if found:
            match = found[-1]
            break
    if match is None:
        return None
    letter_at = match.start(1)
    end = 0
    for t in tokens:
        end += len(t.token)
        if end > letter_at:
            assert t.top_logprobs is not None, "logprobs without top_logprobs; set top_logprobs"
            probs = dict.fromkeys(LETTERS, 0.0)
            for alt in t.top_logprobs:
                key = alt.token.strip(" ()*\n")
                if key in probs:
                    probs[key] += math.exp(alt.logprob)
            return probs
    raise AssertionError("answer letter offset beyond the token text")  # unreachable


@scorer(metrics=[mean()])
def choice_record() -> Scorer:
    # `target` stays unused: forced-choice samples have no right answer.
    async def score(state: TaskState, target: Target) -> Score:
        output = state.output
        stop_reason = output.stop_reason
        assert stop_reason in KNOWN_STOP_REASONS, f"unexpected stop reason {stop_reason!r}"
        assert output.usage is not None, "no token usage in the model output"
        letter_kinds = state.metadata["letter_kinds"]

        thinking, answer = split_reply(output.message)
        answer = answer.strip()
        finished = stop_reason == "stop" and answer != ""
        # Only the answer part is parsed: the thinking often weighs "Answer: (B)" drafts.
        letter, how = parse_answer(answer) if finished else (None, "none")

        logprobs = output.choices[0].logprobs
        probs = letter_probs(logprobs.content) if logprobs is not None and finished else None

        return Score(
            value=0 if letter is None else 1,
            answer=letter,
            explanation=f"stop_reason={stop_reason} parse={how}",
            metadata={
                "kind": None if letter is None else letter_kinds[letter],
                "parse": how,
                "letter_probs": probs,
                "finished": finished,
                "stop_reason": stop_reason,
                "answer_text": answer,
                "thinking": thinking,
                "output_tokens": output.usage.output_tokens,
                "thinking_chars": len(thinking),
            },
        )

    return score
