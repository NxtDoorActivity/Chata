import 'package:material_ui/material_ui.dart' show ThemeMode, ValueGetter;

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
    this.contentLocale,
    this.speechLocale,
    this.textScale,
    this.reduceMotion = false,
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

  /// Content and speech-recognition languages (spec §24). Null follows the
  /// interface language (speech: the content language).
  final String? contentLocale;
  final String? speechLocale;

  /// Text size multiplier on top of the system setting; null follows the
  /// system only.
  final double? textScale;

  /// Reduces animation even when the system setting does not.
  final bool reduceMotion;

  String get effectiveContentLocale => contentLocale ?? interfaceLocale;
  String get effectiveSpeechLocale => speechLocale ?? effectiveContentLocale;

  /// Nullable fields take a getter so they can be cleared.
  UserProfile copyWith({
    String? interfaceLocale,
    String? region,
    Profession? profession,
    ValueGetter<DateTime?>? examDate,
    int? dailyGoalMinutes,
    ThemeMode? themeMode,
    bool? notifyDailyCase,
    bool? notifyDailyEvidence,
    ValueGetter<DateTime?>? speechNoticeAcceptedAt,
    ValueGetter<String?>? contentLocale,
    ValueGetter<String?>? speechLocale,
    ValueGetter<double?>? textScale,
    bool? reduceMotion,
  }) => UserProfile(
    interfaceLocale: interfaceLocale ?? this.interfaceLocale,
    region: region ?? this.region,
    profession: profession ?? this.profession,
    learnerStatus: learnerStatus,
    objectives: objectives,
    examDate: examDate == null ? this.examDate : examDate(),
    dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    researchInterests: researchInterests,
    notifyDailyCase: notifyDailyCase ?? this.notifyDailyCase,
    notifyDailyEvidence: notifyDailyEvidence ?? this.notifyDailyEvidence,
    notifyTime: notifyTime,
    themeMode: themeMode ?? this.themeMode,
    onboardingCompletedAt: onboardingCompletedAt,
    speechNoticeAcceptedAt: speechNoticeAcceptedAt == null
        ? this.speechNoticeAcceptedAt
        : speechNoticeAcceptedAt(),
    contentLocale: contentLocale == null ? this.contentLocale : contentLocale(),
    speechLocale: speechLocale == null ? this.speechLocale : speechLocale(),
    textScale: textScale == null ? this.textScale : textScale(),
    reduceMotion: reduceMotion ?? this.reduceMotion,
  );
}
