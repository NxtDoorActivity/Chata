import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mvp_sports_medicine/features/exams/domain/exam_session.dart';
import 'package:mvp_sports_medicine/features/learn/application/progress_repository.dart';
import 'package:mvp_sports_medicine/features/learn/domain/engagement.dart';
import 'package:mvp_sports_medicine/features/learn/domain/spaced_repetition.dart';

import '../support/harness.dart';

Future<Harness> openSettings(WidgetTester tester, {Harness? harness}) async {
  final h = harness ?? Harness(profile: testProfile());
  await h.pump(tester);
  await tapText(tester, 'Profile');
  await tapText(tester, 'Language, accessibility, privacy, downloads and more');
  return h;
}

Future<void> scrollToTop(WidgetTester tester) async {
  await tester.fling(
    find.byType(Scrollable).first,
    const Offset(0, 3000),
    5000,
  );
  await settle(tester);
}

/// Opens a choice sheet by its title and picks [option].
Future<void> choose(WidgetTester tester, String title, String option) async {
  await tapText(tester, title);
  await tester.tap(find.text(option).last);
  await settle(tester);
}

void main() {
  testWidgets('content and speech languages are independent of the app', (
    tester,
  ) async {
    final h = await openSettings(tester);
    await choose(tester, 'Content language', 'Español (España)');
    await choose(tester, 'Speech recognition language', 'Français');

    final p = (await h.profiles.load())!;
    expect(p.interfaceLocale, 'en-US');
    expect(p.contentLocale, 'es-ES');
    expect(p.effectiveContentLocale, 'es-ES');
    expect(p.speechLocale, 'fr-FR');
    expect(find.text('Settings'), findsWidgets, reason: 'UI stays English');

    await scrollToTop(tester);
    await choose(tester, 'Content language', 'Same as app language');
    expect((await h.profiles.load())!.effectiveContentLocale, 'en-US');
  });

  testWidgets('region names follow the app language', (tester) async {
    final h = Harness(profile: testProfile(locale: 'es-419'));
    await h.pump(tester);
    await tapText(tester, 'Perfil');
    await tapText(
      tester,
      'Language, accessibility, privacy, downloads and more',
    );
    await reveal(tester, 'Estados Unidos');
    expect(find.text('Estados Unidos'), findsOneWidget);
  });

  testWidgets('text size and reduced motion apply across the app', (
    tester,
  ) async {
    final h = await openSettings(tester);
    await tapText(tester, '130%');
    await tapText(tester, 'Reduce motion');

    final p = (await h.profiles.load())!;
    expect(p.textScale, 1.3);
    expect(p.reduceMotion, true);
    final ctx = tester.element(find.text('Reduce motion'));
    expect(MediaQuery.textScalerOf(ctx).scale(10), closeTo(13, 0.01));
    expect(MediaQuery.disableAnimationsOf(ctx), true);

    await scrollToTop(tester);
    await reveal(tester, '130%');
    final system = find.widgetWithText(ChoiceChip, 'System');
    await tester.ensureVisible(system);
    await tester.tap(system);
    await settle(tester);
    expect((await h.profiles.load())!.textScale, isNull);
  });

  testWidgets('voice consent can be withdrawn', (tester) async {
    final h = Harness(
      profile: testProfile().copyWith(speechNoticeAcceptedAt: () => testNow),
    );
    await openSettings(tester, harness: h);
    await reveal(tester, 'Withdraw');
    expect(find.textContaining('You accepted the voice notice'), findsOne);
    await tapText(tester, 'Withdraw');
    expect((await h.profiles.load())!.speechNoticeAcceptedAt, isNull);
    expect(find.textContaining('Not accepted'), findsOneWidget);
  });

  testWidgets('learning data can be exported and deleted; access is kept', (
    tester,
  ) async {
    final h = Harness(profile: testProfile());
    await h.progress.recordAttempt(
      ExerciseAttempt(
        exerciseId: 'ex.rc.infraspinatus_nerve',
        lessonId: 'lesson.anatomy.shoulder.rotator_cuff',
        objectiveIds: const [],
        correct: true,
        answer: const ['a'],
        answeredAt: testNow,
      ),
      exerciseIndex: 0,
      exerciseCount: 5,
    );
    h.achievements.store[Achievement.firstAnswer] = testNow;
    await openSettings(tester, harness: h);

    await tapText(tester, 'Export my data');
    expect(find.text('Your data'), findsOneWidget);
    expect(find.textContaining('1 records'), findsOneWidget);
    await tapText(tester, 'Close');

    await tapText(tester, 'Delete my learning data');
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settle(tester);
    expect(find.text('Your learning data was deleted.'), findsOneWidget);
    expect(h.progress.attempts, isEmpty);
    expect(h.achievements.store, isEmpty);
    expect(await h.profiles.load(), isNotNull);
    expect(await h.entitlements.load(), isNotNull);
  });

  testWidgets('installed content is listed under downloads', (tester) async {
    await openSettings(tester);
    await reveal(tester, 'demo.boc_questions');
    expect(find.text('demo.boc_questions'), findsOneWidget);
    expect(find.text('config.exam_blueprints'), findsOneWidget);
  });

  testWidgets('the notification center lists what needs attention', (
    tester,
  ) async {
    final h = Harness(profile: testProfile());
    h.progress.reviews['ex.rc.infraspinatus_nerve'] = ReviewItem(
      exerciseId: 'ex.rc.infraspinatus_nerve',
      lessonId: 'lesson.anatomy.shoulder.rotator_cuff',
      objectiveIds: const [],
      streak: 1,
      intervalDays: 1,
      ease: 2.5,
      lapses: 0,
      dueOn: LocalDay.of(testNow),
      lastReviewedOn: LocalDay.of(testNow).addDays(-1),
      recentScores: const [1],
    );
    h.achievements.store[Achievement.firstAnswer] = testNow;
    await h.exams.save(
      ExamSession(
        id: 'open',
        blueprintId: 'blueprint.boc',
        spec: ExamSpec(
          kind: ExamKind.practice,
          mode: ExamMode.exam,
          formatId: 'quick',
          questionCount: 10,
        ),
        questionIds: ['examq.boc.demo.001', 'examq.boc.demo.002'],
        optionOrders: {
          'examq.boc.demo.001': ['a', 'b', 'c', 'd'],
          'examq.boc.demo.002': ['a', 'b', 'c', 'd'],
        },
        startedAt: _t,
        updatedAt: _t,
        answers: {'examq.boc.demo.001': 'a'},
      ),
    );
    await h.pump(tester);
    await tester.tap(find.byTooltip('Notifications'));
    await settle(tester);

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('1 exercise due'), findsOneWidget);
    expect(find.text('Exam in progress'), findsOneWidget);
    expect(find.textContaining('1 of 2 answered'), findsOneWidget);
    expect(find.text('Baseline assessment available'), findsOneWidget);
    expect(find.text('Achievement: First answer'), findsOneWidget);
    expect(find.text("Today's clinical case is ready."), findsOneWidget);

    await tapText(tester, 'Baseline assessment available');
    expect(find.text('BOC Certification Preparation'), findsOneWidget);
  });
}

final _t = DateTime(2026, 12, 8, 9);
