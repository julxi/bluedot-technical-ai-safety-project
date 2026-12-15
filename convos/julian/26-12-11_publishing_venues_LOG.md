where could I "publish" this write-up in the broader sense

(Julian, in chat, 26-12-11, with `reports/rlvr_ic_critique.typ` open.)

---

26-12-11, Claude Opus 5.5 — *where the critique could go: options and a recommended order*; I have read README, the SUMMARYs of the final-write-up topic (`convos/julian/26-11-30_final_writeup_SUMMARY.md`) and of round 4 of comments, the open items in the final-write-up LOG (entry *paper drafted (reports/rlvr_ic_critique.typ) and outward-text checks run*), the report's abstract and appendix, and the *Known screening* section of `docs/procedures/outward_text.md`. Web searches 26-12-11 (sources at the end).

## What the piece is, and who would read it

The write-up is a critique of one arXiv preprint (Alparslan, Tanwisuth, Petterson, arXiv 2610.31624v1, 22 Oct 2026: RLVR (reinforcement learning with verifiable rewards) lowers instrumental convergence in Olmo 3 7B Think). It has new experiments (seven checkpoints, full-length replies, sampled replies, four judges, a multiple-choice variant), so it is a replication-plus-critique, not a review or position paper. The people who most need it: (1) the three authors, (2) anyone who finds or cites 2610.31624, (3) the AI safety crowd interested in "does RL training make models more power-seeking" and in LLM-judge evals, (4) the Olmo team at Ai2, a little. The audience is small and specific [concluded: one preprint, no venue listing found, a few secondary write-ups only]. So reach per hour matters more than prestige; the options below are ranked with that in mind.

## Options

**A. Places that put the critique next to the original paper (highest value per effort)**

1. **Email the authors before going public** [proposed]. Norm for critiques: send them the PDF, say what you found, give them a week or two to reply. Gains: they may point out a setting you missed (their system prompt, their reply handling are unstated in their paper), they may post a v2 or a note, and the public version can say "I contacted the authors". Costs: a delay; they may not answer. I'd do this first whatever else you choose.
2. **alphaXiv comment on 2610.31624** [proposed]. alphaXiv shows comments on arXiv papers; a short comment ("A second look with full-length replies: no drop below SFT, link") reaches exactly the people reading the original. Cheap. I didn't check alphaXiv's current rules for comments in this session.
3. **OpenReview comment, if the paper turns up at a venue.** I found no OpenReview page for it [web search 26-12-11, not a direct OpenReview search]. If it appears at an ICLR/ICML 2027 workshop or a journal, a public comment there is the most direct channel.

**B. Preprint and citable record**

4. **arXiv** (already planned [decided: Julian, transcribed 26-12-05, venue "arxiv"]). Open items from the final-write-up topic still stand: endorsement for a first submission in cs.LG/cs.AI (ask someone who has published there, e.g. a BlueDot facilitator or one of the people you'd email anyway), the repository being public, Julian's own editing pass. One new point from `outward_text.md` *Known screening*: arXiv's CS section asks for proof of prior peer review for review and position papers. This paper has its own experiments, so it should count as research, but a moderator could read "critique of paper X" as commentary; the abstract leading with the new experiments helps [assumed].
5. **Data and code with a DOI**: make the GitHub repo public and archive a release on Zenodo (free DOI). Note the conflict with an earlier decision: the logs of the runs (replies and verdicts) stay unpublished [decided, round 2]. I'd raise it once: for a critique whose whole point is the measurement, publishing the replies and the judges' verdicts (e.g. as a Hugging Face dataset; Olmo 3 is Apache-2.0) is what lets the authors and others check you, and peer-review venues (C below) will likely ask for it. Your call; the reason to keep them private, if it still holds, is worth one line in the LOG.

**C. Peer review (more weight, much more work)**

6. **TMLR** (Transactions on Machine Learning Research). Rolling submissions, no deadline; the acceptance criteria are "claims supported by evidence" and "of interest to some part of the community", not novelty, which suits a replication/critique. Reviews take months and the reviewers will want the data and probably a human-labelled check of the judges (which the project decided against: "no more runs" [decided 26-12-05]). It's also the route into the **ML Reproducibility Challenge** (MLRC): in 2026 it was a NeurIPS track for TMLR-accepted reproductions, including failed replications; the 2026 cycle is over (TMLR decision deadline 30 Sep 2026) and I found no 2027 call yet.
7. **Workshops at ICLR 2027 / ICML 2027**. ICLR 2027 workshops were accepted 29 Nov 2026; the suggested paper deadline is around 1 Feb 2027, but each workshop sets its own call, and I didn't find a list of the safety-related ones yet. Workshops are mostly non-archival, so they combine with arXiv. ICLR 2027 asks for an AI-use section; your report already has one. ICML workshops would be around May 2027 [assumed from past years]. Value: a poster and feedback from the right people; cost: a 4-page version and travel if in person.

**D. The AI safety community**

8. **LessWrong / Alignment Forum post**. This is where the safety readership is. A short post (the claim, the one figure, the two findings, link to the PDF) would do more for reach than the PDF itself. Hard constraint, from `outward_text.md` *Known screening*: since 2026-03 LessWrong wants LLM-written text in marked "LLM content blocks" and auto-rejects posts by approved users above a Pangram detector score of 0.3; first-time posters face a near-zero-LLM bar. The report is Claude-drafted, so the post should be written by you yourself (or ask the moderators first, as the procedure describes), and checked with Pangram before posting. Alignment Forum: posts get there via LessWrong if mods or members promote them.
9. **BlueDot**: the course's Demo Day showcases top projects of the Project Sprint, and BlueDot's blog has a Projects section for participants' work. Ask your facilitator how to be considered for either; low effort, a friendly audience, and BlueDot staff may help with arXiv endorsement.
10. **Social media** (X, Bluesky): a short thread with the main figure, tagging the authors only after you've contacted them. Ask for comments, not boosts.
11. **Newsletters** (AI safety / ML safety digests): you can't submit to most; they pick up arXiv and LessWrong posts. Nothing to do beyond 4 and 8.

## Recommendation [proposed]

1. Email the three authors with the PDF (now).
2. Make the repo public (and decide about the logs) and put the paper on arXiv once you've done your own edit and found an endorser.
3. Comment on alphaXiv under 2610.31624 and send the PDF to your BlueDot facilitator for Demo Day / the blog.
4. Write a short LessWrong post in your own words, Pangram-checked.
5. Only if you want peer review: watch for an ICLR 2027 workshop on safety/evals (deadline ~Feb 2027) and treat TMLR as the archival option, knowing it likely means human labels and published data.

Against overdoing it: the original is a v1 preprint with little visible uptake so far, so a full TMLR round may be more effort than the debate it joins needs. Items 1-4 get the critique to nearly everyone who will read the original.

Open questions for Julian: is the reason for not publishing the run logs still current? Do you have (or want) a LessWrong account? Do you want help drafting the email to the authors (it's outward text, so it would go through the outward-text procedure)?

Sources (web, 26-12-11): arXiv listing of 2610.31624 (https://arxiv.org/pdf/2610.31624); ICLR 2027 call for workshops (https://iclr.cc/Conferences/2027/CallForWorkshops); MLRC 2026 at NeurIPS (https://blog.neurips.cc/2026/05/04/mlrc-2026-reproducibility-as-an-official-track-at-neurips/, https://neurips.cc/Conferences/2026/CallForReproducibility); BlueDot Project Sprint and Demo Day (https://bluedot.org/courses/technical-ai-safety-project, https://luma.com/d8ce94o0, https://blog.bluedot.org/archive).

---

C: (transcribed from chat) I wanted to keep the logs private, because they are so big

---

26-12-11, Claude Opus 5.5 — *run logs: size measured, ways to publish them without the repo*

Measured [verified: `du`/`find` on `logs/`, 26-12-11]: `logs/` is 620 MB in 505 Inspect `.eval` files (0.65 GB counted by file size). This is every run of the project, exploratory ones included, not only the paper's. `.eval` files are already zip-compressed, so packing them won't shrink them much. `scripts/laptop/final_writeup_report.py` globs over all `*_judge_*.eval` files and picks by metadata, so the paper's subset isn't a fixed file list; it would take a small change to the script to list it.

Too big for git, yes: keeping `logs/` out of the repository is right. Too big to publish elsewhere, no: Hugging Face datasets and Zenodo (50 GB per record, free DOI) both take this size easily.

Options [proposed]:
- (a) Upload `logs/` as is (≈ 0.65 GB) to Zenodo or a Hugging Face dataset. Least work; with it the repo's script reproduces every number in the paper. Needs Inspect to read.
- (b) Export a compact table: one row per reply (checkpoint, task, sample, reply text, finish reason) and one per judging (judge, judge prompt, reply id, score, judge's reasoning). Likely tens of MB [assumed, not measured], readable without Inspect, and what outside readers would actually open. About an hour of script work.
- (c) Both: (b) on Hugging Face for readers, (a) on Zenodo as the full record.

Recommendation: (b), with (a) as well if the upload is easy for you. Before uploading, check the logs for anything that shouldn't go out: API keys shouldn't be in Inspect logs, but the headers record environment and machine details [assumed; to grep before upload]. The paper's appendix then changes from "which aren't published" to the link.

---

Would (b) include all replies?

(Julian, in chat, 26-12-11.)

---

26-12-11, Claude Opus 5.5 — *scope of the compact export (option b)*

Proposed scope [proposed]: every reply the paper's numbers come from, in full (thinking and answer, plus finish reason and token count), and every judging of those replies. That is greedy replies at the seven checkpoints (7 × 76 = 532), sampled replies (7 × 76 × 8 = 4,256), the multiple-choice runs, and the two 1,024-token reference runs of the final model. Left out: exploratory runs not in the paper (older Phi-4/Mistral judges, prompt-stability rounds, step 1375); they could go in as a second table marked "not used in the paper".

Size estimate [assumed, not measured]: median reply ≈ 1,900 tokens (`reports/data/final_writeup/lengths.csv`, greedy), so roughly 8 KB of text per reply; ≈ 5,000 free-text replies → ≈ 40 MB of text, a few MB of judgings, ≈ 10 MB compressed. The thinking text is most of it; dropping it would cut the size but also what makes the cut-off finding checkable (66 of 76 final replies end mid-thinking at 1,024 tokens).

---

C: (transcribed from chat) I'd like to stop tracking the pdf's in the reports folder. I still want the critique pdf to be accesible without compilation though. What can I do?

---

C: (transcribed from chat) yes, write the workflow and untrack the pdfs

---

26-12-15, Claude Opus 5.5 — *report PDFs untracked, critique PDF published as a GitHub Release; repo found to be public*

The "yes" answers my proposal to compile the critique in GitHub Actions and attach the PDF to a GitHub Release, instead of keeping it in git.

- `.github/workflows/release-report.yml`: pushing a tag `report-v*` compiles `reports/rlvr_ic_critique.typ` with Typst 0.14.2 and creates a release with the PDF. [verified: `actionlint` passes; compiling from a clean copy of the git index with only Typst's built-in fonts gives the same text as the local PDF, 26-12-15]. The workflow itself hasn't run on GitHub yet.
- `README.md` links to `releases/latest/download/rlvr_ic_critique.pdf`. The link works only after the first release exists.
- `reports/*.pdf` is gitignored, and the three PDFs are removed from the index (local files kept). Old versions stay in the git history.
- Open: `reports/judge_vs_mc.typ` cites `reports/qic_replication.pdf` as "in the repository above", which stops being true. Options: cite the `.typ`, or attach that PDF to the release.

The GitHub repository is already public [verified: its page answers 200 without a login, 26-12-15]. So the repository link in the critique's Appendix A works, but the dataset-licence question (InstrumentalEval prompts in `data/input/etpm.json`, copied from a repo with no licence), which was to be settled before going public, is now live. Raised with Julian in chat.

---

C: (transcribed from chat) can you update the references to the report. For example in the readme

---

26-12-15, Claude Opus 5.5 — *first release report-v1 live; references to the report updated*

Julian pushed the tag `report-v1`; the release exists and the README link serves the PDF [verified: the link answers 200, 26-12-15]. Updated: README (release links, status, index rows), the SUMMARYs of this topic, the final write-up and comments round 4, and the citation in `reports/judge_vs_mc.typ` (now `reports/qic_replication.typ`, because the PDF isn't in git any more). LOGs keep their old `.pdf` mentions, because they are append-only.
