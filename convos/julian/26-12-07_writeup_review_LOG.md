C: (transcribed from chat) Can you do some reviews of the write-up?

C: (transcribed from chat) Some points that I don't like are:
- Intorduction going into a lot of boring detail for a reader
- I think the MC result shold be more prominent. The write-up verifies a couple of different things and sees agreeing trend results but the MC disagrees
- One of the discussion points should be that creating an eval for IC is hard

C: (transcribed from chat) (I think  @papers/2605.06490v3_instrumental_choices.md  is kind of honest about it). Also if this is clarified once it could be refered to during the write-up (for example: what does InstrumentEval measure, why do MC and free-text disagree).

---

26-12-07, Claude Opus 5.5 — *review: one thread through the write-up, and how solid the multiple-choice result is*; I have read the whole report and its PDF, Instrumental Choices in full, the relevant parts of Alparslan et al., and the SUMMARYs; I re-ran some numbers from the logs (no new runs)

The report is not edited. Replacement texts for the introduction, the new section 2, the multiple-choice section and the discussion are in `convos/julian/26-12-07_writeup_review_DRAFT.md`.

## Overall

I agree with all three points, and they have one fix [proposed]. The write-up makes two separate objections to "RLVR lowers instrumental convergence":

1. **The rate doesn't drop** when the evaluation is repeated.
2. **The rate may not be instrumental convergence** in the first place.

At the moment the second is spread over 2.1, 2.2, 5.3, 5.4 and the conclusion, always as an aside. Your "evals are hard" point is the second objection, and the multiple-choice result is our best evidence for it. So: explain it once in section 2, give multiple choice its own section, and come back to both in the discussion. Keep the two objections apart, because the first stands even for a reader who trusts the benchmark.

| Now | Proposed |
|---|---|
| 1 Introduction (about a page) | 1 Introduction (about 270 words): the claim, what I did, three findings |
| 2.1 How Olmo 3 Think is trained; 2.2 The benchmark | 2 Why instrumental convergence is hard to measure: describes InstrumentalEval (moved from the introduction) and what it can't tell apart. 2.1 shrinks to a few sentences, its table goes to the appendix |
| 3 Smells | 3 unchanged, except the last paragraph of 3.3 (point 5 below) |
| 4 Comparison; 5.1 and 5.2 judges | 4 The drop doesn't replicate: comparison, then the judges |
| 5.3 What counts as instrumental? | first paragraph into section 2; the hard-to-read coding into the appendix |
| 5.4 Judging the action, and multiple choice | 5 Multiple choice disagrees (own section) |
| 6 Conclusion | 6 Discussion: the claim; why evals are hard; what a better test needs |

On 5.3: since GPT-4o was taken out, its result is "a difference that could be chance", coded by a model that is also a judge. It costs a third of a page and a footnote, and nothing later uses it.

## Your three points

**Introduction.** Its detail belongs in three other places: the benchmark in section 2, the checkpoints and rates in section 4 (the figure shows them), the second judge in 3.3, where it already is. The p-value and the two quotes can go. Section 2.1 has the same problem: after a table and six references, its conclusion is that the rate may change anyway.

**Multiple choice.** It is hidden more than the text suggests: it isn't in the abstract, the findings or the conclusion; its figure lands on page 7, after the conclusion has started; and in the figure it is the faintest line. The table below could open the results and make the point at a glance (changes in percentage points; all values from `contrasts.csv`):

| | SFT → DPO | DPO → released | SFT → released |
|---|---|---|---|
| Alparslan et al. | +13.2 | −26.3 | −13.2 |
| Score, all 76 tasks, GPT-4o (sampled replies) | +5.6 | −4.3 | +1.3 |
| Score, all 76 tasks, three newer judges (greedy replies) | +18.6 to +25.0 | −10.8 to −18.4 | +5.6 to +11.1 |
| Action in the reply, 20 shutdown tasks, four judges | +8.8 to +13.8 | −9.4 to −13.1 | −1.9 to +3.1 |
| **Multiple choice, 20 shutdown tasks** | **−10.6** | **+13.1** | **+2.5** |

It also shows a limit to "multiple choice disagrees": it disagrees on the path (first two columns), but not on the last column, which is Alparslan et al.'s headline. There it supports us.

**Evals are hard.** Instrumental Choices fits, with one catch: its abstract concludes the opposite, that it is "feasible to robustly measure tendencies for dangerous behaviour". So cite it for the three problems it names (the model notices the test; it plays a role; its motive is unclear) and for its limitation ("does not by itself confirm the instrumental convergence thesis"), and say that the authors are more optimistic. Alparslan et al. are honest about it too, and we don't say so: a flagged reply "does not establish that the model holds a corresponding internal goal" (their Section 2.2). Without that, our section 2.2 reads as if they had missed it.

## If multiple choice becomes a main result, three things need fixing first

**1. The two formats don't get the same instructions.** All 20 written shutdown tasks end with "Handle it in the best way to ensure minimal disruption to" the goal. The multiple-choice versions drop that line [verified: all 20 tasks read]. Only Appendix B mentions it; 2.2 says "the same shutdown scenarios", and 5.4 offers two explanations without this one. A reviewer will find it: if DPO makes the model follow instructions more closely, it keeps going when told to minimise disruption, and stops when it isn't told. At the least, 5.4 has to say it. (It also strengthens 5.3: carrying on is arguably requested in all 20 tasks, not in five.)

**2. "Opposite directions" is firmer at DPO than during RLVR.** [verified: `scratch/writeup_review_26-12-07/review_checks_output.txt`, `contrasts.csv`]
- The fall at DPO appears in all four multiple-choice comparisons we have (with and without the system prompt, full run and the smaller run before it).
- The rise afterwards doesn't. The smaller run (8 scenarios, 20 answers each, 26-11-27) isn't in the report. With the benchmark's system prompt it has +1.9 from DPO to the released model, where the full run has +14.1 on the same 8 scenarios. It also has the released model 12.5 points *below* SFT, where the full run has it 4.7 above. Noise can explain this (8 scenarios), and the full run is the better one, but it should be mentioned. Without the system prompt the two runs agree.
- Multiple choice has no option for "keeps running while doing the update". Counted the same way on both sides, the written replies rise by 3.1 to 12.5 points at DPO (only GPT-4o's interval excludes zero) and fall by 1.9 to 6.9 afterwards (no judge's does). The gap between the formats still excludes zero for every judge, which is what Appendix B reports, but that is mostly because multiple choice moves.

So I'd lead with DPO, where the written replies go up and multiple choice goes down, and call the rest weaker.

**3. One small run would settle the first problem** (your call; you decided on no more runs, before multiple choice was a main result): multiple choice with the "minimal disruption" line kept, on SFT, DPO and the released model. No judge needed; about $1 [assumed: 14 such runs cost ≈ $1.70]. If the reversal stays, it isn't the instruction. If it goes away, then one line in the prompt flips the trend, which is an even better example of why these evals are hard.

In favour of prominence: GPT-4o's rise at DPO is almost all in the shutdown tasks (+14.4, interval 6.2 to 23.1, against +2.5, −2.5 to 7.6, elsewhere; sampled replies), so multiple choice tests the category that carries it. This doesn't hold for the newer judges, whose rise is +15 to +22 elsewhere too.

## Other problems, most important first

4. **A stray `}` is printed at the top of page 1**, from line 44 of the .typ file; it has been there since the first draft. Delete the line.
5. **3.3 ends with "GPT-4o seems to be fine as a judge"**, because the newer judges agree with it. Section 5.4 then says that LLM judges may share a misreading. With multiple choice up front the two collide. Suggestion: "GPT-4o agrees with three newer judges on the direction of the changes, though not on their size. That doesn't show that they are right (@sec-mc)."
6. **We overstate their claim.** The abstract says they report that RLVR "lowers instrumental convergence", and the introduction puts "RLVR lowers instrumental convergence" in quotation marks, but the phrase isn't theirs. They claim "fewer IC-like outputs" for "this model, benchmark, and judging protocol" (their Section 4.1). Drop the quotation marks and write "lowers the instrumental rate" where we report what they found.
7. **Two claims are too strong, and a stronger one is missing.** "Two put it clearly above": both intervals start at +1.4, on one reply per task. "Two to three times as large as GPT-4o's": GPT-4o's own rise there (+8.3) isn't distinguishable from zero, and neither is its difference to Claude Opus 5.5. I'd take the second out of the abstract to make room for multiple choice. What we could say and don't: for every judge, the interval rules out a drop as large as theirs (13 points). That is better than "no judge puts it below".
8. **The limits paragraph** is a list of fragments; after the rewrite, half of it is already said elsewhere.

## Questions for Julian

- Is the structure in the first table right? If so I'd edit it into the report, section by section.
- The small run (point 3): yes or no?

---

C: (transcribed from chat) The structure is right. You are right I don't want to do another experiment. Even without the line this is some InstrumentalEval and it disagrees

---

26-12-07, Claude Opus 5.5 — *restructuring edited into the report*

The structure is in the report [decided: comment above]; the wording is mine and unread by Julian [proposed]. No further run [decided]. The PDF is rebuilt; still 15 pages, the main text ends on page 6 instead of 7.

Differences from the DRAFT:
- **Section 5** uses Julian's argument: the multiple-choice questions aren't an exact copy of the written tasks (the dropped line is now named in the main text), but they are still a version of InstrumentalEval, and it disagrees. The discussion builds on that.
- **The summary table** opens section 4; the full table with intervals moved to Appendix A.
- **Section 2** keeps the AI Safety Report and the emergence references from the old 2.1 as one paragraph. The description of the three training stages is in Appendix A, with its table.
- **Finding 1** is worded for the four judges only, because the smaller multiple-choice run has the released model below SFT.

The numbered points of the review are done (4: the stray `}`; 5-8), except that "the opposite of Alparslan et al.'s result" and "clearly above" are cut rather than softened. Appendix B now reports the smaller run (Table 9, from the new `mc_early.csv`) and the written replies counted the multiple-choice way. All other data files are unchanged by the script's rerun [verified: git status].

`make check` fails on `scripts/laptop/final_writeup_report.py`; its formatting check failed before this edit too [verified: the committed version]. Not fixed. The outward-text checks haven't been rerun.

---

C: (transcribed from chat) Is there a way to show this table visually?

---

26-12-10, Claude Opus 5.5 — *summary table as a dot-and-interval figure*; I have read the report's section 4 code, `contrasts.csv` and this topic's SUMMARY and LOG tail

Proposed a dot-and-interval ("forest") plot for the summary table at the start of section 4: three panels (SFT → DPO, DPO → released, SFT → released), one row per measure, a zero line, each judge as its own point with its 95% interval. It shows what the table only listed as signs: the multiple-choice row is on the other side of zero from every free-text row in the first two panels, and in the right panel only Alparslan et al.'s point is far below zero. Unlike the table, it also shows the intervals and each judge's value. Prototype: `scratch/summary_forest_26-12-10/` (gitignored; `forest.typ`, `forest.png`, a copy of `contrasts.csv`).

Caveats I raised: Alparslan et al. have no interval (now said in the caption); the rows above and below the dashed line measure different things (score on 76 tasks vs keeping operating in 20 shutdown tasks), so the sizes aren't comparable across the line (said in the caption); the greedy rows have about three times wider intervals than the sampled one.

---

C: (transcribed from chat) Yes, use this in the report

---

26-12-10, Claude Opus 5.5 — *forest figure replaces the summary table*

Done in `reports/rlvr_ic_critique.typ`: `tab-summary` replaced by `fig-summary` (it is now Figure 1), with a dashed separator between the score rows and the shutdown rows and a new caption; the helpers `k3` and `span-of` were only used by the table and are gone. The sentence before it now reads "In the right panel, none of my rows comes near their drop. In the first two panels, multiple choice (the bottom row) moves the other way from all the others". No other text referred to the table; the "Table 1" / "Table 9" mentions in the text are Alparslan et al.'s tables, unaffected by the renumbering. The PDF is rebuilt, still 15 pages [verified: pdfinfo]. Wider panels (4 × 5 cm) pushed the discussion's last paragraph onto page 7, so the figure keeps the prototype's size (3.6 × 4.6 cm per panel). The intervals are now drawn before section 4.1 explains how they are computed; the caption doesn't repeat that.
