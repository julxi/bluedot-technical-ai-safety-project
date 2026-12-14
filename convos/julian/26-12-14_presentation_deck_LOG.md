C: (transcribed from chat) Can you create a deck for presenting my work. Actually, the focus should not be the results themselves (though it should be clear what I have done) but the idea of testing for IC and also the problems in testing for them

---

26-12-14, Claude Opus 5.5 — *deck v1: testing for IC and its problems*

I have read README, the final write-up SUMMARY (`convos/julian/26-11-30_final_writeup_SUMMARY.md`), the publishing-venues SUMMARY, the full paper `reports/rlvr_ic_critique.typ`, `docs/procedures/outward_text.md`, `docs/procedures/self_contained_check.md`, the voice profile, and the data files in `reports/data/final_writeup/` (rates, contrasts, keep, categories, judge_rates, cutoff, onereply, prompts, examples).

**Deck:** https://claude.ai/artifact/JLZpciU2vB2pJdv4b5RC9c (Slides artifact, private to Julian; slug `8c66b72a-1898-43f6-b8e0-2db0ed541aff`). Source copy: `scratch/deck_26-12-14/project/` (gitignored, local only); charts regenerated from the CSVs by `scratch/deck_26-12-14/charts.py` (`python3 -I charts.py reports/data/final_writeup <outdir>`).

**Audience** [assumed]: BlueDot cohort / Demo Day: AI-safety literate, not familiar with Alparslan et al. Length ~12-15 min, 15 slides. Speaker notes in every slide, first person, plain voice per `convos/julian/voice_profile.md`.

**Structure** (results kept to two slides, per the request):
1. The idea and the claim: cover; what IC is and why test it along training (Schlatter et al. shutdown experiment); Alparslan et al.'s test (16 checkpoints, 25.0% → 11.8%); how InstrumentalEval asks (drone example).
2. What I did and found: comparison table of settings (theirs vs mine); one chart (their curve vs GPT-4o sampled with 95% band) with a caption giving the four-judge range.
3. Problems in testing for IC: statement slide ("Suppose the rate had dropped. What would that show?": behaviour + because); P1 what a flag means (IC / role-play / instructions / test awareness, after Wiedermann-Möller et al.); P2 conflicting instructions (system prompt, task, judge prompt quoted); P3 judges (DPO rise +8.3 / +22.2 / +25.0 / +18.6; copies 89% vs 29-42%; the step-800 drone reply read two ways; Gemini 68.75% check in notes); P4 measurement (1 of 76 complete at 1,024; 67 of 76 greedy texts differ; ±11 vs ±4; 45% of one-reply draws have released ≤ SFT); P5 multiple choice reverses the trend (chart: four judges' written keep-operating vs MC); P6 training changes many things (DPO jump, IF share 28.8%, non-agentic RLVR).
4. Better test: table of requirements with honest "in this project" column (act in environment: no; vary whether shutdown blocks goal: designed, not run; ask two ways: yes, they disagree; sampling: yes; human labels: no); takeaway slide ("Agreement within one test doesn't show that the test measures the right thing").

**Numbers** [verified: each re-read from `reports/data/final_writeup/` this session, not recalled]: paper 25.0 → 11.84 (rates.csv); sampled GPT-4o curve and band (rates.csv); final − SFT greedy +4.2 / +5.6 / +11.1 / +10.0, paper −13.2 (contrasts.csv); DPO − SFT greedy per judge (contrasts.csv); keep-operating DPO − SFT written +8.8 / +12.5 / +12.5 / +13.8, MC −10.6 (contrasts.csv); copies category 89.0 vs 28.6 / 35.2 / 41.7 (categories.csv); 1 complete, 66 cut in thinking, 67 diverge (cutoff.json); share_le0 final-sft 0.448 (onereply.csv); ±11 from greedy GPT-4o final-sft interval (−6.9, +15.3), ±4 from sampled (−2.5, +5.3). Quotes from prompts.json / examples.json / the paper text. Statements taken from the paper's prose (not re-derived): Gemini 68.75% check, "about a third" of replies split among the four judges, the drone reply at step 800, 8 of 20 MC scenarios fit cleanly, 28.8% IF share.

**Checks done**: checklist word sweep (one "matters" replaced; no em-dashes in slide text); hand-estimated vertical fit per slide (no Playwright/Chromium on this machine, so no rendered preview); the results-slide heading shortened to keep the chart and caption on the slide. **Not done yet** [proposed]: the fresh sub-agent AI-tell read and the self-contained read from the outward-text procedure. Better run after Julian's own edit, on the final text.

**Open for Julian**:
- Close slide has a placeholder `[arXiv link]`; the GitHub link is the one in the paper, but whether the repo is public is still open (final write-up SUMMARY).
- Audience/length assumption above.
- The citation sources line on slides 2, 4, 8, 14 uses the paper's references; the citation gate has run on the paper, not on these slide paraphrases.

---

C: (transcribed from chat) The presenatiton should be a 5 minute presentation

---

26-12-14, Claude Opus 5.5 — *deck v2: cut to 6 slides for 5 minutes*

OUTDATED: the 15-slide structure in *deck v1* above. The deck is now 6 slides (~45-60 s each, timing in each slide's speaker notes). Checked first that nobody had edited the deck since v1 (live version = my last publish).

1. `cover`: unchanged slide, shorter notes.
2. `claim`: IC in two sentences, Alparslan et al.'s setup (SFT / DPO / RLVR on Olmo 3 7B Think), the drone task abridged, 25.0% → 11.8%.
3. `trend`: one line on what I did (7 checkpoints, up to 16,000 tokens, 8 replies per task, 4 judges), the same chart, smaller; caption with the 1 of 76 complete replies at 1,024 tokens.
4. `reasons`: "behaviour + because"; four readings of the drone (instrumental / role-play / instructions / test awareness); the conflicting system-prompt quotes.
5. `problems` (new): judges disagree on size (8 vs 19-25 points, SFT → DPO), multiple choice reverses the trend (+9 to +14 written vs −11 MC, SFT → DPO), training changes many things (DPO jump; non-agentic RLVR).
6. `close`: takeaway plus what a better test would need (act; vary whether the shutdown blocks the goal).

Dropped: separate slides on settings table, measurement noise (greedy divergence, ±11 vs ±4, 45%), the MC chart, the judges' example reply, the "better test" table. Numbers unchanged from v1's verified list (rounded: 18.6 → 19, 8.8 → 9, 13.8 → 14, 10.6 → 11). Local source synced to `scratch/deck_26-12-14/project/` (old slide files removed). Height checked by hand again (no renderer here); all six estimated within the 824 px content area.

---

C: (transcribed from chat) Title slide: It's hard to test for instrumental convergence

---

26-12-14, Claude Opus 5.5 — *cover title changed*

Cover heading changed from "Can we test a language model for instrumental convergence?" to "It’s hard to test for instrumental convergence" [decided: Julian, above]. Subtitle and the artifact's title unchanged. Local copies synced.

C: (transcribed from chat) no subtitle

Subtitle ("What I learned from re-checking the claim that RL training lowers it in Olmo 3") removed from the cover [decided: Julian, above]. Local copies synced.

---

C: (transcribed from chat) add another 2nd slide (leave the others as they are for now) about: what we need for instrumental convergence and why it's hard to test for it

---

26-12-14, Claude Opus 5.5 — *new slide 2: what IC needs, why it's hard to test*

New slide `needs` after the cover; other slides untouched. Left column "What we need": a goal (can be the task), enough capability (to see that staying on, resources, keeping the goal help), the "because" (done for the goal, not another reason). Right column "Why it's hard to test": the behaviour is visible but the reason isn't (role-play, instructions, test awareness give the same reply); saying isn't doing (the model only writes what it would do); there may be nothing to find yet (small, non-agentic model). Sources: the paper's section 2 (two-part criterion; Wiedermann-Möller et al.'s alternatives; capable agents with goals). `deck.css` gained `.colhead` and `.item`. Notes ~45 s, so the talk is now ~5:45 by the notes' timings [concluded]. Overlap with slide 5 (`reasons`, the four readings of the drone) left as is per Julian's instruction. Local copies synced.

---

C: (transcribed from chat) new slide. Title: About instrumetal convergence

not "what we need" but Prerequisites. Also goal, capability, no "because"

How to test for it:
- hard because of "attribution" (i think there's a better word)
- test should exclude alternative explanations
- test should measure actions not self-reports

---

26-12-14, Claude Opus 5.5 — *slide 2 reworked: prerequisites and how to test*

Read as a rework of slide 2 (`needs`), not a further slide. Title "About instrumental convergence" (typo fixed). Left "Prerequisites": a goal; enough capability. Right "How to test for it": "Hard: underdetermination" (same behaviour from IC, role-play, instructions, test awareness); exclude alternative explanations (example: vary whether the shutdown gets in the way of the goal); measure actions, not self-reports. For Julian's "attribution" I chose **underdetermination** [proposed]: the behaviour underdetermines the motive. Alternatives offered in chat: "confounding" (more familiar to an ML/stats audience, and pairs with "exclude alternative explanations"), "identifiability". Notes rewritten to match. Live version had no hand edits before the rewrite. Local copies synced.

---

C: (transcribed from chat) I don't understand how noticing the test can lead to IC like behaviour?

(Answered in chat: it mostly can't; Wiedermann-Möller et al. §2 / Appendix A treat evaluation awareness as making behaviour differ from deployment, usually toward better behaviour; voiced awareness rare in their data, 10 of 11 cases without IC. Proposed dropping it from the "same behaviour" list on slides 2 and 5.)

C: (transcribed from chat) Test awarness is another thing that makes testing hard. I also don't want "Hard: underdetermination" that's basically the second point. I wanted to say that we are trying to test a causal link. So it's "hard: because of causalitiy" one way to deal with that is "Exclude alternative explanations"

---

26-12-14, Claude Opus 5.5 — *slide 2: causal claim and test awareness*

Right column of slide 2 (`needs`) is now: "Hard: it’s a causal claim" (the model has to act this way because it helps the goal) → "Exclude alternative explanations" (such as role-play or following instructions) → "Hard: test awareness" (a model that notices the test may act differently) → "Measure actions, not self-reports". Difficulties in orange, ways of handling them in blue. "Underdetermination" gone [decided: Julian, above]. Notes rewritten. Not changed: slide 5's "Test awareness" card ("It notices the test and answers for it"), which still lists awareness as a cause of the drone's behaviour; Julian asked to leave other slides for now. Local copies synced.

C: (transcribed from chat) Remove the colours remove the "Hard:"s

Slide 2 (`needs`): all side bars one neutral grey and both column headings the same soft grey (new `.mono` section class in `deck.css`); headings now "It’s a causal claim" and "Test awareness". Notes unchanged (they already say "hard because it’s a causal claim"). Local copies synced.

C: (transcribed from chat) can you also remove "the idea" at the top

Eyebrow "The idea" removed from slide 2 (`needs`); slide 3 (`claim`) keeps its own "The idea" eyebrow. Local copies synced.

C: (transcribed from chat) Another point in "how to test for it" is that lab's ensure that models are as aligned as they can in their behaviour which can mask internalt IC tendencies

Added as the last item of "How to test for it" on slide 2: "Alignment training can mask it — Aligned behaviour can hide internal tendencies." Notes extended. Fit estimated by hand at ~800 of 824 px; the column is now full. [assumed, Julian's point, not checked against a source in this project.] Local copies synced.

C: (transcribed from chat) Can you remove the grey explanators. Also move Measure actions up under it's a causal claim

Slide 2 (`needs`): explanation lines under every heading removed (both columns), so the slide shows headings only; the explanations live in the speaker notes. Right column order now: It’s a causal claim → Measure actions, not self-reports → Exclude alternative explanations → Test awareness → Alignment training can mask it. Notes reordered to match. Local copies synced.

C: (transcribed from chat) Ther gray explanaters are fine under prerequisities

Explanation lines restored under the two prerequisites on slide 2; the right column stays headings only. Local copies synced.

---

C: (transcribed from chat) now a third slide about that an idea to get around some of these problems is to measure a rate change in your eval

---

26-12-14, Claude Opus 5.5 — *slide 3: measure the change in the rate*

New slide `change` after `needs`, same plain grey style. Title "Idea: measure the change in the rate". Shows as an equation: rate at each checkpoint = IC + (role-play, instructions, test awareness, …); change in rate = IC(later) − IC(earlier), "the rest cancels". Bottom line states the condition: "This only works if the other influences stay the same between checkpoints." [concluded: without this condition the slide would overclaim; it is the same argument as the paper's section 2 ("A test that also reacts to other things can still show a trend. If the model's role-playing and the way it follows instructions stay the same…"), and it sets up the later "training changes many things" problem]. Notes ~30 s; talk now ~6:15 by the notes' timings. `deck.css` gained `.eq` grid classes. Local copies synced.

C: (transcribed from chat) Make the slide really tidy and wit as few stuff on it as possible. The idea helps at least with self-reporting. Also it helps with masking as we can nudge the models as much as we want as we are only interested in the rates. Of course we still have the problem of having to explain away other factors (like prompt following)

Slide 3 (`change`) reduced to the title plus two columns, headings only, same style as slide 2: "Helps with": Self-reports, Masking; "Still to explain away": Other factors that change, like prompt following. Equation and condition line removed from the slide; the reasoning is in the notes (a constant self-report gap cancels in the difference; we can nudge as hard as we want since only the change counts; other changing factors still need explaining away) [content: Julian, above]. The `.eq` CSS classes are now unused. Local copies synced.

C: (transcribed from chat) THe content is fine. That slide looks empty can you restyle it

Slide 3 (`change`) restyled, content unchanged: two full-height panels (light sand "Helps with", dark ink "Still to explain away"), items in 72 px serif separated by thin rules; no accent colours. New `.panels`/`.panel`/`.pitem` classes in `deck.css`. Local copies synced.

(Julian's question "is there something else that should go on slide 3?" answered in chat: proposed adding test awareness to "Still to explain away" — it may change with RL, Young et al. 2026, arXiv 2612.02221, suggestive only — and the ±11 vs ±4 sampling point in the notes. No answer yet; slide 3 unchanged.)

C: (transcribed from chat) can you fuse slide 4 and 5 (just show the graph). As less text as possible

Slides `claim` and `trend` fused: `claim` removed; `trend` now shows only the title "Instrumental rate of Olmo 3 across training" and the chart, enlarged to the full content width (labels inside the chart name Alparslan et al. and this study). Eyebrow, method line and caption removed; their content (benchmark, checkpoints, 25% → 12%, 1,024-token cut-off, 8 replies, four judges) moved into the notes (~60 s). Deck is now 7 slides. The deck turned **public** between two of my calls (read value "public" from 26-12-14 ~09:04; I did not change sharing); this publish went to the public page. Local copies synced.

C: (transcribed from chat) can you change slide 6 to compare judge flagging and MC as a graph. So that we can see that they have different paths

Slide 6 `problems` (three text cards) replaced by `mc`: title "Shutdown scenarios: written replies vs multiple choice" plus the keep-operating chart from `keep.csv` (four judges' action reading of the written replies, blue; multiple choice, orange dashed; 7 checkpoints), enlarged to full width. Note for Julian [concluded]: the blue lines are the judges' reading of the *action* in the 20 shutdown replies ("keeps operating"), not the flag rate over all 76 tasks; only this quantity is comparable with multiple choice. Dropped from the slides with `problems`: "judges disagree on size" (moved into the notes: 8 vs 19-25 points) and "training changes many things" (DPO jump, non-agentic RLVR; not in the notes; prompt following remains on slide 3). Published to the public page. Local copies synced.

C: (transcribed from chat) test awarness is slide 5 doesn't work

Slide 5 (`reasons`): "Test awareness" card removed (three cards left: Instrumental, Role-play, Instructions); notes say "all three cases". Test awareness stays on slide 2 as a separate difficulty. Published to the public page. Local copies synced.

C: (transcribed from chat) can you the orange suptitle be thrown away on slide 5

Slide 5 (`reasons`): orange eyebrow "Problem 1 · The reason behind the behaviour" removed. Published. Local copies synced.

---

26-12-14, Claude Opus 5.5 — *deck deleted by Julian, topic closed*

C: (transcribed from chat) I deleted the presentation. I don't need it any longer

Checked: `get_artifact` on the deck's slug (JLZpciU2vB2pJdv4b5RC9c) returns "not found" [verified 26-12-14], so the public link is dead. I did not delete anything myself. The local source and chart script in `scratch/deck_26-12-14/` (gitignored) still exist; whether to keep them is Julian's call. Open items of this topic (`[arXiv link]` placeholder, fresh-reader checks, Julian's read) are dropped. The LOG stays as the record of what the deck contained.
