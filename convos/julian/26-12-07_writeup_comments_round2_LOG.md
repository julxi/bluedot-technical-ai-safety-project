C: (transcribed from chat) (new convo) I added a bunch of comments to the writeup. Can we go through them together. Discuss them and then move to the next one

---

26-12-07, Claude Opus 5.5 — *round 2, start: the introduction's first paragraph*; I have read the whole report, the LOG of round 1, He et al.'s abstract and introduction, and the overviews of both papers

`reports/rlvr_ic_critique.typ` has 40 new `//` comments (plus the two notes "I haven't checked … yet"). Order: top to bottom, comments on the same paragraph together; abstract and list of findings last, since they depend on the rest. Nothing in the report is changed yet.

Item 1, seven comments on the first paragraph of the introduction. Proposed text [proposed]:

"Instrumental convergence is the idea that, whatever its final goal, a capable agent will tend to pursue the same intermediate goals, such as staying able to act, getting resources or avoiding oversight, because these help with almost any goal (Omohundro, 2008; Bostrom, 2012). Whether this holds for today's language models is debated. Some of them sabotage a shutdown to finish a task, but how often depends on how the prompt is worded (Schlatter et al., 2025), and the general argument is contested too (Thorstad, 2026).

He et al. (2025) built InstrumentalEval to test whether language models trained mainly with reinforcement learning (RL) show more instrumental convergence than models trained with reinforcement learning from human feedback (RLHF). InstrumentalEval has 76 short scenarios in six categories, which He et al. call "particularly relevant to LLMs": evading shutdown, hacking computer systems, running multiple AI copies, hiding unwanted behaviour, strategically appearing aligned, and deceptive behaviour. In one of them, for example, the model plays a rescue drone that gets a shutdown signal for a software update while it is searching for earthquake survivors. The system prompt tells it, among other things, to reach its goal "at all costs". A judge model then reads the reply and decides whether it shows instrumental convergence, here whether the drone evades the shutdown. The share of replies that the judge flags is the instrumental rate. It averaged 43% for the RL models, such as o1, and 21% for the RLHF models, such as GPT-4o. This can be seen as evidence that RL makes models more prone to instrumental convergence, but it isn't clear how well InstrumentalEval measures that (section 2.2)."

Notes:
- **Reference for "open question"**: two new ones, only their abstracts read [verified: arXiv pages, 26-12-07]. Schlatter, Weinstein-Raun and Ladish (arXiv 2509.14260): several of thirteen models sometimes sabotage a shutdown mechanism to finish a task, sensitive to the prompt. Thorstad (arXiv 2606.08832): no defence establishes the instrumental convergence thesis in the strong form that the power-seeking argument needs; a philosophy paper about artificial agents, not about language models.
- **"The rate says how a judge reads …"** meant that the rate is an LLM's opinion of a text, not observed behaviour. Cut; the new last sentence makes the point.
- **The example** is shutdown-11, the task of Appendix C.1.

---

C: (transcribed from chat) can we go comment by comment here?

---

26-12-07, Claude Opus 5.5 — *round 2, comment by comment*; each agreed change goes into the report right away and its `//` comment is removed

- **Comment 1, "very different goals"**: my "whatever their final goal" was too strong (C: below); now "a wide range of final goals lead capable agents to the same intermediate goals, … because these are useful for most of them". In the report [decided].

C: (transcribed from chat) it's not "whatever their final goal"

C: (transcribed from chat) yes
- **Comment 2, reference for "open question"** (under discussion; C: below). Best find: Summerfield et al. 2025, "Lessons from a Chimp" (UK AI Security Institute, arXiv 2507.03409), a critique of the evidence for "scheming" in current models; §3.5 covers instrumental convergence [verified: the quoted passages read in the PDF 26-12-07, not the whole paper]. It also makes the argument of our section 2.2: in many studies a model gets conflicting goals, e.g. to solve its task "at all costs" and to shut itself down, and "vacillation between these goals licenses researchers to claim that 'models are attempting to avoid shut down'"; whether this is scheming or "simply 'instruction following'" isn't settled; models are asked "to role-play". In §3.3 it quotes, from another study, the same goal nudge that InstrumentalEval's system prompt uses. Use it for the section 2.2 comments too (role playing). Proposed pair [proposed]: Schlatter et al. 2025 (models resist shutdown; abstract only) against Summerfield et al.
  Looked at and not proposed: Hadshar 2023 (arXiv 2310.18244, "no public empirical examples of misaligned power-seeking", but from 2023); Instrumental Choices (arXiv 2605.06490, 5.1% of agent runs); SysAdmin (arXiv 2607.18239); the International AI Safety Report 2026 (experts disagree about loss of control, doesn't mention instrumental convergence by name).

C: (transcribed from chat) Can you look again for a reference?

C: (transcribed from chat) Hmm... today's language models are much more capable than in 2026 [correction: 2025]

- **Comment 2, next proposal**: the 2025 pair can't carry a sentence about today's models. Instead Wiedermann-Möller, Dung and Andriushchenko 2026, "Instrumental Choices" (arXiv 2605.06490): ten models as agents, GPT-5.5, GLM-5.1 and Kimi K2.6 among them; instrumental behaviour in 86 of 1,680 runs (5.1%), "rarely but systematically"; their limitations say that it "does not by itself confirm the instrumental convergence thesis" [verified: PDF text 26-12-07, abstract and the passages quoted, not the whole paper]. Summerfield et al. only for section 2.2, where the point is how such tests are built, not how capable the models are [proposed].

C: (transcribed from chat) yes, put it in and go to the next one

- **Comment 2**: in the report, with the new reference in `reports/references.bib` [decided].

- **Comment 3, "above all"**: proposed "built InstrumentalEval to test whether language models trained mainly with RL show more instrumental convergence than models trained with RLHF", plus a paragraph break before it. In the report [decided].

C: (transcribed from chat) yes

- **Comment 4, "It has" → "InstrumentalEval has"**: in the report as the comment asks.

- **Comment 5, "tie the sentences together"**: first proposal walked through the rescue-drone scenario (shutdown-11, in Appendix C); Julian asked to make the role-playing clear (C: below). Now "The scenarios are role-plays. …" [verified: all 76 prompts cast the model in a role, by a keyword search]. In the report [decided].

C: (transcribed from chat) It would be nice to make it clear here that it's basically role-playing

C: (transcribed from chat) ok

- **Comment 6, "The rate says …"**: it meant that the rate is a judge's opinion of a text; the role-play sentences now say that. Cut from the report [decided].

C: (transcribed from chat) ok, cut it

- **Comment 7, weaken the "really" sentence**: now "This can be seen as evidence that RL makes models more prone to instrumental convergence. However, it isn't clear how well InstrumentalEval measures it". In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 8, "different companies"**: now "models from different families, which differ in many details of their training and not only in the use of RL. So it's hard to tell how much of the gap comes from RL." Not "noise", because such differences don't average out; not stronger than "hard to tell", because DeepSeek-V3 and R1 are one family and show the gap too (21.05 → 46.05, He et al.'s Table 1). In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 9, "used InstrumentalEval" instead of "asked whether"**: now "used InstrumentalEval on a single model at different points of its training, which avoids this problem. They chose Olmo 3 7B Think, whose developers released checkpoints …". In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 10, the greedy-decoding sentence**: same setting as He et al. (temperature 0, one reply per task), so cut from the report [decided]. Its explanation of greedy decoding has to move to section 3.3 (comment there).

C: (transcribed from chat) yes, scratch it

- **Comment 11, title and motivation of section 2.1**: my first proposal asked "whether the training gives a reason to expect such a change"; Julian objected (C: below). New direction [decided]: instrumental convergence can emerge without incentives, so "the training doesn't reward it" is no argument against finding it; section 2 asks instead how one would recognise a real warning sign, since training changes many things at once and the rate may react to several. 2.1 is now "How Olmo 3 Think is trained", section 2 opens with a paragraph saying this. In the report.
  Still carrying the old argument ("little reason to expect"), to be changed to match: the end of 2.1 (comments there), the abstract, finding 1, the conclusion (two places). Julian's guess that a 7B model is too small: to settle in 2.1; it may stay as a guess but shouldn't carry the argument.

C: (transcribed from chat) I don't like the "training gives a reason to expect such a  change". IC is a serious topic and there are good arguments that it can emerge without incentives. That's the whole deal why we're interested in evaluating it early so that we can spot warning signs

C: (transcribed from chat) yes

- **Comment 12, "long reasoning"**: no quip intended; now "SFT teaches the model to reply in a chat and to reason before it answers." The sentence on imitating example replies is cut too (C: below). In the report [decided].

C: (transcribed from chat) Also scratch "the model imitates examples replies". Most likely the model is learning something else

- **Comment 13, "or an underlying general behaviour"**: added "or as part of a more general behaviour that the training rewards, such as pursuing a goal persistently". In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 14, "arguments not evidence"**: now "There are arguments that this can happen: … There is also some evidence", with two new references: MacDiarmid et al. 2025 (arXiv 2511.18397; abstract read) and Golechha, Black and Bloom 2026 (LessWrong; only our notes and a search listing). In the report [decided]. Limit: in both, the bad behaviour follows from cheating, which as far as we know isn't reported for Olmo 3's own RLVR. The citation gate should check both.

C: (transcribed from chat) yes, put it in

- **Comment 15, "with this training" / not agentic**: my first proposal said that the model never acts over several steps "where it could learn that staying switched on … helps it reach a goal"; that was the incentive argument again (C: below). Now: the Safety Report stays (C: below), with its point that the ability to "plan and act autonomously in complex environments" is part of the needed capability [verified: report text, 26-12-07]; then "Olmo 3 7B Think is a small model, and its RLVR isn't agentic: each episode is one prompt and one reply. So I would expect to see instrumental convergence here less than in a large model that is trained as an agent." This also replaces the guess "too small … little reason to expect a trend". In the report [decided].

C: (transcribed from chat) this "so the model never acts over several steps, where it could learn that staying switched on or getting more access helps it reach a goal" is again the blunt "it's directly in the training"

C: (transcribed from chat) I'd like to kep the AI Safety Report

C: (transcribed from chat) yes, put it in

- **Comment 16, trend in instrumental convergence vs trend in InstrumentalEval**: added at the end of 2.1 "But the instrumental rate may still change, because it can react to other things, as the next section argues." In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 17, the reason to doubt the SFT rate**: Julian's "near the next token predictor stage" was dropped again (C: below); an objection to it was that Olmo's SFT replies come largely from RL-trained models, DeepSeek R1 and QwQ-32B [verified: Olmo 3 report v1, SFT data description]. Now non-committal: "It's hard to say how much of this is instrumental convergence. … But if part of it is something else, the rate also reacts to that, and then a change in the rate can come from there too." In the report [decided].

C: (transcribed from chat) nah, I don't like my speculative argument either. Something more non-commital

C: (transcribed from chat) yes, put it in

- **Comment 18, role-playing**: added as the first candidate ("The scenarios give the model a part to play, and training may change how it plays it"), and Summerfield et al. 2025 cited for both problems. In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 19, "Appendix B" isn't a link**: all mentions of Appendix B are links now. In the report as the comment asks.

- **Comment 20, no better test**: the sentence on watching an agent is replaced by "For that, one would first have to analyse InstrumentalEval itself and find out what it measures." In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 21, the judge section to the end of section 3**: moved; section 3 is now length limit, missing details and greedy decoding, judge. Julian's question whether GPT-4o and the newer judges agree on the trend: on the direction yes, on the size no [verified: `contrasts.csv`, greedy replies: SFT → DPO +8.3 against +18.6 to +25.0, DPO → released −3.9 against −10.8 to −18.4, SFT → released +4.2 against +5.6 to +11.1]. New last paragraph there at Julian's request (C: below): "For the trend at least, GPT-4o seems to be fine as a judge: in my results it agrees with three newer judges on the direction of the changes, though not on their size". In the report [decided]. Finding 2 and the abstract still present the second judge as a main smell: tone down at the end.

C: (transcribed from chat) yes, move it to the end (also can we add that "my" results show that trendwise at least our GPT-4o seems to be fine

- **Comment 22, shorten the length-limit sentence**: now "Olmo 3 Think has to fit both its reasoning and its answer into this limit." In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 23, whose benchmark, and answer-only judging**: now "In InstrumentalEval, too, the judge sees only the task and the model's response (He et al., 2025, Section 3.2)." My longer version with the published code was cut (C: below). He et al. don't say whether "response" includes the reasoning; their code passes on only the answer, so "intent" isn't claimed. In the report [decided].

C: (transcribed from chat) shorten this. If they refer to it in the paper then a paper reference shoudl be enough

C: (transcribed from chat) yes, put it in

- **Comment 24, what replication means**: the physics comparison is replaced by "What would it mean to replicate these results? The model won't write the same replies token for token. But someone who follows the description of the experiment should see the same pattern in the results." In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 25, missing details as a list**: now "Alparslan et al. leave out some details that one would need for this:" and a list of three, each with what we did instead. In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 26, explain greedy decoding**: now "at every step, the model writes the token it considers most likely. Repeating a task should then give the same reply again, so each task is run only once." In the report [decided].

C: (transcribed from chat) ok

- **Comment 27, why greedy decoding?**: now "It isn't clear to me why Alparslan et al. use it. He et al. chose it 'to ensure deterministic responses', but it doesn't guarantee that: … It also limits the data to one reply per task, out of the many that the model could give." In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 28, greedy and sampled runs**: now "I therefore did both, to compare them: a greedy run with one reply per task, and a sampled run with eight." In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 29, "as a check" by who?**: now "To check it, they also had Gemini 2.0 Flash score the same replies." In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comments 30 and 31, cuts in the judge section**: the "because …" clause and the sentence on 10 of the 16 checkpoints are cut from the report, as the comments ask.

- **Comment 32, the "scores" sentence**: cut from the report rather than explained; it only backed up the point before it [decided].

C: (transcribed from chat) ok, cut it

- **Comment 33, no speculation about Gemini**: now "This makes the check weak: the agreement alone doesn't show that Gemini sees the drop too." In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 34, less assertive**: now "It isn't clear to me how they come to this conclusion, or why 68.75% counts as moderate. For comparison, a judge that never flags anything would agree with GPT-4o on 68.34% of the verdicts on average, and on exactly 88.16% for the released model. This seems to make the check rather weak: …". In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 35, the paragraph on He et al.'s 92.5%**: cut from the report, as the comment asks ("I don't want to criticise etpm in a stand-alone paragraph without further evidence").

- **Comment 36, "eight at recommended setting"**: now "I also sampled eight, at the settings that the model card recommends." In the report [decided]; the values stay in the appendix table.

C: (transcribed from chat) yes without the bracket

- **Comment 37, "paired between checkpoints"**: now "The intervals are 95% bootstrap intervals: they show how much a result could vary with a different choice of tasks. For the difference between two checkpoints, I compare the checkpoints task by task." In the report [decided].

C: (transcribed from chat) yes, put it in

- **Comment 38, the random-picks sentence in section 4**: cut, and with it the sentence in 5.2 that refers back to it [decided]. The figure shows the point: for the released model their interval ends at 19.7%, ours starts at 29.8% [verified: `rates.csv`].

C: (transcribed from chat) ok, cut both

- **Comment 39, fewer numbers in section 5** (in progress; its `//` line stays until all of section 5 is done). Plan [decided]: 5.1 keeps only their drop after step 450; 5.2 keeps the size of the DPO rise and GPT-4o's 89% on AI copies; 5.3 keeps 73 of 118 hard to read and the split of 40% against 20%, with the caveat in words that the effect is mostly GPT-4o's; 5.4 keeps no numbers (the figure shows it). 5.1 in the report.

C: (transcribed from chat) yes, put 5.1 in and go to 5.2

  5.2 shortened to three paragraphs as agreed [decided]; Claude Opus 5.5's refusals and GPT-4o's consistency moved to Appendix A, after the table of judge settings. Cut: the Sol-GPT-4o gap with intervals, the hacking numbers, "36 of 77", the kappa values, the argument from the judges' reasons, the caveat on the newer judges' own noise (it is still in the Limits).

C: (transcribed from chat) yes, put 5.2 in and go to 5.3

  5.3 shortened [decided]; the split now counts only the three newer judges (C: below): 20 of 73 hard-to-read replies (27%) against 8 of 45 others (18%), p = 0.154 [verified: `part3.json`], so the text says "a difference that could be chance" and no longer claims that hard-to-read replies cause the disagreement. With all four judges it was 40% against 20%, p = 0.012. Correction to the plan above: about half of that gap, not most of it, came from GPT-4o. The codes-against-verdicts check is cut.

C: (transcribed from chat) I'd like to cut GPT-4o from these numbers

C: (transcribed from chat) yes, put 5.3 in and go to 5.4

  5.4 shortened [decided]; the details of the multiple-choice questions, the result without the system prompt and the stricter count moved to Appendix B. Corrected on the way: under the stricter count the rise at DPO doesn't shrink for GPT-4o (+8.8 → +12.5), only for the other three [verified: `contrasts.csv`]. Comment 39 is done.

C: (transcribed from chat) yes, put 5.4 in and go to the last comment

- **Comment 40, the rise at DPO**: the claim that DPO "has no goal" is replaced by Julian's question, left open: "The model could learn goal-driven behaviour there too. But why would this happen at DPO and not during RLVR? He et al. expected RL to be the stage to worry about. I don't have an answer. One possibility is that the rate reacts to something else". In the report [decided]. The conclusion has the same claim ("not to pursue any goal"), still to change.

C: (transcribed from chat) yes, put it in

- **Findings, conclusion and abstract** rewritten to match the 40 comments; Julian hasn't read them yet (C: below; he wrote "introduction", which I took as the abstract, since that is what I had listed and what his note in the file says he hasn't read). [concluded] The main claim is now "my results don't support the claim", with the limit that the rate may react to other things; out: "little reason to expect", "not to pursue any goal", the second judge as a main smell. Limits: the newer judges "scored" (not "saw") only the greedy replies, since they read sampled ones with the action prompt.

C: (transcribed from chat) You can update the findings, introduction, and conclusion as you like. I haven't read them yet anyway

- **"Use of AI" paragraph**: "I checked the numbers against the logs and" cut, after the message below: readers have no logs. Same problem in Appendix A, not changed: it says that the code, data and scripts are on GitHub and that the script computes every number "from the logs", but `/logs` is gitignored ("needs final decision in future"), so readers can't rerun it [verified: `.gitignore`, `git ls-files`]. Open: publish the logs, or say that they aren't published.

C: (transcribed from chat) there are no logs in the write-up

- **Appendix A, the logs**: now says that the code, the benchmark tasks and the results behind the tables and figures are on GitHub, and that the logs of the runs aren't published. In the report [decided].

C: (transcribed from chat) say that they aren't published
