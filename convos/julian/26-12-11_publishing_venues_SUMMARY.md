# SUMMARY: Where to publish the critique (`reports/rlvr_ic_critique.typ`) in the broader sense

**Last updated:** 26-12-15 (critique PDF published as GitHub Release `report-v1`, PDFs untracked; repo found to be already public)

Julian asked where the write-up (a critique of arXiv 2610.31624, "RLVR lowers instrumental convergence in Olmo 3 7B Think") could be published, in the broad sense. Full list with reasons in the LOG entry *where the critique could go: options and a recommended order*.

Proposed order [proposed, not yet ratified]:
1. Email the three authors with the PDF before going public (norm for critiques; their unstated settings may matter).
2. Public repo + arXiv (arXiv already chosen [decided 26-12-05]; still open: endorsement, Julian's own edit). Reconsider publishing the run logs (replies and verdicts), against the round-2 decision to keep them private [decided]: a critique of a measurement is checkable only with them.
3. alphaXiv comment under 2610.31624; send to the BlueDot facilitator (Demo Day, blog Projects section).
4. Short LessWrong post in Julian's own words, Pangram-checked (LessWrong auto-rejects LLM-heavy text; see `docs/procedures/outward_text.md`, *Known screening*).
5. Optional peer review: an ICLR 2027 workshop (paper deadlines ~1 Feb 2027, per workshop) or TMLR (rolling; likely asks for data and human labels; also the route to the ML Reproducibility Challenge, 2027 call not out yet).

Facts checked by web search 26-12-11: no OpenReview page for 2610.31624 found; ICLR 2027 workshops accepted 29 Nov 2026; MLRC 2026 is over. arXiv's peer-review requirement for CS review/position papers shouldn't apply (the report has its own experiments) [assumed].

Run logs: Julian kept them private because of their size (C: transcribed 26-12-11). Measured 620 MB, 505 `.eval` files, all project runs, exploratory ones included [verified: `du`/`find` on `logs/`, 26-12-11]: too big for git, not for Hugging Face or Zenodo. Proposed: export a compact replies + judgings table (readable without Inspect) to Hugging Face, optionally the raw logs to Zenodo; grep the logs for machine details before upload. Julian asked whether the export would include all replies. Proposed scope [proposed]: every reply behind the paper's numbers, in full (thinking and answer, finish reason, token count), and all their judgings: greedy replies at the seven checkpoints (7 × 76 = 532), sampled replies (7 × 76 × 8 = 4,256), the multiple-choice runs, and the two 1,024-token reference runs; exploratory runs left out or put in a second table marked "not used in the paper". Estimated ≈ 40 MB of text, ≈ 10 MB compressed [assumed, not measured]; keeping the thinking is what makes the cut-off finding checkable. Waiting on Julian.

Open questions for Julian: which log option, if any; LessWrong account; help drafting the author email.

**PDF of the critique**: no longer in git [decided: C: transcribed 26-12-15]. Pushing a tag `report-v*` runs `.github/workflows/release-report.yml`, which compiles the report and attaches the PDF to a GitHub Release; the README links to the newest one. First release `report-v1` published 26-12-15 [verified: the README link answers 200]. `reports/judge_vs_mc.typ` now cites `reports/qic_replication.typ` instead of the untracked PDF.

**The repo is already public** [verified: page answers 200 without a login, 26-12-15], so this open licence question is live (not yet discussed): the InstrumentalEval prompts committed in `data/input/etpm.json` come verbatim from a repo with no licence (yf-he/InstrumentalEval). Options: ask He et al. for permission (could go in the authors email), or replace the file with a download script plus hash check. See `convos/julian/26-11-21_instrumental_eval_harness_SUMMARY.md` and `convos/julian/26-11-16_rlvr_instrumental_convergence_LOG.md`, *Licence caveat for vendoring*.

- See also: `convos/julian/26-11-30_final_writeup_SUMMARY.md` — the write-up itself; its open items (repo public, AI-use statement, arXiv endorsement) feed into step 2.
- See also: `convos/julian/26-11-16_public_research_log_SUMMARY.md` — the public research log (Google Doc), another public channel of the project.
- See also: `convos/julian/26-12-14_presentation_deck_SUMMARY.md` — slide deck for presenting the work (e.g. BlueDot Demo Day); deleted 26-12-14, no longer needed.
