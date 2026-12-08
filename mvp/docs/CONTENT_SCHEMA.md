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

Bundled packages: `assets/content/demo/demo_content_v1.json` (all `demo_unreviewed`), `assets/content/config/exam_blueprints_v1.json` (`draft`, unverified).

## Item types in use

### `subject`
`subjectId`, `title`, `regionOrganized` (bool), `icon`, `professions` (`athletic_training`, `physiotherapy`). One subject id is shared by both curricula where content is common.

### `curriculum`
`profession`, `subjectIds` (ordered). AT has 18, PT 29 (tested).

### `lesson`
`subjectId`, `professions`, `unit`, `chapter`, `region` (nullable), `title`, `estimatedMinutes`, `stage` (`learn|recognize|associate|recall|explain|apply|retain`), `introduction`, `objectives[] {id, text}`, `exercises[]`.

Exercise (`kind: multipleChoice | multipleSelect`): `id`, `prompt`, `options[] {id, text}`, `correctOptionIds[]`, `explanation`, `misconceptions {optionId: text}` (wrong options only), `clinicalApplication`, `objectiveIds[]` (must exist in the lesson). Validity is checked in `test/unit/content_test.dart`.

### `clinicalCaseIntro`
Presenting information only: `title`, `topic`, `region`, `difficulty`, `estimatedMinutes`, `professions`, `patient {label, ageYears, activity, setting}`, `chiefComplaint`, `introduction`. Must contain no diagnosis or findings (tested).

### `dailySchedule`
`clinicalCaseIds[]`, `evidenceLessonIds[]`, `evidenceTopic`. The app picks by local day index.

### `examBlueprint`
`profession`, `name`, `shortName`, `verification` (`pending_official_verification|verified`), `domains[] {id, number, title, weight}`, `baseline {questionCount, perDomain, hints, immediateFeedback}`, `formats[] {id, questionCount, singleDomain, timeLimitMinutes}`.

## Planned types

| Type | Key fields | Milestone |
|---|---|---|
| `exercise.*` (matching, dragDrop, sequence, cloze, typedRecall, voiceRecall, hotspot) | `answerRubric` id | 3 |
| `answerRubric` | accepted answers, synonyms, abbreviations, components with weights, partial-credit rules, locale | 3 |
| `anatomyAsset` | vector file, view (anterior…), layer (superficial/deep), region | 3 |
| `anatomyStructure` | stable id (e.g. `struct.shoulder.ac_joint`), names per locale, origin, insertion, action, innervation, relations | 3 |
| `anatomyHotspot` | structure id, asset id, polygon/path | 3 |
| `question` | stem, options, key, explanation, references, blueprint domain, subject, objectives, difficulty | 5 |
| `clinicalCase` | see CLINICAL_SIMULATOR.md | 4 |
| `researchSummary` | see RESEARCH_SYSTEM.md | 6 |

## Editorial metadata (spec §29)

To be added to every item envelope before production: `author`, `reviewer`, `references[]`, `publishedAt`, `lastReviewedAt`, `revision` history. Until then the envelope carries `version` and `reviewStatus`.
