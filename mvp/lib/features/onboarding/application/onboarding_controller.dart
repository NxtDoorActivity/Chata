import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../app/locales.dart';
import '../../learn/domain/curriculum.dart';
import '../../profile/domain/user_profile.dart';

/// Onboarding sequence from spec §8 (the splash screen and dashboard are
/// separate routes).
enum OnboardingStep {
  welcome,
  language,
  region,
  profession,
  status,
  objectives,
  examDate,
  dailyGoal,
  interests,
  notifications,
  trial,
}

const dailyGoalChoices = [5, 10, 15, 20, 30];

class OnboardingDraft {
  const OnboardingDraft({
    this.step = OnboardingStep.welcome,
    this.localeTag,
    this.region,
    this.profession,
    this.learnerStatus,
    this.objectives = const {},
    this.examDate,
    this.dailyGoalMinutes = 10,
    this.interests = const {},
    this.notifyDailyCase = false,
    this.notifyDailyEvidence = false,
    this.notifyTime = '08:00',
  });

  final OnboardingStep step;
  final String? localeTag;
  final String? region;
  final Profession? profession;
  final LearnerStatus? learnerStatus;
  final Set<LearningObjectiveKind> objectives;
  final DateTime? examDate;
  final int dailyGoalMinutes;
  final Set<ResearchInterest> interests;
  final bool notifyDailyCase;
  final bool notifyDailyEvidence;
  final String notifyTime;

  bool get canContinue => switch (step) {
    OnboardingStep.language => localeTag != null,
    OnboardingStep.region => region != null,
    OnboardingStep.profession => profession != null,
    OnboardingStep.status => learnerStatus != null,
    OnboardingStep.objectives => objectives.isNotEmpty,
    _ => true,
  };

  bool get isComplete =>
      localeTag != null &&
      region != null &&
      profession != null &&
      learnerStatus != null &&
      objectives.isNotEmpty;

  OnboardingDraft copyWith({
    OnboardingStep? step,
    String? localeTag,
    String? region,
    Profession? profession,
    LearnerStatus? learnerStatus,
    Set<LearningObjectiveKind>? objectives,
    DateTime? Function()? examDate,
    int? dailyGoalMinutes,
    Set<ResearchInterest>? interests,
    bool? notifyDailyCase,
    bool? notifyDailyEvidence,
    String? notifyTime,
  }) => OnboardingDraft(
    step: step ?? this.step,
    localeTag: localeTag ?? this.localeTag,
    region: region ?? this.region,
    profession: profession ?? this.profession,
    learnerStatus: learnerStatus ?? this.learnerStatus,
    objectives: objectives ?? this.objectives,
    examDate: examDate == null ? this.examDate : examDate(),
    dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    interests: interests ?? this.interests,
    notifyDailyCase: notifyDailyCase ?? this.notifyDailyCase,
    notifyDailyEvidence: notifyDailyEvidence ?? this.notifyDailyEvidence,
    notifyTime: notifyTime ?? this.notifyTime,
  );
}

class OnboardingController extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() => OnboardingDraft(
    localeTag: matchSupportedTag(PlatformDispatcher.instance.locale),
  );

  void update(OnboardingDraft Function(OnboardingDraft) change) =>
      state = change(state);

  void next() {
    if (!state.canContinue) return;
    final i = state.step.index;
    if (i < OnboardingStep.values.length - 1) {
      state = state.copyWith(step: OnboardingStep.values[i + 1]);
    }
  }

  void back() {
    final i = state.step.index;
    if (i > 0) state = state.copyWith(step: OnboardingStep.values[i - 1]);
  }

  /// Builds the profile once every required answer is present.
  UserProfile toProfile(DateTime now) {
    final d = state;
    if (!d.isComplete) {
      throw StateError('Onboarding is incomplete');
    }
    return UserProfile(
      interfaceLocale: d.localeTag!,
      region: d.region!,
      profession: d.profession!,
      learnerStatus: d.learnerStatus!,
      objectives: d.objectives,
      examDate: d.examDate,
      dailyGoalMinutes: d.dailyGoalMinutes,
      researchInterests: d.interests,
      notifyDailyCase: d.notifyDailyCase,
      notifyDailyEvidence: d.notifyDailyEvidence,
      notifyTime: d.notifyTime,
      themeMode: ThemeMode.system,
      onboardingCompletedAt: now,
    );
  }

  void reset() => state = build();
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingDraft>(
      OnboardingController.new,
    );
