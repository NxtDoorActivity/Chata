# Content Schema

## Packages

```json
{
  "packageId": "demo.core",
  "version": 1,
  "channel": "demo",
  "items": [ { "id": "...", "type": "...", "version": 1, "locale": "en-US",
               "reviewStatus": "demo_unreviewed", "payload": { } } ]
}
```

A package is installed only if its version is newer than the installed one; the older copy's items are replaced. `reviewStatus` is one of `draft`, `under_review`, `changes_requested`, `approved`, `published`, `archived`, `demo_unreviewed`. Production builds install only `published` (DECISIONS D-005). Items are stored per locale; lookups fall back to `en-US`.

Bundled packages: `assets/content/demo/demo_content_v1.json` (all `demo_unreviewed`), `assets/content/config/exam_blueprints_v1.json` (`draft`, unverified), `assets/content/demo/boc_demo_questions_v1.json` (all `demo_unreviewed`).

## Item types in use

### `subject`
`subjectId`, `title`, `regionOrganized` (bool), `icon`, `professions` (`athletic_training`, `physiotherapy`). One subject id is shared by both curricula where content is common.

### `curriculum`
`profession`, `subjectIds` (ordered). AT has 18, PT 29 (tested).

### `lesson`
`subjectId`, `professions`, `unit`, `chapter`, `region` (nullable), `title`, `estimatedMinutes`, `stage` (`learn|recognize|associate|recall|explain|apply|retain`), `introduction`, `objectives[] {id, text}`, `exercises[]`.

Exercise (`kind: multipleChoice | multipleSelect`): `id`, `prompt`, `options[] {id, text}`, `correctOptionIds[]`, `explanation`, `misconceptions {optionId: text}` (wrong options only), `clinicalApplication`, `objectiveIds[]` (must exist in the lesson). Validity is checked in `test/unit/content_test.dart`.

Exercise (`kind: typedRecall`), answered by typing or voice: `id`, `prompt`, `rubric` (an `answerRubric`, below), `explanation`, `misconceptions` (unused; distractor feedback lives in the rubric), `clinicalApplication`, `objectiveIds[]`.

Exercise (`kind: matching`): `pairs[] {id, prompt, answer}`, `extraAnswers[] {id, text}` (answers that match nothing), `misconceptions[] {pairId, answerId, text}` (feedback for a specific wrong pairing; `answerId` is a pair id or an extra answer id), `partialCredit` (one share per pair), plus the common fields. Answers are shown in a stable shuffled order.

Exercise (`kind: sequence`): `items[] {id, text}` in the correct order, `partialCredit`. Learners start from a stable shuffle that is never already solved. Partial credit is the longest run of items already in the right relative order divided by the item count, so one misplaced item costs one item.

Exercise (`kind: cloze`): `text` with `{{blankId}}` placeholders, `blanks[] {id, display, accepted[], distractors[], ignoreWords[]}`, `partialCredit` (one share per blank). Each blank is graded like a one-part typed recall answer. The content test checks that placeholders and blanks match one to one.

`answerRubric`: `id`, `components[] {id, display, accepted[], weight (default 1)}`, `distractors[] {forms[], feedback}`, `ignoreWords[]`, `partialCredit` (default false). Accepted forms list synonyms and abbreviations; matching ignores case, accents, punctuation and the ignore words, and tolerates 0 edits for terms of up to 4 letters, 1 up to 8 and 2 beyond. A distractor beats an equally close accepted form. With one component, naming a distractor as well scores 0 (hedging); with several, each distractor named subtracts one component's share. Without `partialCredit` anything below full marks scores 0. The content test checks that every accepted form and display credits its component and that no distractor collides with an accepted form.

### `clinicalCaseIntro`
Presenting information only: `title`, `topic`, `region`, `difficulty`, `estimatedMinutes`, `professions`, `patient {label, ageYears, activity, setting}`, `chiefComplaint`, `introduction`. Must contain no diagnosis or findings (tested).

### `clinicalCase`
The hidden facts of a case, read only by the encounter engine (CLINICAL_SIMULATOR.md). `caseId` (the `clinicalCaseIntro` it belongs to), `objectiveIds[]` (lesson learning objectives the case applies; results feed their mastery, D-023), plus:
- `history[] {id, prompt, keywords[][], status (present|absent|patientUnknown), reply, finding, relevance (key|supporting|routine|unnecessary|contraindicated), redFlag}`. A typed question matches when every keyword group has a word in it; a trailing `*` matches any ending. `prompt` is offered as a guided question and must give nothing away.
- `exam[] {id, category (observation|palpation|rom|strength|specialTest|neuro), label, aliases[], result, abnormal, palpation (pointTender|diffuseTender|alteredSensation|normal; palpation items only), patientResponse, relevance, feedback}`.
- `reasoning {impressions[] {id, display, accepted[], credit (0–1), feedback}, ignoreWords[], differentials[] {id, display, accepted[], plausible, feedback}, keyEvidence[] (history and exam ids)}`.
- `management[] {id, label, kind (appropriate|acceptable|unnecessary|unsafe), safetyCritical, feedback}`.
- `documentation {items[] {id, section (subjective|objective|assessment|plan), display, accepted[], keywords[][], conflicts[], source}, inaccurate[] {section, forms[], feedback}, example {subjective, objective, assessment, plan}}`. `source` is the history or exam id the fact comes from (documenting it without obtaining it is flagged). Matching is per clause (D-021).
- `scoring {history, exam, reasoning, management, documentation (weights), safetyCap, differentialsExpected}`, `summary` (shown only in the report).

The simulator test checks ids are unique, key evidence exists, every guided question matches its own intent when typed, every impression form credits its own impression, documentation sources exist, and the example note documents every item with no inaccurate statement.

### `dailySchedule`
`clinicalCaseIds[]`, `evidenceLessonIds[]`, `evidenceTopic`. The app picks by local day index.

### `examBlueprint`
`profession`, `name`, `shortName`, `verification` (`pending_official_verification|verified`), `domains[] {id, number, title, weight}`, `baseline {questionCount, perDomain, hints, immediateFeedback}`, `formats[] {id, questionCount, singleDomain, timeLimitMinutes, custom, testletsOnly}`, `practiceSecondsPerQuestion` (draft timing for timed practice), `tagLabels {region: {id: label}, skill: {id: label}}`.

### `examQuestion`
`blueprintId`, `domainId`, `subjectId`, `stem`, `options[] {id, text}` (four in the demo bank), `answer` (an option id; checked on load), `explanation`, optional `hint` (study mode only), `objectiveIds[]` (lesson learning objectives; feed mastery), optional `region` and `skill` (keys of the blueprint's `tagLabels`), `references[]` (reviewer-supplied citations only; never generated), optional `testletId`. Questions must be original; never copy protected examination items (DECISIONS D-025).

### `examTestlet`
`blueprintId`, `domainId` (where the testlet counts during assembly), `title`, `scenario`, `questionIds[]` (asked in this order; each question's `testletId` must name the testlet). Format entries may set `testletsOnly` (DECISIONS D-026).

## Planned types

| Type | Key fields | Milestone |
|---|---|---|
| `exercise.*` (hotspot, labelling) | structure ids, `answerRubric` | 3 |
| `anatomyAsset` | vector file, view (anterior…), layer (superficial/deep), region | 3 |
| `anatomyStructure` | stable id (e.g. `struct.shoulder.ac_joint`), names per locale, origin, insertion, action, innervation, relations | 3 |
| `anatomyHotspot` | structure id, asset id, polygon/path | 3 |
| `researchSummary` | see RESEARCH_SYSTEM.md | 6 |

## Editorial metadata (spec §29)

To be added to every item envelope before production: `author`, `reviewer`, `references[]`, `publishedAt`, `lastReviewedAt`, `revision` history. Until then the envelope carries `version` and `reviewStatus`.
