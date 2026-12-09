# Requirements Tracker

Statuses: **Not started** · **In progress** · **Implemented** · **Tested** · **Awaiting professional review** · **Production ready**.

"Tested" means automated tests cover the behaviour in this repository. Nothing is **Production ready**: no clinical, translation, accessibility or security review has taken place, and the app has not run on a physical iOS or Android device. Paths are relative to `mvp/`.

Last updated: voice questions in the clinical simulator, 2026-12-09.

## Internal prototype items (spec §34)

| # | Requirement | Status | Source | Tests | Known limitations / dependencies | Review needed |
|---|---|---|---|---|---|---|
| 1 | Flutter foundation | Tested | `lib/main.dart`, `lib/app/` | `test/widget/app_flow_test.dart` | Not yet built for iOS/Android: no Android SDK or Xcode in the dev container | Device testing |
| 2 | Light and dark themes | Tested | `lib/core/theme/` | `theme_contrast_test.dart`, dark-mode widget test | Source Serif 4 bundled for headings; body font is the platform sans | Design sign-off against approved renders |
| 3 | Approved dashboard | Implemented | `lib/features/dashboard/` | `app_flow_test.dart` | Approved renders were not available in the repo; layout follows spec §9 text | Compare with approved renders |
| 4 | Main navigation (5 tabs, deep-link routes) | Tested | `lib/app/router.dart`, `lib/app/app_shell.dart` | `app_flow_test.dart` | Deep links are routes only; OS link registration and notification taps not wired | — |
| 5 | Onboarding and profession selection | Tested | `lib/features/onboarding/` | `onboarding_controller_test.dart`, `app_flow_test.dart` | Region names English-only; separate content/speech language preferences not yet in onboarding | — |
| 6 | Anatomy module | In progress | `assets/content/demo/demo_content_v1.json` | `content_test.dart` | One demo lesson (rotator cuff), unreviewed | Clinical review |
| 7 | Biomechanics module | In progress | same | same | One demo lesson (levers), unreviewed | Clinical review |
| 8 | Pharmacology module | In progress | same | same | One demo lesson (NSAIDs), unreviewed | Clinical review |
| 9 | Multiple-choice exercises (and multiple select) | Tested | `lib/features/learn/presentation/choice_exercise_view.dart`, `lib/features/learn/domain/curriculum.dart` | `content_test.dart`, `app_flow_test.dart` | Multi-select is all-or-nothing (open question Q-09) | Rubric review |
| 10 | Drag-and-drop exercises (matching, sequencing) | Tested | `lib/features/learn/presentation/matching_exercise_view.dart`, `sequence_exercise_view.dart`, `lib/features/learn/domain/curriculum.dart`, `exercise_grading.dart` | `test/unit/structured_exercises_test.dart`, `content_test.dart`, `app_flow_test.dart` | Matching: tap an answer then an item, or long-press and drag (drag tested). Sequencing: drag to reorder or move buttons (buttons tested; the reorder drag gesture is not covered by an automated test). Both start from a stable shuffle; partial credit is set per exercise (D-014). Not yet tried on a device or with VoiceOver/TalkBack | Rubric review; device and screen-reader testing |
| 11 | Interactive anatomical hotspots | Not started | — | — | On hold until the original vector art is supplied (D-016) | Anatomical review |
| 12 | Voice recall | Implemented | `lib/core/speech/speech_service.dart`, `lib/features/learn/presentation/recall_exercise_view.dart` | `test/widget/voice_recall_test.dart` (fake recognizer), `recall_grading_test.dart` (transcript-style answers), `database_test.dart` | Processing notice before first use; transcript shown and editable; typed and spoken answers graded identically; failures fall back to typing with no penalty; on-device recognition requested (D-015). Real recognition has not been run: no iOS or Android device in the dev container, and medical-term accuracy per locale is unmeasured | Device testing per locale; privacy review of the notice wording |
| 13 | Typed recall | Tested | `lib/features/learn/domain/recall_grading.dart`, `lib/features/learn/presentation/recall_exercise_view.dart` | `test/unit/recall_grading_test.dart`, `test/unit/content_test.dart`, `test/widget/app_flow_test.dart` | Deterministic rubric grading: accent and punctuation folding, synonyms and abbreviations, typo tolerance scaled by term length (spelling shown, not penalised), multi-part answers with optional partial credit, known-wrong answers that block hedging. Three demo rubrics only. Whitespace tokenisation does not suit Japanese or Chinese answers (DECISIONS D-013) | Answer dictionaries and distractor lists need clinical review |
| 14 | Clinical simulator engine | In progress | `lib/features/simulator/`, `docs/CLINICAL_SIMULATOR.md`, `user_case_session` | `test/unit/simulator_test.dart`, `test/widget/simulator_test.dart`, `database_test.dart` | Case facts as a separate `clinicalCase` item; deterministic engine; findings hidden until asked or assessed; sessions saved and resumable (D-020). Beginner, intermediate and advanced levels (D-022). One demo case, unreviewed. Not yet: scenario selection, emergency flow, additional demo cases | Clinical and rubric review of the case |
| 15 | Simulated patient communication | Implemented | `intent_matcher.dart`, encounter History tab, `lib/core/speech/dictation.dart` | `simulator_test.dart` (unit and widget, fake recognizer) | Questions typed or spoken, matched to case intents by keyword groups (typo-tolerant), plus guided suggested questions. A spoken question fills the field for checking before it is asked; each event records whether it was spoken (D-024). Present, absent, unknown to patient, not understood and ambiguous are distinguished; unsupported questions get a fixed reply and no fact. Real speech recognition not yet run on a device | Intent phrasings per locale need review; device testing of recognition |
| 16 | Observation and palpation | In progress | encounter Examination tab, `FindingKind` tokens | `simulator_test.dart`, `theme_contrast_test.dart` | Chosen from a searchable list; palpation results shown with finding colour, icon and text plus the patient's response. The interactive body model waits for the artwork (D-016) | Anatomical review |
| 17 | ROM, strength, special tests | In progress | encounter Examination tab | `simulator_test.dart` | Predetermined results per test, revealed on selection; contraindicated tests flagged in the report. Advanced learners name assessments from memory (D-022). Not yet: animations, learner-assigned MMT grades, educational demonstrations | Clinical review |
| 18 | Assessment and management inputs | Tested | encounter Assessment and Plan tabs | `simulator_test.dart` (unit and widget) | Typed impression graded by the recall grader with synonyms and no hedging; differentials; supporting findings cited from obtained findings only; management choices in a stable shuffled order. Not yet: voice entry, an explicit uncertainty or further-examination field | Rubric review |
| 19 | Clinical performance reporting | Tested | `case_report.dart`, `case_report_screen.dart` | `simulator_test.dart` (unit and widget) | Overall and section scores, safety issues with a score cap, impression and differential feedback, cited and missed evidence, missed key questions and tests, unnecessary tests, management feedback, teaching summary, timeline; competency disclaimer. XP earned, mastery changes for the case's objectives and recommended lessons are recorded at submission (D-023). Not yet: references, replay | Rubric review |
| 20 | SOAP documentation review | Tested | encounter Note tab, `case_report.dart`, `lib/core/speech/dictation.dart` | `simulator_test.dart` (unit and widget) | Four sections, typed or dictated; filling adds only obtained findings and the learner's own assessment and plan; the report marks subjective and objective lines as from the examination or added by the learner, and lists missing items, inaccurate statements, findings documented without being assessed, and the example note (D-021). Phrase and clause-keyword matching can under-credit unusual wording. Dictation not run on a device | Documentation rubric review |
| 21 | BOC baseline assessment engine | In progress | `assets/content/config/exam_blueprints_v1.json`, `lib/features/exams/` | `content_test.dart` | Blueprint and Exams screen only; no question bank or session engine. Domain terms unverified | Verify against official BOC documents |
| 22 | 50-question domain exam engine | Not started | — | — | Format defined in blueprint config only | — |
| 23 | Adaptive study recommendations | Tested | `lib/features/learn/domain/recommendations.dart`, Practice → Recommended for you | `recommendations_test.dart`, `review_test.dart` | Deterministic rules over mastery, due reviews, lesson progress, learner type and exam date (D-018). Simulator results reach recommendations through mastery (D-023). Inputs not yet available: exam results, research interests; targeted questions and scenarios need those features. Lessons are recommended whole; a lesson cannot yet be opened at one objective | Learning-science review of priorities |
| 24 | Spaced repetition | Tested | `lib/features/learn/domain/spaced_repetition.dart`, `lib/features/practice/presentation/review_screen.dart`, `user_review_item` | `spaced_repetition_test.dart`, `database_test.dart`, `review_test.dart` | Documented simplified SM-2 per exercise, scheduled by local day (D-017). Review sessions from Practice and the dashboard; review answers do not move lesson positions. No review reminders yet (notifications not built). Intervals and thresholds are initial values to tune with real use | Learning-science review of intervals |
| 25 | Mastery tracking | Tested | `lib/features/learn/domain/mastery.dart`, `lib/features/profile/presentation/mastery_screen.dart` | `spaced_repetition_test.dart`, `review_test.dart` | Five levels per learning objective from recent accuracy, coverage and retention across days, with decay when long overdue (D-017). Inputs: lesson and review answers, and completed clinical cases as extra accuracy evidence that cannot lift an objective above Developing on its own (D-023); exam performance will feed in when exams exist. Shown in Profile → Mastery | Learning-science review of thresholds |
| 26 | Multilingual content architecture | Tested | `lib/l10n/`, `lib/app/locales.dart`, content locale fallback in `content_repository.dart` | `content_test.dart`, `app_flow_test.dart` | 9 locales wired; non-English UI strings partially drafted and unreviewed (`lib/l10n/untranslated.json`) | Translation review |
| 27 | Offline storage | Tested | `lib/core/database/` | `database_test.dart` | SQLite, local only. Not encrypted at rest (SECURITY.md) | Security review |
| 28 | Download architecture | In progress | `ContentPackage` import (`lib/features/content/`) | `content_test.dart`, `database_test.dart` | Versioned package install exists; no download manager, network or storage UI | — |
| 29 | Optional user accounts | Not started | — | — | Guest mode is the only mode; backend undecided (Q-01) | — |
| 30 | Synchronization architecture | Not started | `docs/OFFLINE_ARCHITECTURE.md` (design) | — | — | — |
| 31 | Lifetime purchase and trial architecture | In progress | `lib/features/entitlement/` | `entitlement_test.dart`, `app_flow_test.dart` | Local 14-day trial and expiry screen work; no store purchase, restore or server verification | Store policy check |
| 32 | Content management and review workflow | In progress | `ReviewStatus`, `ContentReleasePolicy` (`lib/features/content/domain/content.dart`) | `content_test.dart`, `database_test.dart` | Workflow states and production safeguard only; no authoring tool | — |
| 33 | Research feed | In progress | `lib/features/research/` | `app_flow_test.dart` | Empty-state shell; no retrieval. Nothing invented | — |
| 34 | Publication details | Not started | — | — | Milestone 6 | — |
| 35 | Bookmarks and collections | Not started | — | — | Milestone 6 | — |
| 36 | Publication reader | Not started | — | — | Milestone 6 | — |
| 37 | Highlighting, underlining, annotations | Not started | — | — | Milestone 6 | — |
| 38 | Daily clinical case notifications | In progress | Preferences stored (`user_profile`) | `onboarding_controller_test.dart` | No notification package or scheduling yet | — |
| 39 | Research notifications | Not started | — | — | Milestone 6/8 | — |

## Other specification areas

| Section | Requirement | Status | Notes |
|---|---|---|---|
| §2 | Display name "MVP" | Implemented | `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` |
| §5 | No subscriptions, ads, paid hints, energy | Implemented (by absence) | Must be re-checked whenever purchases are added |
| §5 | Trial preserves data at expiry | Tested | Expiry routes to `AccessScreen`; nothing is deleted |
| §6 | Layered feature architecture, DI, repositories | Implemented | See ARCHITECTURE.md |
| §6 | Responsive tablet layouts | Tested | Navigation rail ≥600 dp; content width capped at 720 dp |
| §7 | Logo | In progress | Text placeholder in Source Serif 4 (`mvp_wordmark.dart`), kept by owner's choice until the approved asset is supplied |
| §7 | Typography and font licensing | Implemented | Source Serif 4 (SIL OFL 1.1) bundled with its licence; body font open (Q-05) |
| §7 | Semantic colour tokens | Tested | WCAG AA contrast enforced by tests |
| §8 | Onboarding 13-step sequence | Tested | Splash + 11 steps + dashboard |
| §9 | Adaptive dashboard by learner type | In progress | Subtitle varies; recommendations adapt to learner type in Practice (D-018); the dashboard keeps its minimal Continue Learning and Today structure |
| §12/13 | 18 AT and 29 PT subject catalogues, shared subject reuse | Tested | Structure only; most subjects have no lessons |
| §14 | Learning progression stages | In progress | Stage stored per lesson; not yet shown or sequenced |
| §14 | Fill-in-the-blank exercises | Tested | `cloze_exercise_view.dart`; each blank uses the typed recall grader (spelling tolerance, synonyms, distractor feedback) |
| §14 | Feedback: why correct/incorrect, misconceptions, clinical application | Tested | References and related-concept links not yet supported |
| §15 | XP distinct from mastery | Tested | XP never feeds mastery or recommendations; Profile shows performance apart from activity (D-019) |
| §15 | XP, streaks and achievements | Tested | `engagement.dart`, `achievements.dart`, `user_achievement`; tests in `engagement_test.dart` (unit and widget), `database_test.dart`. XP once per exercise per day and once per case per day; cases count as practice days; one rest day keeps a streak; 11 achievements kept once earned (D-019, D-023). Daily challenges, quests, personalized goals, milestones and reminders not built |
| §15 | No punishment for breaks, no predatory mechanics | Tested | Rest-day tolerance; XP never removed; no lives, energy, loot or paid boosts |
| §18.2 | Case intro shows presenting info only | Tested | `content_test.dart` checks the intro payload has no diagnosis/findings keys; `app_flow_test.dart` checks no finding text is shown |
| §18.3 | Unsupported questions never produce findings | Tested | `simulator_test.dart`: unrecognized and ambiguous questions carry no intent and reveal nothing |
| §18.5 | Hidden findings never shown before assessment | Tested | Engine exposes only asked or performed facts; unit and widget tests check before and after |
| §18.12 | Note never shows unobtained findings without distinction | Tested | Filling uses only obtained findings; other lines are marked "Added by you"; documenting an unassessed finding is flagged |
| §18.13 | Difficulty levels | Tested | Chosen on the case intro and fixed once started. Beginner: suggestions shown, relevant assessments listed, teaching notes kept apart from findings. Intermediate: suggestions on request, full searchable list. Advanced: no suggestions, assessments named from memory. Findings are identical at every level (D-022). Labels on the body model wait for the artwork; plan options are listed at every level |
| §18.11 | Unsafe decisions never rewarded | Tested | Unsafe choices, contraindicated tests and missed safety-critical actions cap the score (D-020) |
| §20 | Configurable BOC blueprint | In progress | Content-driven; marked unverified |
| §24 | Nine launch locales | In progress | See LOCALIZATION.md |
| §29 | Demo content safeguard | Tested | Production channel installs only `published` items |
| §32 | Colour never the sole signal | Tested | Finding kinds have icons; exercise feedback uses icons and text |
| §33 | No secrets in source control | Implemented | No keys exist yet |
| §38 | Documentation set | Implemented | `docs/`, `README.md`, `CLAUDE.md` |
| §40 | Trademark clearance | Not started | Not obtained; see DECISIONS Q-11 |
