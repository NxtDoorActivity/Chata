import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../learn/domain/curriculum.dart';

enum LearnerStatus {
  undergraduate,
  graduate,
  examCandidate,
  recentlyCertified,
  practicing;

  bool get isStudent =>
      this == undergraduate || this == graduate || this == examCandidate;
}

enum LearningObjectiveKind {
  academic,
  certification,
  retention,
  clinicalReasoning,
  evidenceBasedPractice,
}

enum ResearchInterest {
  orthopedicInjuries,
  rehabilitation,
  sportsMedicine,
  biomechanics,
  pharmacology,
  emergencyMedicine,
  neurologicalRehabilitation,
  strengthConditioning,
  sportsNutrition,
  therapeuticModalities,
  injuryPrevention,
  mentalHealth,
  generalMedicalConditions,
}

/// Launch locales (spec §24), as BCP-47 tags.
const supportedLocaleTags = <String>[
  'en-US',
  'es-419',
  'es-ES',
  'pt-BR',
  'fr-FR',
  'it-IT',
  'de-DE',
  'ja-JP',
  'zh-CN',
];

class UserProfile {
  const UserProfile({
    required this.interfaceLocale,
    required this.region,
    required this.profession,
    required this.learnerStatus,
    required this.objectives,
    required this.examDate,
    required this.dailyGoalMinutes,
    required this.researchInterests,
    required this.notifyDailyCase,
    required this.notifyDailyEvidence,
    required this.notifyTime,
    required this.themeMode,
    required this.onboardingCompletedAt,
    this.speechNoticeAcceptedAt,
  });

  final String interfaceLocale;
  final String region;
  final Profession profession;
  final LearnerStatus learnerStatus;
  final Set<LearningObjectiveKind> objectives;
  final DateTime? examDate;
  final int dailyGoalMinutes;
  final Set<ResearchInterest> researchInterests;
  final bool notifyDailyCase;
  final bool notifyDailyEvidence;

  /// Local time of day, `HH:mm`.
  final String notifyTime;
  final ThemeMode themeMode;
  final DateTime onboardingCompletedAt;

  /// When the learner acknowledged how voice answers are processed (spec
  /// §33). Voice input is not started before this is set.
  final DateTime? speechNoticeAcceptedAt;

  UserProfile copyWith({
    String? interfaceLocale,
    Profession? profession,
    ThemeMode? themeMode,
    bool? notifyDailyCase,
    bool? notifyDailyEvidence,
    DateTime? speechNoticeAcceptedAt,
  }) => UserProfile(
    interfaceLocale: interfaceLocale ?? this.interfaceLocale,
    region: region,
    profession: profession ?? this.profession,
    learnerStatus: learnerStatus,
    objectives: objectives,
    examDate: examDate,
    dailyGoalMinutes: dailyGoalMinutes,
    researchInterests: researchInterests,
    notifyDailyCase: notifyDailyCase ?? this.notifyDailyCase,
    notifyDailyEvidence: notifyDailyEvidence ?? this.notifyDailyEvidence,
    notifyTime: notifyTime,
    themeMode: themeMode ?? this.themeMode,
    onboardingCompletedAt: onboardingCompletedAt,
    speechNoticeAcceptedAt:
        speechNoticeAcceptedAt ?? this.speechNoticeAcceptedAt,
  );
}
