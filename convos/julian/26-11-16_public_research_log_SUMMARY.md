# SUMMARY: Public research log (link-commentable)

**Last updated:** 26-12-14 (sync: no activity since 26-11-16 noted; intro-wording point and backlink to the publishing-venues topic added)

Julian wants a research log that anyone with the link can comment on, without having to maintain it by hand alongside the repo.

**The doc:** [Research Log – BlueDot Technical AI Safety Project](https://docs.google.com/document/d/1foNERlByg2XP0skNTYstDExaZpIFwBivshpkliqlv7k/edit). Drive file ID: `1foNERlByg2XP0skNTYstDExaZpIFwBivshpkliqlv7k`. Shared as anyone-with-link = commenter. It contains a title, a one-sentence intro, a "Current status" section and an empty "Log" heading. Entries go at the bottom, in chronological order. [verified: read back via Drive connector 26-11-16]

- [decided] One Google Doc, per Julian's chat message transcribed in the LOG. Earlier options (a Claude Doc, one Google Doc per entry, a public GitHub repo) are no longer being pursued.
- [concluded] Entries are a curated digest drafted by an agent from the repo LOG/SUMMARY pairs, not a mirror of the LOGs. Julian approves each entry before it's added. Entry text gets the `docs/procedures/outward_text.md` pass.
- [concluded] Appending to the doc needs the **Google Docs connector** (in-place edits). The Google Drive connector alone can only create files, share them, and read them with comments. I initially said a single Google Doc couldn't be appended to, but that only applied to the connectors in that session. The Docs connector was not enabled on 26-11-16.
- Reading comments back into the repo works with Drive `read_file_content` + `includeComments`.

Open: Julian enables the Google Docs connector. After that, define the `!publish` step (which could become a procedure file) and decide how often entries come out and who the commenters are. The doc's one-sentence intro was written in Julian's voice without the outward-text pass; he may want to reword it. No LOG records any activity on the doc after 26-11-16 (the "Current status" section still says the topic is being chosen, as of the LOG).

- LOG: `convos/julian/26-11-16_public_research_log_LOG.md`
- See also: `convos/julian/26-12-11_publishing_venues_SUMMARY.md` — where to publish the finished critique; the research log is another public channel of the project.
