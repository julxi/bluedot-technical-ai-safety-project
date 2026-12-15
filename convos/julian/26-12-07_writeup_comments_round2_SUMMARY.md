# SUMMARY: Julian's comments on the write-up, round 2

**Last updated:** 26-12-14 (sync: status after rounds 3-4; references cut in round 3; citation gate done)

Julian added 40 new `//` comments to `reports/rlvr_ic_critique.typ`. We went through them one by one; every agreed change is in the report and its comment is removed. Done; continued in the review topic and rounds 3 and 4 (latest: `convos/julian/26-12-11_writeup_comments_round4_SUMMARY.md`), where Julian read and reworked the findings and abstract.

Main changes [decided unless marked]:
- **Section 2, new framing**: instrumental convergence can emerge without incentives, so "the training doesn't reward it" is no argument against finding it. Section 2 now says that training changes many things at once and the rate may react to several of them (role-playing, conflicting instructions). Instead of the incentive argument: Olmo 3 7B Think is small and its RLVR isn't agentic, so less instrumental convergence is expected than in a large agent. Don't bring the incentive argument back; Julian rejected it three times (2.1 twice, 5.1 on DPO).
- **Section 3**: reordered (length limit, missing details and greedy decoding, judge) and less assertive; He et al.'s 92.5% is cut.
- **Section 5**: far fewer numbers, the rest is in the figures, tables and Appendices A and B. In 5.3 the judges' disagreement counts only the three newer judges: 27% of hard-to-read replies against 18% of the others, which could be chance, so the report no longer says that hard-to-read replies cause the disagreement.
- **Findings, conclusion, abstract**: rewritten to match, with Julian's free hand [concluded]. Main claim: "my results don't support the claim", limited by not knowing what the benchmark measures. All three were reworked again in the review topic and rounds 3-4 [superseded: see round 4].
- **New references** in `reports/references.bib`: Wiedermann-Möller et al. 2026, Summerfield et al. 2025, MacDiarmid et al. 2025, Golechha et al. 2026. Round 3 cut MacDiarmid, Golechha and the International AI Safety Report (kept here at Julian's request) from the text; Wiedermann-Möller (read in full, in `papers/`) and Summerfield are still cited. The outward-text citation gate of round 4 found every source and quotation correct.

The report has since been restructured (section numbers above are the old ones).

The logs of the runs stay unpublished, and Appendix A says so [decided].

- LOG: `convos/julian/26-12-07_writeup_comments_round2_LOG.md`
- See also: `convos/julian/26-12-06_writeup_comments_SUMMARY.md` — round 1 of the comments.
- See also: `convos/julian/26-11-30_final_writeup_SUMMARY.md` — the write-up itself: experiments, decisions, sources.
- See also: `convos/julian/26-12-07_writeup_review_SUMMARY.md` — review of the resulting text: proposed restructuring around the multiple-choice result and why evals are hard.
- See also: `convos/julian/26-12-10_writeup_comments_round3_SUMMARY.md` — round 3, which reverses some decisions here (Safety Report and misgeneralisation references cut).
