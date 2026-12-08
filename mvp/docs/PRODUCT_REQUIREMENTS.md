# MVP: Sports Medicine — Master Product Requirements

Version 1.0. This is the approved master specification, recorded section by section. Every requirement is tracked in [REQUIREMENTS_TRACKER.md](REQUIREMENTS_TRACKER.md). Do not silently remove, replace or simplify an approved feature; material product changes need documented approval ([DECISIONS.md](DECISIONS.md)).

## 1. Development directive

Build a professional, cross-platform educational app, **MVP: Sports Medicine**, as a senior Flutter engineer, architect, UI/UX designer, educational software developer and simulation engineer. Do not attempt the full production app in one session: establish the architecture, split work into milestones and implement features systematically. The goal is a fully functional, maintainable, commercially releasable mobile app.

## 2. Product identity

- Application name: MVP: Sports Medicine. Home screen name: MVP. Meaning: Most Valuable Player.
- Tagline (proposed): *Better knowledge. Better care.*
- Brand philosophy: the most valuable player is the athlete or patient receiving care, not the clinician. Better knowledge, reasoning, practical skills and evidence-based practice equip clinicians to care for patients.
- Mission: make healthcare education accessible, interactive, enjoyable and sustainable throughout a clinician's career.
- Design philosophy: feel like a video game; look like a premium professional healthcare app; teach like a high-quality academic program; reward mastery rather than participation alone; encourage lifelong learning; prioritize patient safety and clinical reasoning.
- Must not feel like a children's game, a textbook or a generic multiple-choice exam app.

## 3. Product vision

Combine: interactive learning (Duolingo-inspired), minimalist visual education (Imprint-inspired), certification exam preparation, interactive clinical simulation, evidence-based medicine and research discovery, academic publication reading and annotation, personalized lifelong education. References are for design and functionality only; do not copy proprietary assets, interfaces, content or branding.

MVP is educational. It is not an EMR, a real patient management platform, a diagnostic service, a substitute for supervised clinical education or professional judgment, or an official certification exam provider.

## 4. Target audience

- Initial professions: athletic trainers; physiotherapists / physical therapists.
- Users: undergraduate students, graduate students, certification candidates, recently certified and experienced professionals, professionals seeking knowledge retention.
- Architecture must allow more professions later without a rewrite; additional professions are out of launch scope.

## 5. Business model

- USD $40 one-time lifetime purchase; 14-day free trial.
- No subscriptions (monthly or annual), ads, paid energy, paid hints, extra exam fees, extra language fees, extra profession fees, premium research subscription or separate simulator purchase.
- All core functionality included; switching between athletic training and physiotherapy needs no extra purchase.
- Free trial gives the complete experience. At expiry: preserve progress, bookmarks, annotations, exam results and preferences; present the lifetime purchase. Do not charge automatically unless an explicitly approved, compliant purchasing model requires it.
- Purchase requirements: Apple App Store and Google Play purchases; restoration; secure entitlement verification; cross-platform entitlement sync where platform rules permit; regional pricing and currencies; offline entitlement after verification.
- Verify current Apple and Google purchasing policies before implementing production purchases.
- The $40 lifetime model is confirmed. Identify long-term operating costs and sustainability concerns without replacing the model.

## 6. Technology and platform

- Flutter and Dart; one shared codebase for iPhone, iPad, Android phones and tablets. Responsive layouts, not stretched phone UIs.
- Architecture: modular feature-based; presentation, application, domain and data layers; reusable UI components; dependency injection; consistent state management; repository-based data access; offline-first; secure local storage; versioned DB migrations; centralized error handling; automated testing; content versioning; accessible localization infrastructure.
- Evaluate maintained packages for state management, routing, database, networking, secure storage, speech recognition and purchases. Document the reason for each major dependency. No unnecessary dependencies or expensive cloud services.
- Backend: evaluate options on affordability, scalability, authentication, sync, publication retrieval, push notifications, content delivery, purchase verification, security, offline compatibility and lock-in. Do not commit to paid services without explaining costs and alternatives.

## 7. Branding and visual identity

- Use the attached approved logo and dashboard renders as primary references.
- Logo: serif lettering; oversized central V; smaller M and P; closely spaced; cream-gold on midnight navy; flat minimalist. Do not add snakes, circular borders, caduceus, Rod of Asclepius, mascots, gloss, heavy bevels or 3D effects. Do not redesign the logo.
- Primary colours: Midnight Navy #102A43, Medical Teal #148C80, Soft Mint #9EDCD0, Cream Gold #E5D4B8. Supporting: Clinical White #FFFFFF, Cool Gray #F4F7F9.
- Accessible semantic tokens for: primary text, secondary text, backgrounds, elevated surfaces, borders, success, warning, error, clinical findings, interactive selections.
- Typography: elegant serif headings where appropriate; clean readable sans-serif for body, navigation, educational content, exam questions, clinical documentation and research. Verify font licensing.
- Appearance: light, dark, automatic.
- Principles: minimalist, premium, professional, spacious, accessible, calm, consistent, purposeful. Avoid excessive statistics, overwhelming dashboards, competing colours, unnecessary pop-ups, excessive animation, large promotional banners, childish illustrations, intrusive gamification, cluttered menus. Every screen has one clear primary purpose.

## 8. Onboarding

Sequence: (1) splash with approved logo; (2) welcome; (3) language; (4) country/region; (5) profession; (6) student or professional status; (7) primary learning objective; (8) optional certification exam date; (9) daily learning goal; (10) clinical research interests; (11) notification preferences; (12) free trial introduction; (13) main dashboard.

- Completable without unnecessary account creation; all selections changeable later.
- Objectives: academic learning, certification preparation, professional knowledge retention, clinical reasoning improvement, evidence-based practice. Multiple pathways may run simultaneously.

## 9. Main dashboard

Follow the approved light and dark renders; stay minimalist.

- Header: MVP branding, personalized greeting, current date where appropriate, notification center.
- Continue Learning: current subject, current lesson, brief progress indicator, resume action.
- Today: Daily Clinical Case and Daily Evidence, each with short title, topic and estimated time.
- Avoid excessive XP, achievements, exam statistics or charts; detailed analytics belong in Profile or Exams.
- Adaptive: students may get academic lessons, weak-topic reviews, certification recommendations; professionals may get clinical refreshers, daily scenarios, relevant publications, EBP recommendations. Same minimalist structure for all.

## 10. Main navigation

Five bottom tabs: **Learn** (subjects, courses, visual lessons, references; dashboard is its default view), **Practice** (active recall, personalized review, clinical scenarios, simulator), **Exams** (certification prep, baseline assessments, practice exams, analytics), **Research** (publications, summaries, personal library, annotations), **Profile** (progress, achievements, mastery, downloads, account, settings). Support deep links so notifications open specific cases, publications or lessons.

## 11. Learning pathways

Academic Learning (subject-based, students); Certification Preparation (adaptive plans, simulated assessments); Professional Refresher (spaced repetition, daily cases, daily research, retention, personalized clinical review, advanced topics). Users keep finding value after graduation and certification.

## 12. Athletic training curriculum (18 subjects)

Human Anatomy; Human Physiology; Biomechanics & Kinesiology; Pathophysiology; Orthopedic Evaluation; General Medical Conditions; Pharmacology; Therapeutic Rehabilitation; Therapeutic Modalities; Emergency Medicine; Injury Prevention; Taping, Bracing & Protective Equipment; Sports Nutrition; Strength & Conditioning; Psychosocial Aspects; Healthcare Administration; Research & Evidence-Based Practice; Clinical Scenarios.

Each subject: units, chapters, lessons, interactive exercises, knowledge checks, review activities, mastery assessments, relevant clinical scenarios. Organize by anatomical region where applicable.

## 13. Physiotherapy curriculum (29 subjects)

Human Anatomy; Human Physiology; Biomechanics & Kinesiology; Pathophysiology; Pharmacology; General Medical Conditions; Therapeutic Exercise; Therapeutic Modalities; Nutrition; Psychosocial Aspects; Healthcare Administration; Research & Evidence-Based Practice; Clinical Scenarios; Musculoskeletal Evaluation; Orthopedic Rehabilitation; Neurological Rehabilitation; Cardiopulmonary Rehabilitation; Pediatric Rehabilitation; Geriatric Rehabilitation; Manual Therapy; Gait Analysis & Functional Movement; Pain Science; Prosthetics & Orthotics; Acute Care Rehabilitation; Integumentary & Wound Care; Pelvic Health; Vestibular Rehabilitation; Exercise Prescription; Professional Ethics & Responsibilities.

Reuse foundational content between professions where appropriate; keep profession-specific content where scope, responsibilities or requirements differ.

## 14. Interactive learning engine

- Reusable exercise types: multiple choice, multiple select, matching, drag and drop, anatomical identification, interactive anatomical hotspots, fill in the blank, sequencing, typed recall, voice recall, verbal explanations, clinical reasoning exercises, interactive patient simulations.
- Progression: Learn → Recognize → Associate → Recall → Explain → Apply → Retain.
- Lessons about 5–10 minutes; shorter personalized reviews supported.
- Feedback explains why correct, why incorrect, common misconceptions, clinical applications, related concepts to review; references and links where appropriate.
- Do not rely exclusively on multiple choice.

## 15. Gamification

- Concepts: campaign (curriculum), skill trees (subject mastery), daily quests (cases and EBP), boss encounters (complex simulations), XP, achievements, difficulty scaling, training mode, player statistics (clinical strengths and weaknesses).
- Features: XP, streaks, achievements, subject mastery, personalized goals, daily challenges, milestones, knowledge retention scores, optional reminders.
- Never: paid lives, energy limits, loot boxes, gambling mechanics, artificial study restrictions, predatory engagement, punishment for breaks.
- XP is distinct from mastery; XP never implies clinical proficiency. Patient safety and clinical reasoning outrank speed and rewards.

## 16. Anatomical illustration system

- Original minimalist 2D illustrations; photorealistic/3D not prioritized for initial release.
- Anatomy: bones, muscles, tendons, ligaments, peripheral nerves, relevant vascular structures, joints, landmarks.
- Views: anterior, posterior, medial, lateral, region-specific, superficial and deep layers.
- Interaction: tap, highlight, zoom, pan, toggle labels, switch layers and views; display origins, insertions, actions, innervations and clinically relevant relationships.
- Vector assets where practical; each structure has a stable unique identifier; reusable hotspot definitions across lessons, exams and simulations.
- Artwork and hotspot placement need qualified professional review. No copyrighted anatomy illustrations without permission.

## 17. Voice and typed active recall

- Signature feature: show an unlabelled structure, ask e.g. "What muscle is highlighted?"; the user speaks or types without answer choices.
- Speech: microphone input, transcription display, user correction, regional accents, medical terminology, minor pronunciation variation, synonyms, common abbreviations, multi-part answers, partial credit, retries. Prefer on-device recognition; disclose cloud processing.
- Typed recall always available, with equal scoring weight. Never penalize microphone failure or recognition errors.
- Grading: validated answer dictionaries, accepted synonyms, structured components, context-aware rules, profession-specific terminology, clinically reviewed rubrics. Not exclusively exact matching; no unrestricted AI judgment of medical correctness. No autocomplete that reveals answers. Grade knowledge, not pronunciation or accent.

## 18. MVP clinical simulator

A flagship differentiator: an interactive simulated patient encounter, not a case-based quiz. The user discovers findings through their own evaluation; history and exam results are never given up front. Each encounter has predetermined, professionally reviewed findings. AI may interpret questions but never fabricates or alters findings.

### 18.1 Scenario selection
Daily case; unlimited practice; region selection; profession-specific; specialty; difficulty; random; personalized from weaknesses; previously completed. Categories may include orthopedic injuries, general medical conditions, emergencies, neurological conditions, rehabilitation, return-to-sport decisions, differential diagnosis, red flags, pharmacology considerations.

### 18.2 Patient introduction
Only presenting information (e.g. "A 20-year-old collegiate volleyball athlete enters the athletic training room complaining of right shoulder pain."). Show fictional profile, age, activity or sport, chief complaint, difficulty, estimated duration. Never reveal the diagnosis.

### 18.3 Subjective examination
- Natural communication by speech, typing or guided prompts (in appropriate difficulty modes). Example questions: onset, location, mechanism, aggravating and relieving factors, numbness/tingling, prior injury, pain level, a pop, medical conditions.
- Patient answers conversationally from predetermined case information; supports equivalent phrasings and follow-ups.
- Covers mechanism, onset, location, duration, symptom characteristics, aggravating/relieving factors, associated symptoms, previous injuries, medical history, medications, functional limitations, red flags, patient goals (not all relevant to every case).
- Must distinguish: findings present; absent; not assessed; unknown to the patient; questions the simulator cannot interpret. Unsupported questions never generate fabricated answers.
- Record questions and responses; learner can dictate or type subjective documentation.

### 18.4 Observation
Interactive patient model with anatomical views; spoken or typed requests (deformity, swelling, ecchymosis, atrophy, posture, guarding, gait). Show visual findings or return predetermined findings. Support swelling, bruising, deformity, posture, asymmetry, guarding, atrophy, gait deviations. Temperature only by simulated touch or measurement. Animated gait and functional movement where appropriate; multiple views.

### 18.5 Interactive palpation
- Region-specific model: tap structure or region, zoom, switch views, toggle layers, speak or type the structure (shoulder examples: AC joint, clavicle, coracoid, bicipital groove, greater tubercle, deltoid, rotator cuff regions, posterior structures). Structures validated by qualified reviewers.
- Predetermined point tenderness: highlight red, textual finding, patient response ("That's exactly where it hurts."). Non-tender: normal result and response ("No, that doesn't hurt.").
- Finding colours: red point tenderness; orange diffuse tenderness; blue altered sensation; mint assessed without abnormal findings; neutral not assessed. Always with text or symbol equivalents; never colour alone.
- Hidden findings never revealed before assessment. Selecting a non-tender structure is not automatically incorrect; grade clinical relevance of the examination.

### 18.6 Range of motion
Active, passive and resisted assessments chosen or spoken by the user (e.g. shoulder flexion/abduction/IR/ER, knee flexion/extension, ankle DF/PF). Case findings: degrees, normal/limited, pain, painful arc, end-feel, compensation, movement quality, side-to-side differences. Animate with approved assets where available. Never show all findings automatically.

### 18.7 Manual muscle testing
Select or request tests; findings such as 5/5, 4/5, painful resistance, weakness, inability, compensation; appropriate grading conventions. Advanced: observe a simulated performance and assign the grade. Explanations in post-case feedback.

### 18.8 Special tests
Independent selection; searchable database; guided selection (beginner); free recall (advanced); voice and typed requests; educational demonstrations. Results: positive, negative, equivocal, pain, laxity, apprehension, symptom reproduction, other. A positive test never reveals the diagnosis; teach interpretation and limitations. Support multiple appropriate tests, unnecessary tests, contraindicated tests, ambiguous findings and cases needing further examination or referral.

### 18.9 Additional assessments
Extensible system: dermatomes, myotomes, reflexes, sensory, neurovascular, functional testing, balance, coordination, gait, vital signs, emergency procedures. Offer only those appropriate to the encounter and scope.

### 18.10 Assessment and differential diagnosis
Input for primary suspected condition, differentials, supporting findings, findings against alternatives, uncertainty, need for more examination, red flags. Spoken and typed. Accept multiple reasonable phrasings; evaluate reasoning quality; support cases without a definitive diagnosis; accept justified referral or further evaluation.

### 18.11 Plan and management
Immediate management, activity modification, emergency action, referral, further diagnostics, rehab goals, therapeutic exercise, follow-up, patient education, return-to-activity and return-to-sport. Evaluate on safety, available information, scope, evidence, appropriateness and patient factors. Never reward unsafe but efficient decisions.

### 18.12 SOAP documentation
Generate a simulated SOAP record from the user's examination. Type, dictate, review findings, edit before submission, compare with an approved example, review missing or inaccurate items. Never populate the note with findings the user did not obtain without clearly distinguishing them. Educational only; no identifiable real patient information.

### 18.13 Difficulty
- Beginner: structured guidance, optional prompts, visible labels, guided steps, relevant test options, immediate feedback, straightforward presentations.
- Intermediate: limited guidance, optional labels, independent history and palpation, searchable tests, open-ended reasoning, more complex presentations, feedback per section or at completion.
- Advanced: no leading prompts, hidden labels, free-recall history and exam selection, independent palpation, complex differentials, red flags, ambiguous findings, feedback after submission.
- Actual findings always available when assessed at every level. Distinguish clinical findings from grading feedback.

### 18.14 Gameplay
Encounter → subjective → observation → palpation → ROM → strength → special and additional tests → assessment → plan → documentation and feedback. Allow clinically appropriate order variations; don't force unnecessary or contraindicated assessments. Emergency scenarios allow immediate intervention and escalation without a routine orthopedic exam.

### 18.15 Performance report
Overall, subjective, observation, palpation, ROM and strength, special test selection, reasoning, differential, management, safety, documentation. Also: strengths, missed findings, alternative assessments, unnecessary or contraindicated assessments, reasonable alternative impressions, improvements, references, recommended lessons, XP, mastery updates. Replay cases; full examination timeline. Scoring uses a professionally reviewed rubric; safety outranks speed, XP and completion. Scores do not establish real-world competency.

### 18.16 Case architecture
Case ID; version; profession; specialty; region; difficulty; duration; learning objectives; fictional demographics; chief complaint; predetermined subjective responses; accepted question intents; medical history; observation findings; hotspot IDs; palpation, ROM, MMT, special test and additional findings; red flags; contraindicated assessments; acceptable impressions; differentials; acceptable management; safety-critical actions; reasoning rubric; documentation rubric; feedback; references; review status; last-reviewed date; translations. Separate case facts from language generation; the language layer may not introduce clinical facts.

## 19. Daily clinical case

New case daily; optional push notification (e.g. "Your daily clinical case is ready. A volleyball athlete presents with progressive shoulder pain. Can you determine the appropriate evaluation?") that opens the scenario. Support user-selected time, local time zone, completion history, previous daily cases, difficulty personalization, profession-specific cases, knowledge-gap recommendations, offline access when downloaded. Never limit users to one case per day.

## 20. BOC certification preparation

Dedicated center for athletic training. Five domains: (1) Risk Reduction, Wellness and Health Literacy; (2) Assessment, Evaluation and Diagnosis; (3) Critical Incident Management; (4) Therapeutic Intervention; (5) Health Administration and Professional Responsibility. Verify the official BOC practice analysis and terminology before production; keep the blueprint configurable.

### 20.1 Baseline assessment
Recommended on first entry. 100 questions, 20 per domain, randomized, no hints, no immediate feedback, results after submission. Display and require acknowledgment of: *"Please refrain from using outside resources, including textbooks, notes, search engines and artificial intelligence, when answering these questions. This assessment is designed to identify your current strengths and weaknesses so that MVP can personalize your learning experience."* Preserve original results. Identify weaknesses by domain, subject, region, learning objective and clinical skill. Generate a personalized study plan.

### 20.2 Practice examinations
10, 25, 50 (single domain), 100 (mixed), 175 (full simulated), custom counts and subjects, clinical testlets. Full exam timing and distribution configurable and verified. Timed and untimed. Flagging, navigation, review, progress, autosave, resume, submission confirmation, history.

### 20.3 Study mode and exam mode
Study: immediate explanations, references, optional hints, recommended review. Exam: no hints, no explanations or grading until submission, no external-answer assistance.

### 20.4 Analytics
Overall %, domain, subject, time, incorrect answers, explanations, historical improvement, weak-topic recommendations, reassessment suggestions, baseline comparisons. Never present scores as official BOC scaled scores; never guarantee success. Long-term bank: ≥3,000 original, reviewed BOC-style questions. Never copy protected exam questions.

## 21. Physiotherapy certification preparation

Configurable engine: NPTE for applicable US users; profession-specific blueprints; country-specific pathways where supported; baseline assessments; practice exams; study plans; analytics. Do not assume all countries share one process; verify official structures and eligibility. New blueprints without rebuilding the engine.

## 22. MVP Research — evidence-based practice hub

Flagship. Reduce barriers to finding, accessing and interpreting research by delivering relevant evidence to clinicians. Functions: personalized feed, automated discovery, notifications, search, filtering, summaries, clinical breakdowns, source links, personal library, annotation, offline reading, research-based exercises.

- **22.1 Discovery.** Evaluate authorized sources: PubMed, Europe PMC, Journal of Athletic Training, BJSM, JOSPT, Sports Health, Physical Therapy & Rehabilitation Journal, Cochrane Library, JSCR, NATA position statements, APTA clinical practice guidelines, other reputable sources. Authorized APIs, feeds, licensed integrations and permitted metadata only; no scraping of restricted sites or paywall bypass. Centralized retrieval and caching; deduplicate by DOI, PMID, PMCID and other IDs; keep metadata and version history.
- **22.2 Feed.** Interests (orthopedic injuries, rehabilitation, sports medicine, biomechanics, pharmacology, emergency medicine, neurological rehabilitation, strength and conditioning, sports nutrition, modalities, injury prevention, mental health, general medical conditions). Personalize by profession, interests, specialties, bookmarks and explicit preferences. Filters: date, journal, author, topic, study design, publication type, open access. Prioritize relevance and quality over volume.
- **22.3 Details.** Title, authors, journal, date, DOI, PMID or other IDs, study design, abstract where permitted, original link, open-access status, correction/retraction status. Clearly separate MVP-authored summaries from original text.
- **22.4 Breakdown.** Objective; design; population; intervention or exposure; comparison; outcomes; results; clinical significance; limitations; potential bias; applicability; potential implications; reference. Distinguish statistical vs clinical significance, strength vs certainty of evidence, generalizability, preliminary vs established evidence, clinical practice guidelines. No single study as definitive guidance. Summaries need professional review before production. Never fabricate citations, findings or details.
- **22.5 Reading options.** ~1-minute quick summary; ~5-minute clinical breakdown; original publication where legally permitted, otherwise a link. No full copyrighted articles without rights.
- **22.6 Notifications.** Daily digest, weekly digest, publication-triggered, off. Informative, not intrusive (e.g. "New Evidence | ACL Rehabilitation. Are time-based return-to-sport criteria enough? …"). "New" only when status and date are verified; no misleading summaries; no invented content to fill a schedule; distinguish new research from previously published featured evidence.
- **22.7 Library.** Bookmarks; custom collections (create, rename, organize); reading history; search saved items; download permitted content; manage offline items; review all highlights and annotations.
- **22.8 Reader.** Minimalist academic reader: text size, light/dark, in-article search, position restoration, bookmarking, permitted downloads, citation info, source access. Distraction-free.
- **22.9 Markup.** Select text to highlight, underline, add/edit notes, remove annotations, change colours. Customizable colours (defaults: yellow important findings; green clinical applications; blue methodology; pink limitations; purple further investigation). View all highlights and notes across publications. Reliable anchoring to content and versions; preserve where possible and flag unresolved anchors. Sync when enabled.
- **22.10 Exports.** Copy citation; APA, AMA, Vancouver; annotation and highlight exports. Respect copyright for quoted content; never export unauthorized full publications.
- **22.11 Offline.** Download MVP summaries, reviewed breakdowns, permitted open-access and licensed content, annotations. Deleting downloads never deletes bookmarks or annotations.
- **22.12 Research-based learning.** Exercises on study design, interpreting results, statistical vs clinical significance, limitations, bias, applicability, integrating research with expertise, patient values. Teach critical appraisal, not memorized conclusions.
- **22.13 Quality and corrections.** Monitor updates, corrections and retractions; detect duplicates; editorial review; reviewed summaries; last-reviewed dates; user error reports. Show retraction/correction status on bookmarks; never silently present outdated interpretations as current.

## 23. Adaptive learning

Track at learning-objective level. Inputs: lesson performance, recall accuracy, exam performance, simulation performance, frequency of errors, retention, time since successful recall, goals, exam date. Outputs: recommendations, weak-subject reviews, targeted questions, relevant scenarios, spaced repetition, foundational lessons, progress assessments. Mastery levels (proposed): Unassessed, Developing, Proficient, Strong, Mastered — based on demonstrated learning and retention, never only XP or time. Documented, testable spaced-repetition algorithm.

## 24. Multilingual support

Launch with eight languages in nine locales: en-US, es-419, es-ES, pt-BR, fr-FR, it-IT, de-DE, ja-JP, zh-CN. Localize interface, onboarding, lessons, exercises, exam questions, explanations, simulations, patient responses, research summaries, notifications, errors and accessibility labels. Independent preferences for interface language, content language, anatomical terminology language, speech recognition language and region. Support regional medical terminology. Literal machine translation is not assumed medically accurate; content requires translation review; unreviewed translations are never published as validated. All languages included in the purchase.

## 25. Offline-first

Downloadable: lessons, subjects, curricula, language packs, practice exams, clinical scenarios, anatomical assets, research summaries, permitted publications. Offline: learning, typed recall, validated grading, practice exams, simulations from downloaded data, spaced repetition, recommendations, progress, research reading and annotation, voice recognition where supported. If unrestricted NLP is unavailable offline, provide a clearly identified local alternative without inventing patient responses. Download manager: available content, progress, size, free storage, pause/resume, Wi-Fi only, updates, deletion. Deleting downloads never deletes progress or personal records. Auto-sync when online; clear offline indicators; no constant connectivity after purchase verification.

## 26. Accounts and synchronization

Accounts optional. Guest mode; optional registration; secure authentication; recovery; biometrics where supported; account deletion; guest-to-account migration; cross-device sync of progress, mastery, exam results, case history, achievements, bookmarks, collections, reading history, annotations, preferences and entitlements where permitted. Conflict resolution; no duplicate progress; protection against data loss.

## 27. Profile and analytics

Streak, XP, achievements, completed lessons, subject mastery, cases completed, research reading, exam history, study time, goals; performance over time. Settings: profession, pathways, appearance, language, notifications, research interests, accessibility, privacy, downloads, account, purchase restoration. Distinguish demonstrated performance from engagement metrics.

## 28. Notifications

Optional: daily case, daily evidence, new publications, spaced repetition, study reminders, personalized review, certification milestones, corrections/retractions of saved publications. User-selected times, time zones, quiet hours, independent categories, daily/weekly frequency, opt-out, deep linking. No guilt-based or manipulative language; professional, concise copy.

## 29. Content management system

Manage lessons, illustrations, exercises, exam questions, scenarios, research summaries, translations, references, grading rubrics. Workflow: Draft → Under review → Changes requested → Approved → Published → Archived. Metadata: ID, author, reviewer, version, profession, subject, objectives, difficulty, language, references, review status, publication date, last-reviewed date, revision history. Quality: qualified review, original material, validated accuracy, anatomical review, translation review, evidence-based references, user error reports, regular updates. No unverified AI-generated medical content in production. Demo content clearly labelled as unreviewed, with technical safeguards preventing it from shipping in production.

## 30. AI integration

May assist with: question interpretation, synonym recognition, transcription processing, structured answer classification, simulated patient communication, feedback drafting, research summary drafting and translation drafting (both for professional review). Must not: invent findings, change patient facts, fabricate publications or citations, publish unreviewed interpretations, diagnose real patients, override validated rubrics. Separate approved data, user input, NL interpretation, deterministic findings, validated scoring and response generation. Schema-validated structured outputs; safe handling of unsupported requests, low confidence and network failure. Prefer deterministic local functionality; no paid AI for basic interactions; minimize inference cost.

## 31. Data architecture

Versioned model covering at minimum: UserProfile, UserPreferences, Profession, Curriculum, Subject, Unit, Chapter, Lesson, LearningObjective, Exercise, Question, AnswerRubric, AnatomyAsset, AnatomyStructure, AnatomyHotspot, UserProgress, MasteryRecord, ReviewSchedule, ExaminationBlueprint, ExaminationSession, ExaminationResult, ClinicalCase, SimulatedPatient, SubjectiveQuestionIntent, SubjectiveFinding, ObjectiveFinding, PalpationFinding, RangeOfMotionFinding, MuscleTestFinding, SpecialTestFinding, ClinicalAssessmentRubric, ClinicalManagementRubric, ClinicalCaseSession, ClinicalCaseResult, SOAPDocumentation, ResearchPublication, ResearchSummary, ResearchCollection, Bookmark, Annotation, ReadingHistory, DownloadedContent, ContentVersion, ContentReview, Achievement, NotificationPreference, PurchaseEntitlement, LocalizationRecord, SynchronizationRecord. Separate personal data from published content; stable IDs; versioned schemas; migration, sync and content updates without losing progress.

## 32. Accessibility

Screen readers, dynamic text, accessible contrast, reduced motion, keyboard navigation where applicable, tablet accessibility, descriptive labels, voice and typed alternatives, accessible anatomical selection alternatives. Never colour alone for findings. Core functions usable without speech recognition or precise touch.

## 33. Privacy and security

Minimal data collection; no identifiable real patient records; fictional patients only. Secure authentication, encrypted transport, secure credential storage, backend access controls, account deletion, data export where applicable, privacy controls, microphone permission handling, secure purchase verification. Prefer local speech; don't retain raw recordings by default; disclose external processing. No secrets in source control. Security testing before release.

## 34. Internal prototype requirements

1 Flutter foundation · 2 light and dark themes · 3 approved dashboard · 4 main navigation · 5 onboarding and profession selection · 6 anatomy module · 7 biomechanics module · 8 pharmacology module · 9 multiple choice · 10 drag and drop · 11 anatomical hotspots · 12 voice recall · 13 typed recall · 14 simulator engine · 15 simulated patient communication · 16 observation and palpation · 17 ROM, strength, special tests · 18 assessment and management inputs · 19 performance reporting · 20 SOAP review · 21 BOC baseline engine · 22 50-question domain exam engine · 23 adaptive recommendations · 24 spaced repetition · 25 mastery tracking · 26 multilingual content architecture · 27 offline storage · 28 download architecture · 29 optional accounts · 30 sync architecture · 31 lifetime purchase and trial architecture · 32 CMS and review workflow · 33 research feed · 34 publication details · 35 bookmarks and collections · 36 reader · 37 highlighting, underlining, annotations · 38 daily case notifications · 39 research notifications.

Limited demo content is acceptable internally; it is not the production curriculum. Never mark an unimplemented feature as complete.

## 35. Development roadmap

Ten phases: (1) foundation; (2) user interface; (3) learning engine; (4) clinical simulator; (5) exam engine; (6) research hub; (7) adaptive learning and gamification; (8) backend and platform; (9) production content; (10) testing and release. Detail in [ROADMAP.md](ROADMAP.md). The prototype is a milestone; public launch must meet production requirements.

## 36. Testing requirements

Unit, widget, integration, database, navigation, localization, sync, offline, purchase, accessibility and notification tests. Simulator: consistent findings; no fabricated findings for unsupported questions; equivalent questions give equivalent information; palpation hidden until assessed; fair grading of alternatives; safety-critical actions; contraindications; accepted uncertainty; SOAP distinguishes obtained vs unassessed; rubric-based grading. Research: identification, deduplication, accurate citations, valid links, access restrictions, preserved bookmarks, stable anchors, offline annotation sync, corrections and retractions. Voice: languages, terminology, equivalents, correction, typed fallback, permissions, offline, failure recovery. No production-readiness claims without testing.

## 37. Nonfunctional requirements

Fast launch; responsive; minimal animation, battery and network use; caching; stable under interrupted connections; recovery after restarts; progress preserved; content updates without rewrites; clear errors. Document performance targets against representative devices.

## 38. Project documentation

README, PRODUCT_REQUIREMENTS, ARCHITECTURE, DESIGN_SYSTEM, ROADMAP, CONTENT_SCHEMA, CLINICAL_SIMULATOR, RESEARCH_SYSTEM, LOCALIZATION, OFFLINE_ARCHITECTURE, SECURITY, TESTING, CHANGELOG, REQUIREMENTS_TRACKER, DECISIONS, COST_ESTIMATES, CLAUDE.md. The tracker lists requirement, status, source files, test coverage, limitations, dependencies and review needs, using: Not started · In progress · Implemented · Tested · Awaiting professional review · Production ready. An interface alone is never "production ready".

## 39. Source control

Git; clean repository; meaningful, feature-based commits; documented decisions; no secrets; no unnecessary generated files; clear environment configuration; reproducible setup. Before modifying: inspect, understand dependencies, preserve working features, update tests and docs. Don't delete or replace approved features without documented reason and approval.

## 40. Release requirements

Complete content, languages, clinical and translation review, functionality; validate purchases, offline, accessibility, privacy and security; internal testing; closed beta; resolve critical defects; store compliance; content update, research editorial, and correction/retraction procedures. Verify trademark availability and commercial rights for the MVP name and logo; never imply clearance has been obtained.

## 41. Initial development instructions

Inspect the environment; initialize Flutter if new. First tasks: read the spec; create this document; create the tracker; identify open technical decisions; identify recurring-cost services; establish architecture; define the initial data model; establish the design system; create the roadmap; initialize the app; splash; light/dark themes; main navigation; onboarding; minimalist dashboard; local content database; clearly labelled demo content; write and run tests; document; identify the next milestone. Build real files and code, run formatting, analysis and tests, document unavailable tools, never fabricate results, never create paid accounts or deploy infrastructure without approval.

## Final objective

A professional lifelong learning platform where users learn anatomy, understand medical concepts, practise active recall, prepare for certification, perform simulated evaluations, develop clinical reasoning, practise documentation, maintain knowledge, discover and annotate evidence, and keep learning throughout their careers. The patient remains the most valuable player. *Better knowledge. Better care.*
