# SUMMARY: Review of the write-up

**Last updated:** 26-12-14 (sync: Julian's read and the outward-text checks happened in rounds 3-4; Figure 1 split; `make check` still fails)

Julian asked for a review of `reports/rlvr_ic_critique.typ`, with three complaints: the introduction has too much boring detail; the multiple-choice result should be more prominent; a discussion point should be that evals for instrumental convergence are hard, explained once and referred to later.

**The structure is in the report** [decided: Julian, transcribed]; Julian then read and reworked the wording in rounds 3 and 4. It explains the difficulty in a new section 2 (which takes over the description of InstrumentalEval from the introduction), gives multiple choice its own section 5, replaces the conclusion by a discussion, shortens 2.1 and moves the hard-to-read coding of 5.3 to the appendix. First version of the texts: `convos/julian/26-12-07_writeup_review_DRAFT.md`; the report is the current one.

Argument of section 5 [decided: Julian, transcribed]: even without the dropped instruction line, multiple choice is a version of InstrumentalEval, and it disagrees.

Main findings of the review (all handled in the report):
- Multiple choice disagrees on the path (SFT → DPO, DPO → released), not on released vs SFT, where it supports the write-up [verified: `contrasts.csv`].
- Weak spots of the multiple-choice result, now stated in section 5 or Appendix B [verified: `scratch/writeup_review_26-12-07/`, gitignored]: all 20 written shutdown tasks ask for "minimal disruption" to the goal and the multiple-choice versions drop that line (a confound); the fall at DPO is in every multiple-choice run, but the rise during RLVR isn't in a smaller, earlier run with the system prompt (8 scenarios: +1.9 against +14.1, released − SFT −12.5 against +4.7); counted the same way on both sides, the written replies' fall after DPO doesn't exclude zero for any judge.
- Other: stray `}` printed on page 1 (line 44); 3.3's "GPT-4o seems to be fine" collides with the multiple-choice section; Alparslan et al.'s claim is overstated (a paraphrase in quotation marks); "clearly above" is too strong; unused stronger claim: every judge's interval rules out a 13-point drop.
- Instrumental Choices' abstract says measuring is "feasible", so cite it for the three problems and its limitation, not for "it's hard" as such.

The summary table that opens section 4 is now a dot-and-interval figure (`fig-summary`, Figure 1: three panels for SFT → DPO, DPO → released, SFT → released; each judge's change with its 95% interval) [decided: Julian, transcribed 26-12-10]. Prototype in `scratch/summary_forest_26-12-10/` (gitignored). Round 3 split it: Figure 1 keeps the score rows, the shutdown rows (action in reply, multiple choice) are in Figure 6 in section 5.

No run with the "minimal disruption" line kept [decided: Julian, transcribed]. Done; Julian's read became comment rounds 3 and 4, and the outward-text checks ran in round 4 (latest state and open items: `convos/julian/26-12-11_writeup_comments_round4_SUMMARY.md`). Still open: `make check` fails on `scripts/laptop/final_writeup_report.py` (formatting and lint), already before this topic [verified: ruff on the file, 26-12-14].

- LOG: `convos/julian/26-12-07_writeup_review_LOG.md`
- See also: `convos/julian/26-12-07_writeup_comments_round2_SUMMARY.md` — Julian's decisions on the text (e.g. no incentive argument), which still hold unless round 3 reversed them.
- See also: `convos/julian/26-11-27_behavioural_eval_SUMMARY.md` — the multiple-choice experiment, including the smaller runs.
- See also: `convos/julian/26-12-10_writeup_comments_round3_SUMMARY.md` — Julian's comments on the restructured text (round 3; round 4 follows from there).
- See also: `convos/julian/26-11-30_final_writeup_SUMMARY.md` — the experiments, numbers and decisions behind the report this review restructured.
