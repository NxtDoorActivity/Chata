# Testing

Run from `mvp/`:

```sh
flutter analyze
flutter test
```

Latest results (2026-12-08, typed recall, Flutter 3.50.2, Linux container): `flutter analyze` — no issues; `flutter test` — **291 tests passed** (2026-12-09, after milestone 2 settings and notification center). Milestone 1 ended at 81.

## Suites

| File | Covers |
|---|---|
| `test/unit/recall_grading_test.dart` | Normalisation and accents, edit distance, typo tolerance by length, synonyms and abbreviations, multi-part partial credit, all-or-nothing rubrics, closest-match (teres major vs minor), hedging, distractor penalties, ignore words, empty answers |
| `test/unit/structured_exercises_test.dart` | Stable shuffle, longest-run scoring, matching per-pair credit and misconceptions, sequencing partial credit and invalid orders, cloze segments, per-blank grading, abbreviations, spelling and distractors |
| `test/widget/voice_recall_test.dart` | Voice recall with a scripted fake recognizer: processing notice, transcript fills the field, correction before checking, declined notice, declined permission, nothing recognised, unsupported language, input mode recorded, speech locale mapping |
| `test/unit/spaced_repetition_test.dart` | Local days, review quality, scheduler intervals (good, hard, forgotten, early answers, ease floor, cap), due queue order, every mastery level, decay rules, case scores as accuracy evidence that never replaces exercises |
| `test/unit/recommendations_test.dart` | New learner, student and professional priorities, exam-date boost and its conditions, weak-objective selection and cap, most recent unfinished lesson, limit |
| `test/widget/review_test.dart` | Practice recommendations (first lesson, weak objective with exam countdown); review session from the dashboard (schedule advances, lesson position untouched), empty-queue explanation, lesson answers feed the queue, mastery screen |
| `test/unit/engagement_test.dart` | XP per exercise per day and by score, streaks with one rest day, current vs longest, every achievement condition; case XP once per case per day, separate from exercise ids, cases as practice days, case achievements |
| `test/widget/engagement_test.dart` | First answer unlocks an achievement and shows streak and XP in Profile; achievements screen; performance shown apart from activity |
| `test/unit/simulator_test.dart` | Equivalent phrasings, typo tolerance and specificity in question matching; unsupported and ambiguous questions reveal nothing; findings hidden until asked or assessed; repeat answers consistent; JSON round trip; spoken input recorded but never for guided questions; recognizer hints contain no findings; full-marks run; exam order and extra normal tests do not change scores; impression synonyms, partial credit and hedging; differentials; evidence only from obtained findings; unsafe, contraindicated, missed-critical and red-flag safety rules; guidance per difficulty level, level fixed once started, assessments named from memory (aliases, typos, filler words, unknown and ambiguous names, repeats); SOAP filling from obtained findings only, no duplicates, provenance, listed findings and clause conflicts, unassessed and inaccurate statements, empty note; demo case content checks including a complete example note |
| `test/widget/simulator_test.dart` | History answers only what is asked (typed, unsupported, guided); exam results appear only once performed, with search; note filled from the examination with only performed tests; submitted evaluation shows report, note provenance, safety cap, saved score, XP earned, mastery change, recommended lessons and the First case achievement; note dictation after the notice; beginner teaching notes; intermediate suggestions on request; advanced free-recall assessments with unknown names revealing nothing; spoken history question checked before asking; recognition failure sends nothing; advanced assessment named aloud; unfinished evaluation resumes at the latest answer |
| `test/unit/exam_engine_test.dart` | Demo question bank well formed (four options, valid answer, no references, known subjects, objectives and tags, 5 per domain, all demo); invalid answer rejected; baseline per-domain draw and shortfall; reproducible seeded draws; equal split across domains and spillover from a short domain; domain-only exams; option shuffling; exam mode changes and clears without feedback; study mode check locks the answer; baseline acknowledgment and no hints; unknown options ignored; flags and navigation bounds; total and per-question time and time-up; submitted sessions frozen; JSON round trip; scores by domain, subject, region, skill and objective; unanswered as incorrect; removed questions; study plan order and missed objectives; baseline comparison; testlets well formed, asked whole and in order in testlet-only, mixed and baseline exams, counted in their own domain, brought in whole by a chosen subject, left out when incomplete, custom exams limited to subjects and combined with domains, and scored by scenario; exam evidence capped at Developing; exam XP once per question per day; SQLite save, resume, submit and discard |
| `test/widget/exam_test.dart` | Baseline: integrity statement must be acknowledged, no hints or feedback, flag, question grid labels, submission confirmation counts, results with not-a-scaled-score notice and study plan, flagged filter, original baseline on the Exams screen; study mode explanation, pending references and locked answer; exam mode without feedback and clearing an answer; single-domain shortfall notice; timed exam counts down and submits itself; resume at the saved question and discard; reassessment suggestion, Focus next and comparison with the original baseline; a clinical testlet shows its scenario with each question; a custom exam limited to a chosen subject |
| `test/widget/settings_test.dart` | Content and speech languages independent of the app language; region names in the app language; text size and reduced motion applied app-wide; voice notice withdrawn; data export and deletion keeping profile and access; installed packages; notification center items and navigation |
| `test/unit/entitlement_test.dart` | Trial start, 14-day boundary, days remaining, lifetime override, trial recorded once |
| `test/unit/content_test.dart` | Release policy (production installs only published), demo package fully labelled, 18/29 subject curricula, exercise answer-key validity, recall and blank rubric consistency, matching/sequence/cloze well-formed and solvable, case intro has no diagnosis/findings, grading, BOC blueprint, locale fallback |
| `test/unit/database_test.dart` | Real SQLite via FFI: schema/migrations, profile round-trip, trial recorded once, versioned import, v1 to v2 upgrade keeps attempts, progress survives content deletion, restart keeps attempt history, activity in local time, achievements unlock once, case sessions resume and complete, exam session table, language and accessibility settings round trip, learning-data export and deletion keep profile and access (and every `user_` table is classified), installed packages listed |
| `test/unit/theme_contrast_test.dart` | WCAG AA contrast for all text tokens in both themes; finding icons distinct |
| `test/unit/onboarding_controller_test.dart` | Required vs optional steps, notifications opt-in, locale matching |
| `test/widget/app_flow_test.dart` | Full onboarding to dashboard; dashboard content; all five tabs; profession-specific subjects; lesson answer, feedback and recorded attempt; typed recall partial credit, spelling note and recorded score; matching by tap and by drag; sequencing with move buttons; fill in the blank; case intro without diagnosis; expired trial; tablet navigation rail; dark mode and Spanish |

Widget tests use `test/support/harness.dart`, which overrides repositories with in-memory implementations, fixes the clock at 2026-12-08 09:30 and loads bundled packages from disk.

## Not yet possible in this environment

- iOS and Android builds and device/integration tests: the container has no Xcode and no Android SDK. Integration tests (`integration_test/`) should be added once a device or emulator is available.
- Real speech recognition (accuracy, accents, permissions dialogs, on-device availability): needs iOS and Android devices; the app flow is tested with a fake.
- Purchase, notification and sync tests: features not built.
- Screen reader passes (VoiceOver/TalkBack) and manual accessibility review.

## Policy

Do not claim production readiness without the relevant test category (§36). Simulator, research and voice test lists in the spec become required suites in their milestones.
