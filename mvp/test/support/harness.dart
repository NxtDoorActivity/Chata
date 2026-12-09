import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mvp_sports_medicine/app/mvp_app.dart';
import 'package:mvp_sports_medicine/core/speech/speech_service.dart';
import 'package:mvp_sports_medicine/core/time/clock.dart';
import 'package:mvp_sports_medicine/features/content/data/bundled_content.dart';
import 'package:mvp_sports_medicine/features/content/data/content_repository.dart';
import 'package:mvp_sports_medicine/features/content/domain/content.dart';
import 'package:mvp_sports_medicine/features/entitlement/data/entitlement_repository.dart';
import 'package:mvp_sports_medicine/features/entitlement/domain/entitlement.dart';
import 'package:mvp_sports_medicine/features/exams/application/exam_providers.dart';
import 'package:mvp_sports_medicine/features/learn/application/achievements.dart';
import 'package:mvp_sports_medicine/features/learn/application/progress_repository.dart';
import 'package:mvp_sports_medicine/features/learn/domain/curriculum.dart';
import 'package:mvp_sports_medicine/features/profile/data/personal_data.dart';
import 'package:mvp_sports_medicine/features/profile/data/profile_repository.dart';
import 'package:mvp_sports_medicine/features/simulator/application/simulator_providers.dart';
import 'package:mvp_sports_medicine/features/profile/domain/user_profile.dart';

import 'fake_speech.dart';

/// Fixed test time: Tuesday 8 December 2026, 09:30 local.
final testNow = DateTime(2026, 12, 8, 9, 30);

ContentPackage loadPackage(String asset) => ContentPackage.fromJson(
  jsonDecode(File(asset).readAsStringSync()) as Map<String, dynamic>,
);

UserProfile testProfile({
  Profession profession = Profession.athleticTraining,
  LearnerStatus status = LearnerStatus.undergraduate,
  String locale = 'en-US',
  DateTime? examDate,
}) => UserProfile(
  interfaceLocale: locale,
  region: 'US',
  profession: profession,
  learnerStatus: status,
  objectives: const {LearningObjectiveKind.certification},
  examDate: examDate,
  dailyGoalMinutes: 10,
  researchInterests: const {ResearchInterest.rehabilitation},
  notifyDailyCase: false,
  notifyDailyEvidence: false,
  notifyTime: '08:00',
  themeMode: ThemeMode.light,
  onboardingCompletedAt: testNow,
);

class Harness {
  Harness({UserProfile? profile, Entitlement? entitlement})
    : profiles = InMemoryProfileRepository(profile),
      entitlements = InMemoryEntitlementRepository(
        entitlement ?? Entitlement(trialStartedAt: testNow),
      );

  final content = InMemoryContentRepository();
  final InMemoryProfileRepository profiles;
  final InMemoryEntitlementRepository entitlements;
  final progress = InMemoryProgressRepository();
  final speech = FakeSpeechService();
  final achievements = InMemoryAchievementRepository();
  final cases = InMemoryCaseSessionRepository();
  final exams = InMemoryExamSessionRepository();
  late final personal = InMemoryPersonalDataRepository(
    progress: progress,
    achievements: achievements,
    cases: cases,
    exams: exams,
  );

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(400, 860),
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(() => testNow),
          contentRepositoryProvider.overrideWithValue(content),
          bundledPackagesProvider.overrideWithValue(
            () async => [for (final a in bundledPackageAssets) loadPackage(a)],
          ),
          profileRepositoryProvider.overrideWithValue(profiles),
          entitlementRepositoryProvider.overrideWithValue(entitlements),
          progressRepositoryProvider.overrideWithValue(progress),
          speechServiceProvider.overrideWithValue(speech),
          achievementRepositoryProvider.overrideWithValue(achievements),
          caseSessionRepositoryProvider.overrideWithValue(cases),
          examSessionRepositoryProvider.overrideWithValue(exams),
          personalDataRepositoryProvider.overrideWithValue(personal),
        ],
        child: const MvpApp(),
      ),
    );
    await settle(tester);
  }
}

Future<void> settle(WidgetTester tester) => tester.pumpAndSettle();

Future<void> tapText(WidgetTester tester, String text) async {
  await reveal(tester, text);
  await tester.ensureVisible(find.text(text).first);
  await tester.tap(find.text(text).first);
  await settle(tester);
}

/// Scrolls the visible list until [text] is built (lists build lazily).
Future<void> reveal(WidgetTester tester, String text) async {
  if (find.text(text).evaluate().isNotEmpty) return;
  await tester.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find.byType(Scrollable).hitTestable().first,
  );
}

Future<void> resumeAt(Harness h, String lessonId, int index, int count) =>
    h.progress.recordAttempt(
      ExerciseAttempt(
        exerciseId: 'seed',
        lessonId: lessonId,
        objectiveIds: const [],
        correct: true,
        answer: const [],
        answeredAt: testNow,
      ),
      exerciseIndex: index - 1,
      exerciseCount: count,
    );
