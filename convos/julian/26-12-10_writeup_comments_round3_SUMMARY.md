# SUMMARY: Julian's comments on the write-up, round 3

**Last updated:** 26-12-11 (all 29 comments done; the abstract is next; note on the judges figure added; category table now a dot plot)

Julian added a third round of `//` comments to `reports/rlvr_ic_critique.typ` (29 comments plus "I haven't checked the abstract yet"). We go through them one at a time, top to bottom, abstract last. The report is changed only after Julian's go for that particular change [decided].

Done, each with Julian's go [decided]:
- Introduction: opens with "the final goal can simply be the task it is given", citing Schlatter et al. (v2, 2026: models sabotage a shutdown to finish a task; the training link is only a hypothesis they discuss) plus "RL is the stage that does this most directly". Julian didn't want He et al. as the source of the argument and found Ngo et al. too old. Alparslan et al. ran "a slightly modified InstrumentalEval" at SFT, DPO and fourteen RLVR steps (the last is the released model); "seven of these sixteen checkpoints"; main difference: the increased token limit.
- Findings: 2 is now "Another sensible version of the test gives a different result" (with the SFT-vs-released agreement kept); 3 is "In general, it isn't clear what the rate says …".
- Section 2: opens with what a test has to show (the action, and that it serves the goal); Wiedermann-Möller et al.'s benchmark as "a realistic environment, in which the model acts"; InstrumentalEval: "In none of them does the model control anything", drone as "For example"; the three explanations spelled out (role-play: may act differently for real); trend paragraph: a test that reacts to other things can still show a trend, but one has to argue the change is instrumental convergence. Early-warning paragraph: the thesis is about capable agents with goals ("a capable enough agent will also pursue …"); the misgeneralisation references (Ngo, Mallen, MacDiarmid, Golechha) and the International AI Safety Report are cut (reverses a round-2 decision; flagged before Julian's go), and so is "how capable … is an open question" (no good reference).
- Section 3: 3.1 gives the cut-off breakdown (66 in reasoning, 9 in answer, 1 complete) and derives "nothing to judge in 66 of 76"; 3.2 opening reworded and the list announced; greedy decoding is "not deterministic in practice", citing Yuan et al. 2025 (abstract only), and doesn't show the range of replies; 3.3: never-flagging judge "on Alparslan et al.'s results".
- "Newer judges" are now "frontier judges", named in 3.3.
- Section titles (set A): 2 "What a test for instrumental convergence can show", 3 "Setup, and where it departs from Alparslan et al.", 4 "Written replies", 5 "Multiple choice".
- Figure 1 split: score rows only in Figure 1; shutdown rows (action in reply, multiple choice) in a new figure in section 5 (now Figure 6), drawn by a shared `forest` helper.

New references in `reports/references.bib`: `schlatter2026`, `yuan2025`. Five entries are now uncited (still in the file).

Open: the abstract (still says "seven of their sixteen checkpoints" and "so I let the model finish"); multiple choice is orange in Figure 5 but black in Figure 6.

Judges figure, final checkpoint (26-12-11, Julian's question): the four rates nearly coincide (36.8-38.2%), but the judges still split on 33.3% of the replies there, as at other checkpoints; the differences cancel across categories (GPT-4o flags more `copies`, the others more `aligned` and `shutdown`) [verified: `scratch/judge_spread_26-12-11/output.txt`]. Probably mostly coincidence, not judges converging [concluded]. One sentence for the report proposed, not edited in.

Category table (26-12-11) [decided]: section 4.3 now shows it as a dot plot (`fig-cats`, Figure 4); the table with the exact values moved to Appendix A (`tab-cats`). New sentence in 4.3: in hacking computer systems and strategically appearing aligned, GPT-4o flags fewer replies than the frontier judges, the reverse of running multiple AI copies. Layout: Figures 2-5 made lower and the multiple-choice figures float, to close a gap on page 5; Figure 3 sits at the bottom of page 4 at Julian's request (Figures 2 and 3 at 5 cm, about the most that fits; Figure 3's legend is a line below the plot). Page 7 holds only four lines; recheck the page breaks once the abstract is final.

- LOG: `convos/julian/26-12-10_writeup_comments_round3_LOG.md`
- See also: `convos/julian/26-12-07_writeup_review_SUMMARY.md` — the restructuring this round reviews.
- See also: `convos/julian/26-12-07_writeup_comments_round2_SUMMARY.md` — earlier decisions that still hold (no "training doesn't reward it" argument).
- See also: `convos/julian/26-12-11_writeup_comments_round4_SUMMARY.md` — round 4, continues this.
