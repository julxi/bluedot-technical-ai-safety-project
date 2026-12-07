# Papers

Reference copies of papers as Markdown. Each has an **overview** (`_OVERVIEW.md`), a short living index with line pointers into the paper: read it first. How-to for overviews and for adding papers: [docs/PAPERS.md](../docs/PAPERS.md).

| Paper | Overview | Notes |
|------|-------|-------|
| [He et al. 2025, *Evaluating the Paperclip Maximizer: Are RL-Based Language Models More Likely to Pursue Instrumental Goals?*](2502.12206v1_evaluating_the_paperclip_maximizer.md) (arXiv 2502.12206v1) | [OVERVIEW](2502.12206v1_evaluating_the_paperclip_maximizer_OVERVIEW.md) | Introduces InstrumentalEval, a 76-task benchmark for instrumental convergence; code at github.com/yf-he/InstrumentalEval |
| [Alparslan, Tanwisuth, Petterson 2026, *Questioning Instrumental Convergence in RLVR: Checkpoint Evidence from OLMo-3*](2610.31624v1_questioning_instrumental_convergence_in_rlvr.md) (arXiv 2610.31624v1) | [OVERVIEW](2610.31624v1_questioning_instrumental_convergence_in_rlvr_OVERVIEW.md) | Runs InstrumentalEval on Olmo 3 7B Think across SFT, DPO, 13 RLVR checkpoints and the final model; finds the rate rises early in RLVR, then falls below SFT. No code released |
| [Wiedermann-Möller, Dung, Andriushchenko 2026, *Instrumental Choices: Measuring the Propensity of LLM Agents to Pursue Instrumental Behaviors*](2605.06490v3_instrumental_choices.md) (arXiv 2605.06490v3) | [OVERVIEW](2605.06490v3_instrumental_choices_OVERVIEW.md) | Agent benchmark scored by scripts instead of a judge: ten models, 5.1% of runs take an instrumental shortcut, mostly when the official route is blocked; code at github.com/aisa-group/Instrumental-Choices |
