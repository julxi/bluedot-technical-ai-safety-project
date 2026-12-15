# SUMMARY: Presentation deck (testing for instrumental convergence and its problems)

**Last updated:** 26-12-14 (sync: slide 5 shows three readings, not four; timing and number-check notes made precise)

**Status: closed.** Julian deleted the deck on 26-12-14 because he no longer needs it (his chat message is transcribed in the LOG, entry *deck deleted by Julian, topic closed*); the artifact link below is dead [verified 26-12-14: "not found"]. Local source still in `scratch/deck_26-12-14/` (gitignored). The open items further down are dropped. The rest of this SUMMARY describes what the deck contained.

Julian asked for a deck presenting the project, with the focus on the idea of testing for instrumental convergence (IC) and the problems in testing for it, not on the results, while making clear what he did. Then: it should be a 5-minute presentation [decided: Julian, transcribed in the LOG].

**Deck (deleted 26-12-14):** was https://claude.ai/artifact/JLZpciU2vB2pJdv4b5RC9c (Slides artifact, public before deletion). Local source and chart script: `scratch/deck_26-12-14/` (gitignored). 7 slides, speaker notes with timings (about 6:15 in total by the notes when last counted, before slides 4 and 5 were fused), in Julian's voice.

**Shape** [concluded, not yet ratified]: cover (“It’s hard to test for instrumental convergence”, no subtitle [decided: Julian]) → “About instrumental convergence”: prerequisites (goal, capability) and how to test for it (right column headings only, in this order: it’s a causal claim; measure actions, not self-reports; exclude alternative explanations; test awareness; alignment training can mask it; no colour coding, explanations in the notes) [content: Julian's outline and chat corrections] → idea: measure the change in the rate (helps with self-reports and masking, since we can nudge as hard as we want; other changing factors like prompt following still to explain away; headings only) [content: Julian] → one chart slide, “Instrumental rate of Olmo 3 across training”: Alparslan et al.'s curve vs my re-run, no other text; their setup and my changes are in the notes → problem 1, the reason behind the behaviour (three readings of the drone: instrumental, role-play, instructions; the test-awareness card was removed at Julian's request, after I had answered in chat that test awareness mostly can't produce this behaviour; it stays on slide 2 as a separate difficulty; conflicting prompt instructions) → chart slide “Shutdown scenarios: written replies vs multiple choice” (judges' action reading vs multiple choice, opposite paths; judges' size disagreement in the notes; “training changes many things” dropped) → takeaway and what a better test would need. A first 15-slide version (~12-15 min) was cut down; its extra material (settings table, measurement noise, MC chart, better-test table) is described in the LOG. Audience assumed: BlueDot cohort / Demo Day [assumed].

Numbers were re-read from `reports/data/final_writeup/` when the slides were built [verified 26-12-14, per number in the LOG]; a few statements of the first version came from the paper's prose instead, and those slides were later cut.

**Open (dropped with the deletion):** `[arXiv link]` placeholder on the last slide; whether the GitHub repo is public; the fresh-reader AI-tell and self-contained checks (best after Julian's own edit); no rendered preview was possible (no Playwright on this machine), slide fit estimated by hand.

- LOG: `convos/julian/26-12-14_presentation_deck_LOG.md`
- See also: `convos/julian/26-11-30_final_writeup_SUMMARY.md` — the write-up whose content the deck presents (`reports/rlvr_ic_critique.typ`).
- See also: `convos/julian/26-12-11_publishing_venues_SUMMARY.md` — BlueDot Demo Day is one of the listed outlets.
