# Clinical Simulator — Design

Status: **not started** (milestone 4). Implemented so far: the patient-introduction screen (§18.2), finding colour + icon tokens, and the rule that the intro carries no hidden facts.

## Principles

1. Case facts are data, authored and reviewed. Nothing generates or alters them at runtime.
2. The learner discovers findings; nothing hidden is in UI state until the matching assessment is performed.
3. Language is a separate layer that can only phrase facts already in the case.

## Pipeline per learner action

```
input (speech/text/tap) → interpretation → intent id (or "unrecognized")
  → deterministic lookup in case facts → FindingResult
  → response rendering (template, optionally LLM-phrased, never adding facts)
  → timeline event
```

`FindingResult` is one of: `present(finding)`, `absent`, `notAssessed`, `patientDoesNotKnow`, `unrecognized`. `unrecognized` returns a fixed "I'm not sure what you mean" style reply and never a fact.

## Case schema (`clinicalCase`)

`id`, `version`, `professions`, `specialty`, `region`, `difficulty`, `estimatedMinutes`, `objectives`, `patient` (fictional demographics), `chiefComplaint`, plus:

- `subjective`: map intent id → response facts (`present|absent|unknown`) with authored phrasings; `intents`: id → accepted phrasings/synonyms per locale.
- `observation`: finding per observation intent (swelling, ecchymosis, deformity, atrophy, posture, guarding, gait…), with view ids and optional visual overlay ids.
- `palpation`: structure id (shared anatomy ids) → `pointTender | diffuseTender | alteredSensation | normal` + patient response.
- `rom`: movement id → {active, passive, degrees, contralateral, pain, painfulArc, endFeel, compensation}.
- `mmt`: test id → grade + notes.
- `specialTests`: test id → result (`positive|negative|equivocal`) + qualifiers (pain, laxity, apprehension…); `contraindicatedTests`.
- `additional`: dermatomes, myotomes, reflexes, neurovascular, vitals…
- `redFlags`, `safetyCriticalActions`.
- `assessment`: acceptable primary impressions (with synonyms), differentials, acceptable "refer / cannot determine" outcomes.
- `management`: acceptable, unsafe and contraindicated actions.
- `rubrics`: reasoning, documentation, per-section weights; safety items can cap the overall score.
- `feedback`, `references`, `reviewStatus`, `lastReviewedAt`, `translations`.

## Interpretation

Default: a local deterministic matcher (normalized text, synonym and abbreviation dictionaries, per-case intent phrasings). Works offline at no cost. An optional LLM interpreter may later map free text to an **existing** intent id with a confidence score, validated against a JSON schema; low confidence falls back to `unrecognized` or offers matching guided prompts.

## Palpation UI

Region model with tappable structures (stable ids); zoom, views, layers; labels by difficulty. Before assessment every structure is `notAssessed` (neutral). After tapping, the structure shows its finding colour **and** icon **and** text, plus the patient response.

## Scoring

Rubric-driven, per section, reviewed by clinicians. Assessing a normal structure is not penalized; relevance is scored. Missing a safety-critical action or performing a contraindicated test is flagged prominently regardless of other scores. Reports state that scores do not establish clinical competency.

## SOAP

Prefilled only with findings the learner obtained, each tagged with its source event; anything else the learner adds is shown as "learner-entered". Comparison with the approved example highlights omissions.

## Tests required (spec §36)

Consistency of findings; no facts for unsupported questions; equivalent questions → equal results; hidden until assessed; fair grading of alternative exams; safety-critical and contraindicated handling; accepted uncertainty; SOAP provenance; rubric conformance.
