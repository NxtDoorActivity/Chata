// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'MVP: Sports Medicine';

  @override
  String get tagline => 'Mejor conocimiento. Mejor atención.';

  @override
  String get navLearn => 'Aprender';

  @override
  String get navPractice => 'Practicar';

  @override
  String get navExams => 'Exámenes';

  @override
  String get navResearch => 'Investigación';

  @override
  String get navProfile => 'Perfil';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonSkip => 'Omitir';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Try again';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get errorGeneric => 'Something went wrong. Your progress is saved.';

  @override
  String get demoContentLabel => 'Demo content · not professionally reviewed';

  @override
  String get inDevelopment => 'In development';

  @override
  String get welcomeTitle => 'Bienvenido a MVP';

  @override
  String get welcomeBody =>
      'The most valuable player is your patient. Build the knowledge, reasoning and skills to care for them well.';

  @override
  String get welcomeStart => 'Comenzar';

  @override
  String onbStepOf(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get onbLanguageTitle => 'Elige tu idioma';

  @override
  String get onbLanguageBody =>
      'You can set interface, content and speech languages separately later.';

  @override
  String get onbRegionTitle => '¿Dónde estudias o ejerces?';

  @override
  String get onbRegionBody =>
      'Used for certification pathways and regional terminology.';

  @override
  String get onbProfessionTitle => 'Elige tu profesión';

  @override
  String get onbProfessionBody =>
      'You can switch at any time. Both professions are included.';

  @override
  String get professionAthleticTraining =>
      'Entrenamiento atlético (Athletic Training)';

  @override
  String get professionPhysiotherapy => 'Fisioterapia';

  @override
  String get onbStatusTitle => '¿En qué etapa de tu carrera estás?';

  @override
  String get statusUndergraduate => 'Undergraduate student';

  @override
  String get statusGraduate => 'Graduate student';

  @override
  String get statusExamCandidate => 'Certification exam candidate';

  @override
  String get statusRecentlyCertified => 'Recently certified';

  @override
  String get statusPracticing => 'Practicing professional';

  @override
  String get onbObjectivesTitle => '¿En qué te gustaría enfocarte?';

  @override
  String get onbObjectivesBody =>
      'Choose one or more. You can follow several pathways at once.';

  @override
  String get objectiveAcademic => 'Academic learning';

  @override
  String get objectiveCertification => 'Certification preparation';

  @override
  String get objectiveRetention => 'Professional knowledge retention';

  @override
  String get objectiveClinicalReasoning => 'Clinical reasoning';

  @override
  String get objectiveEbp => 'Evidence-based practice';

  @override
  String get onbExamDateTitle => 'When is your certification exam?';

  @override
  String get onbExamDateBody =>
      'Optional. MVP uses it to pace your study plan.';

  @override
  String get onbExamDatePick => 'Choose a date';

  @override
  String get onbExamDateNone => 'No date yet';

  @override
  String onbExamDateSelected(String date) {
    return 'Exam date: $date';
  }

  @override
  String get onbGoalTitle => 'Define una meta diaria de aprendizaje';

  @override
  String get onbGoalBody =>
      'Short, regular sessions help retention. Taking breaks is never penalized.';

  @override
  String goalMinutes(int minutes) {
    return '$minutes minutes a day';
  }

  @override
  String get onbInterestsTitle => 'Which research topics interest you?';

  @override
  String get onbInterestsBody => 'Optional. Shapes your research feed.';

  @override
  String get interestOrthopedicInjuries => 'Orthopedic injuries';

  @override
  String get interestRehabilitation => 'Rehabilitation';

  @override
  String get interestSportsMedicine => 'Sports medicine';

  @override
  String get interestBiomechanics => 'Biomechanics';

  @override
  String get interestPharmacology => 'Pharmacology';

  @override
  String get interestEmergencyMedicine => 'Emergency medicine';

  @override
  String get interestNeurologicalRehabilitation =>
      'Neurological rehabilitation';

  @override
  String get interestStrengthConditioning => 'Strength and conditioning';

  @override
  String get interestSportsNutrition => 'Sports nutrition';

  @override
  String get interestTherapeuticModalities => 'Therapeutic modalities';

  @override
  String get interestInjuryPrevention => 'Injury prevention';

  @override
  String get interestMentalHealth => 'Mental health';

  @override
  String get interestGeneralMedicalConditions => 'General medical conditions';

  @override
  String get onbNotificationsTitle => 'Notifications';

  @override
  String get onbNotificationsBody =>
      'Choose what MVP may remind you about. You can change this at any time.';

  @override
  String get notifyDailyCase => 'Daily Clinical Case';

  @override
  String get notifyDailyEvidence => 'Daily Evidence';

  @override
  String get notifyTime => 'Delivery time';

  @override
  String get notificationsPendingNote =>
      'Notification delivery is not connected in this build yet. Your choices are saved.';

  @override
  String get onbTrialTitle => 'Tu prueba gratuita de 14 días';

  @override
  String get onbTrialBody =>
      'Full access to everything in MVP for 14 days. No payment details are needed and you will not be charged automatically.';

  @override
  String get onbTrialAfter =>
      'Afterwards, one lifetime purchase unlocks everything: both professions, every language, exam and feature. No subscriptions and no ads.';

  @override
  String get onbTrialProgressKept =>
      'Your progress, bookmarks, notes and results are kept whatever you decide.';

  @override
  String get onbTrialStart => 'Comenzar prueba gratuita';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'No notifications';

  @override
  String get notificationsEmptyBody =>
      'Reviews that are due, today\'s case and unfinished work appear here.';

  @override
  String get continueLearning => 'Continuar aprendiendo';

  @override
  String get resume => 'Reanudar';

  @override
  String get start => 'Start';

  @override
  String get review => 'Review';

  @override
  String lessonProgress(int done, int total) {
    return '$done of $total exercises';
  }

  @override
  String get today => 'Hoy';

  @override
  String get dailyCase => 'Caso clínico del día';

  @override
  String get dailyEvidence => 'Evidencia del día';

  @override
  String get browseSubjects => 'Browse all subjects';

  @override
  String get recommendedStudent => 'Recommended for your studies';

  @override
  String get recommendedProfessional => 'Clinical refresher';

  @override
  String get subjectsTitle => 'Subjects';

  @override
  String subjectLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
      zero: 'Lessons in development',
    );
    return '$_temp0';
  }

  @override
  String get lessonObjectives => 'In this lesson';

  @override
  String get lessonBegin => 'Begin';

  @override
  String get exerciseSelectOne => 'Select one answer';

  @override
  String get exerciseSelectAll => 'Select all that apply';

  @override
  String exerciseCount(int current, int total) {
    return 'Exercise $current of $total';
  }

  @override
  String get check => 'Check';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get feedbackCorrect => 'Correct';

  @override
  String get feedbackIncorrect => 'Not quite';

  @override
  String get feedbackMisconception => 'Common misconception';

  @override
  String get feedbackClinical => 'Clinical application';

  @override
  String feedbackCorrectAnswer(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String get lessonComplete => 'Lesson complete';

  @override
  String lessonScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get lessonMasteryNote =>
      'Mastery is measured over time through review, not by a single lesson.';

  @override
  String get backToLearn => 'Back to Learn';

  @override
  String get restartLesson => 'Restart lesson';

  @override
  String get lessonNotFound => 'This lesson isn\'t available.';

  @override
  String get practiceSimulatorTitle => 'Clinical simulator';

  @override
  String get practiceSimulatorBody =>
      'Evaluate simulated patients: history, observation, palpation, testing, assessment and plan.';

  @override
  String get practiceReviewTitle => 'Personalized review';

  @override
  String get practiceReviewBody =>
      'Spaced repetition of what you have learned.';

  @override
  String get caseFictionalPatient => 'Fictional patient';

  @override
  String caseAge(int age) {
    return '$age years old';
  }

  @override
  String get caseChiefComplaint => 'Chief complaint';

  @override
  String get caseDifficulty => 'Difficulty';

  @override
  String get caseDuration => 'Estimated time';

  @override
  String get caseBegin => 'Begin evaluation';

  @override
  String get caseSimulatorPending =>
      'This case has no examination findings installed yet.';

  @override
  String get difficultyBeginner => 'Beginner';

  @override
  String get difficultyIntermediate => 'Intermediate';

  @override
  String get difficultyAdvanced => 'Advanced';

  @override
  String get examsBlueprintPending =>
      'Exam structure pending verification against the official specifications.';

  @override
  String get examsBaselineTitle => 'Baseline assessment';

  @override
  String examsBaselineBody(int count, int perDomain) {
    return '$count questions, $perDomain per domain. No hints; results after submission.';
  }

  @override
  String get examsDomains => 'Domains';

  @override
  String get examsPracticeFormats => 'Practice exams';

  @override
  String examsFormatQuestions(int count) {
    return '$count questions';
  }

  @override
  String get examsDisclaimer =>
      'MVP practice scores are not official scaled scores and do not guarantee certification.';

  @override
  String get examsNoBlueprint =>
      'No verified exam blueprint is available for this profession yet.';

  @override
  String get researchFeedEmptyTitle => 'No verified publications yet';

  @override
  String get researchFeedEmptyBody =>
      'MVP will retrieve publications only from authorized sources such as PubMed and Europe PMC. Summaries are published after professional review.';

  @override
  String get researchInterests => 'Your interests';

  @override
  String get researchLibrary => 'Library';

  @override
  String get researchLibraryEmpty =>
      'Bookmarks, collections, highlights and notes will appear here.';

  @override
  String get profileAccess => 'Access';

  @override
  String accessTrialActive(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Free trial · $days days left',
      one: 'Free trial · 1 day left',
    );
    return '$_temp0';
  }

  @override
  String get accessTrialExpired => 'Trial ended';

  @override
  String get accessLifetime => 'Lifetime access';

  @override
  String get accessNotStarted => 'Trial not started';

  @override
  String get profileLessonsCompleted => 'Lessons completed';

  @override
  String get profileEngagementNote =>
      'XP, streaks and achievements reflect activity. They are kept separate from demonstrated mastery and never indicate clinical proficiency.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsProfession => 'Profession';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsRedoOnboarding => 'Redo onboarding';

  @override
  String get settingsRedoOnboardingBody => 'Your progress and access are kept.';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get accessExpiredTitle => 'Your free trial has ended';

  @override
  String get accessExpiredBody =>
      'Everything you have done is saved: progress, bookmarks, notes and exam results.';

  @override
  String get accessUnlock => 'Unlock lifetime access';

  @override
  String get accessOneTime => 'One-time purchase. No subscriptions.';

  @override
  String get accessStoreNotConnected =>
      'Store purchases are not connected in this development build.';

  @override
  String get exerciseRecallInstruction =>
      'Answer from memory by typing or speaking. Small spelling slips are accepted.';

  @override
  String get recallFieldLabel => 'Your answer';

  @override
  String get feedbackPartial => 'Partly correct';

  @override
  String recallParts(int earned, int total) {
    return '$earned of $total parts';
  }

  @override
  String recallSpelling(String term) {
    return 'Accepted. Correct spelling: $term';
  }

  @override
  String get recallExpected => 'Expected answer';

  @override
  String recallAlsoAccepted(String terms) {
    return 'Also accepted: $terms';
  }

  @override
  String get recallHedged =>
      'A known incorrect answer was given as well, so this could not be credited.';

  @override
  String get recallExtraPenalty => 'Incorrect extra items reduce the score.';

  @override
  String get recallPartFound => 'Correct';

  @override
  String get recallPartMissing => 'Missing';

  @override
  String get exerciseMatchInstruction =>
      'Tap an answer, then tap the item it belongs to. You can also press and hold an answer to drag it.';

  @override
  String get exerciseSequenceInstruction =>
      'Put the items in order. Drag them, or use the arrows.';

  @override
  String get exerciseClozeInstruction =>
      'Type the missing words. Small spelling slips are accepted.';

  @override
  String get matchAnswersHeading => 'Answers';

  @override
  String get matchEmptySlot => 'Choose an answer below';

  @override
  String get matchPlaceHere => 'Tap to place the selected answer';

  @override
  String get matchCorrectMatches => 'Correct matches';

  @override
  String itemsCorrect(int earned, int total) {
    return '$earned of $total correct';
  }

  @override
  String itemsInPlace(int earned, int total) {
    return '$earned of $total in place';
  }

  @override
  String get sequenceMoveUp => 'Move up';

  @override
  String get sequenceMoveDown => 'Move down';

  @override
  String get sequenceCorrectOrder => 'Correct order';

  @override
  String clozeBlankLabel(int number) {
    return 'Blank $number';
  }

  @override
  String clozeExpected(int number, String answer) {
    return 'Blank $number: $answer';
  }

  @override
  String get voiceStart => 'Answer by voice';

  @override
  String get voiceStop => 'Stop listening';

  @override
  String get voiceRetry => 'Speak again';

  @override
  String get voiceListening => 'Listening… Say your answer.';

  @override
  String get voiceReviewTranscript =>
      'Check the transcript and correct it if needed before checking.';

  @override
  String get voiceUnavailable =>
      'Voice input isn’t available for this language on this device. You can type your answer instead.';

  @override
  String get voicePermissionDenied =>
      'Microphone or speech recognition access was declined. You can type your answer, or allow access in your device settings.';

  @override
  String get voiceNoSpeech =>
      'Nothing was recognised. Try again or type your answer.';

  @override
  String get voiceFailed =>
      'Voice input stopped unexpectedly. Try again or type your answer.';

  @override
  String get voiceNoticeTitle => 'Voice answers';

  @override
  String get voiceNoticeBody =>
      'Your device’s speech service turns what you say into text, which appears in the answer box for you to check. The app asks for on-device recognition. On some devices the system speech service (Apple or Google) may process audio online. The app does not record or keep audio. Spoken and typed answers are graded the same way, and recognition problems never count against you.';

  @override
  String get voiceNoticeAccept => 'Continue';

  @override
  String get voiceNoticeDecline => 'Not now';

  @override
  String get reviewTitle => 'Review';

  @override
  String reviewDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises due',
      one: '1 exercise due',
    );
    return '$_temp0';
  }

  @override
  String get reviewTileBody => 'Spaced review of what you have practised';

  @override
  String get reviewNothingDue => 'Nothing is due for review today.';

  @override
  String reviewNextDue(String date) {
    return 'Next review: $date';
  }

  @override
  String get reviewEmpty =>
      'Exercises you answer in lessons come back here, spaced over days and weeks, so you remember them.';

  @override
  String get reviewStart => 'Start review';

  @override
  String reviewProgress(int current, int total) {
    return 'Review $current of $total';
  }

  @override
  String get reviewComplete => 'Review complete';

  @override
  String reviewSummary(int correct, int total) {
    return '$correct of $total fully correct';
  }

  @override
  String get reviewDone => 'Done';

  @override
  String get masteryTitle => 'Mastery';

  @override
  String get masteryEntrySubtitle => 'By learning objective';

  @override
  String get masteryIntro =>
      'Mastery reflects what you have recalled correctly over time, not XP or time spent. Levels rise as you answer correctly on separate days and fall back when reviews are long overdue.';

  @override
  String get masteryUnassessed => 'Unassessed';

  @override
  String get masteryDeveloping => 'Developing';

  @override
  String get masteryProficient => 'Proficient';

  @override
  String get masteryStrong => 'Strong';

  @override
  String get masteryMastered => 'Mastered';

  @override
  String masteryAnswered(int attempted, int total) {
    return '$attempted of $total exercises answered';
  }

  @override
  String get masteryOverdue => 'Review overdue';

  @override
  String get masteryEmpty =>
      'No lessons are available for your profession yet.';

  @override
  String get recommendedTitle => 'Recommended for you';

  @override
  String recommendedStrengthen(String lesson) {
    return 'Strengthen · $lesson · recent answers were mostly incorrect';
  }

  @override
  String get recommendedContinue => 'Continue where you left off';

  @override
  String get recommendedStart => 'Next lesson in your curriculum';

  @override
  String recommendedExamSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your exam is in $days days. Weak topics and reviews come first.',
      one: 'Your exam is tomorrow. Weak topics and reviews come first.',
      zero: 'Your exam is today.',
    );
    return '$_temp0';
  }

  @override
  String get profilePerformance => 'Demonstrated performance';

  @override
  String get profileActivity => 'Activity';

  @override
  String get streakTitle => 'Practice streak';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'None',
    );
    return '$_temp0';
  }

  @override
  String streakLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Longest: $count days',
      one: 'Longest: 1 day',
      zero: 'Longest: none yet',
    );
    return '$_temp0';
  }

  @override
  String get streakRestNote =>
      'one rest day between practice days keeps a streak going';

  @override
  String get xpTitle => 'XP';

  @override
  String xpValue(int xp) {
    return '$xp XP';
  }

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String achievementsCount(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String get achievementsIntro =>
      'Achievements mark milestones in your learning. Once unlocked, they stay unlocked.';

  @override
  String get achievementsPerformance => 'Learning';

  @override
  String get achievementsEngagement => 'Activity';

  @override
  String get achievementLocked => 'Not yet unlocked';

  @override
  String achievementUnlocked(String date) {
    return 'Unlocked $date';
  }

  @override
  String get achievementFirstAnswer => 'First answer';

  @override
  String get achievementFirstAnswerDesc => 'Answer your first exercise.';

  @override
  String get achievementStreak3 => 'Three practice days';

  @override
  String get achievementStreak3Desc => 'Practise on 3 days in a streak.';

  @override
  String get achievementStreak7 => 'Seven practice days';

  @override
  String get achievementStreak7Desc => 'Practise on 7 days in a streak.';

  @override
  String get achievementStreak30 => 'Thirty practice days';

  @override
  String get achievementStreak30Desc => 'Practise on 30 days in a streak.';

  @override
  String get achievementXp500 => '500 XP';

  @override
  String get achievementXp500Desc => 'Earn 500 XP.';

  @override
  String get achievementLessonComplete => 'Lesson complete';

  @override
  String get achievementLessonCompleteDesc =>
      'Answer every exercise in a lesson.';

  @override
  String get achievementSpacedPractice => 'Spaced practice';

  @override
  String get achievementSpacedPracticeDesc =>
      'Answer 10 exercises again on a later day.';

  @override
  String get achievementObjectiveStrong => 'Strong recall';

  @override
  String get achievementObjectiveStrongDesc =>
      'Reach Strong in a learning objective.';

  @override
  String get achievementObjectiveMastered => 'Mastered';

  @override
  String get achievementObjectiveMasteredDesc =>
      'Reach Mastered in a learning objective.';

  @override
  String get caseResume => 'Resume evaluation';

  @override
  String caseLastResult(String score) {
    return 'Last completed: $score';
  }

  @override
  String get encounterTitle => 'Evaluation';

  @override
  String get encounterSaved => 'Your progress is saved.';

  @override
  String get encounterTabHistory => 'History';

  @override
  String get encounterTabExam => 'Examination';

  @override
  String get encounterTabAssessment => 'Assessment';

  @override
  String get encounterTabPlan => 'Plan';

  @override
  String get encounterHistoryIntro =>
      'Ask the patient questions in your own words, or choose a suggested question. Only what you ask is revealed.';

  @override
  String get encounterAskHint => 'Ask the patient a question';

  @override
  String get encounterAsk => 'Ask';

  @override
  String get encounterYou => 'You';

  @override
  String get encounterPatient => 'Patient';

  @override
  String get encounterSuggested => 'Suggested questions';

  @override
  String get encounterUnrecognized =>
      'The simulator can\'t answer that in this case. Try rephrasing, or choose a suggested question.';

  @override
  String get encounterAmbiguous =>
      'That question could mean more than one thing. Try asking about one thing at a time.';

  @override
  String get historyPresent => 'Reported';

  @override
  String get historyAbsent => 'Denied';

  @override
  String get historyUnknown => 'Patient doesn\'t know';

  @override
  String get historyNotUnderstood => 'Not understood';

  @override
  String get encounterExamIntro =>
      'Choose assessments to perform. Each result stays hidden until you perform it.';

  @override
  String get encounterExamSearch => 'Search assessments';

  @override
  String get encounterExamNone =>
      'No assessment in this case matches your search.';

  @override
  String get examObservation => 'Observation';

  @override
  String get examPalpation => 'Palpation';

  @override
  String get examRom => 'Range of motion';

  @override
  String get examStrength => 'Strength';

  @override
  String get examSpecialTest => 'Special tests';

  @override
  String get examNeuro => 'Neurological and vascular';

  @override
  String get findingNotAssessed => 'Not assessed';

  @override
  String get findingPointTender => 'Point tenderness';

  @override
  String get findingDiffuseTender => 'Diffuse tenderness';

  @override
  String get findingAlteredSensation => 'Altered sensation';

  @override
  String get findingNormal => 'No abnormal finding';

  @override
  String get findingAbnormal => 'Abnormal finding';

  @override
  String get encounterImpression => 'Primary impression';

  @override
  String get encounterImpressionHint => 'Your most likely clinical impression';

  @override
  String get encounterDifferentials => 'Differential diagnoses';

  @override
  String get encounterDifferentialsHint => 'One per line';

  @override
  String get encounterEvidence => 'Supporting findings';

  @override
  String get encounterEvidenceIntro =>
      'Select the findings that support your impression.';

  @override
  String get encounterEvidenceEmpty =>
      'Findings you obtain in History and Examination appear here.';

  @override
  String get encounterPlanIntro => 'Select every action you would take.';

  @override
  String get encounterFinish => 'Finish and see report';

  @override
  String get encounterFinishTitle => 'Submit your evaluation?';

  @override
  String get encounterFinishBody =>
      'You can\'t change your answers after submitting.';

  @override
  String get encounterFinishConfirm => 'Submit';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get reportTitle => 'Performance report';

  @override
  String get reportOverall => 'Overall score';

  @override
  String get reportDisclaimer =>
      'An educational score for this simulated case. It does not establish clinical competency.';

  @override
  String get reportSafety => 'Safety';

  @override
  String reportSafetyCapped(String cap) {
    return 'Overall score capped at $cap because of a safety issue.';
  }

  @override
  String get safetyUnsafeAction => 'Unsafe action chosen';

  @override
  String get safetyContraindicated => 'Contraindicated assessment performed';

  @override
  String get safetyMissedCritical => 'Safety-critical action missed';

  @override
  String get safetyMissedRedFlag => 'Red-flag question not asked';

  @override
  String get reportSections => 'By section';

  @override
  String get sectionHistory => 'History';

  @override
  String get sectionExam => 'Examination';

  @override
  String get sectionReasoning => 'Clinical reasoning';

  @override
  String get sectionManagement => 'Management';

  @override
  String get reportImpression => 'Your impression';

  @override
  String get reportNoAnswer => 'No answer given';

  @override
  String get reportImpressionAccepted => 'Accepted';

  @override
  String get reportImpressionPartial => 'Partly accepted';

  @override
  String get reportImpressionNotAccepted => 'Not accepted';

  @override
  String get reportImpressionHedged =>
      'More than one impression was named, so none is credited.';

  @override
  String reportExpected(String impression) {
    return 'Expected: $impression';
  }

  @override
  String get reportDifferentials => 'Differentials';

  @override
  String get reportDifferentialsNamed => 'You considered';

  @override
  String get reportDifferentialsMissed => 'Also worth considering';

  @override
  String get reportDifferentialsUnlikely => 'Less likely here';

  @override
  String get reportDifferentialsUnmatched => 'Not recognised by this case';

  @override
  String get reportEvidence => 'Supporting findings';

  @override
  String get reportEvidenceCited => 'Key findings you cited';

  @override
  String get reportEvidenceMissed => 'Key findings not cited';

  @override
  String get reportMissedHistory => 'Key questions not asked';

  @override
  String get reportMissedExam => 'Key assessments not performed';

  @override
  String get reportUnnecessary => 'Assessments that added little here';

  @override
  String get reportManagement => 'Management';

  @override
  String get managementChosen => 'Chosen';

  @override
  String get managementNotChosen => 'Not chosen';

  @override
  String get managementAppropriate => 'Appropriate';

  @override
  String get managementAcceptable => 'Acceptable';

  @override
  String get managementUnnecessary => 'Unnecessary';

  @override
  String get managementUnsafe => 'Unsafe';

  @override
  String get reportSummary => 'Case summary';

  @override
  String get reportTimeline => 'Examination timeline';

  @override
  String get reportDone => 'Done';

  @override
  String get reportUnavailable =>
      'This report is unavailable because the case has changed since it was completed.';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String get dictate => 'Dictate';

  @override
  String get encounterTabNote => 'Note';

  @override
  String get noteIntro =>
      'Write your SOAP note. Filling from your examination adds only what you asked and assessed; you can edit everything before submitting.';

  @override
  String get noteFill => 'Fill from my examination';

  @override
  String get noteSubjective => 'Subjective';

  @override
  String get noteObjective => 'Objective';

  @override
  String get noteAssessment => 'Assessment';

  @override
  String get notePlan => 'Plan';

  @override
  String noteImpressionLine(String impression) {
    return 'Impression: $impression';
  }

  @override
  String noteDifferentialsLine(String list) {
    return 'Differentials: $list';
  }

  @override
  String get sectionDocumentation => 'Documentation';

  @override
  String get reportNote => 'Your note';

  @override
  String get reportNoteEmpty => 'No note was written.';

  @override
  String get noteFromExam => 'From your examination';

  @override
  String get noteAddedByYou => 'Added by you';

  @override
  String get reportNoteMissing => 'Not documented';

  @override
  String get reportNoteInaccurate => 'Inaccurate';

  @override
  String get reportNoteUnassessed => 'Documented but not assessed';

  @override
  String get reportNoteUnassessedDetail =>
      'You did not perform this in the encounter, so it should not be in your note.';

  @override
  String get reportNoteExample => 'Example note';

  @override
  String get caseLevel => 'Level';

  @override
  String get levelBeginnerHelp =>
      'Suggested questions, a list of relevant assessments, and a teaching note after each one.';

  @override
  String get levelIntermediateHelp =>
      'Suggested questions on request and a searchable list of every assessment.';

  @override
  String get levelAdvancedHelp =>
      'No suggestions. Name each question and assessment from memory; feedback comes after you submit.';

  @override
  String get encounterShowSuggestions => 'Show suggested questions';

  @override
  String get encounterRecallIntro =>
      'Name an assessment to perform, such as a test or a structure to palpate. Only assessments in this case can be performed.';

  @override
  String get encounterRecallHint => 'Assessment to perform';

  @override
  String get encounterPerform => 'Perform';

  @override
  String get encounterExamUnrecognized =>
      'That assessment isn\'t available in this case. Check the name, or try another assessment.';

  @override
  String get encounterExamAmbiguous =>
      'That could mean more than one assessment. Be more specific.';

  @override
  String get encounterExamRepeat => 'Already performed.';

  @override
  String get teachingNote => 'Teaching note';

  @override
  String reportLevel(String level) {
    return 'Level: $level';
  }

  @override
  String get achievementFirstCase => 'First case';

  @override
  String get achievementFirstCaseDesc => 'Complete a clinical case.';

  @override
  String get achievementSafeCase => 'Safe and thorough';

  @override
  String get achievementSafeCaseDesc =>
      'Score 80% or more on a clinical case with no safety issue.';

  @override
  String get reportProgress => 'Progress';

  @override
  String reportXpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String get reportXpNote => 'XP reflects activity, not clinical skill.';

  @override
  String get reportXpNone => 'No new XP: this case already earned XP today.';

  @override
  String reportMasteryChange(String before, String after) {
    return '$before → $after';
  }

  @override
  String get reportRecommended => 'Recommended lessons';

  @override
  String masteryCases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clinical cases',
      one: '1 clinical case',
    );
    return '$_temp0';
  }

  @override
  String get examsDemoBank =>
      'Practice questions are demo content: original questions, not professionally reviewed and not taken from any official examination.';

  @override
  String get examsResumeTitle => 'Exam in progress';

  @override
  String examsResumeBody(int answered, int total) {
    return '$answered of $total answered';
  }

  @override
  String get examsResume => 'Resume';

  @override
  String get examsDiscard => 'Discard';

  @override
  String get examsDiscardConfirm =>
      'Discard the exam in progress? Its answers will be lost.';

  @override
  String get examsBaselineStart => 'Start baseline';

  @override
  String get examsBaselineRetake => 'Retake baseline';

  @override
  String get examsBaselineRecommended =>
      'Recommended first. It shows your strengths and weaknesses by domain and builds your study plan.';

  @override
  String examsBaselineOriginal(int percent, String date) {
    return 'Original baseline: $percent% on $date';
  }

  @override
  String examsBaselineReassess(int days) {
    return 'It has been $days days since your last baseline. Retaking it shows your progress; your original result is kept.';
  }

  @override
  String get examsNewExam => 'New practice exam';

  @override
  String get examsFormatQuick => 'Quick';

  @override
  String get examsFormatShort => 'Short';

  @override
  String get examsFormatDomain => 'Single domain';

  @override
  String get examsFormatMixed => 'Mixed';

  @override
  String get examsFormatFull => 'Full simulated exam';

  @override
  String get examsFormatCustom => 'Custom';

  @override
  String get examsChooseDomain => 'Domain';

  @override
  String get examsChooseDomains => 'Domains';

  @override
  String get examsQuestionCount => 'Questions';

  @override
  String get examsModeStudy => 'Study';

  @override
  String get examsModeExam => 'Exam';

  @override
  String get examsModeStudyHelp =>
      'Feedback, explanations and hints after each question.';

  @override
  String get examsModeExamHelp =>
      'No hints, feedback or grading until you submit.';

  @override
  String get examsTimed => 'Timed';

  @override
  String examsTimedHelp(int minutes, int count) {
    return '$minutes minutes for $count questions. This is practice timing, not the official exam\'s.';
  }

  @override
  String get examsStart => 'Start';

  @override
  String examsShortfall(int available, int requested) {
    String _temp0 = intl.Intl.pluralLogic(
      available,
      locale: localeName,
      other: '$available questions',
      one: '1 question',
    );
    return 'The demo bank has $_temp0 for this choice, so this exam will have $available instead of $requested.';
  }

  @override
  String get examsNoQuestions =>
      'No questions are available for this choice yet.';

  @override
  String get examsReplaceConfirm =>
      'Starting a new exam discards the one in progress.';

  @override
  String get examsHistory => 'History';

  @override
  String examsHistoryItem(int percent, int correct, int total) {
    return '$percent% · $correct of $total correct';
  }

  @override
  String get examsKindBaseline => 'Baseline';

  @override
  String get examsKindPractice => 'Practice';

  @override
  String get examsFocusNext => 'Focus next';

  @override
  String get examsPractiseDomain => 'Practise this domain';

  @override
  String get examsProgressByDomain => 'Progress by domain';

  @override
  String examsDomainProgress(int percent, int total) {
    return '$percent% across $total questions';
  }

  @override
  String examsDomainBaseline(int percent) {
    return 'Baseline $percent%';
  }

  @override
  String get examsIntegrityTitle => 'Before you begin';

  @override
  String get examsIntegrityStatement =>
      'Please refrain from using outside resources, including textbooks, notes, search engines and artificial intelligence, when answering these questions. This assessment is designed to identify your current strengths and weaknesses so that MVP can personalize your learning experience.';

  @override
  String get examsIntegrityAgree =>
      'I understand and will answer without outside resources';

  @override
  String get examsBegin => 'Begin';

  @override
  String examsQuestionOf(int number, int total) {
    return 'Question $number of $total';
  }

  @override
  String get examsFlag => 'Flag for review';

  @override
  String get examsUnflag => 'Remove flag';

  @override
  String get examsFlagged => 'Flagged';

  @override
  String get examsNavigator => 'All questions';

  @override
  String get examsPrevious => 'Previous';

  @override
  String get examsNext => 'Next';

  @override
  String get examsReview => 'Review and submit';

  @override
  String get examsCheck => 'Check answer';

  @override
  String get examsHint => 'Show hint';

  @override
  String get examsHintLabel => 'Hint';

  @override
  String get examsExplanation => 'Explanation';

  @override
  String get examsReferences => 'References';

  @override
  String get examsReferencesPending =>
      'No references yet. They are added during professional review.';

  @override
  String examsCorrectAnswer(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String examsTimeRemaining(String time) {
    return '$time left';
  }

  @override
  String examsTimeElapsed(String time) {
    return '$time elapsed';
  }

  @override
  String get examsAnswered => 'Answered';

  @override
  String get examsUnanswered => 'Unanswered';

  @override
  String get examsCurrent => 'Current';

  @override
  String get examsClearAnswer => 'Clear answer';

  @override
  String get examsSubmitTitle => 'Submit exam?';

  @override
  String examsSubmitBody(int answered, int total) {
    return '$answered of $total questions answered.';
  }

  @override
  String examsSubmitUnanswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unanswered questions will be marked incorrect.',
      one: '1 unanswered question will be marked incorrect.',
    );
    return '$_temp0';
  }

  @override
  String examsSubmitFlagged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions are still flagged.',
      one: '1 question is still flagged.',
    );
    return '$_temp0';
  }

  @override
  String get examsSubmit => 'Submit';

  @override
  String get examsKeepWorking => 'Keep working';

  @override
  String get examsTimeUp => 'Time is up, so your exam was submitted.';

  @override
  String get examsResultTitle => 'Results';

  @override
  String examsResultScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String examsResultPercent(int percent) {
    return '$percent%';
  }

  @override
  String get examsResultNotScaled =>
      'Percentage of demo questions answered correctly. This is not an official BOC scaled score and does not predict your result.';

  @override
  String examsResultTime(String time) {
    return 'Time: $time';
  }

  @override
  String examsResultPace(String time) {
    return 'About $time per answered question';
  }

  @override
  String get examsByDomain => 'By domain';

  @override
  String get examsBySubject => 'By subject';

  @override
  String get examsByRegion => 'By body region';

  @override
  String get examsBySkill => 'By clinical skill';

  @override
  String get examsByObjective => 'By learning objective';

  @override
  String get examsVsBaseline => 'Compared with your original baseline';

  @override
  String examsChange(int before, int after) {
    return '$before% → $after%';
  }

  @override
  String get examsStudyPlan => 'Your study plan';

  @override
  String get examsStudyPlanEmpty =>
      'Every domain is at 80% or above. Keep practising with mixed exams.';

  @override
  String get examsStudyLessons => 'Lessons to review';

  @override
  String get examsQuestions => 'Questions';

  @override
  String get examsFilterAll => 'All';

  @override
  String get examsFilterIncorrect => 'Incorrect';

  @override
  String get examsFilterFlagged => 'Flagged';

  @override
  String examsYourAnswer(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String get examsNoAnswer => 'Not answered';

  @override
  String examsMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions are no longer in the bank and were not scored.',
      one: '1 question is no longer in the bank and was not scored.',
    );
    return '$_temp0';
  }

  @override
  String get examsDone => 'Done';

  @override
  String get examsOriginalBaseline => 'Original baseline';

  @override
  String masteryExams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exam questions',
      one: '1 exam question',
    );
    return '$_temp0';
  }

  @override
  String get examsCorrectOption => 'Correct answer';

  @override
  String get examsYourChoice => 'Your answer';

  @override
  String examsQuestionNumber(int number) {
    return 'Question $number';
  }

  @override
  String get examsMode => 'Mode';

  @override
  String get examsFormatTestlets => 'Clinical testlets';

  @override
  String get examsFormatTestletsHelp =>
      'Scenarios with several questions each, asked together.';

  @override
  String get examsScenario => 'Clinical scenario';

  @override
  String examsScenarioPart(int number, int total) {
    return 'Question $number of $total in this scenario';
  }

  @override
  String get examsByTestlet => 'By clinical scenario';

  @override
  String get examsTestletRounding =>
      'Scenarios are kept whole, so the exam can have a few questions fewer than chosen.';

  @override
  String get examsChooseSubjects => 'Subjects';

  @override
  String get examsSubjectsHelp =>
      'Choose none for every subject. A clinical scenario is included whole if any of its questions is in a chosen subject.';

  @override
  String get regionUS => 'Estados Unidos';

  @override
  String get regionCA => 'Canadá';

  @override
  String get regionMX => 'México';

  @override
  String get regionBR => 'Brasil';

  @override
  String get regionAR => 'Argentina';

  @override
  String get regionCO => 'Colombia';

  @override
  String get regionCL => 'Chile';

  @override
  String get regionES => 'España';

  @override
  String get regionGB => 'Reino Unido';

  @override
  String get regionIE => 'Irlanda';

  @override
  String get regionFR => 'Francia';

  @override
  String get regionIT => 'Italia';

  @override
  String get regionDE => 'Alemania';

  @override
  String get regionJP => 'Japón';

  @override
  String get regionCN => 'China';

  @override
  String get regionAU => 'Australia';

  @override
  String get regionNZ => 'Nueva Zelanda';

  @override
  String get regionOther => 'Otro';

  @override
  String get settingsEntrySubtitle =>
      'Language, accessibility, privacy, downloads and more';

  @override
  String get settingsLearning => 'Learning';

  @override
  String get settingsRegion => 'Region';

  @override
  String get settingsDailyGoal => 'Daily goal';

  @override
  String settingsDailyGoalValue(int minutes) {
    return '$minutes minutes a day';
  }

  @override
  String get settingsExamDate => 'Exam date';

  @override
  String get settingsExamDateNone => 'Not set';

  @override
  String get settingsExamDateClear => 'Clear exam date';

  @override
  String get settingsLanguages => 'Languages';

  @override
  String get settingsAppLanguage => 'App language';

  @override
  String get settingsContentLanguage => 'Content language';

  @override
  String get settingsSpeechLanguage => 'Speech recognition language';

  @override
  String get settingsSameAsApp => 'Same as app language';

  @override
  String get settingsSameAsContent => 'Same as content language';

  @override
  String get settingsLanguagesNote =>
      'Content not yet available in the chosen language is shown in English. Translations are not professionally reviewed yet.';

  @override
  String get settingsAccessibility => 'Accessibility';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsTextSizeSystem => 'System';

  @override
  String get settingsTextSizeHelp =>
      'Larger sizes are applied on top of your device\'s text size.';

  @override
  String get settingsReduceMotion => 'Reduce motion';

  @override
  String get settingsReduceMotionHelp =>
      'Turns off page animations. Your device\'s reduce-motion setting is always followed.';

  @override
  String get settingsVoiceAlternative =>
      'Every voice feature has a typed alternative, and nothing requires precise touch: lists and buttons work with screen readers and keyboards.';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsVoiceProcessing => 'Voice processing';

  @override
  String settingsVoiceAccepted(String date) {
    return 'You accepted the voice notice on $date.';
  }

  @override
  String get settingsVoiceNotAccepted =>
      'Not accepted. The notice is shown the first time you use the microphone.';

  @override
  String get settingsVoiceWithdraw => 'Withdraw';

  @override
  String get settingsVoiceWithdrawn =>
      'Voice input is off until you accept the notice again.';

  @override
  String get settingsLocalData =>
      'Your profile, progress, cases and exams are stored only on this device. Nothing is sent to a server in this build.';

  @override
  String get settingsExport => 'Export my data';

  @override
  String get settingsExportTitle => 'Your data';

  @override
  String settingsExportBody(int tables, int rows) {
    return '$tables tables, $rows records. Copy the JSON to keep it.';
  }

  @override
  String get settingsCopy => 'Copy';

  @override
  String get settingsCopied => 'Copied';

  @override
  String get settingsDelete => 'Delete my learning data';

  @override
  String get settingsDeleteConfirm =>
      'Delete all progress, answers, reviews, achievements, cases and exams on this device? This cannot be undone. Your profile, settings and access are kept.';

  @override
  String get settingsDeleteAction => 'Delete';

  @override
  String get settingsDeleted => 'Your learning data was deleted.';

  @override
  String get settingsDownloads => 'Downloads';

  @override
  String get settingsDownloadsNote =>
      'Content is bundled with the app in this build. Downloading, updating and removing packages will arrive with the content service.';

  @override
  String settingsPackage(int version, int items, String channel) {
    return 'Version $version · $items items · $channel';
  }

  @override
  String get settingsAccount => 'Access and account';

  @override
  String get settingsAccountNote =>
      'Accounts and sync are not available in this build.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsInAppNote =>
      'These updates are shown in the app. Notifications on your device need the notification service, which is not connected in this build.';

  @override
  String get inboxReviewsBody => 'Reviewing now keeps what you\'ve learned.';

  @override
  String get inboxDailyCaseBody => 'Today\'s clinical case is ready.';

  @override
  String inboxCaseInProgress(String title) {
    return 'Case in progress: $title';
  }

  @override
  String get inboxCaseInProgressBody => 'Continue where you stopped.';

  @override
  String inboxExamInProgressBody(int answered, int total) {
    return '$answered of $total answered. Continue where you stopped.';
  }

  @override
  String get inboxBaselineTitle => 'Baseline assessment available';

  @override
  String get inboxBaselineBody =>
      'It shows your strengths and weaknesses by domain.';

  @override
  String get inboxReassessTitle => 'Time for a new baseline';

  @override
  String inboxAchievementTitle(String title) {
    return 'Achievement: $title';
  }
}

/// The translations for Spanish Castilian, as used in Spain (`es_ES`).
class AppLocalizationsEsEs extends AppLocalizationsEs {
  AppLocalizationsEsEs() : super('es_ES');

  @override
  String get welcomeStart => 'Empezar';

  @override
  String get onbTrialStart => 'Empezar prueba gratuita';
}
