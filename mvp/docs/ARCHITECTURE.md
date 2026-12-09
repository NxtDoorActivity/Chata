# Architecture

## Layers

Each feature in `lib/features/<feature>/` is split by responsibility:

| Layer | Contains | Depends on |
|---|---|---|
| `domain/` | Plain Dart models and rules (`Entitlement`, `Lesson`, `ChoiceExercise.isCorrect`, `ContentReleasePolicy`) | nothing app-specific |
| `data/` | Repository interfaces and implementations (`Sqflite*`, `InMemory*`) | domain, `core/database` |
| `application/` | Riverpod providers and controllers that combine repositories into state | domain, data |
| `presentation/` | Widgets and screens | application, domain, `core/` |

`lib/core/` holds cross-cutting code: theme tokens, database and migrations, shared widgets, the injectable clock and the error reporter. `lib/app/` wires the app: `MvpApp`, router, shell, global state (`bootstrapProvider`, `profileProvider`, `entitlementProvider`), localized enum labels and locale helpers.

## Dependency injection and state

Riverpod is both the DI container and state layer. Every repository is exposed through a provider (`contentRepositoryProvider`, `profileRepositoryProvider`, `entitlementRepositoryProvider`, `progressRepositoryProvider`, `personalDataRepositoryProvider` for export and deletion), as are the database (`appDatabaseProvider`, overridden in `main()`), the clock (`clockProvider`) and the bundled-content loader (`bundledPackagesProvider`). Tests replace any of them with `ProviderScope(overrides: …)`.

## Startup

1. `main()` opens SQLite (`mvp.db`), running migrations, and installs the error reporter.
2. The router starts at `/splash`. `bootstrapProvider` installs bundled content packages; `profileProvider` and `entitlementProvider` load local state.
3. Router redirects: no profile → `/onboarding`; expired trial → `/access`; otherwise `/learn`.

## Navigation

`go_router` with a `StatefulShellRoute.indexedStack` of five branches (Learn, Practice, Exams, Research, Profile). Full-screen flows (lesson player, case, notification center) are pushed on the root navigator; Settings is a child route of Profile. Paths are defined in `Routes` and double as deep-link targets, e.g. `/learn/lesson/<id>`, `/practice/case/<id>`. `AppShell` shows a bottom `NavigationBar` below 600 dp width and a `NavigationRail` above.

## Data

SQLite with explicit versioned migrations (`lib/core/database/migrations.dart`, `schemaVersion`). Content and personal data are in separate tables:

| Table | Kind | Purpose |
|---|---|---|
| `content_package` | content | Installed package id + version |
| `content_item` | content | Typed content items, keyed by (id, locale), JSON payload |
| `user_profile` | personal | Onboarding answers and preferences, including content and speech languages, text size and reduced motion (v8) |
| `user_entitlement` | personal | Trial start, lifetime purchase |
| `user_lesson_progress` | personal | Resume position and completion per lesson |
| `user_exercise_attempt` | personal | Every answer with its learning objectives, score and input mode |
| `user_review_item` | personal | Spaced-repetition state per answered exercise: streak, interval, ease, lapses, due day, recent scores (updated in the same transaction as each answer) |
| `user_achievement` | personal | Achievements unlocked, with the time each was first earned |
| `user_case_session` | personal | One run of a clinical case: timeline of questions and assessments, assessment and plan draft, completion time, score and safety flag |
| `user_exam_session` | personal | One exam sitting: spec, drawn questions and option order, answers, flags, checked and hinted questions, time per question, acknowledgment and submission times, correct and total counts. Submitted rows are never changed or deleted |

## Data model coverage (spec §31)

| Entity | Where |
|---|---|
| UserProfile, UserPreferences, NotificationPreference | `UserProfile` / `user_profile` (preferences are columns for now) |
| Profession | `Profession` enum |
| Curriculum, Subject | `curriculum`, `subject` content items; `Subject` model |
| Unit, Chapter | Fields on `Lesson` (promote to items when they need their own content) |
| Lesson, LearningObjective, Exercise | `Lesson`, `LearningObjective`, `Exercise` (sealed) |
| UserProgress | `user_lesson_progress`, `user_exercise_attempt` |
| ReviewSchedule | `ReviewItem` / `user_review_item` |
| Achievement | `Achievement` / `user_achievement` |
| ClinicalCase (facts) | `ClinicalCase` / `content_item` type `clinicalCase` |
| CaseSession | `CaseSession`, `Encounter` / `user_case_session` |
| Question, Examination session and result | `ExamQuestion` / `content_item` (`examQuestion`); `ExamSession` / `user_exam_session`; `ExamResult` computed on demand |
| MasteryRecord | `ObjectiveMastery`, computed from review items (not stored, so it can never drift from the evidence) |
| ExaminationBlueprint | `examBlueprint` content items; `ExamBlueprint` |
| ClinicalCase (intro only) | `clinicalCaseIntro`; `ClinicalCaseIntro` |
| ContentVersion, ContentReview | `version`, `review_status` on items; `content_package` |
| PurchaseEntitlement | `Entitlement` / `user_entitlement` |
| LocalizationRecord | `locale` on content items; ARB files |

All other entities in §31 (AnswerRubric, Anatomy*, the clinical case finding types and rubrics, SOAPDocumentation, Research*, Bookmark, Annotation, ReadingHistory, DownloadedContent, Achievement, SynchronizationRecord) are specified in [CONTENT_SCHEMA.md](CONTENT_SCHEMA.md), [CLINICAL_SIMULATOR.md](CLINICAL_SIMULATOR.md) and [RESEARCH_SYSTEM.md](RESEARCH_SYSTEM.md) and will be added with their milestones.

## Errors

`ErrorReporter` catches Flutter and platform errors and logs them locally. `AppFailure` subtypes describe expected failures; screens show the localized `errorGeneric` message and a retry where useful (splash). No crash-reporting service is connected.

## Extending to new professions

A profession is an enum value plus a `curriculum.<profession>` content item and optional exam blueprints. Subjects are shared by id across curricula.
