# Research System — Design

Status: **feed shell only** (empty state; nothing invented). Full hub is milestone 6.

## Retrieval

Server-side, centralized, cached, so devices never call sources directly and requests are not repeated per user.

| Source | Access | Notes |
|---|---|---|
| PubMed (NCBI E-utilities) | Public API, free; API key raises rate limits | Metadata, abstracts per publisher terms |
| Europe PMC REST API | Public, free | Includes open-access full text for permitted licences |
| Crossref | Public, free | DOI metadata, update/retraction notices (Crossmark) |
| Retraction Watch data (via Crossref) | Free | Retraction status |
| Journals (JAT, BJSM, JOSPT, Sports Health, JSCR, others), Cochrane, NATA, APTA | Only via authorized APIs, RSS feeds or licences | No scraping; no paywall bypass |

Each candidate source needs a terms-of-use check before use.

## Records

`ResearchPublication`: ids (DOI, PMID, PMCID), title, authors, journal, dates, study design, publication type, open-access status and licence, abstract availability, correction/retraction status, version history. Dedupe on DOI → PMID → PMCID → normalized title + first author + year.

`ResearchSummary` (MVP-authored, reviewed): quick summary (~1 min), clinical breakdown sections (§22.4), evidence-strength statements, reviewer, `lastReviewedAt`, linked publication version. Always visually distinct from original text.

Personal: `Bookmark`, `ResearchCollection`, `ReadingHistory`, `Annotation` (publication id + content version + anchor: text quote with prefix/suffix and offsets, style, colour, note), `DownloadedContent`. Stored in `user_` tables; deleting a download keeps bookmarks and annotations. Unresolved anchors after a content change are kept and flagged.

## Feed

Ranking by profession, interests, specialties and bookmarks; quality signals (study design, guideline status); filters per §22.2. A notification only says "new" for verified recent publication dates; no notification if nothing suitable exists.

## Exports

APA, AMA, Vancouver citation formatting from structured metadata; annotation and highlight export containing only the user's own text plus short quoted excerpts.

## Learning link

The "Daily Evidence" slot currently opens a critical-appraisal lesson (statistical vs clinical significance) that cites no publication.
