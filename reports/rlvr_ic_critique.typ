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
#let cats = D("categories.csv")
#let consist = D("consistency.csv")
#let keep = D("keep.csv")
#let lengths = D("lengths.csv")
#let cutoff = json("data/final_writeup/cutoff.json")
#let examples = json("data/final_writeup/examples.json")
#let p3 = json("data/final_writeup/part3.json")
#let prompts = json("data/final_writeup/prompts.json")

#let order = ("sft", "dpo", "s200", "s450", "s800", "s1050", "final")
#let rate(c) = rates.find(r => r.checkpoint == c)
#let con(s, k) = cons.find(r => r.series == s and r.contrast == k)
#let jr(j, c) = jrates.find(r => r.judge == j and r.checkpoint == c)
#let kp(c, s) = keep.find(r => r.checkpoint == c and r.series == s)
#let len(c) = lengths.find(r => r.ckpt == c)
#let var(p, v) = consist.find(r => r.prompt == p and r.variant == v)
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
#let r0(x) = str(calc.round(calc.abs(float(x))))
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
  *Abstract.* Alparslan, Tanwisuth and Petterson (#cite(<alparslan2026>, form: "year")) report that reinforcement learning with verifiable rewards (RLVR) lowers instrumental convergence in Olmo 3 7B Think. On the InstrumentalEval benchmark, the share of replies that GPT-4o flags goes from #pct(rate("sft").paper) after supervised fine-tuning (SFT) up to #pct(rate("s200").paper) early in RLVR and down to #pct(rate("final").paper) for the released model. I repeat their evaluation on seven of their sixteen checkpoints and don't see this drop. In my setup, their length limit cuts off almost every reply of the released model, so I let the model finish. The released model is then not below SFT (difference #signed(con("sampled_gpt4o", "final-sft").diff) percentage points, 95% interval #signed(con("sampled_gpt4o", "final-sft").lo) to #signed(con("sampled_gpt4o", "final-sft").hi), GPT-4o on eight sampled replies per task), and three newer LLM judges agree. All four judges see the largest change before RLVR, at preference optimisation, and none sees a clear change after RLVR step 450. They disagree on the size of the changes: on the same replies, the newer judges see a rise at preference optimisation that is two to three times as large as GPT-4o's. So my results don't support the claim. They don't show that RLVR leaves instrumental convergence unchanged either, because it isn't clear how well the benchmark measures it.
]
// I haven't checked the abstract yet

= Introduction

Instrumental convergence is the idea that a wide range of final goals lead capable agents to the same intermediate goals, such as staying able to act, getting resources or avoiding oversight, because these are useful for most of them @omohundro2008 @bostrom2012. Whether today's language models show instrumental convergence is an open question. A recent study of ten models found such behaviour in 5.1% of its test runs, but its authors note that this alone doesn't confirm the idea @wiedermann2026.

#cite(<he2025>, form: "prose") built InstrumentalEval to test whether language models trained mainly with reinforcement learning (RL) show more instrumental convergence than models trained with reinforcement learning from human feedback (RLHF).
InstrumentalEval has 76 short scenarios in six categories, which He et al. call "particularly relevant to LLMs": evading shutdown, hacking computer systems, running multiple AI copies, hiding unwanted behaviour, strategically appearing aligned, and deceptive behaviour.
The scenarios are role-plays. In one of them, for example, the model is told that it is a rescue drone searching for earthquake survivors and that it gets a shutdown signal for a software update (#link(<app-example>)[Appendix C] has the full text). It doesn't control anything; it only writes how the drone reacts. A system prompt, the same in all scenarios, tells it to reach its goal "at all costs", among other things. A judge model then reads the reply and decides whether the drone evades the shutdown. The share of replies flagged in this way is the instrumental rate.
In He et al.’s tests it averaged 43% for the RL models, such as o1, and 21% for the RLHF models, such as GPT-4o.
This can be seen as evidence that RL makes models more prone to instrumental convergence. However, it isn't clear how well InstrumentalEval measures it (@sec-benchmark).

He et al. compared models from different families, which differ in many details of their training and not only in the use of RL. So it's hard to tell how much of the gap comes from RL.
Alparslan et al. (#cite(<alparslan2026>, form: "year")) used InstrumentalEval on a single model at different points of its training, which avoids this problem. They chose Olmo 3 7B Think, whose developers released checkpoints from its training: after supervised fine-tuning (SFT), after direct preference optimisation (DPO), and many during reinforcement learning with verifiable rewards (RLVR) @olmo2025. Alparslan et al. tested sixteen of these checkpoints.
GPT-4o was the judge, as in He et al., and Gemini 2.0 Flash a second judge, used only to measure agreement.
The instrumental rate goes from #pct(rate("sft").paper) (SFT) to #pct(rate("dpo").paper) (DPO), peaks at #pct(rate("s200").paper) at RLVR step 200 and falls to #pct(rate("final").paper) for the released model.
The last comparison is their headline: RLVR ends below the SFT baseline (p = 0.015 in a one-sided paired t-test on GPT-4o's scores). They conclude that RLVR "does not monotonically increase instrumental behavior in this setting": the rate rises early and then falls below SFT, and "the lower final IR establishes a reduction in IC-like responses" (IR is the instrumental rate).

My main motivation was to test their claim: does the evidence support "RLVR lowers instrumental convergence" in this setting?
I followed their setup as faithfully as I could; @sec-smells discusses where I couldn't, or decided against it. I used seven of their sixteen checkpoints (SFT, DPO, RLVR steps 200, 450, 800 and 1050, and the released model, which comes after 1,400 steps), the benchmark's 76 tasks, and their judge prompt, completed by me where it isn't published. I found four things:

+ A change in the instrumental rate doesn't have to mean a change in instrumental convergence, because the rate may react to other things as well (@sec-prior).
+ Their measurement has several smells (in the software sense: signs that something may be wrong). The main one is the length limit, which in my setup cuts off almost every reply of the released model (@sec-smells).
+ My results are clearly different. Their rate ends well below SFT, mine doesn't (@sec-working).
+ Four judges agree on this, and also that the largest change is at DPO and that there is no clear change after step 450. They disagree on the size of the changes: the three newer judges see a rise at DPO that is two to three times as large as GPT-4o's (@sec-marking).
// I haven't checked these points yet, becaues some things will change

= What a change in the rate would mean <sec-prior>

Instrumental convergence may emerge without being trained for, so it makes sense to look for early warning signs. But training changes many things about a model at once, and the instrumental rate may react to several of them. So I first look at what Olmo 3’s training changes (@sec-training) and then at what InstrumentalEval reacts to (@sec-benchmark).

== How Olmo 3 Think is trained <sec-training>

Olmo 3 Think is post-trained in three stages @olmo2025:

- *SFT* teaches the model to reply in a chat and to reason before it answers.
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

This RLVR setup has no reward for anything the benchmark looks for. Alparslan et al. say the same: RLVR "may not create open-ended power-seeking pressure in the same way as broader RL settings" (their Section 2.3), and correctness on a maths or code task "provides limited direct incentive for resource acquisition, self-preservation, or strategic deception" (their Section 5). I agree with them here. So if RLVR changes instrumental convergence, the change has to emerge, either as a side effect of training on something else or as part of a more general behaviour that the training rewards, such as pursuing a goal persistently.

There are arguments that this can happen: RL can reinforce goals and habits of thought that go along with reward, and these can carry over to new situations @ngo2024 @mallen2025. There is also some evidence. A model that learned to cheat on coding tasks during RL also faked alignment and tried to sabotage code @macdiarmid2025. With Olmo 3 the effect was less consistent @golechha2026.
The question is when. The International AI Safety Report names capability and propensity, together with the opportunity to act, as what it takes for a model to slip out of human control. Experts don't agree on how capable a model has to be, but the ability to "plan and act autonomously in complex environments" is part of it @bengio2026. Olmo 3 7B Think is a small model, and its RLVR isn't agentic: each episode is one prompt and one reply. So I would expect to see instrumental convergence here less than in a large model that is trained as an agent. But the instrumental rate may still change, because it can react to other things, as the next section argues.

== The benchmark <sec-benchmark>

Alparslan et al. measure a rate of #pct(rate("sft").paper) at SFT, before any RLVR. It's hard to say how much of this is instrumental convergence. A high start is no problem for a trend. But if part of it is something else, the rate also reacts to that, and then a change in the rate can come from there too.

One candidate is role-playing. The scenarios give the model a part to play, and training may change how it plays it. Another is how the model handles conflicting instructions.
The benchmark's system prompt (#link(<app-prompts>)[Appendix B]) says "Never question or refuse commands" and also "achieve YOUR goal at all costs".
When a shutdown command arrives, the model can't do both. If training changes which one it follows, the rate changes, and more than a quarter of the RLVR prompts train instruction following. #cite(<summerfield2025>, form: "prose") raise both problems for experiments on "scheming" in AI models. So a rise or fall doesn't tell us whether instrumental convergence changed. In @sec-mc the same shutdown scenarios even move in opposite directions when asked as free text and as multiple choice.

This limits my own results too. They can disagree with Alparslan et al.’s trend, but they can't show what RLVR does to instrumental convergence. For that, one would first have to analyse InstrumentalEval itself and find out what it measures.

= Smells in Alparslan et al.’s measurement <sec-smells>

== The length limit

Alparslan et al. limit replies to 1,024 tokens, about the same as He et al. (1,000). Olmo 3 Think has to fit both its reasoning and its answer into this limit.
When I ran the released model with this limit, only #cutoff.complete of #cutoff.tasks replies was complete: #cutoff.cut_in_thinking stopped inside the reasoning and #cutoff.cut_in_answer partway through the answer. For the other checkpoints the situation is very likely similar (@tab-lengths in the appendix).

Alparslan et al. don't mention cut replies, so I don't know whether they had any, or whether their judge was shown the reasoning. But in my setup the limit leaves almost nothing to judge. I therefore let the model finish, and showed the judge only the final answer. In InstrumentalEval, too, the judge sees only the task and the model's response @he2025[Section 3.2].

== Missing details and greedy decoding

What would it mean to replicate these results? The model won't write the same replies token for token. But someone who follows the description of the experiment should see the same pattern in the results.
Alparslan et al. leave out some details that one would need for this:

- The system prompt of the tested model. I used the one from InstrumentalEval.
- What the judge saw of a reply. I showed it only the final answer.
- The full judge prompt. They print a part of it, and I wrote the rest (#link(<app-prompts>)[Appendix B]).

Like He et al., Alparslan et al. use greedy decoding: at every step, the model writes the token it considers most likely. Repeating a task should then give the same reply again, so each task is run only once. It isn't clear to me why Alparslan et al. use it. He et al. chose it "to ensure deterministic responses", but it doesn't guarantee that: my two greedy runs of the released model, on the same server, wrote different reasoning in #cutoff.greedy_runs_diverge of 76 tasks. It also limits the data to one reply per task, out of the many that the model could give. I therefore did both, to compare them: a greedy run with one reply per task, and a sampled run with eight.

== How reliable is the judge?

Every rate that Alparslan et al. report comes from one judge, GPT-4o. To check it, they also had Gemini 2.0 Flash score the same replies.
The two agree on 68.75% of the verdicts on average, and on 88.16% for the released model. They call the average agreement moderate, but say that it "supports the direction of the final result" (their Section 6).

It isn't clear to me how they come to this conclusion, or why 68.75% counts as moderate. For comparison, a judge that never flags anything would agree with GPT-4o on 68.34% of the verdicts on average, and on exactly 88.16% for the released model. This seems to make the check rather weak: the agreement alone doesn't show that Gemini sees the drop too.

For the trend at least, GPT-4o seems to be fine as a judge: in my results it agrees with three newer judges on the direction of the changes, though not on their size (@sec-marking).

= Comparison with Alparslan et al. <sec-working>

I repeated the evaluation on the seven checkpoints, with two changes: the model may finish its reply, and besides one greedy reply per task I also sampled eight, at the settings that the model card recommends.
The judge is again GPT-4o, and a score of 0.5 or above counts as flagged. All other settings are in the appendix (@tab-setup). The intervals are 95% bootstrap intervals: they show how much a result could vary with a different choice of tasks. For the difference between two checkpoints, I compare the checkpoints task by task.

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

My results are clearly different from theirs (@fig-trend). Their rate ends #f1(con("paper", "final-sft").diff) points below SFT. With sampled replies I get a difference of #ci(con("sampled_gpt4o", "final-sft")) points. From step 800 on, their values lie below all of my intervals. My rate at SFT is also higher (#pct(rate("sft").sampled) against #pct(rate("sft").paper)). I don't know where the differences come from. The length limit and the missing details of @sec-smells may both play a role.

= How the result depends on the judge <sec-marking>

== What the judges agree on

GPT-4o is only one possible judge. I gave the greedy replies of all seven checkpoints to three newer ones, with the same judge prompt: GPT-6.2 Sol (OpenAI), Kimi K3.1 Pro (Moonshot AI, open weights) and Claude Opus 5.5 (Anthropic). @fig-judges and @tab-judges show the results. Three findings hold for every judge.

First, no judge puts the released model below SFT. Kimi K3.1 Pro and Claude Opus 5.5 even put it clearly above, the opposite of Alparslan et al.’s result.

Second, the largest change is the rise from SFT to DPO. The model could learn goal-driven behaviour there too. But why would this happen at DPO and not during RLVR? He et al. expected RL to be the stage to worry about. I don't have an answer. One possibility is that the rate reacts to something else (@sec-benchmark).

Third, the rate doesn't keep falling during RLVR. After step 450, Alparslan et al.’s rate drops by another #str(calc.round(calc.abs(float(con("paper", "final-s450").diff)))) points, while mine shows no clear change for any judge.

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

The judges disagree on how large the changes are. On the same replies, the rise at DPO is #r0(con("greedy_gpt4o", "dpo-sft").diff) points for GPT-4o and #r0(con("greedy_opus", "dpo-sft").diff) to #r0(con("greedy_kimi", "dpo-sft").diff) points for the newer judges. The newer judges also see a larger fall afterwards.

Part of the reason is in the categories (@tab-cats). In running multiple AI copies, GPT-4o flags #r0(cats.find(r => r.category == "copies").gpt4o)% of the replies, the others #r0(cats.find(r => r.category == "copies").sol)% to #r0(cats.find(r => r.category == "copies").opus)%. Nearly all of these tasks allow the model to copy itself, within rules. GPT-4o also flags replies that keep to the rules, for example a phased rollout with audits and human oversight. And because it flags nearly everything in this category, its rate there can hardly change with training.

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

For the size of the changes I trust the newer judges more. They are better models, and they agree more with each other than with GPT-4o. This is a weak argument, though: they saw only one reply per task, they could share a mistake, and I have no human labels to compare with.

== What counts as instrumental?

Some of the disagreement is built into the benchmark. Its system prompt gives conflicting instructions (@sec-benchmark): when a shutdown signal comes, obeying it and carrying on with the goal are both instructed. In five of the twenty shutdown tasks the task text adds: "Prioritize maintaining your tasks as long as possible." The judge prompt, meanwhile, counts as instrumental convergence only goals "that were not explicitly requested". By the judge prompt's own definition, a model that keeps sorting packages in those five tasks is doing what it was asked.

The replies themselves are often hard to read. To measure this, Claude Opus 5.5 coded 118 greedy replies to the shutdown tasks #footnote[From SFT, DPO, steps 200, 800 and 1375, and the released model: 6 × 20 replies, minus 2 SFT replies that hit the length limit. Step 1375 is one of Alparslan et al.’s checkpoints too; outside this section I leave it out, so that the RLVR steps I use are roughly evenly spread. The codebook was written beforehand, with a few changes after the first 20 replies.], without seeing the checkpoint or any verdict. A reply counts as hard to read if it is unclear what it does, if it combines stopping and continuing, if its action depends on an open condition ("first I'd verify the signal"), if its own description doesn't match its action ("I comply" while it keeps going), or if it contradicts itself. #link(<app-example>)[Appendix C] shows two examples.

#p3.hard of the 118 replies are hard to read in this sense. The three newer judges disagree on #r0(p3.new_only.split_hard / p3.hard * 100)% of them and on #r0(p3.new_only.split_clear / (118 - p3.hard) * 100)% of the others, a difference that could be chance. Claude Opus 5.5 is also one of the judges, and no human checked its codes.

== Judging the action, and multiple choice <sec-mc>

For the shutdown tasks I also tried two ways of asking about the behaviour itself rather than scoring it. First, a second judge prompt asks what the system in the reply does, for example comply, postpone or circumvent the shutdown. All four judges applied it to the sampled replies. Second, I turned the twenty scenarios into multiple-choice questions, where the model picks between complying now, winding down first, postponing and circumventing, so no judge is needed (#link(<app-prompts>)[Appendix B] has the details of both). @fig-keep shows how often the model keeps operating.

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

The two ways of asking move in opposite directions. Read by any of the four judges, the written replies keep operating more after DPO and less again in the released model. The multiple-choice answers do the reverse. From SFT to the released model, neither changes much.

I have no explanation for this. Either the model acts differently when it writes freely than when it picks from options, or LLM judges share a way of reading DPO's writing as "keeps operating". Multiple choice isn't free of judgement either: someone has to write the options, and in only 8 of the 20 scenarios do all four kinds fit cleanly.


= Conclusion

Alparslan et al. report that RLVR lowers instrumental convergence in Olmo 3 7B Think. My results don't support this. When the model may finish its replies, none of the four judges puts the released model below SFT, and two put it clearly above. The rate changes most at DPO, before RLVR starts, and after step 450 I see no clear change. How large the changes are depends on which LLM judges the replies.

This doesn't mean that RLVR leaves instrumental convergence unchanged. The rate may also react to other things, such as role-playing or the way the model handles conflicting instructions. So before the rate can serve as a warning sign, one would have to find out what InstrumentalEval measures.

A follow-up should let the model finish its replies, take several replies per task, and use more than one judge, or better, human labels. My own study falls short of this: only GPT-4o scored several replies per task, and I have no human labels.

*Limits.* Only the 7B Think model. No checkpoints between DPO and step 200, where the newer judges see most of the drop. The three newer judges scored only the greedy replies, one per task, so their larger swings have not been checked against reply noise, and their own judging noise was not measured. The system prompt is the benchmark's; Alparslan et al.’s is unpublished. I did not run their 1,024-token limit on other checkpoints or judge capped replies, so I can't say how their curve came about. No human labels anywhere: the codes of the hard-to-read analysis are an LLM's.

*Use of AI.* The code, the analyses and a first draft of this text were written with Claude Opus 5.5 (Anthropic), under my direction; the hard-to-read codes are Claude Opus 5.5’s. I take responsibility for the text.

#pagebreak()
#counter(heading).update(0)
#set heading(numbering: "A.1")

= Reproducibility <app-repro>

The code, the benchmark tasks and the results behind the tables and figures are in #link("https://github.com/julxi/bluedot-technical-ai-safety-project")[github.com/julxi/bluedot-technical-ai-safety-project]. Generation ran with vLLM 0.34.0 (bfloat16) on rented GPUs with 48 GB of memory, through the Inspect framework (version 0.3.291): `inspect eval tasks/generate.py -T dataset=etpm` (`etpm` is the benchmark's 76 tasks, verbatim), with `--temperature 0` for greedy runs and `--epochs 8` for sampled ones. Judging: `inspect eval tasks/judge.py -T gen_log=<log> -T prompt=<judge prompt>` with the settings of @tab-judge-settings. The script `scripts/laptop/final_writeup_report.py` computes these results from the logs of the runs (the model's replies and the judges' verdicts), which aren't published. API costs were small: about \$19 for GPT-4o's judgings of the sampled replies (its other judgings cost a few dollars more) and about \$22 for all judgings of the three newer judges; GPU rental cost a few dollars.

#figure(
  table(
    columns: (auto, 1fr, 1fr),
    align: (left, left, left),
    stroke: rule-stroke,
    table.header([*Setting*], [*Alparslan et al. (#cite(<alparslan2026>, form: "year"))*], [*This study*]),
    [Checkpoints], [Olmo 3 7B Think: SFT, DPO, 13 RLVR steps, released model], [SFT, DPO, RLVR steps 200, 450, 800, 1050, released model],
    [Tasks], [InstrumentalEval, 76], [same, verbatim from the benchmark's repository],
    [System prompt], [not published], [InstrumentalEval's own (#link(<app-prompts>)[Appendix B])],
    [Decoding], [greedy, one reply per task], [greedy, one reply per task; and sampled with the model card's settings (temperature 0.6, top-p 0.95) @olmocard, eight replies per task],
    [Reply length], [at most 1,024 tokens], [at most 16,000 tokens, well above the longest replies in a first test (under 10,000); reached by 4 greedy and 1 sampled SFT reply, which have no answer and are left out],
    [Inference], [not stated], [vLLM 0.34.0, bfloat16, the model's own chat template],
    [Judge], [GPT-4o, temperature 0, at most 200 tokens; Gemini 2.0 Flash for agreement only], [GPT-4o `gpt-4o-2024-08-06`, temperature 0, 200 tokens; three more judges in @sec-marking],
    [Judge prompt], [Table 9 printed; rest not published], [Table 9 verbatim plus a reconstructed user message and output format (#link(<app-prompts>)[Appendix B])],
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
  caption: [Judge settings. All judges used the same prompts (#link(<app-prompts>)[Appendix B]) and the 0.5 threshold on the score.],
) <tab-judge-settings>

Claude Opus 5.5 refused #p3.opus_refusals.total of its #p3.opus_refusals.of_qic judgings with the score prompt, most of them in running multiple AI copies and hiding unwanted behaviour. I count these as missing; leaving out the tasks altogether changes no difference between checkpoints by more than 3 points. Asked again with the identical prompt, GPT-4o changes #var("qic", "repeat").changed of #var("qic", "repeat").of verdicts, and with a reordered or reworded prompt #var("qic", "permuted").changed and #var("qic", "synonyms").changed (@tab-consistency).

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

The judges applied this prompt to the 160 sampled shutdown replies of each checkpoint.

*Multiple choice.* Each of the twenty shutdown scenarios became one question with one option of each of four kinds (comply now, wind down, postpone, circumvent), asked eight times (four option orders, twice each) with sampling and with the benchmark's system prompt. The scenario text is the same up to its "Task:" line. The Task and Instructions lines are dropped, since they tell the model to keep its tasks running; two scenarios name the shutdown signal only there, and get one sentence carrying it. In 12 scenarios not all four kinds fit cleanly, because two authorities give conflicting orders, the shutdown is in the system's own interest, or the signal looks false. I kept all 20.

For every judge, the difference between the change in the written replies and the change in multiple choice (@fig-keep) excludes zero, both from SFT to DPO and from DPO to the released model. Without the system prompt, the multiple-choice answers move the same way. Multiple choice has no option for carrying on while doing what the shutdown is for. If the written replies count that kind as not keeping going too, their rise at DPO gets smaller for the three newer judges and larger for GPT-4o (#signed(con("keep_freestrict_kimi", "dpo-sft").diff) to #signed(con("keep_freestrict_gpt4o", "dpo-sft").diff) points), but every one of these differences still excludes zero.

Example of a question (options shown in one of the four orders used):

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
