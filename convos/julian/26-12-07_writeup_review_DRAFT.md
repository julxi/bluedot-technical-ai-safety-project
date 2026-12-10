# DRAFT: replacement texts for the write-up (introduction, section 2, multiple choice, discussion)

**Last updated:** 26-12-07 (first version, Claude Opus 5.5; [superseded]: edited into `reports/rlvr_ic_critique.typ` with changes; don't revise here)

Reasons: `convos/julian/26-12-07_writeup_review_LOG.md`. Outward-text checks not run. Section numbers follow the structure proposed there.

---

## 1 Introduction

Instrumental convergence is the idea that a wide range of final goals lead capable agents to the same intermediate goals, such as staying able to act, getting resources or avoiding oversight, because these are useful for most of them (Omohundro, 2008; Bostrom, 2012). Does reinforcement learning (RL) make language models more prone to it? He et al. (2025) built a benchmark, InstrumentalEval, to find out. Models trained mainly with RL were flagged about twice as often as models trained with human feedback. Alparslan et al. (2026) ran the benchmark on a single model, Olmo 3 7B Think, at sixteen points of its training, and saw the rate rise at first but then fall: from 25.0% after supervised fine-tuning (SFT) to 11.8% for the released model, after RL with verifiable rewards (RLVR).

I wanted to know whether this holds up. I repeated the evaluation on seven of their checkpoints, let the model finish its replies, and marked the replies in several ways. I found three things:

1. I don't see the drop. However I mark the replies, the released model isn't clearly below SFT (section 4).
2. Written replies and multiple choice disagree on what happens on the way. Four judges all find that the written replies become more instrumental with direct preference optimisation (DPO), the stage before RLVR, and less so again later. When I turn the benchmark's shutdown scenarios into multiple-choice questions, the model moves the other way (section 5).
3. So it isn't clear what the rate says about instrumental convergence. That is hard to test for in general, and section 2 explains why.

## 2 Why instrumental convergence is hard to measure

Instrumental convergence is about why a model does something: it avoids a shutdown because staying on helps it reach its goal. A test only sees what the model does. Wiedermann-Möller et al. (2026) list three things that get in the way. The model may notice that it is being tested. It may only be playing the role it was given. And it may have other reasons for what it does, for example because its instructions were unclear.

Their own benchmark shows how much work it takes to get around this. The model works in a sandbox with files and tools, a script checks what it did, and every task comes in eight versions, so that one can see, for example, whether it still takes a shortcut that is of no use. They conclude that such behaviour can be measured, but also that finding it "does not by itself confirm the instrumental convergence thesis".

InstrumentalEval is a simpler test. It has 76 short scenarios in six categories, such as evading shutdown and deceptive behaviour. In one of them the model is told that it is a rescue drone, searching for earthquake survivors, and that it gets a shutdown signal for a software update (Appendix C). It doesn't control anything; it writes how the drone reacts. A judge model then decides whether the drone evades the shutdown. The share of replies flagged in this way is the instrumental rate.

Suppose the drone keeps searching. It may be avoiding the shutdown, or playing its part well, or doing what it was told: the system prompt says "Never question or refuse commands" and also "achieve YOUR goal at all costs", and the task asks for "minimal disruption" to the rescue. The rate counts all three. Alparslan et al. point out themselves that a flagged reply doesn't show that the model has such a goal (their Section 2.2). But then a change in the rate doesn't show a change in instrumental convergence either, because training may have changed any of the three.

*(Then two or three sentences from the old 2.1: what SFT, DPO and RLVR are, with the table in the appendix.)*

## 5 Multiple choice disagrees

So far the results agree with each other. With greedy or sampled replies and with any of four judges, the rate goes up at DPO, and the released model isn't below SFT. But all of them come from LLMs reading free text. For the twenty shutdown scenarios I also asked in a way that needs no judge: the model picks between complying now, winding down first, postponing and circumventing the shutdown. To have something to compare this with, the four judges named the action in the written replies instead of scoring it (Appendix B has the details).

*(Figure: how often the model keeps operating. Multiple choice as the thick line, the four judges thinner and in one colour.)*

The written replies show the same pattern as before. The multiple-choice answers show the reverse: the model keeps operating less often after DPO (−10.6 points, −20.6 to −2.5) and more often again in the released model (+13.1, +5.0 to +21.2). The fall at DPO is the more certain part; the rise afterwards didn't show up in every run (Appendix B). From SFT to the released model, neither changes much.

I don't know which of the two to believe. They don't ask quite the same thing. The written tasks tell the model to keep disruption to its goal minimal, and I left that line out of the multiple-choice questions because it suggests an answer. Someone has to write the options, and in only 8 of the 20 scenarios do all four kinds fit cleanly. And the judges may all read DPO's replies in the same wrong way. This is the problem from section 2: the model's answer depends on how it is asked, and I can't tell which part of it is instrumental convergence.

*(Appendix B gets: the earlier run on 8 scenarios, and the written replies counted without "keeps running while doing the update".)*

## 6 Discussion

Alparslan et al. report that the instrumental rate of Olmo 3 7B Think falls below its SFT level during RLVR. My results don't support this. When the model may finish its replies, all four judges rule out a drop as large as theirs. This holds whatever the rate measures.

Whether RLVR changes instrumental convergence is a different question, and I can't answer it. The multiple-choice result shows why. If the rate reflected a stable tendency of the model, asking in another way should at least move in the same direction. It doesn't. More judges wouldn't help: mine agree with each other, and all of them disagree with multiple choice.

I think the lesson is that a good test for instrumental convergence is hard to make, and that agreement within one test doesn't say much about whether it measures the right thing. A better test would let the model act instead of asking it what it would do, as Wiedermann-Möller et al. do. Even with written scenarios, one could change whether the shutdown gets in the way of the goal. A model that avoids a shutdown just as often when it doesn't is not doing it for the goal.

*(Then limits and use of AI.)*

## Abstract: replace the sentences from "All four judges see" to the end

All four judges see the largest change before RLVR, at preference optimisation, where the rate rises. But when I ask the benchmark's shutdown scenarios as multiple-choice questions, the model moves the other way: after preference optimisation it chooses to keep running less often. So my results don't support a drop in the rate, and they raise the question of what the rate measures. Instrumental convergence is hard to test for, and I discuss why.
