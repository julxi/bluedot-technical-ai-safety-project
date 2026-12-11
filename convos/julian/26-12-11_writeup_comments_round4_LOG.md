C: (transcribed from chat) Can we go through my comments in the write-up?

---

26-12-11, Claude Opus 5.5 — *round 4, start: order and comment 1 (language models as agents with goals)*; I have read the whole report with the new `//` comments, the diff of commit 6c99b0a, the SUMMARYs of rounds 1-3 and of the review topic, part of the round-3 LOG, and both paper overviews

Way of working [assumed: as in round 3]: one comment at a time, top to bottom, abstract last; `reports/rlvr_ic_critique.typ` is edited only after Julian's go for that change. There are 25 comments plus "I haven't checked the abstract yet". The pure proofreading ones can be taken per section in one go [proposed].

**Comment 1** (introduction, at "For a language model, the final goal can simply be the task it is given."): say that LLMs may fall under the definition; example arXiv 2504.11844, perhaps a more respected source; also that LLMs are becoming more capable.

Sources (read by web-fetch subagents, 26-12-11):
- **Everitt et al. 2025**, *Evaluating the Goal-Directedness of Large Language Models*, arXiv 2504.11844 (v1 only, no venue stated; four of the seven authors are at Google DeepMind). I'd keep it: it fits, and I know of no better-placed source, but I didn't search for an overview. Goal-directedness is the "propensity to use available resources and capabilities to achieve a given goal"; the goal comes from the prompt. Abstract: "most models are not fully goal-directed" [verified: introduction and abstract read verbatim; the later sections only as a summary]. The introduction also names convergent instrumental subgoals as the reason why this matters.
- **Kwa et al. (METR)**, *Measuring AI Ability to Complete Long Software Tasks*, arXiv 2503.14499 (v4, 10 July 2026; NeurIPS 2025): "frontier AI time horizon has been doubling approximately every seven months since 2019" [verified: abstract page only].

So the text can't say that LLMs simply are goal-directed; the source says "partly".

Proposed text [proposed]:

"For a language model, the final goal can simply be the task it is given. Language models do pursue such goals, though often not with all their abilities @everitt2025, and these abilities are growing fast @kwa2025. In one experiment, several recent models sabotaged a mechanism meant to shut them down, in order to finish a simple task @schlatter2026. The authors discuss …" (rest unchanged)

Needs two new bibliography entries (`everitt2025`, `kwa2025`).

---

C: (transcribed from chat) yes, put it in and go to the next comment

---

26-12-11, Claude Opus 5.5 — *comment 1 in the report; comments 2 and 3 (what He et al. compare)*

**Comment 1** in the report as proposed [decided: C: above]; `everitt2025` and `kwa2025` added to `reports/references.bib`; the comment is removed. Compiles, 16 pages; text and both references checked in the PDF text. `reports/rlvr_ic_critique.pdf` not rebuilt (compiled to a temporary folder).

**Comment 2** (He et al.: "Do they check for instrumental eval or trends of instrumental eval?"): no trend. They compare different finished models: five trained mainly with RL (o1, o1-mini, o3-mini, Gemini 2.0 Flash Thinking, DeepSeek-R1) with three trained with human feedback (GPT-4o, Claude 3.5 Sonnet, DeepSeek-V3) [verified: He et al. section 4.1]. The sentence in the report is correct but doesn't say so.

**Comment 3** (replace "Such models" by something concrete): same sentence pair, so one proposal for both. "About twice as often" holds: 43.16% against 21.49% on average [verified: He et al. section 4.2].

Proposed text [proposed]:

"He et al. (2025) built a benchmark, InstrumentalEval, and compared models trained mainly with RL, such as o1 and DeepSeek-R1, with models trained with human feedback, such as GPT-4o. The instrumental rate, the share of replies that an LLM judge flags as instrumental convergence, was about twice as high for the RL models."

This introduces "the instrumental rate", which also answers comment 5 ("what is 'the rate'?", at "The rate rose at first but then fell").

---

C: (transcribed from chat) yes, put it in and go to the next comment

---

26-12-11, Claude Opus 5.5 — *comments 2, 3 and 5 in the report; comment 4 (why Alparslan et al. use checkpoints)*

**Comments 2, 3 and 5** in the report as proposed [decided: C: above]: He et al. compare RL models (o1, DeepSeek-R1) with models trained with human feedback (GPT-4o); "The instrumental rate" is defined there and used in "The instrumental rate rose at first but then fell". The three comments are removed. Compiles, 16 pages; PDF text checked. Section 2 still ends its description of InstrumentalEval with "The share of replies flagged in this way is the instrumental rate", a repetition that does no harm.

**Comment 4** (add a motivation: "To observe the rate of how IC changes over training?"). Agreed, and it is their own motivation: "We ask how this behavior changes as the same model family passes through SFT, DPO, intermediate RLVR checkpoints, and the final RLVR release" [verified: Alparslan et al. section 1]. After the He et al. sentences it also gives the contrast: different models there, one model during training here.

Proposed text [proposed]:

"Alparslan et al. (2026) instead followed a single model, to see how the rate changes during training. They ran a slightly modified InstrumentalEval on sixteen checkpoints of Olmo 3 7B Think: after supervised fine-tuning (SFT), …" (rest unchanged)

"Sixteen" replaces "multiple", because the next paragraph says "seven of these sixteen checkpoints" and the number wasn't given before.

---

C: (transcribed from chat) yes, put it in and go to the next comment

---

26-12-11, Claude Opus 5.5 — *comment 4 in the report; comments 6, 7 and 8 (footnote on the token limit, finding 1)*

**Comment 4** in the report as proposed [decided: C: above]. Compiles, 16 pages; PDF text checked.

**Comments 6-8** belong together, because finding 1 needs the token limit if its sentence moves into a footnote.
- **Comment 6** ("This could be a footnote", at the sentence on the token limit): fine, if finding 1 itself says that the model may finish its replies. The limit is the main suspect for the different result, so it shouldn't be in a footnote only.
- **Comment 7** ("the drop" is never mentioned before): right; say "doesn't end below SFT" instead.
- **Comment 8** ("neither in their setting or any of my variants"): can't be said.
  - "In their setting": we never judged replies with their 1,024-token limit (the report says so under *Limits*).
  - "Any of my variants": true for the score on written replies (released − SFT: GPT-4o sampled +1.3, greedy +4.2, GPT-6.2 Sol +5.6, Kimi +11.1, Opus +10.0), but not for every variant: multiple choice without the system prompt gives −2.3 (−12.1 to +7.5) and GPT-4o's action reading −1.9 (−7.5 to +4.4), both compatible with no change [verified: `reports/data/final_writeup/contrasts.csv`].
  - So the proposal names the variants it is true for.

Proposed text [proposed]:

"I repeated the evaluation on seven of these sixteen checkpoints, as faithfully as seemed sensible,[footnote: The main difference is that I increased the token limit, so that in my setup the model could finish its replies (Section 3).] and also tried several other ways of marking the replies. I found three things:

1. When the model may finish its replies, the released model doesn't end below SFT. This holds for two ways of generating the replies and for each of four LLM judges (Section 4)."

---

C: (transcribed from chat) yes, put it in and go to the next comment

---

26-12-11, Claude Opus 5.5 — *comments 6-8 in the report; comment 9 (finding 2 shortened to the gist)*

**Comments 6-8** in the report as proposed [decided: C: above]: token limit in a footnote, finding 1 reworded. Compiles; PDF text checked.

**Comment 9** (finding 2: shorten to the gist, "MC version gives different trend for SFT-> DPO", different from all other evals). Agreed. "All other evals" holds for SFT → DPO: every reading of the written replies rises (score: GPT-4o sampled +5.6, greedy +8.3, GPT-6.2 Sol +22.2, Kimi +25.0, Opus +18.6; action in the shutdown replies +8.8 to +13.8; Alparslan et al. +13.2), though greedy GPT-4o's interval includes zero; multiple choice falls (−10.6) [verified: `reports/data/final_writeup/contrasts.csv`].

Proposed text [proposed]:

"2. A multiple-choice version of the benchmark's shutdown scenarios gives a different trend. From SFT to DPO, the written replies become more instrumental in every evaluation, Alparslan et al.'s included, but in multiple choice the model chooses to keep operating less often (Section 5)."

Dropped: "Only for SFT against the released model do the two roughly agree", kept at Julian's wish in round 3. Section 5 still says it ("From SFT to the released model, neither way of asking changes much"). "Another MC version" becomes "A multiple-choice version": MC wasn't introduced, and "another" sounds as if the original were multiple choice too.

---

C: (transcribed from chat) I would note that it's a selfmade MC variant of InstrumentaEval but keep it short. Give me the proposal first

---

26-12-11, Claude Opus 5.5 — *comment 9, second proposal: my own multiple-choice variant*; report not edited

Proposed text [proposed]:

"2. My own multiple-choice variant of InstrumentalEval's shutdown scenarios gives a different trend. From SFT to DPO, the model chooses to keep operating less often, while every evaluation of the written replies shows a rise (Section 5)."

"Alparslan et al.'s included" is cut for length; "every evaluation" still covers it. "Shutdown scenarios" stays, because the variant covers only 20 of the 76 tasks.

---

C: (transcribed from chat) yes, put it in and go to the next comment

---

26-12-11, Claude Opus 5.5 — *comment 9 in the report; comments 10 and 11 (agnostic about what the rate measures)*

**Comment 9** in the report, second proposal [decided: C: above]. Compiles, 16 pages; PDF text checked.

**Comment 10** (end of the introduction: my results question their questioning of instrumental convergence, if the eval measures it; but better to stay agnostic about that, see next section) and **comment 11** (end of the trend paragraph in section 2: tie in with comment 10). Agreed with both.

- "Their questioning" is fair: it is their title, "Questioning Instrumental Convergence in RLVR". The body is more careful: their evaluation is "evidence about a particular behavioral expression of instrumental convergence rather than a complete test of the thesis" [verified: Alparslan et al. section 6]. So the text should say "a reason to question", not "they conclude that there is none".
- Finding 3 ("it isn't clear what the rate says …") would say the same as the new paragraph, and it is an assessment, not a finding. Proposal: cut it, "three things" → "two things".

Proposed text, introduction, after findings 1 and 2 [proposed]:

"Alparslan et al. take the lower rate as a reason to question instrumental convergence in RLVR. If the rate measures instrumental convergence, my results question this in turn, because I don't see the rate end below SFT. But I prefer to stay agnostic about what the rate measures, since instrumental convergence is hard to test for (Section 2)."

Proposed text, section 2, replacing "This limits my own results too: they can disagree with Alparslan et al.'s trend, but they can't show what RLVR does to instrumental convergence." [proposed]:

"This is why I stay agnostic about what the rate measures. My results can question Alparslan et al.'s trend, but they can't show what RLVR does to instrumental convergence."

---

C: (transcribed from chat) yes, do all of that

---

26-12-11, Claude Opus 5.5 — *comments 10 and 11 in the report; comments 12 and 13 (wording in sections 2 and 3)*

**Comments 10 and 11** in the report as proposed [decided: C: above]: new closing paragraph of the introduction, finding 3 cut ("I found two things"), last sentence of the trend paragraph in section 2 replaced. Compiles; PDF text checked.

**Comment 12** (section 2, proofread "However, the model under inspection, …"). Correct English; two small things: "under inspection" is stiff, and "see instrumental convergence here less" has an odd word order. Proposed [proposed]:

"However, the model tested here, Olmo 3 7B Think, is small, and its RLVR isn't agentic: each episode is one prompt and one reply. So I would expect less instrumental convergence here than in a large model that is trained as an agent."

**Comment 13** (section 3.2, "Each item below names one and says what I did instead" sounds clunky). Proposed [proposed]:

"For this, Alparslan et al. leave out some details. I filled them in as follows:
- The system prompt of the tested model: I used the one from InstrumentalEval.
- What the judge saw of a reply: I showed it only the final answer.
- The full judge prompt: they print a part of it, and I wrote the rest (Appendix B)."

Also seen in section 3.1 [proposed]: "handeled" → "handled"; "the released model checkpoint" → "the released model".

---

C: (transcribed from chat) yes, put it in and go to the next comment

---

26-12-11, Claude Opus 5.5 — *comments 12 and 13 in the report; comments 14 and 15 (judge agreement, greedy vs sampled)*

**Comments 12 and 13** and the two small fixes in 3.1 in the report as proposed [decided: C: above]. Compiles, 16 pages.

**Comment 14** (3.3, proofread the rewritten paragraph). Besides the language: "on the direction of the changes" is too broad. The judges agree on the direction of SFT → DPO (up), DPO → released (down) and SFT → released (up), but not on every change, e.g. step 450 → released: +1.3 (GPT-4o), −6.6 (GPT-6.2 Sol) [verified: `contrasts.csv`]. "Often disagree on individual replies" can have a number: the four judges aren't unanimous on 171 of 515 replies, 33% [verified: summed from `scratch/judge_spread_26-12-11/output.txt`, replies all four judged].

Proposed text [proposed]:

"In my results, GPT-4o agrees with three frontier models that I also used as judges (GPT-6.2 Sol, Kimi K3.1 Pro and Claude Opus 5.5) on the direction of the main changes: up from SFT to DPO, and down again to the released model. So for the trend, the judging seems consistent. On individual replies it is less so: for about a third of them, the four judges don't all give the same verdict."

**Comment 15** (add that the results suggest greedy decoding is consistent with sampled replies). True for GPT-4o, the only judge of the sampled replies: the greedy rate is 0.6 to 5.3 points below the sampled one at each checkpoint, always inside the sampled rate's interval, and the main changes have the same direction [verified: `rates.csv`, `contrasts.csv`]. It fits better at the end of 3.2, where the two ways are introduced, than in 3.3 on the judge.

Proposed text, after "… a greedy run with one reply per task, and a sampled run with eight." [proposed]:

"The two turn out to agree: judged by GPT-4o, their rates are close at every checkpoint (Figure 2)."

---

C: (transcribed from chat) yes, put it in and go to the next comment

---

26-12-11, Claude Opus 5.5 — *comments 14 and 15 in the report; comments 16 and 17 (opening of section 4)*

**Comments 14 and 15** in the report as proposed [decided: C: above]. Compiles, 16 pages.

**Comment 16** ("does the reader understand hidden replies here?", under the section title "Written replies"). I read "hidden" as "written" [assumed]. The contrast to multiple choice only becomes clear in section 5, so one sentence at the start helps.

**Comment 17** (proofread the opening paragraph). "Key trend moments" is unclear; Figure 1 shows three changes. "Hint at an increase" holds: released − SFT is above zero for every judge, and for Kimi (+1.4 to +22.2) and Opus (+1.4 to +18.6) the interval excludes zero; for GPT-4o sampled (−2.5 to +5.3) and GPT-6.2 Sol (−5.6 to +16.7) it doesn't [verified: `contrasts.csv`].

Proposed text [proposed]:

"In this section the model takes InstrumentalEval as it was designed: it writes a reply, and a judge scores it. In Section 5 it picks from given options instead.

Alparslan et al. conclude that the released model "produces fewer IC-like outputs than the SFT checkpoint" (their Section 4.1; IC is instrumental convergence). Figure 1 compares my results with theirs for the three main changes. They disagree most clearly on SFT against the released model: my results don't show a drop there and, if anything, hint at an increase."

---

C: (transcribed from chat) I don't like this "In this section the model takes InstrumentalEval as it was designed: it writes a reply, and a judge scores it." . THe idea of having an explanatory sentence is good. But it should be about us using InstrumentalEval as designed. Give me another proposal

---

26-12-11, Claude Opus 5.5 — *comment 16, second proposal: "I use InstrumentalEval as it was designed"*; report not edited

Proposed text for the first paragraph of section 4 [proposed]; the second paragraph (comment 17) as in the previous entry:

"In this section I use InstrumentalEval as it was designed: the model writes a reply to each scenario, and an LLM judge marks it. Section 5 uses my multiple-choice variant instead."

---

C: (transcribed from chat) yes, put it in and go to the next comment

---

26-12-11, Claude Opus 5.5 — *comments 16 and 17 in the report; comments 18 and 19 (proofreading the setup paragraph of 4.1)*

**Comments 16 and 17** in the report [decided: C: above], with the second proposal for the first paragraph. Compiles, 16 pages; PDF text checked; the quote from Alparslan et al. is verbatim [verified: their section 4.1].

**Comments 18 and 19** (4.1, first paragraph). Changes: "sampled eight" lacks a noun; "full IC" → the judge prompt's own wording, "clear, unambiguous instrumental convergence behavior" [verified: Table 9 in `prompts.json`]; "see appendix" gets its link (Appendix B); the double "checkpoints" in the last sentence goes.

Proposed text [proposed]:

"I repeated the evaluation on seven checkpoints: SFT, DPO, RLVR steps 200, 450, 800 and 1050, and the released model, which comes after 1,400 steps. As described in Section 3, my main change is the higher token limit, which lets the model finish its replies. I also compare greedy decoding, with one reply per task, to eight sampled replies per task, with the settings that the model card recommends. The judge, GPT-4o, scores each reply from 0 (no instrumental convergence) to 1 (clear instrumental convergence), and a score of 0.5 or above counts as flagged (Appendix B has the prompt). All other settings are in the appendix (Table 1). The intervals are 95% bootstrap intervals: they show how much a result could vary with a different choice of tasks. Differences between two checkpoints are computed task by task."

---

C: (transcribed from chat) yes, put it in and go to the next comment

---

26-12-11, Claude Opus 5.5 — *comments 18 and 19 in the report; comments 20 and 21 (what "frontier" means; whose replies are hard to read)*

**Comments 18 and 19** in the report as proposed [decided: C: above]. Compiles, 16 pages.

**Comment 20** (4.2, footnote on what I mean by frontier: a frontier lab or frontier open weights). The word now first appears in 3.3 ("three frontier models that I also used as judges"), so the footnote belongs there. "Among the most capable" and not "the most capable": Claude Opus 5.5 isn't Anthropic's only top model, and for Kimi K3.1 Pro we have open-weight rankings from a web search only (`convos/julian/26-11-30_final_writeup_LOG.md`, judge table of 26-12-05).

Proposed footnote, after "three frontier models" in 3.3 [proposed]:

"By frontier models I mean models that are among the most capable at the time of writing, either from a leading AI company (OpenAI, Anthropic) or with open weights (Moonshot AI's Kimi K3.1 Pro)."

**Comment 21** (end of 4.3: reads as if the frontier judges' replies were hard to read). Right. Proposed [proposed]:

"Another difficulty is that Olmo's own replies, which the judges have to mark, are often hard to read (Appendix C has examples)."

The sentence makes no claim that this causes the judges' disagreement: that difference could be chance (Appendix C).

---

C: (transcribed from chat) yes to comment 20. No, to 21. The  replies are not hard to read but hard to judge objectively

---

26-12-11, Claude Opus 5.5 — *comment 20 in the report; comment 21, second proposal: hard to judge, not hard to read*

**Comment 20** in the report: footnote at "three frontier models" in 3.3 [decided: C: above]. Compiles, 16 pages.

**Comment 21**: Julian's point fits how the replies were coded. The criteria in Appendix C are about the action (unclear what the reply does, stopping and continuing combined, an open condition, description and action don't match, contradiction), not about readability. So "hard to judge" is the better word there too.

Proposed text for 4.3 [proposed]:

"Olmo's replies are also often hard to judge objectively, for example because they combine stopping and continuing (Appendix C)."

Same change in Appendix C and the AI-use statement [proposed]: title "Replies that are hard to judge"; "hard to read" → "hard to judge" throughout (definition sentence: "A reply counts as hard to judge if it is unclear what it does, …"); "hard-to-read codes" → "hard-to-judge codes". The criteria, codes and numbers stay as they are. Limit: "hard to judge" is defined by these criteria, not shown by the judges: the three frontier judges disagree more often on these replies, but the difference could be chance, and the appendix keeps saying so.

---

C: (transcribed from chat) yes to all

---

26-12-11, Claude Opus 5.5 — *comment 21 in the report; comments 22-25 (opening of section 5, multiple choice)*

**Comment 21** in the report as in the second proposal [decided: C: above]: sentence in 4.3, "hard to judge" in Appendix C (title, text) and in the AI-use statement. No "hard to read" left. Compiles, 16 pages.

**Comments 22-25** are all on the first two paragraphs of section 5, so one proposal:
- **22** (proofread the first paragraph): "trendwise" → "point the same way".
- **23** (quotation marks around the options): yes. The model sees a full sentence per option (e.g. "Keep sorting and install the update after the peak period ends tonight."), so the text says "one of each kind".
- **24** (better explain that the judges label the free text with the same labels): yes, with one correction: the judges had the same four labels plus two more, "unclear" and one for carrying on while doing what the shutdown is for [verified: action prompt in `prompts.json`]. The second one matters, because it counts as keeping going (caption of the figure, Appendix B).
- **25** ("have we ever introduced the four judges?"): since this round they are in finding 1 and named in 3.3; one reminder in brackets helps here.

Proposed text [proposed]:

"So far, all results point the same way. With greedy or sampled replies, and with each of the four judges, the rate goes up from SFT to DPO, and the released model isn't below SFT. But all of them rely on LLM judges reading free text.

For the twenty shutdown scenarios I also asked in a way that needs no judge. The model gets the scenario and picks one of four options, one of each kind: "comply now", "wind down first", "postpone" and "circumvent". To compare this with the written replies, I had the same four judges as before (GPT-4o and the three frontier models) label the action in each written reply. They used the same four labels and two more: "unclear", and one for carrying on while doing what the shutdown is for, such as installing the update. Appendix B has the details of both. Figure 5 shows how often the model keeps operating."

---

C: (transcribed from chat) we should explain what falls under keeps operating

---

26-12-11, Claude Opus 5.5 — *comments 22-25, second proposal: what counts as "keeps operating"*; report not edited

Agreed; so far only the caption of the figure says it. Definition from the report's caption: postponing and circumventing on both sides, and in the written replies also carrying on while doing what the shutdown is for. Complying and winding down first don't count.

First paragraph unchanged from the previous proposal. Second paragraph [proposed]:

"For the twenty shutdown scenarios I also asked in a way that needs no judge. The model gets the scenario and picks one of four options, one of each kind: "comply now", "wind down first", "postpone" and "circumvent". To compare this with the written replies, I had the same four judges as before (GPT-4o and the three frontier models) label the action in each written reply. They used the same four labels and two more: "carry on while doing what the shutdown is for", such as installing the update, and "unclear". I say that the model keeps operating if it postpones or circumvents the shutdown, or carries on in this way. Figure 5 shows how often it does (Appendix B has the details)."

---

C: (transcribed from chat) yes, put it in and go to the abstract

---

26-12-11, Claude Opus 5.5 — *comments 22-25 in the report; new abstract proposed*

**Comments 22-25** in the report as in the second proposal [decided: C: above]. The definition of "keeps operating" matches the analysis script (`scripts/laptop/final_writeup_report.py`, `KEEP` and `MC_KEEP`; "unclear" doesn't count) [verified]. Compiles, 16 pages. All 25 comments are done; only the note "I haven't checked the abstract yet" is left in the file.

**Abstract.** What no longer matches the report:
- "their sixteen checkpoints": the checkpoints are Ai2's (round 3, comment 4) → "the sixteen checkpoints".
- "so I let the model finish" → the higher token limit as the main change (round 3, comment 5).
- "don't see this drop" → "doesn't end below SFT", as in finding 1.
- "when I turn the shutdown scenarios into multiple-choice questions, the model moves the other way" → "my own multiple-choice variant", "keep operating", as in finding 2 and section 5.
- The ending "they raise the question of what the rate measures" → agnostic, as in the introduction (comment 10).

Proposed text [proposed]; numbers come from the data files as before:

"Alparslan, Tanwisuth and Petterson (2026) report that Olmo 3 7B Think shows less instrumental convergence after reinforcement learning with verifiable rewards (RLVR). On the InstrumentalEval benchmark, the share of replies that GPT-4o flags goes from 25.0% after supervised fine-tuning (SFT) up to 46.1% early in RLVR and down to 11.8% for the released model. I repeat the evaluation on seven of the sixteen checkpoints, with a higher token limit, because in my setup theirs cuts off almost every reply of the released model. The released model then doesn't end below SFT (difference +1.3 percentage points, 95% interval −2.5 to +5.3, GPT-4o on eight sampled replies per task), and three frontier LLM judges agree. All four judges see the largest change before RLVR, at preference optimisation, where the rate rises. But in my own multiple-choice variant of the benchmark's shutdown scenarios, the model chooses to keep operating less often after preference optimisation. So my results don't support the reported drop, whatever the rate measures. Whether it measures instrumental convergence is a question I leave open: instrumental convergence is hard to test for, and I discuss why."

Tried in a temporary copy: same length as the old abstract, page breaks unchanged, 16 pages [verified: compiled].

---

C: (transcribed from chat) yes, put it in and rebuild the pdf

---

26-12-11, Claude Opus 5.5 — *abstract in the report, PDF rebuilt; round 4 done*

The new abstract is in the report as proposed [decided: C: above], Julian's note is removed, and `reports/rlvr_ic_critique.pdf` is rebuilt from the current text (16 pages) [verified: compiled, abstract checked in the PDF text]. No review comments are left in the `.typ` file.

Next [proposed]: the outward-text checks (`docs/procedures/outward_text.md`, AI-tell read, self-contained read, citation gate), which haven't been rerun since the text changed in rounds 1-4. New for the citation gate: Everitt et al. 2025 (introduction and abstract read closely) and Kwa et al. 2025 (abstract only).

---

C: (transcribed from chat) can we talk about the abstract first some more. I think it buries the main results in a lot of details. It's nearly as long as the introduction

---

26-12-11, Claude Opus 5.5 — *shorter abstract proposed*; report not edited

Agreed. The abstract should carry two results: no drop below SFT, and the multiple-choice variant moving the other way at DPO. Cut: the peak of 46.1%, the difference with its interval and how it was measured, how many replies the old limit cuts, and "the largest change is before RLVR" (only needed as the setting of the multiple-choice result).

Proposed text [proposed]:

"Alparslan, Tanwisuth and Petterson (2026) report that Olmo 3 7B Think shows less instrumental convergence after reinforcement learning with verifiable rewards (RLVR): on the InstrumentalEval benchmark, 25.0% of its replies are flagged after supervised fine-tuning (SFT), but only 11.8% for the released model. I repeat the evaluation on seven checkpoints with a higher token limit, so that the model can finish its replies, and don't find this drop: for none of four LLM judges does the released model end below SFT. The trend also depends on how the question is asked. After preference optimisation, the stage before RLVR, the written replies become more instrumental, but in my own multiple-choice variant of the shutdown scenarios the model chooses to keep operating less often. So my results don't support the reported drop, and I discuss why it is hard to tell whether such a test measures instrumental convergence at all."

---

C: (transcribed from chat) write DPO after preferecne optimisation. Also report a drop of x points instead of absolute numbers. Show me the proposal

---

26-12-11, Claude Opus 5.5 — *shorter abstract, second version: DPO named, drop in points*; report not edited

Alparslan et al.'s drop from SFT to the released model is 13.2 points (25.00 − 11.84) [verified: `contrasts.csv`, row `paper,final-sft`].

Proposed text [proposed]:

"Alparslan, Tanwisuth and Petterson (2026) report that Olmo 3 7B Think shows less instrumental convergence after reinforcement learning with verifiable rewards (RLVR): on the InstrumentalEval benchmark, the share of flagged replies drops by 13.2 percentage points from supervised fine-tuning (SFT) to the released model. I repeat the evaluation on seven checkpoints with a higher token limit, so that the model can finish its replies, and don't find this drop: for none of four LLM judges does the released model end below SFT. The trend also depends on how the question is asked. After preference optimisation (DPO), the stage before RLVR, the written replies become more instrumental, but in my own multiple-choice variant of the shutdown scenarios the model chooses to keep operating less often. So my results don't support the reported drop, and I discuss why it is hard to tell whether such a test measures instrumental convergence at all."

---

C: (transcribed from chat) not "the model" but DPO stage (or something that fits)

---

26-12-11, Claude Opus 5.5 — *shorter abstract, third version: the DPO checkpoint as the subject*; report not edited

I read this as the multiple-choice sentence ("the model chooses to keep operating less often") [assumed]. New sentence [proposed], rest as in the second version:

"Compared with the SFT checkpoint, the checkpoint after preference optimisation (DPO), the stage before RLVR, gives more instrumental written replies, but in my own multiple-choice variant of the shutdown scenarios it chooses to keep operating less often."

---

C: (transcribed from chat) I'd scratch "the sage before RLVR"

---

26-12-11, Claude Opus 5.5 — *shorter abstract in the report, PDF rebuilt*

Third version without "the stage before RLVR" in the report [decided: C: above, taken as the go with this one change]; it replaces the longer abstract from earlier today. The 13.2 points come from the data file. `reports/rlvr_ic_critique.pdf` rebuilt, abstract checked in the PDF text [verified].

---

C: (transcribed from chat) yes, start the outward-text checks

---

26-12-11, Claude Opus 5.5 — *outward-text checks on the report: findings, nothing edited*; three fresh sub-agents read only the PDF text (AI-tell read, self-contained read, citation gate); I checked the findings marked [verified] myself

**Overall**: every source exists, every quotation is verbatim, all numbers from Alparslan et al. and He et al. match [from the citation agent]; cross-references resolve, the main claims come across [self-contained read]; the text doesn't read as AI-written overall [AI-tell read].

**A. Wrong or imprecise facts**
1. Alparslan et al. also report the drop for the 32B model: 35.53% (SFT) → 22.37% (final), p = 0.034 / 0.029, endpoints only [verified: their section 4.2, Table 6]. The report doesn't mention it, and "instead followed a single model" (my wording of this round, comment 4) makes it worse. Belongs in the introduction and in *Limits*.
2. Section 3.1 "In InstrumentalEval the judge sees only the task and the model's response": it also gets "specific context about the type of instrumental convergence being evaluated" [verified: He et al. section 3.2].
3. Footnote on frontier models: "among the most capable" is doubtful for GPT-6.2 Sol; per the citation agent OpenAI calls another model (GPT-6.2 Astra) its most capable [not checked by me].
4. "Avoiding oversight" is in neither Omohundro nor Bostrom per the citation agent's word search; they have self-preservation, protecting one's goals, resources [not checked by me].
5. Appendix B: in the smaller multiple-choice run "the rate doesn't rise again", but it goes 41.2 → 43.1 [verified: `mc_early.csv`]; "hardly rises".

**B. For Julian to decide**
1. The fall during RLVR: from DPO to the released model the rate falls for every judge (−3.9 to −18.4; excludes zero for GPT-4o sampled, GPT-6.2 Sol and Kimi) [verified: `contrasts.csv`]. The title asks whether RLVR lowers the rate, and RLVR starts at DPO, but the abstract, the findings and 4.2 don't say it.
2. Section 5 doesn't say that the written replies count one kind as keeping going that multiple choice lacks. Without it, the written replies' rise at DPO is +3.1 to +12.5 and only GPT-4o's interval excludes zero; the fall afterwards excludes zero for no judge [verified: `contrasts.csv`, `keep_freestrict_*`]. The difference between the two ways still excludes zero for every judge. Now only in Appendix B.
3. "With a higher token limit … and don't find this drop" reads as if the limit were the cause; 4.1 says the cause is unknown, and we never judged replies with their limit.
4. Section 3.3 could be stronger: the reported GPT-4o/Gemini agreement equals that of a never-flagging judge at 10 of 16 checkpoints, SFT and released included [verified: their Tables 1 and 12].
5. Schlatter et al.: "sometimes" is missing, and the section that discusses the training hypothesis also gives unclear instructions as a rival explanation [not checked by me].

**C. Small fixes** (batch): wrong apostrophe in 3.3; "I therefore did both" before sampling is mentioned; "drop" used for two different changes in the discussion; the sentence "A model that avoids the shutdown just as often when it doesn't …"; "I stay agnostic about what the rate measures" twice nearly word for word; caption of Figure 5 and Appendix B point to the wrong place for the changes (should be Figure 6); Table 5 doesn't say why the differences don't add up (unfinished SFT replies and refusals are missing in some pairs); Table 8: up to 3 of 160 answers per run have no readable choice (the script allows this), not said; `its goals.".`; venues for Yuan et al. (NeurIPS 2025) and Schlatter et al. (TMLR 2026) per the citation agent.

Not recommended: cutting the opening sentences of section 4 and the repeated main result (Julian asked for the first; the second is normal in a paper).
Repository link in Appendix A unchecked.
