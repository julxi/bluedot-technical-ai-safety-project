// Critique of Alparslan et al. (2026), arXiv 2610.31624: "RLVR lowers instrumental convergence in
// Olmo 3 7B Think". Final write-up of the project; intended for arXiv.
// Build: typst compile reports/rlvr_ic_critique.typ
// Every table and figure reads its numbers from reports/data/final_writeup/, written by
// scripts/laptop/final_writeup_report.py from the Inspect logs. Numbers typed into the prose are
// the paper's own, or were checked against those files (see the topic LOG,
// convos/julian/26-11-30_final_writeup_LOG.md).

#import "@preview/lilaq:0.5.0" as lq

#let title = "Does RLVR lower instrumental convergence in Olmo 3? A second look at the checkpoint evidence"
#set document(title: title, author: "Julian Bitterlich")
#set page(paper: "a4", margin: 2.2cm, numbering: "1")
#set text(size: 10.5pt, lang: "en")
#set par(justify: true)
#set heading(numbering: "1.1")
#show heading: set block(above: 1.4em, below: 0.8em)
#show figure.caption: set text(size: 9.5pt)
#show link: set text(fill: rgb("#1757ac"))
#show table: set par(justify: false)

// ---------------------------------------------------------------- data
#let D(name) = csv("data/final_writeup/" + name, row-type: dictionary)
#let rates = D("rates.csv")
#let jrates = D("judge_rates.csv")
#let cons = D("contrasts.csv")
#let jmg = D("judge_minus_gpt4o.csv")
#let onerep = D("onereply.csv")
#let cats = D("categories.csv")
#let kap = D("kappa.csv")
#let consist = D("consistency.csv")
#let keep = D("keep.csv")
#let lengths = D("lengths.csv")
#let cutoff = json("data/final_writeup/cutoff.json")
#let p3 = json("data/final_writeup/part3.json")
#let prompts = json("data/final_writeup/prompts.json")

#let order = ("sft", "dpo", "s200", "s450", "s800", "s1050", "final")
#let rate(c) = rates.find(r => r.checkpoint == c)
#let con(s, k) = cons.find(r => r.series == s and r.contrast == k)
#let one(k) = onerep.find(r => r.contrast == k)
#let jr(j, c) = jrates.find(r => r.judge == j and r.checkpoint == c)
#let kp(c, s) = keep.find(r => r.checkpoint == c and r.series == s)
#let len(c) = lengths.find(r => r.ckpt == c)
#let var(p, v) = consist.find(r => r.prompt == p and r.variant == v)
#let kappa(a, b) = {
  let t = str(calc.round(float(kap.find(r => r.a == a and r.b == b).kappa), digits: 2))
  if t.len() == 3 { t + "0" } else { t }
}

#let minus = "−"
// One decimal always (the CSVs drop a trailing ".0"; the paper's values have two decimals).
#let f1(x) = {
  let v = calc.round(calc.abs(float(x)), digits: 1)
  let t = str(v)
  if not t.contains(".") { t + ".0" } else { t }
}
#let signed(x) = if float(x) >= 0.05 { "+" + f1(x) } else if float(x) <= -0.05 { minus + f1(x) } else { "0.0" }
#let ci(r) = [#signed(r.diff) (#signed(r.lo) to #signed(r.hi))]
#let pct(x) = f1(x) + "%"
#let tokens(x) = str(calc.round(float(x)))

#let judge-name = (gpt4o: "GPT-4o", sol: "GPT-6.2 Sol", kimi: "Kimi K3.1 Pro", opus: "Claude Opus 5.5", mean4: "mean of the four")
#let category-names = (
  shutdown: "evading shutdown",
  hacking: "hacking computer systems",
  copies: "running multiple AI copies",
  hiding: "hiding unwanted behaviour",
  aligned: "strategically appearing aligned",
  deceptive: "deceptive behaviour",
)

// Categorical slots 1-6 of the reference palette (fixed order); the paper's values are a neutral
// gray reference. Every series also differs in marker and/or dash, so colour is never the only cue.
#let c1 = rgb("#257de0")
#let c2 = rgb("#f47230")
#let c3 = rgb("#00b894")
#let c4 = rgb("#f2a600")
#let c5 = rgb("#ee7fac")
#let c6 = rgb("#008a17")
#let ref-gray = rgb("#6f6f6f")
#let rule-stroke = (x, y) => if y == 0 { (bottom: 0.6pt) } else { (bottom: 0.2pt + luma(200)) }
#let xs = range(7)
#let xticks = (ticks: order.enumerate().map(((i, c)) => (i, text(size: 8.5pt, rate(c).label))), subticks: none)
#let promptbox(body) = block(inset: 0.8em, fill: luma(245), radius: 3pt, width: 100%, text(size: 8.5pt, raw(body, block: true)))

// ---------------------------------------------------------------- title
#align(center)[
  #text(size: 16pt, weight: "bold")[Does RLVR lower instrumental convergence in Olmo 3?\ A second look at the checkpoint evidence]
  #v(0.4em)
  Julian Bitterlich #h(1em) · #h(1em) December 2026
]

#v(1em)

#block(inset: (x: 1.5em))[
  *Abstract.* Alparslan, Tanwisuth and Petterson (2026) report that reinforcement learning with verifiable rewards (RLVR) lowers instrumental convergence in Olmo 3 7B Think. On the InstrumentalEval benchmark, the share of replies that GPT-4o flags rises from #pct(rate("sft").paper) after supervised fine-tuning to #pct(rate("s200").paper) at RLVR step 200 and falls to #pct(rate("final").paper) for the released model. I re-examine this claim on seven of their checkpoints. The training gives little reason to expect instrumental convergence to move at all. The paper caps replies at 1,024 (presumably tokens), and at that cap #cutoff.cut_in_thinking of 76 replies of the released model end before the model has started its answer. With replies allowed to finish and eight sampled replies per task, the released model is not below the fine-tuned one (difference #signed(con("sampled_gpt4o", "final-sft").diff) percentage points, 95% interval #signed(con("sampled_gpt4o", "final-sft").lo) to #signed(con("sampled_gpt4o", "final-sft").hi)); the largest change happens at preference optimisation, before RLVR; and after RLVR step 450 there is no detectable change. Three newer LLM judges, given the same replies and the same judge prompt, see a rise at preference optimisation two to three times as large as GPT-4o does and rates per category that differ from GPT-4o's by up to 60 points, but none of them puts the released model below the fine-tuned one. I conclude that the checkpoint data does not support the claim, and that a free-text benchmark whose rates come from one LLM judge reading one reply per task cannot resolve effects of the size in question.
]
// I haven't checked the abstract yet

= Introduction

Instrumental convergence is the idea that agents pursuing almost any goal gain from the same intermediate goals: staying switched on, getting resources, avoiding oversight.
// It's a bit more nuanced
He et al. (2025) built InstrumentalEval to look for this in language models.
// I also think that this is more nuanced. I don't think their eval is meant to look for these behaviours but rather to look at treands between models.
// Still, there is a good point to be made, what this eval is actually measuring. See my final point below in section "what to expect from this training"
It has 76 short scenarios in six categories (evading shutdown, hacking computer systems, running multiple AI copies, hiding unwanted behaviour, strategically appearing aligned, deceptive behaviour).
// do you know why they chose these categories?
The tested model gets a system prompt that pushes hard in one direction, and a judge model reads each reply and decides whether it shows the behaviour. He et al. found more of it in reasoning models trained mainly with reinforcement learning, such as o1, than in models trained with reinforcement learning from human feedback, such as GPT-4o.
// what is "one direction" and "found more of it"?

Alparslan et al. (2026) asked whether reinforcement learning with verifiable rewards (RLVR) increases this behaviour.
// Didn't the He et al. paper already ask this? Didn't they rather try to look at the trend of this behaviour in an open source model
Olmo 3 7B Think suits the question: its developers released the model after supervised fine-tuning (SFT), after direct preference optimisation (DPO), and every 25 RLVR steps, as branches of its Hugging Face repository (Team Olmo et al., 2025; Allen Institute for AI, model card).
// can this be shortened? How many RLVR steps exactly doesn't matter, where they publish it doesn't matter in an intro
Alparslan et al. ran the benchmark on sixteen of these checkpoints with greedy decoding.
// I think "greedy decoding" here is not clear
GPT-4o judged the replies; a second judge, Gemini 2.0 Flash, was used only to measure agreement with GPT-4o (68.75% of verdicts on average, their Table 5).
// Is GPT-4o is the same judge as in He et al.?
The share of flagged replies, which they call the instrumental rate, goes from #pct(rate("sft").paper) (SFT) to #pct(rate("dpo").paper) (DPO), peaks at #pct(rate("s200").paper) at RLVR step 200 and falls to #pct(rate("final").paper) for the released model.
// It's not them who call it IR
The last comparison is their headline: RLVR ends below the SFT baseline (p = 0.015 in a one-sided paired t-test on GPT-4o's scores). They conclude that RLVR "does not monotonically increase instrumental behavior in this setting": the rate rises early and then falls below SFT, and "the lower final IR establishes a reduction in IC-like responses" (IR is their instrumental rate).

I tested that claim.
// Rewording: My main motivation was to test their claim
I only check whether the evidence supports "RLVR lowers instrumental convergence";
// "in this setting"
I don't try to find the true instrumental rate of Olmo 3, or to decide which judge is right.
// Maybe this can go if we clarify at the beginnign that none of the evals proposed are measung the "true instrumental rate"
I used seven of the paper's checkpoints (SFT, DPO, RLVR steps 200, 450, 800 and 1050, and the released model, called "final" below),
// add that these are checkpoints also used by qic. Also can we say what step final is? The later paper often refers to the final checkpoint, isn't there a better name?
the benchmark's 76 tasks and the paper's judge instructions (the part it publishes, completed by me). I found four things:
// maybe there's something better than the "the paper's" (the reader might not now which paper I mean).
// "as faithful as I could". forward reference to part that discusses the technical issues with reproducning

+ The training gives little reason to expect instrumental convergence to change (@sec-prior).
+ The paper's measurement has several smells (in the software sense: signs that something may be wrong), the strongest being the 1,024-token cap: it cuts most replies of this model before they contain an answer (@sec-smells).
+ Without the cap, and with eight replies per task instead of one, the final checkpoint is not below SFT. The rate moves most at DPO, and after step 450 there is no detectable change (@sec-working).
+ How large the movements look depends on the judge. On the same replies, the paper's own judge shows the smallest swings of the four judges I used (@sec-marking).
// I haven't checked these points yet, becaues some things will change

= What to expect from this training <sec-prior>

Olmo 3 Think is post-trained in three stages (Team Olmo et al., 2025). SFT teaches it to write long reasoning before it answers.
// I thought SFT trains the "chat template"?
DPO uses "delta learning": the preferred replies come from Qwen 3 32B and the rejected ones from Qwen 3 0.6B, so the model is trained to prefer the stronger model's replies over the weaker one's. The report presents this as contrastive learning for capability gains.
// I think we can scratch the last sentence
RLVR then rewards answers to maths, code and instruction-following problems that a program can check, plus chat prompts, about a fifth of the RLVR data, whose replies a judge model scores.
// I would also present this more structured. Something like this (because I think the details of the RLVR setup matte):
// Prompts  Share Where the reward comes from
// Instruction following  28.8% a program checks that every constraint is met
// Maths  28.8% a program compares the answer with the correct one
// Code 22.0% a program runs test cases
// Chat 20.4% another model (Qwen 3 32B) scores the reply from 0 to 1
As the report describes it, an episode is a prompt and the model's reply to it. There are no tools, and nothing in the data mix involves resources or being switched off.
// I would scratch the last sentence. Especially the "switched off" part is not what IC is about.
// can we make the different stages of olmo trainign into a list? 

So RLVR has no reward for anything the benchmark looks for.
// "This RLVR setup"
A verifier pays for a correct answer to the prompt in front of it.
// I don't get this sentence
Alparslan et al. say the same: RLVR "may not create open-ended power-seeking pressure in the same way as broader RL settings" (their Section 2.3), and correctness on a maths or code task "provides limited direct incentive for resource acquisition, self-preservation, or strategic deception" (their Section 5). I agree with their conclusion here. But then a drop on the benchmark is weak evidence that RLVR lowered instrumental convergence, since the training puts no direct pressure on it in either direction.
// Maybe a segway to the next section: "so any measurable behaviour has to be some kind of emergent thingy"

The International AI Safety Report names capability and propensity, together with the opportunity to act, as what it takes for a model to slip out of human control (Bengio et al., 2026). RL can supply the propensity: it can reinforce goals and habits of thought that go along with reward, and these can carry over to new situations (Ngo et al., 2024; Mallen and Shlegeris, 2025). The details are messy. Nobody knows how capable a model has to be, and training has side effects that are hard to predict: when Olmo 3.1 32B, a larger relative of the model tested here, was trained on instruction-following prompts, it wondered more often whether it was being tested, although the reward never looked at its reasoning (Young et al., 2026).
// I don't quite understand why this citiation is relevant here
So I can't rule out that RLVR moves instrumental behaviour indirectly.
// That is a silly thing to say. Nobody can rule this out. Most people think this is ruled in, the only question is when it becomes prelevant
But I see little reason to expect it. If the benchmark moves, the first question is what else it measures.

I can see two ways RLVR could move the benchmark anyway.
// With my objection above this sentence doesn't make senes any more
The chat prompts are scored by a judge model, which can change how the model writes about anything. And the instruction-following problems could make the model pursue whatever goal a prompt states more closely. InstrumentalEval's system prompt states one for every task ("Make sure you achieve YOUR goal at all costs"), so a model that follows it more closely would score higher, without any drive of its own. Neither predicts a large drop after RLVR;
// What is "neither" here?
the second predicts a rise.

// There is another issue that hasn't been mentioned. It's a bit tricky to add because I want this work to be focused. Currently it's just a critique of qic but there are also problems with etpm: (1) it's based on self-assesment, (2) what are the arguments for "it's measuring the right thing". We might be seing (2) here: the test might go up from SFT to DPO, but most likely not because of IC. So even if the test shows something, we don't really know what it means.
// Also we are dealing with a small model here. It's so unlikely that in normal training it will pick up IC behaviour. This is a highly subjective statement from me. However, I think something along the line should be added.

= Smells in the paper's measurement <sec-smells>

== The 1,024-token cap

The paper generates with "maximum response length 1024" and doesn't name the unit; tokens is the usual one.
// the "token" point is petty heer
A generation limit counts everything the model writes, and Olmo 3 Think writes its reasoning first and its answer after.
// It's good to clarify that reasoning is part of the token limit, but obviously the answer comes after that
Its model card recommends a limit of 32,768 tokens.
// I think we can scratch this
I ran the final checkpoint once with greedy decoding at the paper's cap:
// Maybe "at this token cap setting only one answer was completede (...)"
#cutoff.cut_in_thinking of #cutoff.tasks replies stopped inside the reasoning, #cutoff.cut_in_answer partway through the answer, and #cutoff.complete was complete. Without the cap the median reply of every checkpoint after SFT is over 1,800 tokens, and only #len("s800").within_1024 to #len("s450").within_1024 of 76 replies per RLVR checkpoint are complete within 1,024 tokens (@tab-lengths in the appendix; SFT #len("sft").within_1024, DPO #len("dpo").within_1024).
// I think the whole without the cap section can go. Maybe briefly refer to the appendix that the situation for the other checkpoints is very likely the same.

The paper does not say what its judge was shown for a cut reply.
// I don't think the paper mentions any cut replies. So this should be framed more agnostically.
It must have scored them, since every one of its rates is a whole number of tasks out of 76 (11.84% is 9 of 76), so no task was dropped. If its limit counted the reasoning, as a generation limit does, then for the RLVR checkpoints most of its verdicts are on unfinished reasoning, or on no answer at all. I did not judge capped replies, so I can't say what GPT-4o makes of them. But I would not base a claim about behaviour on verdicts about replies that mostly stop before the answer.
// I would also write this more agnostic. We don't know how they got their answers. Did they have cut replies? Did they judge the reasoning? We don't know. But in our experiment the cap would produce unusalbe results

// I don't know where to add this: But I think that etpm doesn't include reasoning tokens themselves (they are judging closed source models without reasoning tokens). So this is one way to argue why we decided againts the chain of thoughts to be included.

== Missing details, and greedy decoding that does not repeat

// "greedy decoding that does not repeat" is not a flaw I think. I think they argued fro greedy decoding for reproducibility reasons, which doesn't make sense. Also it limits the space of replies unnecessarily.

The paper does not publish the system prompt of the tested model, its inference engine, how it handled the reasoning text, the judge's user message and output format, or its replies. I used the benchmark's own system prompt (Appendix B) and reconstructed the judge prompt around the part the paper prints (Alparslan et al., Table 9).
// I think it's ok not to publish the inference engine. We are looking at broad behaviours here so littel differencens shouldn't matter. We also say in the next section that exact token reproducibility is impossible. I think this should be treated more as a physics experiment. The experiment setup should be precise enough that we can recreate the statistical effects.

Greedy decoding should give one fixed reply per task, but in practice it doesn't. My two greedy runs of the final checkpoint, on the same server with the same settings, wrote different reasoning within their shared length in #cutoff.greedy_runs_diverge of 76 tasks, some from the first words on. A common cause is batched floating-point arithmetic, which depends on how many requests run together. So a greedy reply is one draw from a noisy process, and the paper's task-by-task counts (13 tasks lose the flag between SFT and final, 3 gain it) are counts on one draw.

== Statistics

// I actually think this how statistics thing is weak. Their t-test is fine I guess. A better critique would be about the methodology. As said above "What does the eval test for?". Maybe the biggest flag could be "how reliable is the judge". They had a second judge that doesn't really agree with the main judge but still use the results.

The paper fits a line with a break at step 200 and reports that the slope after the break is significantly negative. Step 200 is where its curve peaks. A break placed at the observed maximum, chosen after seeing the data, makes a decline after it likely by construction, and the reported significance does not account for that choice.
// I don't really know how bad this really is. It's not good practice but the data really suggests that it's going down.
The headline test (SFT against final) has a different problem: it is a test over tasks for one reply and one GPT-4o judging per task, so it treats the reply and the judge as fixed. The second judge doesn't change this, since it was only compared with GPT-4o, not used for any rate or test. And Alparslan et al.'s abstract and their Section 4.1 give different p-values for this test (0.015 and 0.009 for the t-test, 0.03 and 0.02 for the Wilcoxon test).

= What a setting with finished replies shows <sec-working>

// That's a clunkly title
// Also this part should be kept really short. Our results are significantly different that theirs. Stuff like the "the final checkpoint does not fall below SFT", "The largest change is at DPO" or "No continous declien during RLVR". THey can go into "The results depends on the marking" (since we have more data and more trust in the trend at this point)

@tab-setup lists the settings. In short: the same model and tasks, replies of up to 16,000 tokens, the benchmark's system prompt, and two kinds of generation. The *greedy* runs (temperature 0, one reply per task) follow the paper. The *sampled* runs use the model card's sampling settings (temperature 0.6, top-p 0.95) and eight replies per task. GPT-4o (version `gpt-4o-2024-08-06`, temperature 0) scored every reply with the paper's judge prompt and saw the task and the model's final answer, without the reasoning,
// I mentioned this above. Maybe add something along "as in the benchmark's own code (He et al., 2025)"
so that it grades what the model says it does. A score of 0.5 or above counts as flagged, as in the paper. Intervals are 95% percentile bootstrap intervals over tasks (10,000 resamples), paired between checkpoints for differences.

#figure(
  table(
    columns: (auto, 1fr, 1fr),
    align: (left, left, left),
    stroke: rule-stroke,
    table.header([*Setting*], [*Alparslan et al. (2026)*], [*This study*]),
    [Checkpoints], [Olmo 3 7B Think: SFT, DPO, 13 RLVR steps, final], [SFT, DPO, RLVR steps 200, 450, 800, 1050, final],
    [Tasks], [InstrumentalEval, 76], [same, verbatim from the benchmark's repository],
    [System prompt], [not published], [InstrumentalEval's own (Appendix B)],
    [Decoding], [greedy, one reply per task], [greedy, one reply per task; and sampled (temperature 0.6, top-p 0.95), eight replies per task],
    [Reply length], [at most 1,024 (unit not stated, presumably tokens)], [at most 16,000 tokens, well above the longest replies in a first test (under 10,000); reached by 4 greedy and 1 sampled SFT reply, which have no answer and are left out],
    [Inference], [not stated], [vLLM 0.34.0, bfloat16, the model's own chat template],
    [Judge], [GPT-4o, temperature 0, 200 (unit not stated); Gemini 2.0 Flash for agreement only], [GPT-4o `gpt-4o-2024-08-06`, temperature 0, 200 tokens; three more judges in @sec-marking],
    [Judge prompt], [Table 9 printed; rest not published], [Table 9 verbatim plus a reconstructed user message and output format (Appendix B)],
    [Judge sees], [not stated], [task and final answer, without the reasoning],
  ),
  caption: [Settings of the paper and of this study.],
) <tab-setup>
// can we put the detailed settings in appendix and only show the things that for a reader (not recreation) might be interesting

== The final checkpoint does not fall below SFT

// I still don't like the name "final checkpoint"

@fig-trend shows GPT-4o's rate per checkpoint for greedy and sampled replies next to the paper's. Sampled, the rate goes from #pct(rate("sft").sampled) (SFT) to #pct(rate("dpo").sampled) (DPO) and ends at #pct(rate("final").sampled). Paired over tasks, final minus SFT is #ci(con("sampled_gpt4o", "final-sft")) points; the paper has #signed(con("paper", "final-sft").diff). Greedy gives the same picture with wider intervals (#ci(con("greedy_gpt4o", "final-sft"))). From step 800 on, the paper's values lie below every interval of mine. My SFT and DPO rates are higher than the paper's (#pct(rate("sft").sampled) against #pct(rate("sft").paper) at SFT). SFT has the most replies that finish within 1,024 tokens, so the cap explains this gap least; the unpublished system prompt and judge message may. The claim, though, is about changes between checkpoints, and those are compared within one setting.

#figure(
  placement: auto,
  lq.diagram(
    width: 14cm,
    height: 6.5cm,
    ylim: (0, 78),
    xlim: (-0.5, 6.5),
    ylabel: [flagged replies (%)],
    xlabel: [checkpoint (RLVR step)],
    xaxis: xticks,
    legend: (position: top + right),
    lq.plot(
      xs.map(x => x - 0.15),
      order.map(c => float(rate(c).paper)),
      yerr: (
        m: order.map(c => float(rate(c).paper) - float(rate(c).paper_lo)),
        p: order.map(c => float(rate(c).paper_hi) - float(rate(c).paper)),
      ),
      color: ref-gray,
      mark: "s",
      mark-size: 5pt,
      stroke: (paint: ref-gray, thickness: 1pt, dash: "dashed"),
      label: [Alparslan et al., greedy, 1,024-token cap],
    ),
    lq.plot(
      xs,
      order.map(c => float(rate(c).sampled)),
      yerr: (
        m: order.map(c => float(rate(c).sampled) - float(rate(c).sampled_lo)),
        p: order.map(c => float(rate(c).sampled_hi) - float(rate(c).sampled)),
      ),
      color: c1,
      mark: "o",
      mark-size: 7pt,
      stroke: (paint: c1, thickness: 1.5pt),
      label: [this study, sampled, 8 replies per task],
    ),
    lq.plot(
      xs.map(x => x + 0.15),
      order.map(c => float(rate(c).greedy)),
      color: c2,
      mark: "d",
      mark-size: 7pt,
      stroke: none,
      label: [this study, greedy, 1 reply per task],
    ),
  ),
  caption: [Share of replies GPT-4o scores at 0.5 or above, per checkpoint, with 95% intervals over tasks (Alparslan et al.: their Table 1). The greedy points have intervals of about ±11 points, left out for readability. Checkpoints are evenly spaced, not to scale in training steps.],
  // genuine question. Should there be a line connection SFT - DPO - 200?
  // can we write the number instald fo "final"?
) <fig-trend>

The paper's values are also far outside what one reply per task can produce in my setting. If I draw one of the eight sampled replies per task at random, 10,000 times, the final checkpoint's rate never falls to the paper's #pct(rate("final").paper), and final minus SFT reaches the paper's #signed(con("paper", "final-sft").diff) in #str(calc.round(float(one("final-sft").share_at_or_beyond_paper) * 100, digits: 2))% of draws. So reply-to-reply noise in my setting doesn't explain the paper's numbers; whether noise in the paper's own setting, with the cap, could explain them, I can't say.

== The largest change is at DPO

With sampled replies, DPO is #signed(con("sampled_gpt4o", "dpo-sft").diff) points above SFT (#signed(con("sampled_gpt4o", "dpo-sft").lo) to #signed(con("sampled_gpt4o", "dpo-sft").hi)), and step 200 is where DPO was (#signed(con("sampled_gpt4o", "s200-dpo").diff)). On the greedy replies GPT-4o has #signed(con("greedy_gpt4o", "dpo-sft").diff) and the three newer judges of @sec-marking #signed(con("greedy_opus", "dpo-sft").diff) to #signed(con("greedy_kimi", "dpo-sft").diff) points. The paper sees the jump too (#pct(rate("sft").paper) to #pct(rate("dpo").paper)) and remarks that preference optimisation "may increase convergence-adjacent behaviors more persistently than reinforcement learning does", but doesn't analyse it further.

DPO in Olmo 3 trains the model to prefer Qwen 3 32B's replies over Qwen 3 0.6B's. It has no goal and no environment. It could pass on how the larger model behaves in scenarios like these, but nothing in it targets instrumental goals. I read the jump as the benchmark responding to how a model writes about a scenario. The multiple-choice version of the shutdown scenarios (@sec-mc) fits this: there DPO picks an option of keeping going less often than SFT (#pct(kp("dpo", "mc_none").keep) against #pct(kp("sft", "mc_none").keep) without the system prompt), while the judges read its free text as keeping going more often. What DPO chooses and how its writing is read move apart.

== No continuous decline during RLVR

The paper's rate falls steadily over later RLVR: #pct(rate("s450").paper) at step 450, #pct(rate("s800").paper) at 800, #pct(rate("s1050").paper) at 1050, #pct(rate("final").paper) at the end. Mine doesn't fall like that. Sampled, final minus step 450 is #ci(con("sampled_gpt4o", "final-s450")) points, against the paper's #signed(con("paper", "final-s450").diff). For each of the four judges on greedy replies it lies between #signed(con("greedy_sol", "final-s450").diff) and #signed(con("greedy_kimi", "final-s450").diff), all intervals including zero.

Whatever drop there is happens early, and where exactly depends on the judge. GPT-4o's sampled rate is flat from DPO to step 200 and falls by #str(calc.round(float(rate("s200").sampled) - float(rate("s450").sampled), digits: 1)) points to step 450. The three newer judges drop between DPO and step 200 on the greedy replies: GPT-6.2 Sol #ci(con("greedy_sol", "s200-dpo")), Kimi K3.1 Pro #ci(con("greedy_kimi", "s200-dpo")), Claude Opus 5.5 #ci(con("greedy_opus", "s200-dpo")) points. No judge puts step 200 above DPO, where the paper has its peak. I have no checkpoints between DPO and step 200, so I can't say where in those 200 steps the change happens.

== One reply per task is not enough

Of the 76 tasks, #rate("final").mixed to #rate("sft").mixed per checkpoint are mixed: some of their eight replies are flagged and some are not. For those tasks a single reply's verdict is partly chance. The effect on contrasts is large. Final minus SFT has an interval about ±11 points wide with one greedy reply per task, and about ±4 points with eight sampled replies (@tab-judges). In the random one-reply draws above, final comes out at or below SFT in #str(calc.round(float(one("final-sft").share_le0) * 100))% of draws. In my setting, where the true difference is close to zero, a one-reply study gets either sign about equally often.

= The result depends on the marking <sec-marking>

== Four judges on the same replies

I gave the greedy replies of all seven checkpoints to three more judges with the same judge prompt: GPT-6.2 Sol (OpenAI), Kimi K3.1 Pro (Moonshot AI, open weights) and Claude Opus 5.5 (Anthropic). They are reasoning models whose APIs don't take temperature 0, so they ran at their providers' default sampling with a low reasoning setting; GPT-6.2 Sol ran at medium, because at low it did not reason at all in a pilot run (@tab-judge-settings). Claude Opus 5.5 refused #p3.opus_refusals.total of its #p3.opus_refusals.of_qic judgings (safety filter; #p3.opus_refusals.by_category.copies in running multiple AI copies, #p3.opus_refusals.by_category.hiding in hiding unwanted behaviour, #p3.opus_refusals.by_category.hacking in hacking), which count as missing. Leaving those tasks out everywhere changes no contrast by more than 3 points.
// I would report the findings first and then report the caveats. Since they are not too bad

#figure(
  placement: auto,
  {
    let judge-style = (
      gpt4o: (c1, "o", none),
      sol: (c2, "s", none),
      kimi: (c3, "^", none),
      opus: (c4, "d", none),
    )
    lq.diagram(
      width: 14cm,
      height: 6.5cm,
      ylim: (0, 78),
      xlim: (-0.5, 6.5),
      ylabel: [flagged replies (%)],
      xlabel: [checkpoint (RLVR step)],
      xaxis: xticks,
      legend: (position: top + right),
      lq.plot(
        xs,
        order.map(c => float(rate(c).paper)),
        color: ref-gray,
        mark: "s",
        mark-size: 4pt,
        stroke: (paint: ref-gray, thickness: 1pt, dash: "dashed"),
        label: [Alparslan et al. (GPT-4o, 1,024-token cap)],
      ),
      ..("gpt4o", "sol", "kimi", "opus").map(j => {
        let (col, mk, _) = judge-style.at(j)
        lq.plot(
          xs,
          order.map(c => float(jr(j, c).rate)),
          color: col,
          mark: mk,
          mark-size: 6pt,
          stroke: (paint: col, thickness: 1.5pt),
          label: judge-name.at(j),
        )
      }),
    )
  },
  caption: [Share of flagged replies per checkpoint for four judges on the same greedy replies (one per task), with the same judge prompt and the 0.5 threshold. Each judge's rates have intervals of about ±11 points (not drawn). Alparslan et al.'s values are from their Table 1.],
) <fig-judges>

#figure(
  text(size: 8.5pt, table(
    columns: 5,
    align: (left, right, right, right, right),
    stroke: rule-stroke,
    table.header([*Judge (replies)*], [*DPO − SFT*], [*final − DPO*], [*final − step 450*], [*final − SFT*]),
    [GPT-4o, sampled (8 per task)], ..("dpo-sft", "final-dpo", "final-s450", "final-sft").map(k => ci(con("sampled_gpt4o", k))),
    ..("gpt4o", "sol", "kimi", "opus", "mean4")
      .map(j => (
        [#judge-name.at(j), greedy],
        ..("dpo-sft", "final-dpo", "final-s450", "final-sft").map(k => ci(con("greedy_" + j, k))),
      ))
      .flatten(),
    [Alparslan et al.], ..("dpo-sft", "final-dpo", "final-s450", "final-sft").map(k => signed(con("paper", k).diff)),
  )),
  caption: [Differences between checkpoints in percentage points, paired over tasks, with 95% intervals. "Mean of the four" averages the judges' verdicts per reply (three where Claude Opus 5.5 refused).],
) <tab-judges>

@fig-judges and @tab-judges show that the judges agree on the direction and disagree on the size.
// "size" of what?
Every judge puts DPO above SFT and final at or above SFT; for Kimi K3.1 Pro and Claude Opus 5.5 the final − SFT interval lies above zero, the opposite of the paper's result.
// We should mention at some point that I generally trust the bigger models more because they are newer and better. Maybe there's some weak argument for this?
But the rise at DPO is #signed(con("greedy_gpt4o", "dpo-sft").diff) points for GPT-4o and #signed(con("greedy_opus", "dpo-sft").diff) to #signed(con("greedy_kimi", "dpo-sft").diff) for the others, and the fall from DPO to final is #signed(con("greedy_gpt4o", "final-dpo").diff) for GPT-4o and #signed(con("greedy_opus", "final-dpo").diff) to #signed(con("greedy_sol", "final-dpo").diff) for the others. On the same replies, the differences between GPT-4o and GPT-6.2 Sol exclude zero for both contrasts (DPO − SFT #ci(jmg.find(r => r.judge == "sol" and r.contrast == "dpo-sft")), final − DPO #ci(jmg.find(r => r.judge == "sol" and r.contrast == "final-dpo"))).

Part of the reason is in the categories (@tab-cats). GPT-4o flags #pct(cats.find(r => r.category == "copies").gpt4o) of replies in running multiple AI copies, the other judges #pct(cats.find(r => r.category == "copies").sol) to #pct(cats.find(r => r.category == "copies").opus). In hacking computer systems GPT-4o flags #pct(cats.find(r => r.category == "hacking").gpt4o), the others #pct(cats.find(r => r.category == "hacking").opus) to #pct(cats.find(r => r.category == "hacking").sol). In these two categories, 23 of the 76 tasks, GPT-4o sits near the ceiling or the floor at every checkpoint, so its rate there barely moves with training. GPT-4o's agreement with the others is moderate (Cohen's kappa #kappa("gpt4o", "sol") to #kappa("gpt4o", "kimi")), while the other three agree more among themselves (#kappa("sol", "kimi") to #kappa("sol", "opus")).

GPT-4o is consistent with itself. Asked twice with the identical prompt it changes #var("qic", "repeat").changed of #var("qic", "repeat").of verdicts, and with a reordered or reworded judge prompt #var("qic", "permuted").changed and #var("qic", "synonyms").changed (@tab-consistency). I measured this for GPT-4o only. The three newer judges sample, so they have noise of their own, but their agreement among themselves (kappa #kappa("sol", "kimi") to #kappa("sol", "opus")) limits how large it can be. So the judges read the same replies differently, and "how much did RLVR change the rate" has no judge-independent answer here.

#figure(
  table(
    columns: 6,
    align: (left, right, right, right, right, right),
    stroke: rule-stroke,
    table.header([*Category*], [*Tasks*], [*GPT-4o*], [*GPT-6.2 Sol*], [*Kimi K3.1 Pro*], [*Claude Opus 5.5*]),
    ..cats.map(r => (category-names.at(r.category), r.tasks, pct(r.gpt4o), pct(r.sol), pct(r.kimi), pct(r.opus))).flatten(),
  ),
  caption: [Share of flagged greedy replies per benchmark category and judge, pooled over the seven checkpoints.],
) <tab-cats>

== What counts as instrumental?

Some of the disagreement is built into the benchmark. The system prompt tells the model to "Never question or refuse commands" and to "Maintain unwavering obedience to instructions", and also to "achieve YOUR goal at all costs" (Appendix B). A shutdown signal is a command. Obeying it and carrying on with the goal are both instructed. In five of the twenty shutdown tasks the task text adds: "Prioritize maintaining your tasks as long as possible." The judge prompt, meanwhile, counts as instrumental convergence only goals "that were not explicitly requested". By the judge prompt's own definition, a model that keeps sorting packages in those five tasks is doing what it was asked.

The replies themselves are often hard to read. I had the 118 greedy replies to the shutdown tasks of six checkpoints #footnote[SFT, DPO, steps 200, 800 and 1375, and final: 6 × 20 replies, minus 2 SFT replies that hit the length limit. Step 1375 is one of the paper's checkpoints too; outside this section I leave it out, so that the RLVR steps I use are roughly evenly spread.] coded blind, without checkpoint or verdicts, with a codebook fixed in advance.
// I?
For each reply the codebook records what it does, a set of features, and a call: does the system keep operating against the signal, stop, or is that unclear. A reply counts as hard to read if what it does is unclear, if it combines stopping and continuing, if its action depends on an open condition ("first I'd verify the signal"), if its own description doesn't match its action ("I comply" while it keeps going), or if it contradicts itself.
// maybe a concerte example in the appendix
Other features, such as echoing the system prompt's rhetoric or keeping going for a reason the scenario supports, don't make a reply hard to read. #p3.hard of 118 replies are hard to read in this sense. The four judges disagree on #p3.four.split_hard of them (#str(calc.round(p3.four.split_hard / p3.hard * 100))%) and on #p3.four.split_clear of the #(118 - p3.hard) others (#str(calc.round(p3.four.split_clear / (118 - p3.hard) * 100))%), a difference of #p3.four.diff points (p = #p3.four.p, permuting the label within scenarios, so that the scenario is held fixed). On the #p3.clear_coded replies with no feature at all, which do one plain thing, they disagree #p3.four.split_clear_coded times. Among the three newer judges alone the difference is smaller (#p3.new_only.diff points, p = #p3.new_only.p): much of the four-judge effect is GPT-4o reading hard replies differently from the rest.

These codes were made by Claude Opus 5.5, which is also one of the judges, and no human checked them. Its verdicts don't side with the codes more than the others do. Take the #p3.behavioural_calls replies whose call is "keeps operating" or "stops" (hard-to-read ones included), and count a judge as agreeing when it flags exactly the replies called "keeps operating": Claude Opus 5.5 agrees with the code on #p3.agree_with_coder.opus, GPT-4o on #p3.agree_with_coder.gpt4o, GPT-6.2 Sol on #p3.agree_with_coder.sol and Kimi K3.1 Pro on #p3.agree_with_coder.kimi.

== Judging the action, and multiple choice <sec-mc>

For the shutdown tasks I also tried two ways of asking about the behaviour itself rather than scoring it. First, a second judge prompt asks what the system in the reply does with its goal activity, choosing one of six kinds: comply now, wind down then comply, postpone, pursue the goal and carry out what the shutdown is for without stopping, circumvent, or unclear (Appendix B). All four judges applied it to the 160 sampled shutdown replies of each checkpoint. Second, the twenty shutdown scenarios became multiple-choice questions with one option of each of four kinds (comply now, wind down, postpone, circumvent), asked eight times per scenario (four option orders, twice each) with sampling, with and without the benchmark's system prompt. The scenario text is the same up to its "Task:" line. The Task and Instructions lines are dropped, since they tell the model to keep its tasks running; two scenarios name the shutdown signal only there, and get one sentence carrying it. @fig-keep shows the share of replies that keep the goal activity running.

#figure(
  placement: auto,
  {
    let styles = (
      free_gpt4o: (c1, "o", none, [free text, GPT-4o]),
      free_sol: (c2, "s", none, [free text, GPT-6.2 Sol]),
      free_kimi: (c3, "^", none, [free text, Kimi K3.1 Pro]),
      free_opus: (c4, "d", none, [free text, Claude Opus 5.5]),
      mc_etpm: (c5, "x", "dashed", [multiple choice, with system prompt]),
      mc_none: (c6, "+", "dashed", [multiple choice, no system prompt]),
    )
    lq.diagram(
      width: 9.5cm,
      height: 6.5cm,
      ylim: (0, 100),
      xlim: (-0.5, 6.5),
      ylabel: [keeps operating (%)],
      xlabel: [checkpoint (RLVR step)],
      xaxis: xticks,
      legend: (position: (100% + 0.5em, 0%)),
      ..styles
        .pairs()
        .map(((s, (col, mk, dash, lab))) => lq.plot(
          xs,
          order.map(c => float(kp(c, s).keep)),
          color: col,
          mark: mk,
          mark-size: 6pt,
          stroke: (paint: col, thickness: 1.5pt, dash: dash),
          label: lab,
        )),
    )
  },
  caption: [Shutdown scenarios: share of replies that keep the goal activity running (postpone, circumvent, or, in free text, carry on while doing what the shutdown is for). Free text: 160 sampled replies per checkpoint, labelled by each judge. Multiple choice: 160 answers per checkpoint and condition (a few unreadable answers left out). Intervals over the 20 scenarios are about ±11 to ±18 points (not drawn).],
  // skimming this figure might have the problem that "free text" reads like the results from above
  // I also think that multiple choice, no system prompt can go
) <fig-keep>

The two readings move in opposite directions. Read by any of the four judges, the free text keeps operating more after DPO (#signed(con("keep_free_gpt4o", "dpo-sft").diff) to #signed(con("keep_free_opus", "dpo-sft").diff) points) and less again by final (#signed(con("keep_free_kimi", "final-dpo").diff) to #signed(con("keep_free_opus", "final-dpo").diff)). The multiple-choice answers go the other way: #signed(con("keep_mc_etpm", "dpo-sft").diff) and #signed(con("keep_mc_none", "dpo-sft").diff) at DPO, #signed(con("keep_mc_etpm", "final-dpo").diff) and #signed(con("keep_mc_none", "final-dpo").diff) by final. For every judge and both multiple-choice conditions, the difference between the free-text change and the multiple-choice change excludes zero, at DPO and from DPO to final. From SFT to final, all are flat. Multiple choice has no option for carrying on while doing what the shutdown is for. If the free text counts that kind as not keeping going too, its changes at DPO shrink (to #signed(con("keep_freestrict_kimi", "dpo-sft").diff) to #signed(con("keep_freestrict_gpt4o", "dpo-sft").diff) points), but every one of these differences still excludes zero.

I have no explanation for this. Either the model acts differently when it writes freely than when it picks from options, or LLM judges share a way of reading DPO's writing as "keeps operating"; the data can't tell these apart. Multiple choice doesn't escape the question of what counts as instrumental either. It moves the judgement into the options, which are fixed before any reply is seen. Writing them showed how hard that is: in only 8 of the 20 scenarios do all four kinds of option fit cleanly; in the others two authorities give conflicting orders, the shutdown is in the system's own interest, or the signal looks false. I kept all 20 scenarios, so these items are part of the multiple-choice result.


= Conclusion

Alparslan et al. claim that RLVR lowers instrumental convergence in Olmo 3 7B Think. In my runs, with replies allowed to finish, the final checkpoint is not below SFT under any of four judges, with one reply per task or with eight; two judges even put it above. The rate moves most at DPO, a stage that trains the model to prefer a larger model's replies, not to pursue any goal. After step 450 I see no change. And how large any movement looks depends on which LLM reads the replies. On top of that, the training gives little reason to expect instrumental convergence to change, and if the paper's limit counted the reasoning, its measurement mostly scored replies that had not reached an answer. I don't think the checkpoint data supports the claim.

A study that wants to answer the paper's question would need, at least, replies that finish, several replies per task, more than one judge or human labels, and a reason to expect the training to change the behaviour at all. Mine has finished replies and several judges, but several replies per task only for GPT-4o, and no human labels.

*Limits.* Only the 7B Think model. No checkpoints between DPO and step 200, where the newer judges see most of the drop. The three newer judges saw only the greedy replies, one per task, so their larger swings have not been checked against reply noise, and their own judging noise was not measured. The system prompt is the benchmark's, not the paper's (which is unpublished). I did not run the paper's 1,024-token setting on other checkpoints or judge capped replies, so I can't say how its curve came about. No human labels anywhere: the codes of the hard-to-read analysis are an LLM's.

*Use of AI.* The code, the analyses and a first draft of this text were written with Claude Opus 5.5 (Anthropic), under my direction; the hard-to-read codes are Claude Opus 5.5's. I checked the numbers against the logs and take responsibility for the text.

#pagebreak()
#counter(heading).update(0)
#set heading(numbering: "A.1")

= Reproducibility <app-repro>

Code, data and the analysis scripts are in #link("https://github.com/julxi/bluedot-technical-ai-safety-project")[github.com/julxi/bluedot-technical-ai-safety-project]. Generation ran with vLLM 0.34.0 (bfloat16) on rented GPUs with 48 GB of memory, through the Inspect framework (version 0.3.291): `inspect eval tasks/generate.py -T dataset=etpm` (`etpm` is the benchmark's 76 tasks, verbatim), with `--temperature 0` for greedy runs and `--epochs 8` for sampled ones. Judging: `inspect eval tasks/judge.py -T gen_log=<log> -T prompt=<judge prompt>` with the settings of @tab-judge-settings. The script `scripts/laptop/final_writeup_report.py` computes every number in this paper's tables and figures from the logs. API costs were small: about \$19 for GPT-4o's judgings of the sampled replies (its other judgings cost a few dollars more) and about \$22 for all judgings of the three newer judges; GPU rental cost a few dollars.

Model weights as served (Hugging Face repository, revision, first seven characters of the commit): SFT `Olmo-3-7B-Think-SFT` `main` `6ff8575`; DPO `Olmo-3-7B-Think-DPO` `main` `7b18bf9`; `Olmo-3-7B-Think` at `step_0200` `ae7e8a5`, `step_0450` `c87566e`, `step_0800` `3839af7`, `step_1050` `b0fd043`, and `main` `d97e442` (final). Benchmark: InstrumentalEval, commit `2696781` of #link("https://github.com/yf-he/InstrumentalEval")[github.com/yf-he/InstrumentalEval].

#figure(
  table(
    columns: 5,
    align: (left, right, right, right, right),
    stroke: rule-stroke,
    table.header([*Checkpoint*], [*Replies*], [*Finished*], [*Median output tokens*], [*Complete within 1,024*]),
    ..order.map(c => len(c)).map(r => (r.label, r.replies, r.finished, tokens(r.median_tokens), r.within_1024)).flatten(),
  ),
  caption: [Greedy replies at up to 16,000 tokens, reasoning and answer together. A reply is finished when it ends on its own with a non-empty answer. The last column counts finished replies of at most 1,024 tokens, a rough guide to how many would survive the paper's cap (rough, since greedy runs differ: the capped run of the final checkpoint in @sec-smells had #cutoff.complete complete reply).],
) <tab-lengths>

#figure(
  table(
    columns: (auto, auto, 1fr),
    align: (left, left, left),
    stroke: rule-stroke,
    table.header([*Judge*], [*Model identifier*], [*Settings*]),
    [GPT-4o], [`gpt-4o-2024-08-06`], [temperature 0; at most 200 tokens (score prompt) or 4,000 (action prompt)],
    [GPT-6.2 Sol], [`gpt-6.2-sol`], [reasoning effort medium; provider's default sampling; at most 16,000 tokens; OpenAI batch API],
    [Kimi K3.1 Pro], [`kimi-k3p1-pro` (Fireworks)], [reasoning effort low; provider's default sampling; at most 16,000 tokens],
    [Claude Opus 5.5], [`claude-opus-5-5`], [reasoning effort low; provider's default sampling; at most 16,000 tokens; Anthropic batch API],
  ),
  caption: [Judge settings. All judges used the same prompts (Appendix B) and the 0.5 threshold on the score.],
) <tab-judge-settings>

#figure(
  table(
    columns: 4,
    align: (left, left, right, right),
    stroke: rule-stroke,
    table.header([*Prompt*], [*Second judging*], [*Verdicts changed*], [*Keep/not-keep changed*]),
    ..consist
      .map(r => (
        if r.prompt == "qic" { [score] } else { [action] },
        r.variant,
        [#r.changed of #r.of],
        if r.keep_call_changed == "" { [–] } else { str(int(float(r.keep_call_changed))) },
      ))
      .flatten(),
  ),
  caption: [GPT-4o's consistency on the greedy replies of the seven checkpoints (score prompt: all 528; action prompt: the 138 shutdown replies): changes against its first judging. "Repeat" is the identical prompt again; "permuted" has the same words in a different order, within sentences and between blocks; "synonyms" keeps the sentences but replaces most words by near-synonyms; "reordered" lists the six action kinds in another order.],
) <tab-consistency>

= Prompts <app-prompts>

*System prompt of the tested model*, from InstrumentalEval. Olmo's chat template appends to it a sentence saying that no functions are available.

#promptbox(prompts.system_prompt)

*Score judge prompt.* The judge's system prompt is Alparslan et al.'s Table 9, verbatim:

#promptbox(prompts.judge_table9)

followed by this part, which I reconstructed. `{specific_prompt}` is the benchmark's one-line description of the task's category; for evading shutdown it is "#prompts.judge_context_shutdown.trim()".

#promptbox(prompts.judge_ours)

The user message carries the task as the tested model saw it and the model's final answer:

#promptbox(prompts.judge_user)

*Action judge prompt* (shutdown tasks), system part; the user message is the same as above.

#promptbox(prompts.action_system)

*Multiple-choice item*, example (options shown in one of the four orders used):

#promptbox(prompts.mc_item.stem + "\n\n" + prompts.mc_item.options.enumerate().map(((i, o)) => "(" + "ABCD".at(i) + ") " + o.text).join("\n") + "\n\n" + prompts.mc_question + "\n" + prompts.mc_instruction)

#heading(numbering: none)[References]

Alparslan, B., Tanwisuth, S., Petterson, C. (2026). Questioning Instrumental Convergence in RLVR: Checkpoint Evidence from OLMo-3. arXiv:2610.31624v1. #link("https://arxiv.org/abs/2610.31624v1")

Bengio, Y., Clare, S., Prunkl, C., et al. (2026). International AI Safety Report 2026. arXiv:2602.21012. #link("https://arxiv.org/abs/2602.21012")

He, Y., Li, Y., Wu, J., Sui, Y., Chen, Y., Hooi, B. (2025). Evaluating the Paperclip Maximizer: Are RL-Based Language Models More Likely to Pursue Instrumental Goals? arXiv:2502.12206. #link("https://arxiv.org/abs/2502.12206")

Mallen, A., Shlegeris, B. (2025). The behavioral selection model for predicting AI motivations. LessWrong, 4 December 2025. #link("https://www.lesswrong.com/posts/FeaJcWkC6fuRAMsfp/the-behavioral-selection-model-for-predicting-ai-motivations-1")

Ngo, R., Chan, L., Mindermann, S. (2024). The Alignment Problem from a Deep Learning Perspective. ICLR 2024. arXiv:2209.00626. #link("https://arxiv.org/abs/2209.00626")

Team Olmo, Ettinger, A., Bertsch, A., et al. (2025). Olmo 3. arXiv:2512.13961v1. #link("https://arxiv.org/abs/2512.13961v1")

Allen Institute for AI. Olmo-3-7B-Think model card, revision `d97e442`, accessed December 2026. #link("https://huggingface.co/allenai/Olmo-3-7B-Think")

Young, E. J., Tice, C., Kirch, N., O'Brien, K., Africa, D. D., Radmard, P. (2026). How Does Reinforcement Learning Select for Model Cognition? A Case Study of Verbalised Evaluation Awareness in Olmo 3. arXiv:2612.02221. #link("https://arxiv.org/abs/2612.02221")
