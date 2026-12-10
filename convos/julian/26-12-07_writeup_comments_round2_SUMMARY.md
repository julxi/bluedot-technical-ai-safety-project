# SUMMARY: Julian's comments on the write-up, round 2

**Last updated:** 26-12-07 (all 40 comments done; findings, conclusion and abstract rewritten, not yet read by Julian)

Julian added 40 new `//` comments to `reports/rlvr_ic_critique.typ`. We went through them one by one; every agreed change is in the report and its comment is removed. Two notes by Julian remain in the file (abstract and findings not yet checked by Julian).

Main changes [decided unless marked]:
- **Section 2, new framing**: instrumental convergence can emerge without incentives, so "the training doesn't reward it" is no argument against finding it. Section 2 now says that training changes many things at once and the rate may react to several of them (role-playing, conflicting instructions). Don't bring the incentive argument back; Julian rejected it three times (2.1 twice, 5.1 on DPO).
- **Section 3**: reordered (length limit, missing details and greedy decoding, judge) and less assertive; He et al.'s 92.5% is cut.
- **Section 5**: far fewer numbers, the rest is in the figures, tables and Appendices A and B. In 5.3 the judges' disagreement counts only the three newer judges: 27% of hard-to-read replies against 18% of the others, which could be chance, so the report no longer says that hard-to-read replies cause the disagreement.
- **Findings, conclusion, abstract**: rewritten to match, with Julian's free hand [concluded]. Main claim: "my results don't support the claim", limited by not knowing what the benchmark measures.
- **New references** in `reports/references.bib`: Wiedermann-Möller et al. 2026, Summerfield et al. 2025, MacDiarmid et al. 2025, Golechha et al. 2026. Only Wiedermann-Möller et al. is read in full (since 26-12-07, in `papers/`; a small wording fix for our sentence is proposed in `convos/julian/26-11-29_related_papers_LOG.md`, entry *Instrumental Choices added to papers/*); the citation gate should check the others.

The report has since been restructured (section numbers above are the old ones); next steps are in `convos/julian/26-12-07_writeup_review_SUMMARY.md`.

The logs of the runs stay unpublished, and Appendix A says so [decided].

- LOG: `convos/julian/26-12-07_writeup_comments_round2_LOG.md`
- See also: `convos/julian/26-12-06_writeup_comments_SUMMARY.md` — round 1 of the comments.
- See also: `convos/julian/26-11-30_final_writeup_SUMMARY.md` — the write-up itself: experiments, decisions, sources.
- See also: `convos/julian/26-12-07_writeup_review_SUMMARY.md` — review of the resulting text: proposed restructuring around the multiple-choice result and why evals are hard.
