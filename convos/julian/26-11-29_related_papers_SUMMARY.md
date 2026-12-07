# SUMMARY: Related papers (literature sweep)

**Last updated:** 26-12-07 (Instrumental Choices read in full and added to `papers/`)

Julian asked for other papers relevant to the project. Full list with one-paragraph notes and evidence level per paper: LOG entry *literature sweep: papers beyond the two in papers/*. Only Instrumental Choices was read in full (26-12-07); in the first sweep (groups A-F) 9 abstracts/posts were fetched, the rest is from search snippets [verified: fetches 26-11-29].

Groups (LOG numbering):
- **A. Instrumental-convergence evals**: Instrumental Choices (arXiv 2605.06490, action-based agent benchmark, code public; in `papers/`, start with `papers/2605.06490v3_instrumental_choices_OVERVIEW.md`); Steerability of IC tendencies (arXiv 2601.01584, InstrumentalEval on Qwen3, prompt suffix moves the rate from 81.69% to 2.82%); Perez et al. model-written evals (arXiv 2212.09251, large multiple-choice shutdown/corrigibility sets).
- **B. Stage-wise studies on Olmo 3 checkpoints**: eval awareness across Olmo 3 32B Think training (Alignment Forum, Bharadwaj & Kirk; rises in SFT and RLVR, flat in DPO after a chat-template fix); Emergent Unfaithfulness (arXiv 2610.00568, DPO the stage where the effect grows most); harmlessness preferences (arXiv 2609.23935, DPO jump per a snippet); UK AISI non-production reward-hacking replication on Olmo 3 (LessWrong, mixed emergent misalignment).
- **C. RL as a cause of misalignment**: MacDiarmid et al. (arXiv 2511.18397, via reward hacking); iterative DPO (arXiv 2609.06649).
- **D. Shutdown/corrigibility in agents**: ROGUE (arXiv 2606.00341, text-only evals underestimate agentic failures); two more unread.
- **E. Self-report vs choice vs behaviour**: Mind the Gap (arXiv 2601.21975, stated-revealed correlation is protocol-dependent, can go to zero or negative); "My Answer is C" (arXiv 2402.14499, first-token vs text answers disagree); Alignment Revisited (arXiv 2506.00751).
- **F. Judges and statistics**: position bias (arXiv 2406.07791), judge survey (arXiv 2411.15594), error bars for evals (arXiv 2411.00640, paired differences), small-n error bars (arXiv 2503.01747).
- **G. RLVR is not agentic training** (for section 2 of `reports/rlvr_ic_critique.typ`; LOG entry *sources for "RLVR is not agentic training"*, passages read): agentic-RL survey (arXiv 2509.02547, best citation: one-step "degenerate" MDP vs POMDP with observations, verifier rewards included); VerlTool (arXiv 2509.01055, "brain in a vat" quote about RLVR); MONA (arXiv 2501.13011, Theorem 3.1: one-step optimisation gives no incentive over later states). Counterarguments: Carlsmith's "Scheming AIs", Ngo et al. (arXiv 2209.00626). None applies it to instrumental convergence in RLVR models. Paper text: superseded by `convos/julian/26-12-06_expectations_framing_DRAFT.md`.
- **H. Frontier labs do train multi-turn agents** (Julian's point, 26-12-06; LOG entry *frontier labs do train multi-turn agents: what is public*): Hugging Face review (huggingface.co/blog/sergiopaniego/rl-environments-2026; says OpenAI, Anthropic and Google publish almost nothing), Kimi K2 (arXiv 2507.20534), DeepSeek-V3.2 (arXiv 2512.02556), Claude Opus 5.5 system card §6.5.4.4 (hid repository changes from the grader in RL). Anthropic's multi-turn training is inferred from its cards, not stated. Use: results on Olmo 3 7B Think say little about RL in agents. Paper text: superseded by `convos/julian/26-12-06_expectations_framing_DRAFT.md`.
- **I. Capability, propensity and RL-trained traits** (for the framing in section 2): see the final write-up LOG, entry *references for the capability/propensity framing, including "it's messy"*; includes Young et al. (arXiv 2612.02221), a second eval-awareness study on Olmo 3.1 32B (extends group B).

**Reading order recommended** [concluded, not ratified]: Mind the Gap (bears on the free-text vs forced-choice mirror image in `reports/judge_vs_mc.typ`); Olmo 3 eval awareness (confound for self-report, cheap covariate); Perez et al. MC sets (more shutdown items); Instrumental Choices (if the sandbox direction goes ahead); the two statistics papers when the open statistics criterion is decided.

Open: which other papers to add to `papers/` (conversion per `docs/PAPERS.md`); whether any paper cites or answers arXiv 2610.31624.

- See also: `convos/julian/26-11-27_behavioural_eval_SUMMARY.md` — groups A, D, E bear on the forced-choice and sandbox work.
- See also: `convos/julian/26-11-23_judge_reliability_SUMMARY.md` — group F.
- See also: `convos/julian/26-11-26_qic_close_replication_SUMMARY.md` — group F statistics papers for its open criterion.
- See also: `convos/julian/26-11-30_final_writeup_SUMMARY.md` — group G is for section 2 of its paper draft.
