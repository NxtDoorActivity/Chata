import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/features/learn/domain/mastery.dart';
import 'package:mvp_sports_medicine/features/learn/domain/spaced_repetition.dart';

final day0 = LocalDay.of(DateTime(2026, 12, 8, 9, 30));

ReviewItem item({
  String id = 'ex.1',
  int streak = 2,
  int interval = 3,
  double ease = 2.5,
  int lapses = 0,
  LocalDay? due,
  List<double> scores = const [1],
  List<String> objectives = const ['lo.a'],
}) => ReviewItem(
  exerciseId: id,
  lessonId: 'lesson.1',
  objectiveIds: objectives,
  streak: streak,
  intervalDays: interval,
  ease: ease,
  lapses: lapses,
  dueOn: due ?? day0,
  lastReviewedOn: day0.addDays(-interval),
  recentScores: scores,
);

void main() {
  group('LocalDay', () {
    test('drops the time and formats as an ISO date', () {
      expect(day0.iso, '2026-12-08');
      expect(LocalDay.parse('2026-12-08'), day0);
      expect(day0.addDays(24).iso, '2027-01-01');
    });

    test('counts calendar days across daylight-saving changes', () {
      final march = LocalDay.of(DateTime(2027, 3, 1));
      expect(march.daysUntil(LocalDay.of(DateTime(2027, 4, 1))), 31);
      expect(day0.daysUntil(day0.addDays(-2)), -2);
    });
  });

  test('quality from score', () {
    expect(ReviewQuality.fromScore(1), ReviewQuality.good);
    expect(ReviewQuality.fromScore(0.75), ReviewQuality.hard);
    expect(ReviewQuality.fromScore(0.5), ReviewQuality.hard);
    expect(ReviewQuality.fromScore(0.25), ReviewQuality.again);
    expect(ReviewQuality.fromScore(0), ReviewQuality.again);
  });

  group('scheduler', () {
    ReviewItem start(double score) => SpacedRepetition.first(
      exerciseId: 'ex.1',
      lessonId: 'lesson.1',
      objectiveIds: const ['lo.a'],
      score: score,
      today: day0,
    );

    test('everything new comes back tomorrow', () {
      for (final s in [1.0, 0.5, 0.0]) {
        final i = start(s);
        expect(i.dueOn, day0.addDays(1));
        expect(i.intervalDays, 1);
      }
      expect(start(1).streak, 1);
      expect(start(0).streak, 0);
      expect(start(0).ease, 2.3);
    });

    test('good reviews on their due days grow 1, 3, then × ease', () {
      var i = start(1);
      final intervals = <int>[];
      var today = day0;
      for (var n = 0; n < 6; n++) {
        today = i.dueOn;
        i = SpacedRepetition.next(i, 1, today);
        intervals.add(i.intervalDays);
      }
      expect(intervals, [3, 8, 20, 50, 125, 180]);
      expect(i.streak, 7);
      expect(i.dueOn, today.addDays(180));
    });

    test('hard grows slowly and lowers ease', () {
      final i = SpacedRepetition.next(item(interval: 10), 0.6, day0);
      expect(i.intervalDays, 12);
      expect(i.ease, closeTo(2.35, 1e-9));
      final short = SpacedRepetition.next(item(interval: 1), 0.6, day0);
      expect(short.intervalDays, 2);
    });

    test('forgetting resets, counts a lapse and lowers ease', () {
      final i = SpacedRepetition.next(item(interval: 20), 0, day0);
      expect(i.streak, 0);
      expect(i.intervalDays, 1);
      expect(i.lapses, 1);
      expect(i.ease, closeTo(2.3, 1e-9));
      expect(i.dueOn, day0.addDays(1));
      // Not learned yet: no lapse.
      expect(SpacedRepetition.next(item(streak: 0), 0, day0).lapses, 0);
    });

    test('ease never falls below the floor', () {
      var i = item(ease: 1.35);
      i = SpacedRepetition.next(i, 0, day0);
      expect(i.ease, SpacedRepetition.minEase);
    });

    test('answering early never lengthens the interval', () {
      final due = day0.addDays(5);
      final i = SpacedRepetition.next(item(due: due, interval: 8), 1, day0);
      expect(i.dueOn, due);
      expect(i.intervalDays, 8);
      expect(i.streak, 2);
      expect(i.recentScores, [1, 1]);
    });

    test('failing early still resets', () {
      final i = SpacedRepetition.next(item(due: day0.addDays(5)), 0, day0);
      expect(i.dueOn, day0.addDays(1));
      expect(i.streak, 0);
    });

    test('keeps the three most recent scores', () {
      var i = item(scores: [1, 0.5, 0]);
      i = SpacedRepetition.next(i, 1, day0);
      expect(i.recentScores, [0.5, 0, 1]);
      expect(i.recentAccuracy, 0.5);
    });

    test('due queue: due only, most overdue first, then hardest', () {
      final items = [
        item(id: 'later', due: day0.addDays(1)),
        item(id: 'today-easy', due: day0, ease: 2.5),
        item(id: 'today-hard', due: day0, ease: 1.5),
        item(id: 'overdue', due: day0.addDays(-3)),
      ];
      expect(SpacedRepetition.dueQueue(items, day0).map((i) => i.exerciseId), [
        'overdue',
        'today-hard',
        'today-easy',
      ]);
      expect(SpacedRepetition.dueQueue(items, day0, limit: 1), hasLength(1));
    });
  });

  group('mastery', () {
    ObjectiveMastery m(List<ReviewItem> items, {int count = 2, LocalDay? on}) =>
        Mastery.of(
          objectiveId: 'lo.a',
          itemCount: count,
          items: items,
          today: on ?? day0,
        );
    final future = day0.addDays(1);

    test('case scores add to accuracy but never replace exercises', () {
      ObjectiveMastery withCases(List<ReviewItem> items, List<double> cases) =>
          Mastery.of(
            objectiveId: 'lo.a',
            itemCount: 2,
            items: items,
            today: day0,
            caseScores: cases,
          );
      final onlyCase = withCases([], [1]);
      expect(onlyCase.level, MasteryLevel.developing);
      expect(onlyCase.caseCount, 1);
      expect(onlyCase.attemptedCount, 0);

      final both = [
        item(id: 'a', due: future, scores: [1]),
        item(id: 'b', due: future, scores: [1]),
      ];
      expect(withCases(both, const []).level, MasteryLevel.strong);
      final weakCase = withCases(both, [0.2]);
      expect(weakCase.accuracy, closeTo(2.2 / 3, 1e-9));
      expect(weakCase.level, MasteryLevel.proficient);
    });

    test('unassessed without answers', () {
      expect(m([]).level, MasteryLevel.unassessed);
      expect(m([]).attemptedCount, 0);
    });

    test('developing until every exercise is answered', () {
      final r = m([item(due: future)]);
      expect(r.level, MasteryLevel.developing);
      expect(r.attemptedCount, 1);
      expect(r.itemCount, 2);
    });

    test('developing with low accuracy', () {
      final r = m([
        item(id: 'a', due: future, scores: [0.5]),
        item(id: 'b', due: future, scores: [0.5]),
      ]);
      expect(r.level, MasteryLevel.developing);
    });

    test('proficient after a first correct pass', () {
      final r = m([
        item(id: 'a', streak: 1, due: future),
        item(id: 'b', streak: 1, due: future, scores: [0.5]),
      ]);
      expect(r.accuracy, 0.75);
      expect(r.level, MasteryLevel.proficient);
    });

    test('strong once recalled on separate days', () {
      final r = m([
        item(id: 'a', streak: 2, due: future),
        item(id: 'b', streak: 2, due: future, scores: [1, 0.5, 1]),
      ]);
      expect(r.level, MasteryLevel.strong);
    });

    test('mastered when retained three weeks with high accuracy', () {
      final r = m([
        item(id: 'a', streak: 4, interval: 21, due: future),
        item(id: 'b', streak: 4, interval: 50, due: future),
      ]);
      expect(r.level, MasteryLevel.mastered);
      final notYet = m([
        item(id: 'a', streak: 4, interval: 20, due: future),
        item(id: 'b', streak: 4, interval: 50, due: future),
      ]);
      expect(notYet.level, MasteryLevel.strong);
    });

    test('long-overdue reviews lower the level one step', () {
      final items = [
        item(id: 'a', streak: 4, interval: 21, due: day0),
        item(id: 'b', streak: 4, interval: 21, due: day0),
      ];
      expect(m(items).level, MasteryLevel.mastered);
      expect(m(items, on: day0.addDays(21)).level, MasteryLevel.mastered);
      final late = m(items, on: day0.addDays(22));
      expect(late.level, MasteryLevel.strong);
      expect(late.decayed, isTrue);
    });

    test('decay never drops below developing', () {
      final r = m([item(due: day0)], count: 1, on: day0.addDays(30));
      expect(r.level, MasteryLevel.proficient);
      final low = m(
        [
          item(due: day0, scores: [0]),
        ],
        count: 1,
        on: day0.addDays(30),
      );
      expect(low.level, MasteryLevel.developing);
      expect(low.decayed, isFalse);
    });
  });
}
