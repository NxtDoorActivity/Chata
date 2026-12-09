# Roadmap

Milestones follow the ten phases of spec §35. Each milestone ends with format, analysis and tests passing and the tracker updated.

| # | Milestone | Scope | Status |
|---|---|---|---|
| 1 | Foundation | Flutter project, architecture, theme tokens, navigation, onboarding, dashboard, SQLite + migrations, content packages and release safeguard, demo lessons, localization scaffolding, local trial, docs, tests | **Done** (this commit) |
| 2 | UI completion | Splash with approved logo asset (when supplied), settings (accessibility, privacy, downloads), notification center, separate content/speech language preferences, localized region names, iOS/Android device runs | Done except the logo splash and device runs, which need the logo files and a device (D-027) |
| 3 | Learning engine | Matching, drag and drop, sequencing, fill-in-the-blank, typed recall with answer dictionaries and synonyms, voice recall (on-device speech, typed fallback), anatomical hotspot viewer with stable structure ids, references in feedback | |
| 4 | Clinical simulator | Case schema, deterministic intent matcher, subjective history, observation, palpation, ROM, MMT, special tests, assessment, plan, SOAP, rubric scoring, difficulty levels, timeline, report | In progress: engine, history, exam lists, assessment, plan, scored report and timeline (D-020) SOAP documentation (D-021) difficulty levels (D-022) case results feeding progress (D-023) and voice questions (D-024) done; more cases (after review of the demo case) next |
| 5 | Exam engine | Question bank schema, baseline (100/20 per domain), domain/mixed/full exams, timer, flagging, autosave/resume, study vs exam mode, analytics | Engine done (D-025) with clinical testlets (D-026) and a 31-question demo bank; next: reviewed questions and official blueprint verification |
| 6 | Research hub | Backend retrieval (PubMed, Europe PMC), dedup, feed, details, reviewed summaries, library, collections, reader, annotations, exports, retraction tracking | |
| 7 | Adaptive learning and gamification | Mastery model, spaced repetition, recommendations, XP, streaks, achievements | |
| 8 | Backend and platform | Accounts, sync, content delivery, notifications, store purchases, restoration, server verification | |
| 9 | Production content | Curricula, illustrations, ≥3,000 questions, scenarios, professional and translation review | |
| 10 | Testing and release | Accessibility, security, clinical validation, beta, store submission | |

## Next milestone (2), first tasks

1. Add the approved logo (SVG) and dashboard renders to `assets/brand/` and match the dashboard to them.
2. Decide whether to bundle a body font (Q-05); Source Serif 4 is done.
3. Run on an iOS simulator and Android emulator; record startup time against a target (§37).
4. ~~Begin milestone 3 in parallel: typed recall grading engine~~ Done: grader, recall exercise view, three demo rubrics, score stored per attempt (schema v2).
5. ~~Matching, sequencing and fill-in-the-blank exercises~~ Done, with tap and drag input (D-014).
6. ~~Voice recall~~ Done in the app (D-015); needs device testing per locale.
7. Anatomical hotspot viewer: on hold until the original artwork is supplied (owner's decision, D-016). No placeholder diagram will be built.
8. Next in milestone 3: references in feedback.
9. ~~Milestone 7 start: spaced repetition and mastery tracking~~ Done (D-017). Remaining in milestone 7: ~~recommendations~~ (done, D-018), ~~XP, streaks, achievements~~ (done, D-019). Spec §15 extras (daily challenges, quests, personalized goals, reminders) depend on the simulator, research feed and notifications.
10. Milestone 4 first slice done (D-020): case facts, engine, history, examination, assessment, plan, report. SOAP documentation (D-021) and difficulty levels (D-022) done. Case results feed XP and mastery (D-023). Voice questions done (D-024). Next: more demo cases, ideally after the first is clinically reviewed.
11. Milestone 5 engine done (D-025): baseline, practice formats, study and exam modes, timing, flags, resume, analytics, study plan and baseline comparison. Needs reviewed questions (spec target 3,000 or more) and verified BOC terms, weights and timing. Clinical testlets done (D-026). Not yet: NPTE content.
12. Milestone 2 settings, languages, accessibility, privacy export and deletion, downloads list and in-app notification center done (D-027). Still open: logo splash and device runs.
