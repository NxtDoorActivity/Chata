import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mvp_sports_medicine/features/learn/domain/spaced_repetition.dart';

import '../support/harness.dart';

const _lesson = 'lesson.anatomy.shoulder.rotator_cuff';

/// A learned item due today (answered correctly yesterday).
ReviewItem dueToday(String exerciseId) => ReviewItem(
  exerciseId: exerciseId,
  lessonId: _lesson,
  objectiveIds: const ['lo.anatomy.rc.innervation'],
  streak: 1,
  intervalDays: 1,
  ease: 2.5,
  lapses: 0,
  dueOn: LocalDay.of(testNow),
  lastReviewedOn: LocalDay.of(testNow).addDays(-1),
  recentScores: const [1],
);

void main() {
  recommendationTests();

  testWidgets('due exercises are reviewed from the dashboard', (tester) async {
    final h = Harness(profile: testProfile());
    for (final id in [
      'ex.rc.infraspinatus_nerve',
      'ex.rc.recall_teres_minor_nerve',
    ]) {
      h.progress.reviews[id] = dueToday(id);
    }
    // Tall enough for the Today section to fit without scrolling.
    await h.pump(tester, size: const Size(400, 1600));

    await tapText(tester, '2 exercises due');
    expect(find.text('Review 1 of 2'), findsOneWidget);
    expect(find.text('The Rotator Cuff'), findsOneWidget);
    await tapText(tester, 'Suprascapular nerve');
    await tapText(tester, 'Check');
    await tapText(tester, 'Next');

    expect(find.text('Review 2 of 2'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'axillary');
    await tester.pump();
    await tapText(tester, 'Check');
    await tapText(tester, 'Finish');

    expect(find.text('Review complete'), findsOneWidget);
    expect(find.text('2 of 2 fully correct'), findsOneWidget);
    expect(find.text('Next review: December 11'), findsOneWidget);

    // The schedule moved on; lesson positions were not touched.
    for (final i in h.progress.reviews.values) {
      expect(i.intervalDays, 3);
      expect(i.streak, 2);
    }
    expect(await h.progress.lesson(_lesson), isNull);
    expect(h.progress.attempts, hasLength(2));

    await tapText(tester, 'Done');
    expect(find.text('2 exercises due'), findsNothing);
  });

  testWidgets('practice explains the review queue before anything is due', (
    tester,
  ) async {
    final h = Harness(profile: testProfile());
    await h.pump(tester);
    await tapText(tester, 'Practice');
    expect(
      find.textContaining('come back here, spaced over days and weeks'),
      findsOneWidget,
    );
  });

  testWidgets('a lesson answer feeds the review queue', (tester) async {
    final h = Harness(profile: testProfile());
    await h.pump(tester);
    await tapText(tester, 'Start');
    await tapText(tester, 'Begin');
    await tapText(tester, 'Supraspinatus');
    await tapText(tester, 'Check');
    final item = h.progress.reviews['ex.rc.supraspinatus_action']!;
    expect(item.dueOn, LocalDay.of(testNow).addDays(1));
    expect(item.objectiveIds, ['lo.anatomy.rc.actions']);
  });

  testWidgets('mastery is shown per learning objective', (tester) async {
    final h = Harness(profile: testProfile());
    for (final id in [
      'ex.rc.infraspinatus_nerve',
      'ex.rc.recall_teres_minor_nerve',
    ]) {
      h.progress.reviews[id] = dueToday(id).copyForTest();
    }
    await h.pump(tester);
    await tapText(tester, 'Profile');
    await tapText(tester, 'Mastery');

    expect(find.textContaining('not XP or time spent'), findsOneWidget);
    expect(find.text('Developing'), findsOneWidget);
    expect(find.text('2 of 3 exercises answered'), findsOneWidget);
    expect(find.text('Unassessed'), findsWidgets);
  });
}

extension on ReviewItem {
  /// Not yet due, so the dashboard stays quiet.
  ReviewItem copyForTest() => ReviewItem(
    exerciseId: exerciseId,
    lessonId: lessonId,
    objectiveIds: objectiveIds,
    streak: streak,
    intervalDays: intervalDays,
    ease: ease,
    lapses: lapses,
    dueOn: dueOn.addDays(1),
    lastReviewedOn: lastReviewedOn,
    recentScores: recentScores,
  );
}

void recommendationTests() {
  testWidgets('practice recommends the first lesson to a new learner', (
    tester,
  ) async {
    await Harness(profile: testProfile()).pump(tester);
    await tapText(tester, 'Practice');
    expect(find.text('Recommended for you'), findsOneWidget);
    expect(find.text('Next lesson in your curriculum'), findsOneWidget);
    expect(find.text('The Rotator Cuff'), findsOneWidget);
  });

  testWidgets('weak objectives are recommended, with the exam countdown', (
    tester,
  ) async {
    final h = Harness(
      profile: testProfile(examDate: testNow.add(const Duration(days: 20))),
    );
    for (final id in [
      'ex.rc.infraspinatus_nerve',
      'ex.rc.recall_teres_minor_nerve',
    ]) {
      h.progress.reviews[id] = ReviewItem(
        exerciseId: id,
        lessonId: _lesson,
        objectiveIds: const ['lo.anatomy.rc.innervation'],
        streak: 0,
        intervalDays: 1,
        ease: 2.3,
        lapses: 0,
        dueOn: LocalDay.of(testNow).addDays(1),
        lastReviewedOn: LocalDay.of(testNow),
        recentScores: const [0],
      );
    }
    await h.pump(tester);
    await tapText(tester, 'Practice');

    expect(
      find.text('Your exam is in 20 days. Weak topics and reviews come first.'),
      findsOneWidget,
    );
    expect(
      find.text('Identify the innervation of each rotator cuff muscle.'),
      findsOneWidget,
    );
    await tapText(
      tester,
      'Strengthen · The Rotator Cuff · recent answers were mostly incorrect',
    );
    expect(find.text('In this lesson'), findsOneWidget);
  });
}
