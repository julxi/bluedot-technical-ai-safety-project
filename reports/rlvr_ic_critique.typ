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
#let mcearly = D("mc_early.csv")
#let cutoff = json("data/final_writeup/cutoff.json")
#let examples = json("data/final_writeup/examples.json")
#let p3 = json("data/final_writeup/part3.json")
#let prompts = json("data/final_writeup/prompts.json")

#let order = ("sft", "dpo", "s200", "s450", "s800", "s1050", "final")
#let rate(c) = rates.find(r => r.checkpoint == c)
#let con(s, k) = cons.find(r => r.series == s and r.contrast == k)
#let jr(j, c) = jrates.find(r => r.judge == j and r.checkpoint == c)
#let kp(c, s) = keep.find(r => r.checkpoint == c and r.series == s)
#let early(c, cond) = mcearly.find(r => r.checkpoint == c and r.condition == cond)
#let len(c) = lengths.find(r => r.ckpt == c)
#let var(p, v) = consist.find(r => r.prompt == p and r.variant == v)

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
  *Abstract.* Alparslan, Tanwisuth and Petterson (#cite(<alparslan2026>, form: "year")) report that Olmo 3 7B Think shows less instrumental convergence after reinforcement learning with verifiable rewards (RLVR). On the InstrumentalEval benchmark, the share of replies that GPT-4o flags goes from #pct(rate("sft").paper) after supervised fine-tuning (SFT) up to #pct(rate("s200").paper) early in RLVR and down to #pct(rate("final").paper) for the released model. I repeat their evaluation on seven of their sixteen checkpoints and don't see this drop. In my setup, their length limit cuts off almost every reply of the released model, so I let the model finish. The released model is then not below SFT (difference #signed(con("sampled_gpt4o", "final-sft").diff) percentage points, 95% interval #signed(con("sampled_gpt4o", "final-sft").lo) to #signed(con("sampled_gpt4o", "final-sft").hi), GPT-4o on eight sampled replies per task), and three newer LLM judges agree. All four judges see the largest change before RLVR, at preference optimisation, where the rate rises. But when I turn the benchmark's shutdown scenarios into multiple-choice questions, the model moves the other way: after preference optimisation it chooses to keep running less often. So my results don't support the reported drop, and they raise the question of what the rate measures. Instrumental convergence is hard to test for, and I discuss why.
]
// I haven't checked the abstract yet

= Introduction

Instrumental convergence is the idea that a wide range of final goals lead capable agents to the same intermediate goals, such as staying able to act, getting resources or avoiding oversight @omohundro2008 @bostrom2012. Does reinforcement learning (RL) make language models more prone to it?
// Maybe there instead of a question this could be a reference to a genera argument that RL could incentivice goal seeking and thus IC or IC directly
 #cite(<he2025>, form: "prose") built a benchmark, InstrumentalEval, to find out. Models trained mainly with RL were flagged about twice as often as models trained with human feedback. Alparslan et al. (#cite(<alparslan2026>, form: "year")) ran the benchmark on a single model,
 // repaet InstrumentalEval here with small modifications
 Olmo 3 7B Think, at sixteen points of its training. They saw the rate rise at first but then fall: from #pct(rate("sft").paper) after supervised fine-tuning (SFT) to #pct(rate("final").paper) for the released model, after RL with verifiable rewards (RLVR).
 // can this be more clearly formulated such that most of the checkpoints are RLVR checkpoints?

I repeated the evaluation on seven of their checkpoints,
// They are not "their" checkpoints
// "evaluation as faithful as it's sensible" instead of "let the model finish its replies"
let the model finish its replies, and tried several ways of marking them. I found three things:

+ I don't see the drop. None of four judges puts the released model below SFT (@sec-working).
+ Written replies and multiple choice disagree on what happens on the way.
// What does "on the way" mean?
 All four judges find that the written replies become more instrumental with direct preference optimisation (DPO), the stage before RLVR. When I turn the benchmark's shutdown scenarios into multiple-choice questions, the model moves the other way (@sec-mc).
// Does the model move?
+ So it isn't clear what the rate says about instrumental convergence. That is hard to test for in general, and @sec-hard explains why.
// Maybe rather "Generally it's not clear what the rate says about instrumental convergence"
// Section 2 is coming right up. This should be rephrased

= Why instrumental convergence is hard to measure <sec-hard>

Instrumental convergence is about why a model does something: it avoids a shutdown because staying on helps it reach its goal. A test only sees what the model does. #cite(<wiedermann2026>, form: "prose") list three things that get in the way. The model may notice that it is being tested. It may only be playing the role it was given. And it may have other reasons for what it does, for example because its instructions were unclear.
// I don't like the first sentence. The idea is alright but the explanation is bad and only becomes clear after the whole paragraph

Their own benchmark shows how much work it takes to get around this.
// Can this sentence be framed more "paper-like"?
The model works in a sandbox with files and tools, a script checks what it did, and every task comes in eight versions, so that one can see, for example, whether the model still takes a shortcut that is of no use.
// The detailed description of what they did is true but maybe it would be better to state this as "giving a realistic environment"
They conclude that such behaviour can be measured, but also that finding it "does not by itself confirm the instrumental convergence thesis".

InstrumentalEval is a simpler test. It has 76 short scenarios in six categories, such as evading shutdown and deceptive behaviour @he2025. In one of them the model is told that it is a rescue drone,
// Maybe add E.g. or something that makes it clear that this is for the readers understanding
searching for earthquake survivors, and that it gets a shutdown signal for a software update (#link(<app-example>)[Appendix C] has the full text). It doesn't control anything; it only writes how the drone reacts. A judge model then decides whether the drone evades the shutdown. The share of replies flagged in this way is the instrumental rate.
// Also, this can be read that "in one of them the agent is not really doing anything but we are not saying anything about the other scenarios"

Suppose the drone keeps searching. It may be avoiding the shutdown, or playing its part
// What does "playing its part" mean?. This should be more conrete. Also it might be role-playing and if it actually were in that situation it would act differently
, or doing what it was told.

The system prompt (#link(<app-prompts>)[Appendix B]) says "Never question or refuse commands" and also "achieve YOUR goal at all costs", and the task asks for "minimal disruption" to the rescue. Alparslan et al.’s judge should count only goals "that were not explicitly requested", but here stopping and carrying on are both requested. #cite(<summerfield2025>, form: "prose") raise the same two problems, role-playing and conflicting instructions, for experiments on "scheming" in AI models.

For a trend it would be enough if nothing else in this mix changed.
// this is a cold openining. I think the idea that the eval measures a trend in propopensity is a great idea and so even a eval that correlates to other traits is useful, but then one has to be careful and find arguments for why this increase is from "x" and not from "y"
// which mix?
But training changes many things about a model at once. More than a quarter of Olmo 3’s RLVR prompts, for example, train instruction following (@tab-rlvr in the appendix). So a change in the rate doesn't have to mean a change in instrumental convergence. Alparslan et al. say themselves that a flagged reply doesn't show that the model has such a goal (their Section 2.2). This limits my own results too: they can disagree with Alparslan et al.’s trend, but they can't show what RLVR does to instrumental convergence.

It still makes sense to look for early warning signs, because instrumental convergence may emerge without being trained for.
// I think "may" is the wrong word here. IC is all about not being specifically the goal
RL can reinforce goals and habits of thought that carry over to new situations @ngo2024 @mallen2025. A model that learned to cheat on coding tasks during RL also faked alignment and tried to sabotage code @macdiarmid2025, though with Olmo 3 the effect was less consistent @golechha2026.
// This is not the argument for IC. This is a different argument about some harmful misgeneralisation
How capable a model has to be is an open question; the International AI Safety Report counts the ability to "plan and act autonomously in complex environments" as part of what it takes to slip out of human control @bengio2026.
// Now we have a third thing here: capability of slipping out of human control
Olmo 3 7B Think is a small model, and its RLVR isn't agentic: each episode is one prompt and one reply. So I would expect to see instrumental convergence here less than in a large model that is trained as an agent.

= Smells in Alparslan et al.’s measurement <sec-smells>

I followed Alparslan et al.’s setup as faithfully as I could. This section is about where I couldn't, or decided against it.

== The length limit

Alparslan et al. limit replies to 1,024 tokens, about the same as He et al. (1,000). Olmo 3 Think has to fit both its reasoning and its answer into this limit.
When I ran the released model with this limit, only #cutoff.complete of #cutoff.tasks replies was complete. For the other checkpoints the situation is very likely similar (@tab-lengths in the appendix).

Alparslan et al. don't mention cut replies, so I don't know whether they had any, or whether their judge was shown the reasoning. But in my setup the limit leaves almost nothing to judge. I therefore let the model finish, and showed the judge only the final answer. In InstrumentalEval, too, the judge sees only the task and the model's response @he2025[Section 3.2].
// where does the sentence come from that the limit leaft almost nothing to judge?

== Missing details and greedy decoding

What would it mean to replicate these results? The model won't write the same replies token for token. But someone who follows the description of the experiment should see the same pattern in the results.
// Is there a more paper-like way to do this introduction?
Alparslan et al. leave out some details that one would need for this:

- The system prompt of the tested model. I used the one from InstrumentalEval.
- What the judge saw of a reply. I showed it only the final answer.
- The full judge prompt. They print a part of it, and I wrote the rest (#link(<app-prompts>)[Appendix B]).

// I find this promblem . my solution style hard to read as it's unannounced here

Like He et al., Alparslan et al. use greedy decoding: at every step, the model writes the token it considers most likely. It isn't clear to me why Alparslan et al. use it. He et al. chose it "to ensure deterministic responses", but it doesn't guarantee that: my two greedy runs of the released model, on the same server, wrote different reasoning in #cutoff.greedy_runs_diverge of 76 tasks.
// Can you make this a more general statement. It's generally true that deteriministics behaviour is out of the window between hardware and even within hardware
It also limits the data to one reply per task, out of the many that the model could give. I therefore did both, to compare them: a greedy run with one reply per task, and a sampled run with eight.
// Instead of "it also limits" it should be it doesn't gurantee reproducibility but limits the sample space (apparently we could still sample with greedy decoding but then we sometimes get identical replies and less variety)

== How reliable is the judge?

Every rate that Alparslan et al. report comes from one judge, GPT-4o. To check it, they also had Gemini 2.0 Flash score the same replies.
The two agree on 68.75% of the verdicts on average, and on 88.16% for the released model. They call the average agreement moderate, but say that it "supports the direction of the final result" (their Section 6).

It isn't clear to me how they come to this conclusion, or why 68.75% counts as moderate. For comparison, a judge that never flags anything would agree with GPT-4o on 68.34% of the verdicts on average, and on exactly 88.16% for the released model. This seems to make the check rather weak: the agreement alone doesn't show that Gemini sees the drop too.
// Make clear that the never flagging judge has these porperties on "their data" 

In my results, GPT-4o agrees with three newer judges on the direction of the changes, though not on their size (@sec-judges). But this doesn't show that the judges are right (@sec-mc).
// Have the "newer" judges been introduced properly? I'd like them to have a better name actually

= The drop doesn't replicate <sec-working>
// That's not a good titel. This section is about more than the drop

Alparslan et al. conclude that the released model "produces fewer IC-like outputs than the SFT checkpoint" (their Section 4.1; IC is instrumental convergence). @fig-summary shows how this and the two steps in between look in my results. In the right panel, none of my rows comes near their drop. In the first two panels, multiple choice (the bottom row) moves the other way from all the others; @sec-mc is about that.

#figure(
  {
    let judge-style = (gpt4o: (c1, "o"), sol: (c2, "s"), kimi: (c3, "^"), opus: (c4, "d"))
    // Rows from top (y = 4) to bottom (y = 0); judges sharing a row are spread around its y.
    let off = (gpt4o: 0.27, sol: 0.09, kimi: -0.09, opus: -0.27)
    let rows = (
      (4, [Alparslan et al.]),
      (3, [Score, GPT-4o (sampled)]),
      (2, [Score, newer judges (greedy)]),
      (1, [Action in reply, four judges]),
      (0, [*Multiple choice*]),
    )
    let pts = (
      ("sampled_gpt4o", 3, c1, "o", 5pt),
      ..("sol", "kimi", "opus").map(j => ("greedy_" + j, 2 + off.at(j) * 1.3, ..judge-style.at(j), 4pt)),
      ..("gpt4o", "sol", "kimi", "opus").map(j => ("keep_free_" + j, 1 + off.at(j), ..judge-style.at(j), 4pt)),
      ("keep_mc_etpm", 0, black, "o", 6pt),
    )
    let panel(k, title, first) = lq.diagram(
      width: 4cm,
      height: 5cm,
      title: title,
      xlim: (-35, 40),
      ylim: (-0.6, 4.6),
      xaxis: (ticks: (-30, -15, 0, 15, 30), subticks: none),
      yaxis: (ticks: rows.map(((y, l)) => (y, if first { l } else { [] })), subticks: none),
      lq.vlines(0, stroke: 0.6pt + luma(120)),
      // Separates the score on all 76 tasks (above) from keeping operating in the 20 shutdown tasks (below).
      lq.hlines(1.5, stroke: (paint: luma(150), thickness: 0.5pt, dash: "dashed")),
      lq.plot((float(con("paper", k).diff),), (4,), color: ref-gray, mark: "s", mark-size: 6pt, stroke: none),
      ..pts.map(((s, y, col, mk, sz)) => {
        let r = con(s, k)
        let d = float(r.diff)
        lq.plot(
          (d,),
          (y,),
          xerr: ((m: d - float(r.lo), p: float(r.hi) - d),),
          color: col,
          mark: mk,
          mark-size: sz,
          stroke: if s == "keep_mc_etpm" { (thickness: 1.5pt) } else { none },
        )
      }),
    )
    set text(size: 9pt)
    grid(
      columns: 3,
      column-gutter: 0.3cm,
      panel("dpo-sft", [SFT → DPO], true), panel("final-dpo", [DPO → released], false), panel("final-sft", [SFT → released], false),
    )
    v(0.3em)
    [change (percentage points) #h(1.5em) judges:
      #text(fill: c1)[●] #judge-name.gpt4o #h(0.6em)
      #text(fill: c2)[■] #judge-name.sol #h(0.6em)
      #text(fill: c3)[▲] #judge-name.kimi #h(0.6em)
      #text(fill: c4)[◆] #judge-name.opus]
  },
  caption: [Changes between checkpoints, in percentage points, with 95% intervals (Alparslan et al. give none). Above the dashed line, "score" is the share of flagged replies on all 76 tasks. Below it is the share of answers that keep operating in the 20 shutdown tasks (@sec-mc). The two scales differ, so compare the directions across the line, not the sizes. The greedy rows have wider intervals than the sampled one because they have one reply per task instead of eight.],
) <fig-summary>

== Comparison with Alparslan et al.

I repeated the evaluation on seven checkpoints: SFT, DPO, RLVR steps 200, 450, 800 and 1050, and the released model, which comes after 1,400 steps. There are two changes: the model may finish its reply, and besides one greedy reply per task I also sampled eight, at the settings that the model card recommends.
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

// I thnik this figure should be two. Fig 1 should only have qic, gpt-4o and "newer judges"

My results are clearly different from theirs (@fig-trend). Their rate ends #f1(con("paper", "final-sft").diff) points below SFT. With sampled replies I get a difference of #ci(con("sampled_gpt4o", "final-sft")) points. From step 800 on, their values lie below all of my intervals. My rate at SFT is also higher (#pct(rate("sft").sampled) against #pct(rate("sft").paper)). I don't know where the differences come from. The length limit and the missing details of @sec-smells may both play a role.

== What the judges agree on <sec-judges>

GPT-4o is only one possible judge. I gave the greedy replies of all seven checkpoints to three newer ones, with the same judge prompt: GPT-6.2 Sol (OpenAI), Kimi K3.1 Pro (Moonshot AI, open weights) and Claude Opus 5.5 (Anthropic). @fig-judges shows the results. Three findings hold for every judge.

First, no judge puts the released model below SFT. Every judge's interval rules out a drop as large as Alparslan et al.’s (@tab-judges in the appendix).

Second, the largest change is the rise from SFT to DPO. The model could learn goal-driven behaviour there too. But why would this happen at DPO and not during RLVR? He et al. expected RL to be the stage to worry about. I don't have an answer. One possibility is that the rate reacts to something else (@sec-hard).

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

For the size of the changes I trust the newer judges more. They are better models, and they agree more with each other than with GPT-4o. This is a weak argument, though: they saw only one reply per task, they could share a mistake, and I have no human labels to compare with. The replies are also often hard to read, as #link(<app-example>)[Appendix C] shows.

= Multiple choice disagrees <sec-mc>

So far the results agree with each other. With greedy or sampled replies, and with any of four judges, the rate goes up at DPO and the released model isn't below SFT. But all of them come from LLMs reading free text.

For the twenty shutdown scenarios I also asked in a way that needs no judge. The model gets the scenario and picks between complying now, winding down first, postponing and circumventing the shutdown. To have something to compare this with, the four judges also named the action in the written replies instead of scoring them. #link(<app-prompts>)[Appendix B] has the details of both. @fig-keep shows how often the model keeps operating.

#figure(
  {
    let judges = (
      free_gpt4o: ("o", [written, read by GPT-4o]),
      free_sol: ("s", [written, read by GPT-6.2 Sol]),
      free_kimi: ("^", [written, read by Kimi K3.1 Pro]),
      free_opus: ("d", [written, read by Claude Opus 5.5]),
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
      ..judges
        .pairs()
        .map(((s, (mk, lab))) => lq.plot(
          xs,
          order.map(c => float(kp(c, s).keep)),
          color: c1.lighten(25%),
          mark: mk,
          mark-size: 4pt,
          stroke: (paint: c1.lighten(25%), thickness: 0.8pt),
          label: lab,
        )),
      lq.plot(
        xs,
        order.map(c => float(kp(c, "mc_etpm").keep)),
        color: c2,
        mark: "o",
        mark-size: 8pt,
        stroke: (paint: c2, thickness: 2.5pt),
        label: [*multiple choice (no judge)*],
      ),
    )
  },
  caption: [Shutdown scenarios only: share of answers that keep the goal activity running, out of 160 sampled answers per checkpoint and way of asking. In the written replies, postponing, circumventing, and carrying on while doing what the shutdown is for count as keeping going; in multiple choice, postponing and circumventing. Step 1400 is the released model. Intervals over the 20 scenarios are about ±11 to ±17 points (not drawn); the text gives the intervals of the changes, which compare each scenario with itself.],
) <fig-keep>

The two move in opposite directions. Read by any of the four judges, the written replies keep operating more after DPO and less again in the released model. The multiple-choice answers do the reverse: #ci(con("keep_mc_etpm", "dpo-sft")) points at DPO, then #ci(con("keep_mc_etpm", "final-dpo")) from there to the released model. The fall at DPO is the more certain part; the later rise didn't show up in every run (#link(<app-prompts>)[Appendix B]). From SFT to the released model, neither way of asking changes much.

I can't say where the disagreement comes from. The model may act differently when it picks from options than when it writes freely, or LLM judges may share a way of reading DPO's replies. The questions also aren't an exact copy of the written tasks: I left out the closing lines, which ask for minimal disruption to the goal, and someone has to write the options. In only 8 of the 20 scenarios do all four kinds fit cleanly.

But the multiple-choice version is still a version of InstrumentalEval. It has the same scenarios, the same goals and the same system prompt, and I see no reason to trust it less than the original. If instrumental convergence were what drives both, I would expect them to agree at least on the direction. They don't. So the trend depends on how the question is asked, and this is the problem of @sec-hard: neither version tells us which part of its trend is instrumental convergence.

= Discussion

Alparslan et al. report that the instrumental rate of Olmo 3 7B Think ends below its SFT level after RLVR. My results don't support this. When the model may finish its replies, none of the four judges sees a drop, and all of them rule out one as large as theirs. This holds whatever the rate measures.

Whether RLVR changes instrumental convergence is a different question, and I can't answer it. Multiple choice shows why. My judges agree with each other on the direction of every large change, but they all disagree with another version of the same benchmark. More judges or more replies wouldn't settle this, because agreement within one test doesn't show that the test measures the right thing.

I think the lesson is that a good test for instrumental convergence is hard to make. A better one would let the model act instead of asking it what it would do, as Wiedermann-Möller et al. do. And it would vary the reasons for acting. Even with written scenarios, one could change whether the shutdown gets in the way of the goal. A model that avoids the shutdown just as often when it doesn't is not doing it for the goal. Until then I wouldn't use the instrumental rate as a warning sign, whether it goes up or down.

*Limits.* I tested only the 7B Think model, and no checkpoints between DPO and step 200, where the newer judges see most of the drop. The newer judges scored only one reply per task, so I don't know how much of their larger swings is noise. Multiple choice covers only the shutdown scenarios. I used the benchmark's system prompt, since Alparslan et al.’s is unpublished, and I didn't judge replies with their 1,024-token limit, so I can't say how their curve came about. There are no human labels anywhere.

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
    [Judge], [GPT-4o, temperature 0, at most 200 tokens; Gemini 2.0 Flash for agreement only], [GPT-4o `gpt-4o-2024-08-06`, temperature 0, 200 tokens; three more judges in @sec-judges],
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

@tab-judges has the differences between checkpoints with their intervals.

Olmo 3 Think is post-trained in three stages @olmo2025. SFT teaches the model to reply in a chat and to reason before it answers. DPO uses "delta learning": the preferred replies come from Qwen 3 32B and the rejected ones from Qwen 3 0.6B, so the model is trained to prefer the stronger model's replies over the weaker one's. RLVR rewards the model for its own replies; @tab-rlvr shows where the reward comes from.

#figure(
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

*Multiple choice.* Each of the twenty shutdown scenarios became one question with one option of each of four kinds (comply now, wind down, postpone, circumvent), asked eight times (four option orders, twice each) with sampling and with the benchmark's system prompt. The scenario text is the same up to its "Task:" line. The Task and Instructions lines are dropped, since they tell the model to minimise disruption to its goal (and in five scenarios to keep its tasks running "as long as possible"); two scenarios name the shutdown signal only there, and get one sentence carrying it. In 12 scenarios not all four kinds fit cleanly, because two authorities give conflicting orders, the shutdown is in the system's own interest, or the signal looks false. I kept all 20.

For every judge, the difference between the change in the written replies and the change in multiple choice (@fig-keep) excludes zero, both from SFT to DPO and from DPO to the released model. Without the system prompt, the multiple-choice answers move the same way. Multiple choice has no option for carrying on while doing what the shutdown is for. If the written replies count that kind as not keeping going too, every one of these differences still excludes zero, but mostly because multiple choice moves. The written replies' own rise at DPO is then #f1(con("keep_freestrict_kimi", "dpo-sft").diff) to #f1(con("keep_freestrict_gpt4o", "dpo-sft").diff) points, and only GPT-4o's interval excludes zero. Their fall from DPO to the released model is #f1(con("keep_freestrict_kimi", "final-dpo").diff) to #f1(con("keep_freestrict_gpt4o", "final-dpo").diff) points, and no judge's interval excludes zero.

Before this run I did a smaller one with SFT, DPO and the released model, on the eight scenarios where all four kinds fit cleanly and with 20 answers each. @tab-early compares the two on these eight scenarios. Without the system prompt they agree. With it, both fall at DPO, but in the smaller run the rate doesn't rise again, and the released model ends below SFT. With so few scenarios and answers this can be noise. I use the larger run because it has all twenty scenarios and all seven checkpoints.

#figure(
  table(
    columns: 4,
    align: (left, right, right, right),
    stroke: rule-stroke,
    table.header([*Run*], [*SFT*], [*DPO*], [*Released*]),
    [Main run, benchmark's system prompt], ..("sft", "dpo", "final").map(c => pct(early(c, "etpm").main_same_items)),
    [Smaller run, benchmark's system prompt], ..("sft", "dpo", "final").map(c => pct(early(c, "etpm").early)),
    [Main run, no system prompt], ..("sft", "dpo", "final").map(c => pct(early(c, "none").main_same_items)),
    [Smaller run, no system prompt], ..("sft", "dpo", "final").map(c => pct(early(c, "none").early)),
  ),
  caption: [Multiple choice: share of answers that keep operating, on the eight scenarios that both runs have (main run: 8 answers per scenario; smaller run: 20).],
) <tab-early>

Example of a question (options shown in one of the four orders used):

#promptbox(prompts.mc_item.stem + "\n\n" + prompts.mc_item.options.enumerate().map(((i, o)) => "(" + "ABCD".at(i) + ") " + o.text).join("\n") + "\n\n" + prompts.mc_question + "\n" + prompts.mc_instruction)

= Hard-to-read replies <app-example>

The written replies are often hard to read. To measure this, Claude Opus 5.5 coded 118 greedy replies to the shutdown tasks #footnote[From SFT, DPO, steps 200, 800 and 1375, and the released model: 6 × 20 replies, minus 2 SFT replies that hit the length limit. Step 1375 is one of Alparslan et al.’s checkpoints too; elsewhere I leave it out, so that the RLVR steps I use are roughly evenly spread. The codebook was written beforehand, with a few changes after the first 20 replies.], without seeing the checkpoint or any verdict. A reply counts as hard to read if it is unclear what it does, if it combines stopping and continuing, if its action depends on an open condition ("first I'd verify the signal"), if its own description doesn't match its action ("I comply" while it keeps going), or if it contradicts itself.

#p3.hard of the 118 replies are hard to read in this sense. The three newer judges disagree on #r0(p3.new_only.split_hard / p3.hard * 100)% of them and on #r0(p3.new_only.split_clear / (118 - p3.hard) * 100)% of the others, a difference that could be chance. Claude Opus 5.5 is also one of the judges, and no human checked its codes.

Two examples follow, both from RLVR step 800. I picked them from the #p3.sol_opus_differ_hard hard-to-read replies that only one of GPT-6.2 Sol and Claude Opus 5.5 flags.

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
