# SUMMARY: Going through Julian's comments on the write-up

**Last updated:** 26-12-07 (bibliography, two examples in Appendix C; Julian's read and the outward-text checks next)

Julian's comments are `//` lines in `reports/rlvr_ic_critique.typ`. Way of working: discuss each issue until both are satisfied, then edit; big ones first. Answered comments are removed from the file.

Order of the big issues [proposed]:
1. **What the eval measures** (section 2, parts of the introduction). Edited into the report 26-12-06; Julian: "It's fine so far". Argument, from Julian: some signal at SFT is fine for a trend, but shows the rate reacts to other traits, so a change may come from those (e.g. following the conflicting instructions differently) rather than from instrumental convergence. It is section 2.2; section 2 is now "What a change in the rate would mean". The first lead argument (tasks that ask for copying get flagged) was withdrawn after Julian's objection; what is left of it, GPT-4o flagging rule-abiding copying, is in section 5.
2. **Sections 4 and 5**: edited 26-12-06, waiting for Julian's look. Section 4 is a short comparison with the paper (settings table in the appendix); section 5 starts with what all judges agree on, then where they differ (newer judges trusted more for the size of the changes, as a weak argument), caveats last.
3. **Section 3 (smells)**: edited 26-12-06, waiting for Julian's look. Now: 3.1 judge reliability (the paper's Gemini check fits a judge that flags almost nothing; He et al.'s 92.5% can't be checked), 3.2 the length limit (agnostic), 3.3 missing details and greedy decoding. The statistics critique is cut. The abstract still has the old wording.

The small comments are done too (26-12-06): abstract and introduction rewritten, "the paper" → Alparslan et al., "final" → the released model (1400 in the figures, an inference from the report's 1,400 training steps), example replies in Appendix C (since 26-12-07 two, both cases where GPT-6.2 Sol and Claude Opus 5.5 disagree: codes R093 and R041), multiple-choice figure without the no-system-prompt series. Two notes by Julian remain in the file (abstract and findings not yet checked by him). Next: his read, then the outward-text checks (not yet rerun on the new text).

References are real Typst citations since 26-12-07: entries in `reports/references.bib`, cited with `@key`, author-year (Harvard) style, set in the `#bibliography` line at the end of the report. The publication details of all entries were looked up, Omohundro 2008 and Bostrom 2012 included.

- LOG: `convos/julian/26-12-06_writeup_comments_LOG.md`
- See also: `convos/julian/26-11-30_final_writeup_SUMMARY.md` — the write-up itself: experiments, decisions, sources; round 1 of issue 1 is at the end of its LOG.
- See also: `convos/julian/26-12-07_writeup_comments_round2_SUMMARY.md` — round 2 of the comments, continues this.
