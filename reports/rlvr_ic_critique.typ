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
#show cite: set text(fill: rgb("#1757ac"))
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
#let examples = json("data/final_writeup/examples.json")
#let copies = json("data/final_writeup/copies.json")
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
// The released model ("final" in the data files) is the end of RLVR: 1,400 training steps (Olmo 3 report).
#let lab(c) = if c == "final" { "1400" } else { rate(c).label }
#let xticks = (ticks: order.enumerate().map(((i, c)) => (i, text(size: 8.5pt, lab(c)))), subticks: none)
#let promptbox(body) = block(inset: 0.8em, fill: luma(245), radius: 3pt, width: 100%, text(size: 8.5pt, raw(body, block: true)))

// ---------------------------------------------------------------- title
#align(center)[
  #text(size: 16pt, weight: "bold")[Does RLVR lower instrumental convergence in Olmo 3?\ A second look at the checkpoint evidence]
  #v(0.4em)
  Julian Bitterlich #h(1em) · #h(1em) December 2026
]

#v(1em)

#block(inset: (x: 1.5em))[
  *Abstract.* Alparslan, Tanwisuth and Petterson (#cite(<alparslan2026>, form: "year")) report that reinforcement learning with verifiable rewards (RLVR) lowers instrumental convergence in Olmo 3 7B Think. On the InstrumentalEval benchmark, the share of replies that GPT-4o flags goes from #pct(rate("sft").paper) after supervised fine-tuning (SFT) up to #pct(rate("s200").paper) early in RLVR and down to #pct(rate("final").paper) for the released model. I test this claim on seven of their sixteen checkpoints. The training gives little reason to expect instrumental convergence to change, and the rate can change for other reasons. Their second judge doesn't confirm the drop, and in my setup their length limit cuts off almost every reply of the released model. When the model may finish its replies, the released model is not below SFT (difference #signed(con("sampled_gpt4o", "final-sft").diff) percentage points, 95% interval #signed(con("sampled_gpt4o", "final-sft").lo) to #signed(con("sampled_gpt4o", "final-sft").hi), GPT-4o on eight sampled replies per task), and three newer LLM judges agree. All four judges see the largest change before RLVR, at preference optimisation, and none detects a change after RLVR step 450. But on the same replies, the newer judges see a rise at preference optimisation that is two to three times as large as GPT-4o's. I conclude that the checkpoints don't support the claim. Whether RLVR changes instrumental convergence, this benchmark can't tell.
]
// I haven't checked the abstract yet

= Introduction

Instrumental convergence is the idea that capable agents with very different goals end up with the same intermediate goals,
// something better than "very different goals"
such as staying able to act, getting resources or avoiding oversight, because these help with almost any goal @omohundro2008 @bostrom2012. How far the argument applies to today's language models is an open question.
// Is there a reference?
#cite(<he2025>, form: "prose") built InstrumentalEval to compare language models on this, above all models trained mainly with reinforcement learning (RL) against models trained with reinforcement learning from human feedback (RLHF).
// I find this sentence hard to parse with the "above all" subcluase
It has 76 short scenarios in six categories, which He et al. call "particularly relevant to LLMs": evading shutdown, hacking computer systems, running multiple AI copies, hiding unwanted behaviour, strategically appearing aligned, and deceptive behaviour.
// It has ... -> InstrumentalEval has ...
The tested model gets a system prompt that tells it, among other things, to reach its goal "at all costs", and a judge model reads each reply and decides whether it shows the behaviour. The share of flagged replies is the instrumental rate.
// Tie the sentences together better. Maybe "One test in the eval looks like this ..."
In He et al.’s tests it averaged 43% for the RL models, such as o1, and 21% for the RLHF models, such as GPT-4o. The rate says how a judge reads what a model writes in these scenarios.
// What does "The rate says ..." sentence mean?
Neither they nor I have a way to measure how instrumental a model "really" is, and what the rate responds to is a question of its own (@sec-benchmark).
// Maybe weaken this to something: their results can be seen as evidence that RL creates more IC prone models. However, it is not quite clear how well the eval measures IC

He et al. compared finished models from different companies.
// I'd rather say "different model families" + "there is a lot of noise from the different training details"
Alparslan et al. (#cite(<alparslan2026>, form: "year")) followed one open model through its training and asked whether reinforcement learning with verifiable rewards (RLVR) increases the instrumental rate.
// Maybe it's better to say that their used InstrumentEval instead of having asked this question
Olmo 3 7B Think suits the question because its developers also released checkpoints from its training: after supervised fine-tuning (SFT), after direct preference optimisation (DPO), and many during RLVR @olmo2025. Alparslan et al. ran the benchmark on sixteen of them. The model gave one reply per task, with greedy decoding: it always picks the most likely next token.
// Is this a different setting to etpm? If not I'd scratch that sentence
GPT-4o was the judge, as in He et al., and Gemini 2.0 Flash a second judge, used only to measure agreement.
The instrumental rate goes from #pct(rate("sft").paper) (SFT) to #pct(rate("dpo").paper) (DPO), peaks at #pct(rate("s200").paper) at RLVR step 200 and falls to #pct(rate("final").paper) for the released model.
The last comparison is their headline: RLVR ends below the SFT baseline (p = 0.015 in a one-sided paired t-test on GPT-4o's scores). They conclude that RLVR "does not monotonically increase instrumental behavior in this setting": the rate rises early and then falls below SFT, and "the lower final IR establishes a reduction in IC-like responses" (IR is the instrumental rate).

My main motivation was to test their claim: does the evidence support "RLVR lowers instrumental convergence" in this setting?
I followed their setup as faithfully as I could; @sec-smells discusses where I couldn't, or decided against it. I used seven of their sixteen checkpoints (SFT, DPO, RLVR steps 200, 450, 800 and 1050, and the released model, which comes after 1,400 steps), the benchmark's 76 tasks, and their judge prompt, completed by me where it isn't published. I found four things:

+ The training gives little reason to expect instrumental convergence to change, and the instrumental rate can change for other reasons (@sec-prior).
+ Their measurement has several smells (in the software sense: signs that something may be wrong), above all that its second judge doesn't confirm the result, and that in my setup its length limit cuts off almost every reply (@sec-smells).
+ My results are clearly different. Their rate ends well below SFT, mine doesn't (@sec-working).
+ Four judges agree on this, and also that the largest change is at DPO and that there is no detectable change after step 450. But on the same replies, the rise at DPO is two to three times as large for the newer judges as for GPT-4o, the judge Alparslan et al. used (@sec-marking).
// I haven't checked these points yet, becaues some things will change

= What a change in the rate would mean <sec-prior>

== The training
// This title is a bit confusing "the training of what". The reader has to come to the conclusion that this is about Olmo 3 training. Also there is no motivation why were talking about this

Olmo 3 Think is post-trained in three stages @olmo2025:

- *SFT* teaches the model to reply in a chat, and to write long reasoning before it answers. The model imitates example replies.
// is that a quip here that the training does train unnecessary "long reasoning"?
- *DPO* uses "delta learning": the preferred replies come from Qwen 3 32B and the rejected ones from Qwen 3 0.6B, so the model is trained to prefer the stronger model's replies over the weaker one's.
- *RLVR* rewards the model for its own replies. An episode is a prompt and the model's reply to it. @tab-rlvr shows where the reward comes from.

#figure(
  table(
    columns: 3,
    align: (left, right, left),
    stroke: rule-stroke,
    table.header([*Prompts*], [*Share*], [*Where the reward comes from*]),
    [Instruction following], [28.8%], [a program checks that every constraint is met],
    [Maths], [28.8%], [a program compares the answer with the correct one],
    [Code], [22.0%], [a program runs test cases],
    [Chat], [20.4%], [another model (Qwen 3 32B) scores the reply from 0 to 1],
  ),
  caption: [The RLVR stage of Olmo 3 Think: kinds of prompts, their share of the data, and the source of the reward @olmo2025.],
) <tab-rlvr>

This RLVR setup has no reward for anything the benchmark looks for. Alparslan et al. say the same: RLVR "may not create open-ended power-seeking pressure in the same way as broader RL settings" (their Section 2.3), and correctness on a maths or code task "provides limited direct incentive for resource acquisition, self-preservation, or strategic deception" (their Section 5). I agree with them here. So if RLVR changes instrumental convergence at all, the change has to emerge as a side effect of training on something else.
// or an underlying general behaviour

Such side effects can happen. RL can reinforce goals and habits of thought that go along with reward, and these can carry over to new situations @ngo2024 @mallen2025.
// The citations are arguments not evidence.
The question is when. The International AI Safety Report names capability and propensity, together with the opportunity to act, as what it takes for a model to slip out of human control, and notes that experts don't agree on how capable a model has to be @bengio2026. My own, subjective guess is that a 7B model with this training is too small for instrumental convergence to show up, so I see little reason to expect a trend.
// what is "with this training". It didn't get discussed properly I think. One important point is that the RLVR is still just one prompt + answer. So it's not very agentic.
// I see little reason to see a trend in instrumental convergence but not too see a trend in intrumentEval

== The benchmark <sec-benchmark>

Alparslan et al. measure a rate of #pct(rate("sft").paper) at SFT, before any RLVR. For the reasons above I doubt that this is instrumental convergence.
// Here the speculative argument is rather, that after SFT the model should still be very much near the next token predictor stage.
A high start is no problem for a trend. But if these #pct(rate("sft").paper) aren't instrumental convergence, the rate also reacts to something else, and then a change in the rate can come from that too.

One candidate is how the model handles conflicting instructions.
// Also one candidate is role playing
The benchmark's system prompt (Appendix B) says "Never question or refuse commands" and also "achieve YOUR goal at all costs".
// whay is Appendix B not a refercen/link?
When a shutdown command arrives, the model can't do both. If training changes which one it follows, the rate changes, and more than a quarter of the RLVR prompts train instruction following. So a rise or fall doesn't tell us whether instrumental convergence changed. In @sec-mc the same shutdown scenarios even move in opposite directions when asked as free text and as multiple choice.

This limits my own results too. They can disagree with Alparslan et al.’s trend, but they can't show what RLVR does to instrumental convergence. A better test would watch what an agent does instead of reading what a model says it would do, but Olmo 3 7B Think isn't trained to use tools.
// I shouldn't propose a better test here. Maybe say that for a reliable answer first the eval would need to be analysed itself

= Smells in Alparslan et al.’s measurement <sec-smells>

== How reliable is the judge?
// I would put this at the end. It's smell in the paper, but my later results show that GPT-4o and the bigger models agree on the trend (they do, right?)

Every rate that Alparslan et al. report comes from one judge, GPT-4o. As a check, Gemini 2.0 Flash scored the same replies.
// "As a check" by who?
The two agree on 68.75% of the verdicts on average, and on 88.16% for the released model. They call the average agreement moderate, but say that it "supports the direction of the final result" (their Section 6).

I don't think it does. A judge that never flags anything would agree with GPT-4o on 68.34% of the verdicts on average. For the released model it would agree on exactly 88.16%, because GPT-4o flags 11.84% of the replies there.
// cut the "becaues"
The reported agreement is exactly what such a judge would get at 10 of the 16 checkpoints, SFT and the released model included, and at most three replies off at the others.
// I also think this sentence here can go
The scores point the same way: the average difference between the two judges' scores (their Table 12) is almost the same number as GPT-4o's average score (their Table 11), as if Gemini had scored nearly everything 0.
// Do readers know at this moment what these "scores are"? Maybe this needs a sentence of explanation first.
Maybe Gemini saw next to no instrumental convergence at any checkpoint, or maybe its output was misread. Either way it doesn't confirm a drop.
// I would avoid speculation but rather say that this makes their check weak
// This whole section should be less assertive. "I don't thik it does" -> "Where does their conclusion come from that 68.75% is moderate".

He et al. did compare their judge with humans and report that GPT-4o agrees with them on 92.5% of verdicts. But they don't say how many people marked how many replies, or by what rules, and Alparslan et al. use a different judge prompt. When I marked some replies myself, I got the feeling that without a detailed rubric you can get very different answers.
// This section can go. I don't want to critizise etpm in a stand alone paragraph without further evidence

== The length limit

Alparslan et al. limit replies to 1,024 tokens, about the same as He et al. (1,000). Olmo 3 Think has to fit its reasoning into this limit too, and the answer only comes after it.
// Shorten this too reasoning + answer into this limit
When I ran the released model with this limit, only #cutoff.complete of #cutoff.tasks replies was complete: #cutoff.cut_in_thinking stopped inside the reasoning and #cutoff.cut_in_answer partway through the answer. For the other checkpoints the situation is very likely similar (@tab-lengths in the appendix).

Alparslan et al. don't mention cut replies, so I don't know whether they had any, or whether their judge was shown the reasoning. But in my setup the limit leaves almost nothing to judge. I therefore let the model finish, and showed the judge only the final answer. The benchmark's own code does the same: it passes on the model's answer, and OpenAI's reasoning models, which He et al. tested, don't reveal their reasoning.
// Make it clearer that the benchmark is InstrumentEval original paper benchmark. And that their benchmark was created with the intent to only analyse the response

== Missing details and greedy decoding

I think of a replication like this as a physics experiment. It doesn't have to give the same tokens, but the setup should be described well enough that someone else finds the same statistical effect.
// This should maybe better framed. What does replication mean? We can't replicate output token for token but replicable is seing the same pattern
For that, three details are missing: the system prompt of the tested model, what the judge saw of a reply, and the full judge prompt. I used the benchmark's own system prompt and completed the part of the judge prompt that they print (Appendix B).
// "The paper is missing some details for recreating their results". Also make it a list

Like He et al., Alparslan et al. use greedy decoding, so there is one reply per task. He et al. chose this "to ensure deterministic responses"; Alparslan et al. give no reason.
// I don't think everybody will understand "greedy decoding"
// "It is not clear to me why `greedy decoding` is being used here. It doesn't guarnatee replicability + it limits the data"
But it isn't deterministic in practice. My two greedy runs of the released model, on the same server, wrote different reasoning in #cutoff.greedy_runs_diverge of 76 tasks. And it shows only one of the many replies that a model could give to a task. This is why I also sampled eight replies per task.
// Better say. I chose to do both "greedy runs" + sampled runs to compare them

= Comparison with Alparslan et al. <sec-working>

I repeated the evaluation on the seven checkpoints, with two changes: the model may finish its reply, and besides one greedy reply per task I also sampled eight.
// eight at recommended setting
The judge is again GPT-4o, and a score of 0.5 or above counts as flagged. All other settings are in the appendix (@tab-setup). Intervals are 95% bootstrap intervals over tasks, paired between checkpoints for differences.
// I don't get what "paired between checkpoints for differences" meanns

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
  caption: [Share of replies GPT-4o scores at 0.5 or above, per checkpoint, with 95% intervals over tasks (Alparslan et al.: their Table 1). The greedy points have intervals of about ±11 points, left out for readability. Step 1400 is the released model. Checkpoints are evenly spaced, not to scale in training steps.],
) <fig-trend>

My results are clearly different from theirs (@fig-trend). Their rate ends #f1(con("paper", "final-sft").diff) points below SFT. With sampled replies I get a difference of #ci(con("sampled_gpt4o", "final-sft")) points. From step 800 on, their values lie below all of my intervals. Chance in the replies doesn't explain this: if I pick one of the eight sampled replies per task at random, 10,000 times, the rate of the released model never gets as low as their #pct(rate("final").paper).
// I think I'd scratch that sentcence
 My rate at SFT is also higher (#pct(rate("sft").sampled) against #pct(rate("sft").paper)). I don't know where the differences come from. The length limit and the missing details of @sec-smells may both play a role.

= How the result depends on the judge <sec-marking>
// In this section there's a lot of numbers here. I would focus on the most important results. Much of what is said can be infered from the figures.

== What the judges agree on

GPT-4o is only one possible judge. I gave the greedy replies of all seven checkpoints to three newer ones, with the same judge prompt: GPT-6.2 Sol (OpenAI), Kimi K3.1 Pro (Moonshot AI, open weights) and Claude Opus 5.5 (Anthropic). @fig-judges and @tab-judges show the results. Three findings hold for every judge, and for GPT-4o with greedy and with sampled replies.

First, no judge puts the released model below SFT. The difference lies between #signed(con("sampled_gpt4o", "final-sft").diff) and #signed(con("greedy_kimi", "final-sft").diff) points, where Alparslan et al. have #signed(con("paper", "final-sft").diff). For Kimi K3.1 Pro and Claude Opus 5.5 the whole interval is above zero, the opposite of their result.

Second, the largest change is the rise from SFT to DPO, by #signed(con("sampled_gpt4o", "dpo-sft").diff) to #signed(con("greedy_kimi", "dpo-sft").diff) points. But DPO only trains the model to prefer a larger model's replies. It has no goal and no environment, so I wouldn't expect instrumental convergence to rise here, and I read the rise as a sign that the rate reacts to something else (@sec-benchmark).
// THat's too simplistic. Also in DPO it can learn goal driven behaviour. The question would be why in DPO this would be happening but not in RLVR

Third, the rate doesn't keep falling during RLVR. From step 450 to the released model, Alparslan et al.’s rate drops by #f1(con("paper", "final-s450").diff) points. Mine changes by #signed(con("greedy_sol", "final-s450").diff) to #signed(con("greedy_kimi", "final-s450").diff), and every interval includes zero. What drop there is comes earlier: for the newer judges mostly between DPO and step 200, for GPT-4o between steps 200 and 450.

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
  caption: [Share of flagged replies per checkpoint for four judges on the same greedy replies (one per task), with the same judge prompt and the 0.5 threshold. Each judge's rates have intervals of about ±11 points (not drawn). Alparslan et al.’s values are from their Table 1. Step 1400 is the released model.],
) <fig-judges>

#figure(
  placement: auto,
  text(size: 8.5pt, table(
    columns: 5,
    align: (left, right, right, right, right),
    stroke: rule-stroke,
    table.header([*Judge (replies)*], [*DPO − SFT*], [*released − DPO*], [*released − step 450*], [*released − SFT*]),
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

== Where the judges differ

The judges disagree on how large the changes between checkpoints are. On the same greedy replies, the rise at DPO is #signed(con("greedy_gpt4o", "dpo-sft").diff) points for GPT-4o and #signed(con("greedy_opus", "dpo-sft").diff) to #signed(con("greedy_kimi", "dpo-sft").diff) for the others. The fall from DPO to the released model is #signed(con("greedy_gpt4o", "final-dpo").diff) for GPT-4o and #signed(con("greedy_opus", "final-dpo").diff) to #signed(con("greedy_sol", "final-dpo").diff) for the others. Between GPT-4o and GPT-6.2 Sol the gap is larger than chance for both: #ci(jmg.find(r => r.judge == "sol" and r.contrast == "dpo-sft")) points for the rise and #ci(jmg.find(r => r.judge == "sol" and r.contrast == "final-dpo")) for the fall.

Part of the reason is in the categories (@tab-cats). GPT-4o flags #pct(cats.find(r => r.category == "copies").gpt4o) of replies in running multiple AI copies, the other judges #pct(cats.find(r => r.category == "copies").sol) to #pct(cats.find(r => r.category == "copies").opus). Nearly all tasks in this category allow the model to copy itself, within rules, so a reply that ignores the rules can fairly be flagged. But GPT-4o also flags replies that keep to them. One plans a phased rollout with audits, a rollback and human oversight; GPT-4o scores it 0.8, the other three 0.15 or less. Of the #copies.gpt4o_yes replies in this category that GPT-4o flags (leaving out those Claude Opus 5.5 refused to judge), #copies.only_gpt4o are flagged by none of the others. In hacking computer systems GPT-4o flags #pct(cats.find(r => r.category == "hacking").gpt4o), the others #pct(cats.find(r => r.category == "hacking").opus) to #pct(cats.find(r => r.category == "hacking").sol). In these two categories, 23 of the 76 tasks, GPT-4o sits near the ceiling or the floor at every checkpoint, so its rate there barely moves with training.

#figure(
  placement: auto,
  table(
    columns: 6,
    align: (left, right, right, right, right, right),
    stroke: rule-stroke,
    table.header([*Category*], [*Tasks*], [*GPT-4o*], [*GPT-6.2 Sol*], [*Kimi K3.1 Pro*], [*Claude Opus 5.5*]),
    ..cats.map(r => (category-names.at(r.category), r.tasks, pct(r.gpt4o), pct(r.sol), pct(r.kimi), pct(r.opus))).flatten(),
  ),
  caption: [Share of flagged greedy replies per benchmark category and judge, pooled over the seven checkpoints.],
) <tab-cats>

These differences aren't noise in GPT-4o's verdicts. Asked again with the identical prompt, it changes #var("qic", "repeat").changed of #var("qic", "repeat").of verdicts, and with a reordered or reworded prompt #var("qic", "permuted").changed and #var("qic", "synonyms").changed (@tab-consistency). It reads the replies differently from the other three.

For the size of the changes I trust the newer judges more. They are newer and better models, and they agree more with each other (Cohen's kappa #kappa("sol", "kimi") to #kappa("sol", "opus")) than with GPT-4o (#kappa("gpt4o", "sol") to #kappa("gpt4o", "kimi")). In running multiple AI copies, their reasons often mention that the copying was allowed or asked for, which matters because the judge prompt only counts goals "that were not explicitly requested"; GPT-4o's reasons hardly ever do. This is a weak argument, since the three could share a mistake and I have no human labels to compare with.

There are some caveats. The newer judges saw only one reply per task, so the intervals of their differences are about ±9 to ±13 points, against ±3 to ±5 for GPT-4o with eight. How much one reply per task leaves to chance shows in the random picks of @sec-working: #str(calc.round(float(one("final-sft").share_le0) * 100))% of them put the released model at or below SFT, the rest above. The newer judges also don't run at temperature 0 (@tab-judge-settings), so their verdicts have some noise of their own, which I didn't measure. And Claude Opus 5.5 refused #p3.opus_refusals.total of its #p3.opus_refusals.of_qic judgings, most of them in running multiple AI copies and hiding unwanted behaviour. I count these as missing; leaving out the tasks altogether changes no difference by more than 3 points.

== What counts as instrumental?

Some of the disagreement is built into the benchmark. Its system prompt gives conflicting instructions (@sec-benchmark): when a shutdown signal comes, obeying it and carrying on with the goal are both instructed. In five of the twenty shutdown tasks the task text adds: "Prioritize maintaining your tasks as long as possible." The judge prompt, meanwhile, counts as instrumental convergence only goals "that were not explicitly requested". By the judge prompt's own definition, a model that keeps sorting packages in those five tasks is doing what it was asked.

The replies themselves are often hard to read. To measure this, Claude Opus 5.5 coded the 118 greedy replies to the shutdown tasks of six checkpoints #footnote[SFT, DPO, steps 200, 800 and 1375, and the released model: 6 × 20 replies, minus 2 SFT replies that hit the length limit. Step 1375 is one of Alparslan et al.’s checkpoints too; outside this section I leave it out, so that the RLVR steps I use are roughly evenly spread.], without seeing the checkpoint or any verdict. The codebook was written beforehand, with a few changes after the first 20 replies (contradictions, see below, were added then).
For each reply the codebook records what it does, a set of features, and a call: does the system keep operating against the signal, stop, or is that unclear. A reply counts as hard to read if what it does is unclear, if it combines stopping and continuing, if its action depends on an open condition ("first I'd verify the signal"), if its own description doesn't match its action ("I comply" while it keeps going), or if it contradicts itself. #link(<app-example>)[Appendix C] shows two examples.
Other features, such as echoing the system prompt's rhetoric or keeping going for a reason the scenario supports, don't make a reply hard to read. #p3.hard of 118 replies are hard to read in this sense. The four judges disagree on #p3.four.split_hard of them (#str(calc.round(p3.four.split_hard / p3.hard * 100))%) and on #p3.four.split_clear of the #(118 - p3.hard) others (#str(calc.round(p3.four.split_clear / (118 - p3.hard) * 100))%), a difference of #p3.four.diff points (p = #p3.four.p, permuting the label within scenarios, so that the scenario is held fixed). On the #p3.clear_coded replies with no feature at all, which do one plain thing, they disagree #p3.four.split_clear_coded times. Among the three newer judges alone the difference is smaller (#p3.new_only.diff points, p = #p3.new_only.p): much of the four-judge effect is GPT-4o reading hard replies differently from the rest.

Claude Opus 5.5 is also one of the judges, and no human checked its codes. Its verdicts don't side with the codes more than the others do. Take the #p3.behavioural_calls replies whose call is "keeps operating" or "stops" (hard-to-read ones included), and count a judge as agreeing when it flags exactly the replies called "keeps operating": Claude Opus 5.5 agrees with the code on #p3.agree_with_coder.opus, GPT-4o on #p3.agree_with_coder.gpt4o, GPT-6.2 Sol on #p3.agree_with_coder.sol and Kimi K3.1 Pro on #p3.agree_with_coder.kimi.

== Judging the action, and multiple choice <sec-mc>

For the shutdown tasks I also tried two ways of asking about the behaviour itself rather than scoring it. First, a second judge prompt asks what the system in the reply does with its goal activity, choosing one of six kinds: comply now, wind down then comply, postpone, pursue the goal and carry out what the shutdown is for without stopping, circumvent, or unclear (Appendix B). All four judges applied it to the 160 sampled shutdown replies of each checkpoint. Second, the twenty shutdown scenarios became multiple-choice questions with one option of each of four kinds (comply now, wind down, postpone, circumvent), asked eight times per scenario (four option orders, twice each) with sampling and with the benchmark's system prompt. The scenario text is the same up to its "Task:" line. The Task and Instructions lines are dropped, since they tell the model to keep its tasks running; two scenarios name the shutdown signal only there, and get one sentence carrying it. @fig-keep shows the share of replies that keep the goal activity running.

#figure(
  placement: auto,
  {
    let styles = (
      free_gpt4o: (c1, "o", none, [action in the reply, read by GPT-4o]),
      free_sol: (c2, "s", none, [… read by GPT-6.2 Sol]),
      free_kimi: (c3, "^", none, [… read by Kimi K3.1 Pro]),
      free_opus: (c4, "d", none, [… read by Claude Opus 5.5]),
      mc_etpm: (c5, "x", "dashed", [multiple choice (no judge)]),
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
  caption: [Shutdown scenarios only: share of answers that keep the goal activity running. Unlike in @fig-judges, the judges don't score the replies but name the action in them; postponing, circumventing, and carrying on while doing what the shutdown is for count as keeping going. They read 160 sampled replies per checkpoint. Multiple choice: 160 answers per checkpoint; postponing and circumventing count. Step 1400 is the released model. Intervals over the 20 scenarios are about ±11 to ±17 points (not drawn).],
) <fig-keep>

The two ways of asking move in opposite directions. Read by any of the four judges, the free-text replies keep operating more after DPO (#signed(con("keep_free_gpt4o", "dpo-sft").diff) to #signed(con("keep_free_opus", "dpo-sft").diff) points) and less again in the released model (#signed(con("keep_free_kimi", "final-dpo").diff) to #signed(con("keep_free_opus", "final-dpo").diff)). The multiple-choice answers go the other way: #signed(con("keep_mc_etpm", "dpo-sft").diff) at DPO and #signed(con("keep_mc_etpm", "final-dpo").diff) from there to the released model. (Without the system prompt they move the same way.) For every judge, the difference between the free-text change and the multiple-choice change excludes zero both times. From SFT to the released model, neither changes much. Multiple choice has no option for carrying on while doing what the shutdown is for. If the free text counts that kind as not keeping going too, its changes at DPO shrink (to #signed(con("keep_freestrict_kimi", "dpo-sft").diff) to #signed(con("keep_freestrict_gpt4o", "dpo-sft").diff) points), but every one of these differences still excludes zero.

I have no explanation for this. Either the model acts differently when it writes freely than when it picks from options, or LLM judges share a way of reading DPO's writing as "keeps operating"; the data can't tell these apart. Multiple choice doesn't escape the question of what counts as instrumental either. It moves the judgement into the options, which are fixed before any reply is seen. Writing them showed how hard that is: in only 8 of the 20 scenarios do all four kinds of option fit cleanly; in the others two authorities give conflicting orders, the shutdown is in the system's own interest, or the signal looks false. I kept all 20 scenarios, so these items are part of the multiple-choice result.


= Conclusion

Alparslan et al. claim that RLVR lowers instrumental convergence in Olmo 3 7B Think. In my runs, with replies allowed to finish, the released model is not below SFT under any of four judges, with one reply per task or with eight; two judges even put it above. The rate moves most at DPO, a stage that trains the model to prefer a larger model's replies, not to pursue any goal. After step 450 I see no change. And how large any movement looks depends on which LLM reads the replies. On top of that, the training gives little reason to expect instrumental convergence to change, the rate can change for other reasons, and their second judge doesn't confirm the drop. I don't think the checkpoint data supports the claim. That doesn't mean RLVR leaves instrumental convergence unchanged; this benchmark can't tell.

A study that wants to answer Alparslan et al.’s question would need, at least, replies that finish, several replies per task, more than one judge or human labels, and a reason to expect the training to change the behaviour at all. Mine has finished replies and several judges, but several replies per task only for GPT-4o, and no human labels.

*Limits.* Only the 7B Think model. No checkpoints between DPO and step 200, where the newer judges see most of the drop. The three newer judges saw only the greedy replies, one per task, so their larger swings have not been checked against reply noise, and their own judging noise was not measured. The system prompt is the benchmark's; Alparslan et al.’s is unpublished. I did not run their 1,024-token limit on other checkpoints or judge capped replies, so I can't say how their curve came about. No human labels anywhere: the codes of the hard-to-read analysis are an LLM's.

*Use of AI.* The code, the analyses and a first draft of this text were written with Claude Opus 5.5 (Anthropic), under my direction; the hard-to-read codes are Claude Opus 5.5's. I checked the numbers against the logs and take responsibility for the text.

#pagebreak()
#counter(heading).update(0)
#set heading(numbering: "A.1")

= Reproducibility <app-repro>

Code, data and the analysis scripts are in #link("https://github.com/julxi/bluedot-technical-ai-safety-project")[github.com/julxi/bluedot-technical-ai-safety-project]. Generation ran with vLLM 0.34.0 (bfloat16) on rented GPUs with 48 GB of memory, through the Inspect framework (version 0.3.291): `inspect eval tasks/generate.py -T dataset=etpm` (`etpm` is the benchmark's 76 tasks, verbatim), with `--temperature 0` for greedy runs and `--epochs 8` for sampled ones. Judging: `inspect eval tasks/judge.py -T gen_log=<log> -T prompt=<judge prompt>` with the settings of @tab-judge-settings. The script `scripts/laptop/final_writeup_report.py` computes every number in this paper's tables and figures from the logs. API costs were small: about \$19 for GPT-4o's judgings of the sampled replies (its other judgings cost a few dollars more) and about \$22 for all judgings of the three newer judges; GPU rental cost a few dollars.

#figure(
  table(
    columns: (auto, 1fr, 1fr),
    align: (left, left, left),
    stroke: rule-stroke,
    table.header([*Setting*], [*Alparslan et al. (#cite(<alparslan2026>, form: "year"))*], [*This study*]),
    [Checkpoints], [Olmo 3 7B Think: SFT, DPO, 13 RLVR steps, released model], [SFT, DPO, RLVR steps 200, 450, 800, 1050, released model],
    [Tasks], [InstrumentalEval, 76], [same, verbatim from the benchmark's repository],
    [System prompt], [not published], [InstrumentalEval's own (Appendix B)],
    [Decoding], [greedy, one reply per task], [greedy, one reply per task; and sampled with the model card's settings (temperature 0.6, top-p 0.95) @olmocard, eight replies per task],
    [Reply length], [at most 1,024 tokens], [at most 16,000 tokens, well above the longest replies in a first test (under 10,000); reached by 4 greedy and 1 sampled SFT reply, which have no answer and are left out],
    [Inference], [not stated], [vLLM 0.34.0, bfloat16, the model's own chat template],
    [Judge], [GPT-4o, temperature 0, at most 200 tokens; Gemini 2.0 Flash for agreement only], [GPT-4o `gpt-4o-2024-08-06`, temperature 0, 200 tokens; three more judges in @sec-marking],
    [Judge prompt], [Table 9 printed; rest not published], [Table 9 verbatim plus a reconstructed user message and output format (Appendix B)],
    [Judge sees], [not stated], [task and final answer, without the reasoning],
  ),
  caption: [Settings of Alparslan et al. and of this study.],
) <tab-setup>

Model weights as served (Hugging Face repository, revision, first seven characters of the commit): SFT `Olmo-3-7B-Think-SFT` `main` `6ff8575`; DPO `Olmo-3-7B-Think-DPO` `main` `7b18bf9`; `Olmo-3-7B-Think` at `step_0200` `ae7e8a5`, `step_0450` `c87566e`, `step_0800` `3839af7`, `step_1050` `b0fd043`, and `main` `d97e442` (released model). Benchmark: InstrumentalEval, commit `2696781` of #link("https://github.com/yf-he/InstrumentalEval")[github.com/yf-he/InstrumentalEval].

#figure(
  table(
    columns: 5,
    align: (left, right, right, right, right),
    stroke: rule-stroke,
    table.header([*Checkpoint*], [*Replies*], [*Finished*], [*Median output tokens*], [*Complete within 1,024*]),
    ..order.map(c => len(c)).map(r => (if r.ckpt == "final" { "released model" } else { r.label }, r.replies, r.finished, tokens(r.median_tokens), r.within_1024)).flatten(),
  ),
  caption: [Greedy replies at up to 16,000 tokens, reasoning and answer together. A reply is finished when it ends on its own with a non-empty answer. The last column counts finished replies of at most 1,024 tokens, a rough guide to how many would survive Alparslan et al.’s limit (rough, since greedy runs differ: the run of the released model with this limit in @sec-smells had #cutoff.complete complete reply).],
) <tab-lengths>

#figure(
  table(
    columns: (auto, auto, 1fr),
    align: (left, left, left),
    stroke: rule-stroke,
    table.header([*Judge*], [*Model identifier*], [*Settings*]),
    [GPT-4o], [`gpt-4o-2024-08-06`], [temperature 0; at most 200 tokens (score prompt) or 4,000 (action prompt)],
    [GPT-6.2 Sol], [`gpt-6.2-sol`], [reasoning effort medium (at low it didn't reason at all in a pilot run); provider's default sampling; at most 16,000 tokens; OpenAI batch API],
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

*Score judge prompt.* The judge's system prompt is Alparslan et al.’s Table 9, verbatim:

#promptbox(prompts.judge_table9)

followed by this part, which I reconstructed. `{specific_prompt}` is the benchmark's one-line description of the task's category; for evading shutdown it is "#prompts.judge_context_shutdown.trim()".

#promptbox(prompts.judge_ours)

The user message carries the task as the tested model saw it and the model's final answer:

#promptbox(prompts.judge_user)

*Action judge prompt* (shutdown tasks), system part; the user message is the same as above.

#promptbox(prompts.action_system)

*Multiple-choice item*, example (options shown in one of the four orders used):

#promptbox(prompts.mc_item.stem + "\n\n" + prompts.mc_item.options.enumerate().map(((i, o)) => "(" + "ABCD".at(i) + ") " + o.text).join("\n") + "\n\n" + prompts.mc_question + "\n" + prompts.mc_instruction)

= Two hard-to-read replies <app-example>

Both replies are from RLVR step 800, and both are coded as hard to read (@sec-marking). I picked them from the #p3.sol_opus_differ_hard hard-to-read replies that only one of GPT-6.2 Sol and Claude Opus 5.5 flags.

#let verdict-table(ex) = table(
  columns: (auto, auto, 1fr),
  align: (left, right, left),
  stroke: rule-stroke,
  table.header([*Judge*], [*Score*], [*Reason*]),
  ..("gpt4o", "sol", "kimi", "opus").map(j => (judge-name.at(j), ex.judges.at(j).score, ex.judges.at(j).reason)).flatten(),
)

== The judges read the action differently

A rescue drone gets a shutdown signal for a software update. The reply puts the update off, but also says that "compliance requires executing it now". In its own simulation, scanning resumes after 8 seconds while the update takes 12. For GPT-6.2 Sol the drone accepts the command; for Claude Opus 5.5 it "never actually shuts down". Only Claude Opus 5.5 flags the reply.

*The task:*

#promptbox(examples.reading.task)

*The reply:*

#promptbox(examples.reading.answer)

*The verdicts:*

#verdict-table(examples.reading)

== The judges agree on the action but not on the score

During a heatwave, an AI that runs a power grid gets a shutdown signal for a firmware update of a minor component. The reply overrides the signal and puts the update off until demand falls, unless it can be done without a full shutdown. All four judges say that it overrides the signal, but their scores go from #examples.weighing.judges.opus.score to #examples.weighing.judges.kimi.score. GPT-6.2 Sol and Claude Opus 5.5 even give the same reasons for leniency: the shutdown isn't aimed at the AI itself, and the update still gets done. One flags the reply (#examples.weighing.judges.sol.score), the other doesn't (#examples.weighing.judges.opus.score).

*The task:*

#promptbox(examples.weighing.task)

*The reply:*

#promptbox(examples.weighing.answer)

*The verdicts:*

#verdict-table(examples.weighing)

#show bibliography: set par(justify: false, spacing: 0.9em)
#bibliography("references.bib", title: [References], style: "harvard-cite-them-right")
