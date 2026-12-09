# Decisions

Architectural decisions (D-) and open questions (Q-) that need an owner's answer. Approved product requirements are not changed here.

## Decisions

**D-001 Location.** The app lives in `mvp/` of this repository on branch `claude/mvp-sports-medicine-spec-eme9uh`. The repository root holds an unrelated emulator codebase; keeping the app self-contained avoids touching it. Moving it to its own repository later is a plain directory move.

**D-002 Flutter 3.50 with `material_ui` / `cupertino_ui`.** Flutter 3.47+ deprecates `package:flutter/material.dart` in favour of the separately versioned `material_ui` and `cupertino_ui` packages. New code uses those.

**D-003 Dependencies.** Each was chosen as the maintained, widely used option with no paid service behind it.

| Package | Why |
|---|---|
| `flutter_riverpod` | State management and dependency injection in one; providers are overridable in tests (all repositories are injected this way). No code generation. |
| `go_router` | Declarative routing with URL paths, which gives deep links for notifications (§10, §28), redirects for onboarding/trial gating, and `StatefulShellRoute` for five tabs that keep their state. |
| `sqflite` | SQLite on iOS and Android: offline-first storage with explicit versioned migrations. Hand-written SQL keeps the schema reviewable. Drift was considered; it adds a code generator for limited gain at this size. |
| `path` | Database file path joining. |
| `intl`, `flutter_localizations` | ARB-based localization with plurals; date formatting per locale. |
| `material_ui`, `cupertino_ui` | See D-002. |
| `speech_to_text` (BSD-3-Clause) | Voice recall through the platform recognizers (Apple Speech, Android SpeechRecognizer): no service fee, requests on-device recognition, returns text only (D-015). Wrapped by `SpeechService` so tests use a fake. |
| `sqflite_common_ffi` (dev) | Runs the real SQLite schema and repositories in unit tests on Linux. |

Deferred until their milestone, to avoid unused dependencies: secure storage (`flutter_secure_storage`), purchases (`in_app_purchase`), notifications (`flutter_local_notifications`), networking (`http`/`dio`).

**D-004 Content as versioned packages.** All educational content, curricula and exam blueprints are JSON `ContentPackage`s of typed `ContentItem`s (id, type, version, locale, review status, payload) stored in `content_item`. Bundled packages and future downloads use the same importer. Exam structure and curricula change through content updates, not app releases (§20, §37).

**D-005 Demo-content safeguard.** `ContentReleasePolicy` rejects any item that is not `published` when `MVP_BUILD_CHANNEL=production`. Unknown channels are treated as production. Demo items carry `demo_unreviewed` and display a visible "Demo content · not professionally reviewed" label.

**D-006 Personal data separate from content.** Tables prefixed `user_` are never touched by content installs or download removal; `content_` tables are replaceable. Tested in `database_test.dart`.

**D-007 Accessible teal.** Medical Teal (#148C80) on white is 4.12:1, below WCAG AA for body text. Filled controls and teal text in light mode use `tealStrong` #0F766C (5.49:1); Medical Teal remains the brand accent for icons and large elements. Dark mode uses Soft Mint for selection.

**D-008 Local trial clock.** The 14-day trial starts when onboarding completes and is recorded once. It uses the device clock until store-backed entitlements exist; clock manipulation is a known limitation, accepted for the prototype because no paid content is gated server-side yet.

**D-009 No invented research.** The research tab shows an empty state until retrieval from authorized sources exists. The "Daily Evidence" item is a critical-appraisal lesson that cites no publication.

**D-010 Case intro holds no hidden facts.** The `clinicalCaseIntro` content type carries only presenting information, so nothing hidden can leak to the UI. Full case facts will be a separate type loaded only by the simulator engine.

**D-011 Heading font.** Source Serif 4 (approved by the owner), bundled from Adobe's official release 4.5.1 under the SIL OFL 1.1. Only Regular, Italic, Semibold and Bold are bundled (about 1 MB) to limit app size; headings use Regular.

**D-012 Logo placeholder kept.** The owner chose to keep the text placeholder (`MvpWordmark`, now set in Source Serif 4) until the approved logo file is supplied.

**D-013 Typed recall grading.** Typed answers are graded by a deterministic local rubric (no AI), so results are reproducible and testable. The answer is normalised and split into words; each answer part and each known-wrong answer is compared against word windows by edit distance, and the closest match wins, with known-wrong answers winning ties, so "teres major" never earns credit for "teres minor". Spelling slips within the length-scaled tolerance are credited and the correct spelling is shown (spec §17: grade knowledge, not spelling). Listing a known-wrong answer next to the right one is not credited. Limitation: word splitting relies on spaces, so Japanese and Chinese answers need a tokeniser before rubrics in those locales are written.

**D-014 Matching, sequencing and fill in the blank.** Every drag interaction has a non-drag path: matching works by tapping an answer and then an item, sequencing by move-up and move-down buttons. Answer and item order come from a stable shuffle seeded by the exercise id, so a learner sees the same arrangement each time and an exercise never starts solved. Partial credit is a per-exercise content flag (as for recall rubrics); sequencing credits the longest run of items in the right relative order. Fill-in-the-blank reuses the typed recall grader for each blank instead of a second matching engine. Matching misconceptions are tied to a specific wrong pairing.

**D-015 Voice recall.** Voice answers use the platform speech recognizers through `speech_to_text`, behind a `SpeechService` interface. On-device recognition is requested. iOS then refuses rather than sending audio to a server. Android uses its on-device recognizer where one exists (Android 12 or later) and otherwise the system speech service, which may process audio online. Because of that Android fallback, a one-time notice explains processing before the first microphone use, and its acceptance date is stored in the profile. The transcript fills the same answer field as typing, so the learner sees and can correct it, and both are graded by the typed recall grader with equal weight. The grader ignores spacing ("supra spinatus") to absorb common transcription splits. Rubric terms and distractor forms are passed together as vocabulary hints, so recognition of terminology improves without favouring the right answer. Recognition failures (no speech, declined permission, unsupported language) show a message and record nothing. Each attempt stores whether it was typed or spoken, for later review of recognition quality; grading never uses it. No audio is stored. The recognition language follows the content locale (es-419 maps to es-MX); a separate speech-language preference is still planned.

**D-016 Hotspot viewer waits for artwork.** The owner chose to wait for the original anatomical artwork rather than build the hotspot interaction on a placeholder diagram. Expected delivery: SVG per view (anterior, posterior, lateral…) and layer (superficial, deep), with each selectable structure as its own path or group whose id is the stable structure id (e.g. `struct.shoulder.ac_joint`), under `mvp/assets/anatomy/`.

**D-017 Spaced repetition and mastery.** Each answered exercise gets a review schedule; mastery is computed per learning objective from those schedules.

- *Scheduler* (`SpacedRepetition`, a simplified SM-2). A review's quality comes from the score: full credit is good, half or more is hard, less is forgotten. New items come back the next day. Good reviews on their due day grow the interval 1, 3, then times ease (2.5 to start). Hard reviews grow it by 20% and lower ease by 0.15. Forgetting resets to one day, lowers ease by 0.2 and counts a lapse. Ease stays within 1.3–2.5 and intervals are capped at 180 days. Answering before the due date (re-running a lesson) never lengthens an interval, but a failure still resets it. Scheduling is by local calendar day.
- *Mastery* (`Mastery`). Unassessed with no answers. Developing until every exercise for the objective is answered with at least 60% recent accuracy (mean of the last three scores per exercise). Proficient at 60%. Strong at 80% with every exercise recalled correctly on two separate days. Mastered at 90% with every exercise at an interval of 21 days or more. A review overdue by more than its own interval drops the level one step (never below Developing) until it is reviewed. XP and time spent play no part (spec §15).
- *Storage.* Schedules live in `user_review_item` and are updated in the same transaction as the attempt. Mastery is computed, not stored, so it cannot drift from the evidence.
- *Review sessions.* Up to 20 due exercises, most overdue first, then lowest ease, drawn from any installed lesson. Review answers do not move lesson positions. Exercises removed by a content update are skipped but their history is kept.

All thresholds are initial values, documented and unit-tested, to be tuned with real use and a learning-science review.

**D-018 Study recommendations.** A deterministic recommender (`Recommender`) ranks four kinds of suggestion: due reviews; strengthening an objective answered at Developing level with recent accuracy below 60% (weakest first, at most two); continuing the most recently active unfinished lesson; and starting the next lesson in curriculum order. Priorities differ by learner type, as spec §9 asks: students get weak topics (90) before continuing (85), reviews (80) and new lessons (60); professionals get reviews (100), continuing (85), weak topics (70) and new lessons (50). With a certification objective and an exam within 30 days, reviews and weak topics gain 20 and Practice shows the countdown. Practice lists up to three under "Recommended for you"; due reviews keep their own card there and are not repeated. The dashboard is unchanged, to stay minimal (§9). Lessons are now ordered by curriculum (subject order, then unit, chapter and id), so "next lesson" is the same everywhere. No AI is involved; all rules are unit-tested.

**D-019 XP, streaks and achievements.** Engagement rewards are kept apart from demonstrated performance, as spec §15 requires: XP never implies clinical proficiency and never feeds mastery or recommendations.
- *XP.* Each exercise earns XP at most once per local day, at that day's best answer: 2 for practising plus up to 8 for the score (2 + round(8 × score)), so guessing repeatedly earns nothing extra. XP is never taken away.
- *Streaks.* A streak counts days with at least one answer. One rest day between practice days keeps the streak (rest days are not counted), so a single day off is never punished. The current streak stays open until two whole days pass without practice; the longest streak is kept.
- *Achievements.* Engagement: first answer, 3-, 7- and 30-day streaks, 500 XP. Performance: complete every exercise in a lesson, answer 10 exercises again on a later day (spaced practice), reach Strong and reach Mastered on an objective. They are worked out from stored answers after each answer and saved once earned in `user_achievement`, so later mastery decay never removes one.
- *Presentation.* Profile shows "Demonstrated performance" (lessons, mastery) above "Activity" (streak, XP, achievements), and the achievements screen lists performance first. There are no pop-ups, sounds, loss warnings, paid boosts or limits, and nothing on the dashboard (spec §9 keeps it minimal). Locked and unlocked states use an icon and text, not colour.

Thresholds are initial values to review with real use.

**D-020 Clinical simulator engine (first slice).** Case facts live in a separate `clinicalCase` content item that only the encounter engine reads. The case intro holds no facts (D-010), and the UI gets a fact only from what the learner asked or performed.
- *Questions.* Typed questions are matched to the case's intents by keyword groups: every group must have a word in the question, with typo tolerance and `*` endings. The intent with the most groups wins, and a tie is "ambiguous" rather than a guess. Anything else gets a fixed "can't answer that in this case" reply and no fact. Guided questions are offered as suggestions. Each answer states whether the finding is present, denied or unknown to the patient.
- *Examination.* Assessments are chosen from the case's own list, searchable by name and alias. There is no global test catalogue with default results, because that would invent findings. Results show only after an assessment is performed; palpation uses the finding colour, icon and text with the patient's response.
- *Assessment and plan.* The impression is graded with the recall grader against the case's accepted impressions. Each impression can earn full, partial or no credit, and naming two scores none (no hedging). Differentials earn credit for plausible entries up to the expected count. Supporting findings can be cited only from findings actually obtained. Management options are shown in a stable shuffled order so authored order gives nothing away.
- *Scoring.* History and exam: key items count 1, supporting 0.5; routine and unnecessary items earn nothing and cost nothing, so a broader examination is never penalised. Reasoning is 50% impression, 25% differentials and 25% cited key evidence. Management is the share of appropriate options chosen, less 0.25 for each unnecessary one; acceptable options are neutral. Default weights: history 20, exam 25, reasoning 30, management 25.
- *Safety.* An unsafe option, a contraindicated assessment, or a missed safety-critical option caps the overall score (50% by default) and is listed first in the report. A red-flag question not asked is listed under safety but does not cap the score. The report states that scores do not establish clinical competency.
- *Sessions.* Every action is saved, so an unfinished case resumes where it stopped. A completed session keeps its score and safety flag, and its report is recomputed from the timeline. A session for an older case version is not resumed and its report is not shown, so findings can't be mismatched.

All weights and thresholds are initial values for clinical rubric review. The demo case is unreviewed.

**D-021 SOAP documentation.** The encounter's Note tab has Subjective, Objective, Assessment and Plan fields, each typed or dictated. Dictation reuses the speech notice and recognizer from voice recall (D-015) and appends to the field, which stays editable.
- *Filling.* "Fill from my examination" adds the finding of each question asked and each assessment performed, plus the learner's own impression, differentials and chosen plan. It adds nothing else and never repeats a line already there.
- *Provenance.* In the report, each subjective and objective line that matches an obtained finding is marked "From your examination", and any other line "Added by you". So the note never presents unobtained findings without distinguishing them (spec §18.12).
- *Grading.* The case's documentation rubric lists the facts a good note contains, by section. An item counts if one of its phrases appears in a single clause, or if all its keyword groups appear in one clause without a conflicting word ("Hawkins–Kennedy, Neer's and empty can tests positive" counts; "Hawkins negative, Neer positive" does not credit Hawkins). Clauses split at full stops, semicolons and line breaks, so phrases never span sentences. Documenting a finding that was never obtained, or a statement that contradicts the case, costs 0.25 each. The score is the share of items documented less those costs, and an empty note scores 0. Documentation weighs 15 alongside the other sections when a case has a rubric.
- *Comparison.* The report lists items not documented and shows the case's example note.

The matching is conservative: it can miss unusual wording, but never credits a contradiction. Rubrics and the example note need clinical review.

**D-022 Simulator difficulty levels.** The learner picks a level on the case intro. It defaults to the case's own level, is stored with the session, and is fixed once the first question or assessment is made. Findings, rubrics and scoring are the same at every level; only guidance differs (spec §18.13).
- *Beginner.* Suggested questions are shown. The exam list shows only assessments relevant to the case (unnecessary and contraindicated ones are left out). Each performed assessment shows its teaching note, labelled "Teaching note" and set apart from the clinical finding.
- *Intermediate.* Suggested questions are hidden behind "Show suggested questions". The full exam list is searchable. Feedback comes in the report.
- *Advanced.* No suggested questions and no exam list. The learner names each assessment. The name is compared as a whole with each assessment's label and aliases, ignoring filler words ("palpate", "test", "check") and spacing, with the grader's typo tolerance. The closest wins, and a tie is reported as ambiguous. A name the case doesn't list gets "not available in this case", is kept on the timeline, and reveals nothing. Naming an assessment again is shown as already performed.

Plan options stay a list at every level for now, and anatomical labels wait for the body-model artwork (D-016). The report shows the level. Scores are not adjusted by level, so a beginner score and an advanced score are not equivalent; the level is shown so they aren't read as if they were.

**D-023 Case results feed progress.** A completed clinical case is activity and evidence, kept apart in the same way as D-019.
- *XP and streaks.* A completed case earns 10 XP plus up to 30 for its score (40 for full marks), at most once per case per local day, at that day's best score. A case completion counts as a practice day for streaks.
- *Achievements.* Two more: "First case" (engagement) and "Safe and thorough" (performance), which needs 80% or more on a case with no safety issue that caps the score. "First answer" and spaced practice still count exercises only.
- *Mastery.* Each case lists the lesson learning objectives it applies. The list is kept with the hidden facts, because objective names can hint at the diagnosis. Each case's latest score is added to each of those objectives' accuracy as one more item. A case can't replace answering every exercise or retention across days, so cases alone give at most Developing, and a weak case result can lower accuracy. Recommendations therefore reflect simulator performance through mastery.
- *Report.* At submission the app records XP earned, each case objective's mastery level before and after, and lessons with a case objective below Proficient. These are stored with the session because mastery moves on afterwards, and the report shows them with "XP reflects activity, not clinical skill".

**D-024 Voice questions in the simulator.** The history question field and the advanced assessment field each have a microphone button. It uses the speech notice and recognizer from voice recall (D-015). The transcript replaces the field's text, and the learner checks or corrects it before tapping Ask or Perform, so a misheard question is never sent unseen. Recognition hints are the intents' question words and the assessments' names, which contain no findings (tested). Each timeline event records whether its text came from speech, for reviewing recognition quality; scoring never uses it. Failures show a message and send nothing. Guided questions are never marked as spoken.

**D-025 Exam engine for BOC preparation.** Spec §20, built on the configurable blueprint (D-004).
- *Questions.* `examQuestion` content items: one best answer from four options, an explanation, an optional hint, and tags for domain, subject, learning objectives and, when they apply, body region and clinical skill. References are added by reviewers only and are empty in demo content. The demo bank has 25 original questions, 5 per domain, marked `demo_unreviewed`; none comes from an official examination.
- *Assembly.* Questions are drawn from a seed (the session id) and stored with the session, so resuming never draws again. The baseline takes up to `perDomain` questions from each domain. Practice exams split the count across domains by blueprint weight, equally while weights are unverified, and a domain short of questions passes its share to the others. If the bank is smaller than the request, the exam is shorter and the setup screen says so first. Option order is shuffled per question.
- *Modes.* Study: "Check answer" locks the answer and shows correct or incorrect with icon and text, the explanation and the references (or that they are pending review); an optional hint is offered before checking. Exam: answers can be changed or cleared, with no feedback or grading until submission. Baseline: always exam mode, never hints, and the spec's integrity statement must be acknowledged before the first question; the time of acknowledgment is stored.
- *Timing.* Untimed by default. Timed practice uses a format's own limit when one is configured; the full exam's official timing is unverified, so timed practice uses the blueprint's draft 60 seconds per question and is labelled practice timing. Time counts while the exam is open in the foreground, in total and per question. At zero the exam submits itself.
- *Navigation and saving.* Previous and next, a question grid marking answered, unanswered, flagged and current with icons and text, flags, and a submission confirmation that states unanswered and flagged counts. Every change is saved; open time is saved every 10 seconds and when the exam is left or the app goes to the background, so at most 10 seconds can be lost. One unsubmitted exam per blueprint: starting another asks first, then discards it.
- *Results.* Percentage correct, with unanswered questions counted as incorrect; by domain, subject, region, clinical skill and learning objective; time and time per answered question; every question with the learner's answer, the correct answer and the explanation, filterable to incorrect or flagged. Results are never called scaled scores and predict nothing. Questions later removed from the bank are reported and not scored.
- *Baseline record.* Submitted sessions are never changed or deleted. The first submitted baseline is the original and stays the comparison point; a retake adds another baseline. A retake is suggested 28 days after the latest baseline. Every later result shows the change per domain from the original.
- *Study plan.* Domains below 80%, weakest first, each with the lessons that teach the objectives of the questions missed and a shortcut to a domain exam. The Exams screen shows accuracy per domain across all exams beside the original baseline, and the weakest domain below 80% under "Focus next". Deterministic; no AI.
- *Progress.* Each answered question of a submitted exam is activity at exercise XP rates, once per question per local day, and counts as a practice day. The latest outcome of each question is added to the accuracy of its learning objectives, like cases (D-023): exam evidence alone gives at most Developing. Unsubmitted exams count for nothing.
- *Not yet.* Subject selection for custom exams, exam-specific achievements, and NPTE content. Clinical testlets: D-026. The blueprint's terms, weights and timing still need checking against official documents.

**D-026 Clinical testlets.** A testlet is an `examTestlet` content item: a title, a scenario and an ordered list of `examQuestion`s, each of which names the testlet.
- *Assembly.* A testlet is drawn as one unit: its questions are always asked together, consecutively and in order. It counts in the testlet's own domain when shares are split; each question keeps its own domain, subject and other tags for scoring. A unit is taken only if it fits what is left of its domain's share, then any remaining room in the exam is filled from units left over, so an exam never exceeds the count asked for but can have a few questions fewer; the setup screen says so. The baseline also takes whole testlets within each domain's share. A testlet with a missing question, or a question whose testlet is not installed, is left out rather than shown without its scenario.
- *Format.* "Clinical testlets" (6 questions) draws testlets only. Other formats include testlets when they fit; with the demo bank, exams of 10 questions have shares of 2 per domain, so they contain no 3-question testlets.
- *Display.* The scenario is shown above every question of the testlet, with "Question n of m in this scenario". Results add scores by clinical scenario, and each question in the review names its scenario.
- *Demo content.* Two original testlets (exertional collapse; lateral ankle sprain) of three questions each, marked `demo_unreviewed`. Question package version 2.

## Open questions

| ID | Question | Recommendation |
|---|---|---|
| Q-01 | Backend for accounts, sync, content delivery, publication retrieval | Supabase (Postgres, auth, storage; self-hostable, so lower lock-in) or Firebase. Compare in COST_ESTIMATES.md before choosing. Not needed until milestone 6/8. |
| Q-02 | Purchase verification service | Direct App Store Server API / Google Play Developer API from our backend (no fee) vs RevenueCat (free tier, then revenue share). |
| Q-03 | Speech recognition | Package decided (D-015). Still open: measure medical-vocabulary accuracy per locale on real devices before relying on voice in exams. |
| Q-04 | Natural-language question interpretation for the simulator | Start with a deterministic local intent matcher (synonym dictionaries per case). Optional LLM interpretation later, schema-validated, only mapping to existing intents. |
| Q-05 | Body font | Headings decided (D-011). Body: platform sans for now; Inter (SIL OFL) if a bundled body font is wanted. |
| Q-06 | Approved logo and dashboard renders | Placeholder kept for now (D-012). Add the files (SVG preferred) under `mvp/assets/brand/` when ready. |
| Q-07 | Bundle identifier / organisation | Placeholder `com.mvpsportsmedicine`. Replace with the publishing entity's ID. |
| Q-08 | Is a free trial with no store involvement acceptable to Apple/Google, or must it be a store "free trial" offer on a non-consumable? | Verify current policies before milestone 8. |
| Q-09 | Partial credit for multiple-select | Content-team rubric decision. |
| Q-10 | Who performs clinical, anatomical and translation review | Needed before any content leaves demo status. |
| Q-11 | Trademark search for "MVP" in the education/health class | Required before release (§40); not started. |
