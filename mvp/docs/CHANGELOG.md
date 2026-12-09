# Changelog

## Unreleased

Added
- Settings screen (Profile → Settings): learning preferences, separate app, content and speech recognition languages, appearance, text size and reduced motion, notification preferences, privacy (voice notice status and withdrawal, data export as JSON, deletion of learning records), installed content packages and access.
- In-app notification center behind the dashboard bell: due reviews, unfinished cases and exams, the daily case, baselines and recent achievements, each opening its screen. No push notifications yet.
- Region names shown in the app language. Database version 8 (language and accessibility settings in `user_profile`).
- Custom practice exams can be limited to chosen subjects, such as Pharmacology or Emergency Medicine, alongside domains and question count.
- Clinical testlets: scenarios with several questions asked together and in order, as their own practice format and inside other exams. Results by clinical scenario. Two original demo testlets, marked unreviewed.
- Exam engine for BOC preparation: a baseline assessment with the integrity statement, practice exams (quick, short, single domain, mixed, full and custom), study and exam modes, optional timing, flags, a question grid, autosave and resume, submission confirmation and history. Results by domain, subject, body region, clinical skill and learning objective, time, every question with its explanation, a study plan by weakest domain, and comparison with the original baseline. Scores are raw percentages, never scaled scores.
- 25 original demo BOC-style questions, 5 per domain, marked unreviewed. Exam answers count toward XP, streaks and mastery. Database version 7 (`user_exam_session`).
- Voice questions in the clinical simulator: speak a history question or, at advanced level, the name of an assessment; the transcript is shown for checking before it is sent.
- Completed clinical cases earn XP (once per case per day), count toward streaks, and add evidence to the mastery of the learning objectives they apply. The report shows XP earned, mastery changes and recommended lessons. New achievements: First case, Safe and thorough.
- Demo case linked to two rotator cuff objectives (case facts version 3).
- Simulator difficulty levels, chosen on the case intro: beginner (suggested questions, relevant assessments, teaching notes), intermediate (suggestions on request, full searchable list) and advanced (no suggestions; assessments named from memory). The level is shown during the case and in the report.
- SOAP documentation in the clinical simulator: a Note tab with typed or dictated sections, filling from findings actually obtained, and report feedback that marks where each line came from, lists missing, inaccurate and unassessed items, and shows an example note.
- Demo case documentation rubric and example note (unreviewed). Case facts version 2; demo package version 5.
- Clinical simulator, first slice: Begin or resume a case from its introduction; ask the patient questions in your own words or choose suggested ones; perform observation, palpation, range of motion, strength, special and neurological assessments from a searchable list; enter an impression, differentials and supporting findings; choose a plan; get a scored report with safety issues, missed findings, feedback, a teaching summary and the examination timeline.
- Demo case facts (unreviewed) for the volleyball shoulder case. Demo package version 4.
- Schema version 6: `user_case_session`.
- XP, streaks and achievements, kept apart from mastery: XP once per exercise per day, streaks that allow one rest day, and nine achievements (engagement and performance) in Profile → Achievements.
- Schema version 5: `user_achievement`.
- Study recommendations in Practice: weak objectives, continue, next lesson and due reviews, ordered by learner type, with an exam countdown when a certification exam is within 30 days.
- Spaced repetition: every answered exercise is scheduled for review (documented simplified SM-2); review sessions from Practice and the dashboard's Today section.
- Mastery tracking per learning objective (Unassessed, Developing, Proficient, Strong, Mastered) from recent accuracy and retention across days, in Profile → Mastery.
- Schema version 4: `user_review_item`.
- Voice recall: answer recall questions by speaking, with a one-time processing notice, an editable transcript, on-device recognition requested, and typing as an always-available alternative with equal scoring.
- Grader ignores spacing, so split or joined words from speech transcripts still match.
- Schema version 3: voice notice date on the profile and input mode (typed or voice) on attempts.
- Matching (tap or drag), sequencing (drag or move buttons) and fill-in-the-blank exercises, with per-pair, per-position and per-blank feedback and optional partial credit.
- Demo exercises (unreviewed): lever-class matching, brachial plexus and prostaglandin-pathway sequencing, p-value and MCID fill in the blank. Demo package version 3.
- Typed recall exercises (spec §17) with a deterministic rubric grader: synonyms and abbreviations, accent and punctuation folding, length-scaled typo tolerance with the correct spelling shown, multi-part answers with partial credit, and known-wrong answers that give targeted feedback and block hedging.
- Demo recall exercises (unreviewed): four rotator cuff muscles, teres minor innervation, NSAID target enzyme. Demo package version 2.
- Schema version 2: `score` column on exercise attempts.
- Source Serif 4 (Adobe 4.5.1, SIL OFL 1.1) bundled for headings and the logo placeholder, with its licence file.

Fixed
- A resumed case history opens at the latest answer, and new answers always scroll fully into view.
- Note phrases are matched within one sentence, so "tests positive. Drop arm…" is not read as "positive drop arm".
- Activity times read back from the database are local, matching the rest of the progress data.
- Review screen header no longer overflows when the demo label is shown on narrow screens.

Changed
- The speech processing notice is shared by voice recall, note dictation and simulator voice questions.
- The simulator's Finish button moved to the Note tab.
- Profile separates demonstrated performance (lessons, mastery) from activity (streak, XP, achievements).
- Lessons are listed in curriculum order (subject, unit, chapter).
- Serif headings and the logo placeholder use Regular weight (Source Serif 4 has no Medium file in the bundled set).

## 0.1.0 — Milestone 1: foundation (2026-12-08)

Added
- Flutter app (`mvp/`) for iOS and Android with feature-based layered architecture, Riverpod DI/state and go_router navigation.
- Brand palette, semantic tokens with tested WCAG AA contrast, light/dark/system themes, clinical finding colour + icon tokens.
- Splash, welcome and 11-step onboarding (language, region, profession, career stage, objectives, exam date, daily goal, research interests, notifications, free trial).
- Minimalist dashboard (greeting, date, notification center, Continue Learning, Today: Daily Clinical Case and Daily Evidence).
- Five-tab shell with navigation rail on tablets; deep-linkable routes.
- SQLite with versioned migrations; separate content and personal tables.
- Versioned content packages with review workflow states and a production safeguard that blocks unreviewed content.
- Demo content (unreviewed): 18 AT and 29 PT subject catalogues; lessons on rotator cuff anatomy, lever systems, NSAIDs, statistical vs clinical significance; one case introduction; draft BOC and NPTE blueprints.
- Lesson player with multiple-choice and multiple-select exercises, explanatory feedback and resumable progress.
- Local 14-day trial and trial-ended screen that keeps all data.
- Localization for nine locales (partial, unreviewed drafts outside English).
- Documentation set and 81 automated tests.
