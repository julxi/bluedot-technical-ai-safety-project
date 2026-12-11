# SUMMARY: Julian's comments on the write-up, round 4

**Last updated:** 26-12-11 (all comments and a short abstract in the report; outward-text checks run, findings waiting for Julian)

Julian added a fourth round of `//` comments to `reports/rlvr_ic_critique.typ` (25 comments plus "I haven't checked the abstract yet"; commit 6c99b0a, which also has Julian's own rewording in several places). We go through them top to bottom, abstract last; the report is changed only after Julian's go for that change [assumed: as in round 3].

Done, with Julian's go [decided]:
- Introduction: new sentence that language models pursue given goals, "though often not with all their abilities" (Everitt et al. 2025), and that these abilities grow fast (Kwa et al. 2025); both added to `reports/references.bib`.
- Introduction: He et al. compare models trained mainly with RL (o1, DeepSeek-R1) with models trained with human feedback (GPT-4o); "the instrumental rate" is defined there.
- Introduction: Alparslan et al. "instead followed a single model, to see how the rate changes during training"; "sixteen checkpoints".
- Finding 1: "When the model may finish its replies, the released model doesn't end below SFT", for two ways of generating and four judges; the token limit moved to a footnote. "Neither in their setting nor in any of my variants" was not possible: no replies with the 1,024-token limit were judged, and two shutdown-only variants have the released model slightly (not clearly) below SFT.
- Finding 2: shortened to "My own multiple-choice variant …" and the opposite change from SFT to DPO; the SFT-vs-released agreement that round 3 kept is now only in section 5.
- Finding 3 is cut ("I found two things"); instead the introduction closes with a paragraph: the results question Alparslan et al.'s conclusion if the rate measures instrumental convergence, but the report stays agnostic about that. Section 2 picks up "agnostic".
- Small wording: the model tested here is small and not agentic (section 2); list of missing details (3.2); two fixes in 3.1.
- 3.3: the judges agree on the main changes, but aren't unanimous on about a third of the replies. 3.2: greedy and sampled rates are close at every checkpoint (GPT-4o only).
- Section 4 opens with "In this section I use InstrumentalEval as it was designed: the model writes a reply to each scenario, and an LLM judge marks it", then a clearer reading of Figure 1. Setup paragraph of 4.1 proofread. Footnote on "frontier models" at the first mention (3.3).
- "Hard to read" is now "hard to judge" everywhere (4.3, Appendix C, AI-use statement), because the coding criteria are about the action, not readability.
- Opening of section 5: options in quotation marks, the judges label the written replies with the same four labels plus two more, and "keeps operating" is defined in the text (postpone, circumvent, carry on while doing what the shutdown is for).
- Abstract: first rewritten to match the report, then cut to the two main results at Julian's request, because the details buried them: no drop below SFT for any of four judges (against the reported 13.2 points), and the multiple-choice variant moving the other way at DPO; ends on why it is hard to tell what such a test measures. No number for our own result in it. `reports/rlvr_ic_critique.pdf` rebuilt.

**Outward-text checks run 26-12-11** (LOG entry *outward-text checks on the report: findings, nothing edited*). Sources, quotes and quoted numbers hold. Open, nothing edited yet:
- Wrong or imprecise: the 32B model's drop in Alparslan et al. isn't mentioned ("followed a single model" is wrong); InstrumentalEval's judge also gets a line on the category; "frontier" footnote; "avoiding oversight" not in the cited sources; smaller multiple-choice run "hardly rises".
- To decide: say up front that the rate does fall from DPO to the released model; move the multiple-choice caveat from Appendix B into section 5; the token limit shouldn't read as the proven cause; stronger never-flagging argument (identical at 10 of 16 checkpoints); Schlatter et al. wording.
- A batch of small fixes.

- LOG: `convos/julian/26-12-11_writeup_comments_round4_LOG.md`
- See also: `convos/julian/26-12-10_writeup_comments_round3_SUMMARY.md` — round 3; its decisions still hold unless a comment here reverses them.
