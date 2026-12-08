import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mvp_sports_medicine/features/entitlement/domain/entitlement.dart';
import 'package:mvp_sports_medicine/features/learn/application/progress_repository.dart';
import 'package:mvp_sports_medicine/features/learn/domain/curriculum.dart';
import 'package:mvp_sports_medicine/features/profile/domain/user_profile.dart';

import '../support/harness.dart';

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

void main() {
  testWidgets('new user completes onboarding and lands on the dashboard', (
    tester,
  ) async {
    final h = Harness(entitlement: const Entitlement());
    await h.pump(tester);

    expect(find.text('Welcome to MVP'), findsOneWidget);
    await tapText(tester, 'Get started');

    expect(find.text('Choose your language'), findsOneWidget);
    await tapText(tester, 'Continue');
    await tapText(tester, 'United States');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Athletic Training');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Undergraduate student');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Certification preparation');
    await tapText(tester, 'Continue');
    expect(find.text('When is your certification exam?'), findsOneWidget);
    await tapText(tester, 'Continue');
    await tapText(tester, 'Continue'); // daily goal default
    await tapText(tester, 'Continue'); // interests optional
    await tapText(tester, 'Continue'); // notifications opt-in
    expect(find.text('Your 14-day free trial'), findsOneWidget);
    await tapText(tester, 'Start free trial');

    expect(find.text('Continue learning'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    final saved = (await h.profiles.load())!;
    expect(saved.profession, Profession.athleticTraining);
    expect(saved.region, 'US');
    final e = await h.entitlements.load();
    expect(e.statusAt(testNow), AccessStatus.trialActive);
  });

  testWidgets(
    'dashboard stays minimal: continue learning and two daily items',
    (tester) async {
      await Harness(profile: testProfile()).pump(tester);

      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('The Rotator Cuff'), findsOneWidget);
      expect(find.text('DAILY CLINICAL CASE'), findsOneWidget);
      expect(find.text('DAILY EVIDENCE'), findsOneWidget);
      expect(
        find.text('Statistical vs. Clinical Significance'),
        findsOneWidget,
      );
      expect(find.textContaining('Demo content'), findsWidgets);
      expect(find.byType(NavigationBar), findsOneWidget);
      for (final tab in ['Learn', 'Practice', 'Exams', 'Research', 'Profile']) {
        expect(find.text(tab), findsOneWidget);
      }
    },
  );

  testWidgets('tabs show their sections', (tester) async {
    await Harness(profile: testProfile()).pump(tester);

    await tapText(tester, 'Exams');
    expect(find.text('BOC Certification Preparation'), findsOneWidget);
    expect(find.textContaining('pending verification'), findsOneWidget);
    await reveal(tester, 'Critical Incident Management');
    expect(find.text('Critical Incident Management'), findsOneWidget);

    await tapText(tester, 'Research');
    expect(find.text('No verified publications yet'), findsOneWidget);

    await tapText(tester, 'Practice');
    expect(find.text('Clinical simulator'), findsOneWidget);

    await tapText(tester, 'Profile');
    expect(find.text('Free trial · 14 days left'), findsOneWidget);
  });

  testWidgets('subject list follows the selected profession', (tester) async {
    final h = Harness(
      profile: testProfile(profession: Profession.physiotherapy),
    );
    await h.pump(tester);
    await tapText(tester, 'Browse all subjects');
    expect(find.text('Subjects'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Pelvic Health'), 200);
    expect(find.text('Pelvic Health'), findsOneWidget);
    expect(find.text('Taping, Bracing & Protective Equipment'), findsNothing);
  });

  testWidgets('a lesson records answers and explains the result', (
    tester,
  ) async {
    final h = Harness(profile: testProfile());
    await h.pump(tester);

    await tapText(tester, 'Start');
    expect(find.text('In this lesson'), findsOneWidget);
    await tapText(tester, 'Begin');

    expect(find.text('Exercise 1 of 7'), findsOneWidget);
    await tapText(tester, 'Infraspinatus');
    await tapText(tester, 'Check');
    expect(find.text('Not quite'), findsOneWidget);
    expect(find.text('Correct answer: Supraspinatus'), findsOneWidget);
    expect(find.text('Common misconception'), findsOneWidget);
    expect(find.text('Clinical application'), findsOneWidget);

    expect(h.progress.attempts, hasLength(1));
    expect(h.progress.attempts.single.correct, isFalse);
    expect(h.progress.attempts.single.objectiveIds, ['lo.anatomy.rc.actions']);

    await tapText(tester, 'Next');
    expect(find.text('Exercise 2 of 7'), findsOneWidget);
    await tapText(tester, 'Suprascapular nerve');
    await tapText(tester, 'Check');
    expect(find.text('Correct'), findsWidgets);
    expect(
      (await h.progress.lesson('lesson.anatomy.shoulder.rotator_cuff'))!
          .nextExerciseIndex,
      2,
    );
  });

  testWidgets('typed recall grades free text and records the score', (
    tester,
  ) async {
    final h = Harness(profile: testProfile());
    await h.progress.recordAttempt(
      ExerciseAttempt(
        exerciseId: 'ex.rc.subscapularis_insertion',
        lessonId: 'lesson.anatomy.shoulder.rotator_cuff',
        objectiveIds: const [],
        correct: true,
        answer: const [],
        answeredAt: testNow,
      ),
      exerciseIndex: 3,
      exerciseCount: 7,
    );
    await h.pump(tester);
    await tapText(tester, 'Resume');

    expect(find.text('Exercise 5 of 7'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'supraspinatis, infraspinatus, teres major',
    );
    await tester.pump();
    await tapText(tester, 'Check');
    expect(find.text('Partly correct · 2 of 4 parts'), findsOneWidget);
    expect(find.text('Missing'), findsNWidgets(2));
    expect(find.text('Incorrect extra items reduce the score.'), findsOne);
    expect(find.text('Common misconception'), findsOneWidget);
    final attempt = h.progress.attempts.last;
    expect(attempt.exerciseId, 'ex.rc.recall_four_muscles');
    expect(attempt.correct, isFalse);
    expect(attempt.answer, ['supraspinatis, infraspinatus, teres major']);
    expect(attempt.score, 0.25);

    await tapText(tester, 'Next');
    expect(find.text('Exercise 6 of 7'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'axilary');
    await tester.pump();
    await tapText(tester, 'Check');
    expect(find.text('Correct'), findsWidgets);
    expect(find.text('Accepted. Correct spelling: Axillary nerve'), findsOne);
    expect(h.progress.attempts.last.score, 1);
  });

  testWidgets('matching works by tapping and by dragging', (tester) async {
    final h = Harness(profile: testProfile());
    await resumeAt(h, 'lesson.biomechanics.levers', 4, 5);
    await h.pump(tester);
    await tapText(tester, 'Resume');
    expect(find.text('Exercise 5 of 5'), findsOneWidget);

    // Tap an answer, then the item.
    await tapText(tester, 'Load between axis and effort');
    await tapText(tester, 'Third-class lever');
    await tapText(tester, 'Effort between axis and load');
    await tapText(tester, 'Second-class lever');
    // Drag the last answer onto its item.
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Axis between effort and load')),
    );
    await tester.pump(const Duration(seconds: 1));
    await gesture.moveTo(tester.getCenter(find.text('First-class lever')));
    await tester.pump();
    await gesture.up();
    await settle(tester);

    await tapText(tester, 'Check');
    expect(find.text('Partly correct · 1 of 3 correct'), findsOneWidget);
    expect(find.text('Correct matches'), findsOneWidget);
    await reveal(tester, 'Clinical application');
    expect(find.text('Common misconception'), findsNWidgets(2));
    final a = h.progress.attempts.last;
    expect(a.exerciseId, 'ex.lever.match_arrangement');
    expect(a.answer, ['first=first', 'second=third', 'third=second']);
    expect(a.score, closeTo(1 / 3, 1e-9));
  });

  testWidgets('sequencing with the move buttons', (tester) async {
    final h = Harness(profile: testProfile());
    await resumeAt(h, 'lesson.pharmacology.nsaids', 4, 5);
    await h.pump(tester);
    await tapText(tester, 'Resume');
    expect(find.text('Exercise 5 of 5'), findsOneWidget);

    final e = loadPackage('assets/content/demo/demo_content_v1.json').items
        .where((i) => i.id == 'lesson.pharmacology.nsaids')
        .map(Lesson.fromContent)
        .single
        .exercises
        .whereType<SequenceExercise>()
        .single;
    final order = e.initialOrder.map((o) => o.id).toList();
    for (var target = 0; target < e.items.length; target++) {
      var at = order.indexOf(e.items[target].id);
      while (at > target) {
        await tester.ensureVisible(find.byTooltip('Move up').at(at));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Move up').at(at));
        await tester.pump();
        order.insert(at - 1, order.removeAt(at));
        at--;
      }
    }
    await tapText(tester, 'Check');
    expect(find.text('Correct · 3 of 3 in place'), findsOneWidget);
    expect(h.progress.attempts.last.answer, ['pla2', 'cox', 'synthases']);
    expect(h.progress.attempts.last.correct, isTrue);
    expect(find.text('Finish'), findsOneWidget);
  });

  testWidgets('fill in the blank grades each blank', (tester) async {
    final h = Harness(profile: testProfile());
    await resumeAt(h, 'lesson.research.statistical_vs_clinical', 3, 4);
    await h.pump(tester);
    await tapText(tester, 'Resume');
    expect(find.text('Exercise 4 of 4'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Blank 1'),
      'alternative',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Blank 2'), 'MCID');
    await tester.pump();
    await tapText(tester, 'Check');
    expect(find.text('Partly correct · 1 of 2 correct'), findsOneWidget);
    expect(find.text('Blank 1: null'), findsOneWidget);
    await reveal(tester, 'Common misconception');
    expect(find.text('Common misconception'), findsOneWidget);
    final a = h.progress.attempts.last;
    expect(a.answer, ['null=alternative', 'mcid=MCID']);
    expect(a.score, 0.5);
  });

  testWidgets('clinical case intro shows presenting information only', (
    tester,
  ) async {
    await Harness(profile: testProfile()).pump(tester);
    await tapText(tester, 'Shoulder pain in a volleyball athlete');
    expect(find.text('Fictional patient'), findsOneWidget);
    expect(find.text('Right shoulder pain'), findsOneWidget);
    await reveal(tester, 'Begin evaluation');
    final begin = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Begin evaluation'),
    );
    expect(begin.onPressed, isNull, reason: 'simulator not implemented yet');
  });

  testWidgets('expired trial shows the purchase screen and keeps data', (
    tester,
  ) async {
    final h = Harness(
      profile: testProfile(),
      entitlement: Entitlement(
        trialStartedAt: testNow.subtract(const Duration(days: 15)),
      ),
    );
    await h.pump(tester);
    expect(find.text('Your free trial has ended'), findsOneWidget);
    expect(
      find.textContaining('Everything you have done is saved'),
      findsOneWidget,
    );
    expect(await h.profiles.load(), isNotNull);
  });

  testWidgets('tablets use a navigation rail', (tester) async {
    await Harness(profile: testProfile())
        .pump(tester, size: const Size(1024, 768));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('dark mode and Spanish render', (tester) async {
    final p = testProfile(locale: 'es-419');
    final dark = UserProfile(
      interfaceLocale: p.interfaceLocale,
      region: p.region,
      profession: p.profession,
      learnerStatus: LearnerStatus.practicing,
      objectives: p.objectives,
      examDate: null,
      dailyGoalMinutes: 10,
      researchInterests: const {},
      notifyDailyCase: false,
      notifyDailyEvidence: false,
      notifyTime: '08:00',
      themeMode: ThemeMode.dark,
      onboardingCompletedAt: testNow,
    );
    await Harness(profile: dark).pump(tester);
    expect(find.text('Aprender'), findsOneWidget);
    expect(find.text('Buenos días'), findsOneWidget);
    final ctx = tester.element(find.text('Buenos días'));
    expect(Theme.of(ctx).brightness, Brightness.dark);
  });
}
