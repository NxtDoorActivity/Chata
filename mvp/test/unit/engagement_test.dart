import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/features/learn/domain/curriculum.dart';
import 'package:mvp_sports_medicine/features/learn/domain/engagement.dart';
import 'package:mvp_sports_medicine/features/learn/domain/mastery.dart';
import 'package:mvp_sports_medicine/features/learn/domain/spaced_repetition.dart';

final today = LocalDay.of(DateTime(2026, 12, 9));

ActivityRecord answer(String id, int daysAgo, double score, {int hour = 9}) =>
    ActivityRecord(
      exerciseId: id,
      answeredAt: DateTime(2026, 12, 9 - daysAgo, hour),
      score: score,
    );

List<ActivityRecord> onDays(List<int> daysAgo) => [
  for (final d in daysAgo) answer('ex.$d', d, 1),
];

EngagementSnapshot snapshot({
  List<ActivityRecord> activity = const [],
  List<Lesson> lessons = const [],
  List<MasteryLevel> mastery = const [],
}) => EngagementSnapshot(
  activity: activity,
  lessons: lessons,
  masteryLevels: mastery,
  today: today,
);

Lesson lessonWith(List<String> exerciseIds) => Lesson(
  id: 'l',
  subjectId: 's',
  unit: 'u',
  chapter: 'c',
  title: 'L',
  estimatedMinutes: 5,
  stage: LearningStage.learn,
  introduction: '',
  objectives: const [],
  exercises: [
    for (final id in exerciseIds)
      ChoiceExercise(
        id: id,
        prompt: '',
        explanation: '',
        clinicalApplication: null,
        objectiveIds: const [],
        multiSelect: false,
        options: const [],
        correctOptionIds: const {},
        misconceptions: const {},
      ),
  ],
  isDemo: true,
);

void main() {
  group('XP', () {
    test('2 for practising plus up to 8 for the score', () {
      expect(Xp.total([answer('a', 0, 1)]), 10);
      expect(Xp.total([answer('a', 0, 0)]), 2);
      expect(Xp.total([answer('a', 0, 0.25)]), 4);
      expect(Xp.total([]), 0);
    });

    test('each exercise counts once a day, at its best answer', () {
      expect(
        Xp.total([
          answer('a', 0, 0, hour: 8),
          answer('a', 0, 1, hour: 9),
          answer('a', 0, 1, hour: 10),
        ]),
        10,
      );
      expect(Xp.total([answer('a', 1, 1), answer('a', 0, 1)]), 20);
      expect(Xp.total([answer('a', 0, 1), answer('b', 0, 1)]), 20);
    });
  });

  group('streaks', () {
    test('none without practice', () {
      final s = Streaks.of([], today);
      expect((s.current, s.longest), (0, 0));
    });

    test('consecutive days', () {
      final s = Streaks.of(onDays([2, 1, 0]), today);
      expect((s.current, s.longest), (3, 3));
    });

    test('one rest day keeps the streak; rest days are not counted', () {
      final s = Streaks.of(onDays([4, 2, 1]), today);
      expect((s.current, s.longest), (3, 3));
    });

    test('two rest days in a row start a new streak', () {
      final s = Streaks.of(onDays([6, 5, 4, 1, 0]), today);
      expect((s.current, s.longest), (2, 3));
    });

    test('the current streak is still open after one rest day', () {
      expect(Streaks.of(onDays([3, 2]), today).current, 2);
      expect(Streaks.of(onDays([4, 3]), today).current, 0);
      expect(Streaks.of(onDays([4, 3]), today).longest, 2);
    });

    test('several answers on one day count as one day', () {
      final s = Streaks.of([answer('a', 0, 1), answer('b', 0, 0)], today);
      expect(s.current, 1);
    });
  });

  group('achievements', () {
    test('nothing before the first answer', () {
      expect(Achievements.earned(snapshot()), isEmpty);
    });

    test('first answer, streaks and XP', () {
      expect(Achievements.earned(snapshot(activity: [answer('a', 0, 0)])), {
        Achievement.firstAnswer,
      });
      final week = Achievements.earned(
        snapshot(activity: onDays([12, 10, 8, 6, 4, 2, 0])),
      );
      expect(week, containsAll([Achievement.streak3, Achievement.streak7]));
      expect(week, isNot(contains(Achievement.streak30)));

      final lots = [for (var i = 0; i < 50; i++) answer('ex.$i', 0, 1)];
      expect(
        Achievements.earned(snapshot(activity: lots)),
        contains(Achievement.xp500),
      );
    });

    test('lesson complete when every exercise has been answered', () {
      final lesson = lessonWith(['a', 'b']);
      expect(
        Achievements.earned(
          snapshot(activity: [answer('a', 0, 1)], lessons: [lesson]),
        ),
        isNot(contains(Achievement.lessonComplete)),
      );
      expect(
        Achievements.earned(
          snapshot(
            activity: [answer('a', 0, 1), answer('b', 0, 0)],
            lessons: [lesson],
          ),
        ),
        contains(Achievement.lessonComplete),
      );
    });

    test('spaced practice counts later-day answers per exercise and day', () {
      final activity = [
        for (var i = 0; i < 10; i++) ...[
          answer('ex.$i', 3, 1),
          answer('ex.$i', 3, 1, hour: 15),
        ],
        for (var i = 0; i < 9; i++) answer('ex.$i', 0, 1),
      ];
      expect(
        Achievements.earned(snapshot(activity: activity)),
        isNot(contains(Achievement.spacedPractice)),
      );
      expect(
        Achievements.earned(
          snapshot(activity: [...activity, answer('ex.9', 1, 0)]),
        ),
        contains(Achievement.spacedPractice),
      );
    });

    test('mastery achievements follow demonstrated levels', () {
      final strong = Achievements.earned(
        snapshot(
          activity: [answer('a', 0, 1)],
          mastery: [MasteryLevel.proficient, MasteryLevel.strong],
        ),
      );
      expect(strong, contains(Achievement.objectiveStrong));
      expect(strong, isNot(contains(Achievement.objectiveMastered)));
      expect(
        Achievements.earned(
          snapshot(
            activity: [answer('a', 0, 1)],
            mastery: [MasteryLevel.mastered],
          ),
        ),
        containsAll([
          Achievement.objectiveStrong,
          Achievement.objectiveMastered,
        ]),
      );
    });

    test('every achievement is either engagement or performance', () {
      expect(
        Achievement.values.where(
          (a) => a.group == AchievementGroup.performance,
        ),
        hasLength(5),
      );
    });
  });

  group('clinical cases', () {
    ActivityRecord caseRun(
      int daysAgo,
      double score, {
      String id = 'case.a',
      bool flagged = false,
      int hour = 9,
    }) => ActivityRecord(
      exerciseId: id,
      answeredAt: DateTime(2026, 12, 9 - daysAgo, hour),
      score: score,
      kind: ActivityKind.clinicalCase,
      safetyFlagged: flagged,
    );

    test('a case earns 10 plus up to 30 XP, once per case per day', () {
      expect(Xp.total([caseRun(0, 1)]), 40);
      expect(Xp.total([caseRun(0, 0)]), 10);
      expect(Xp.total([caseRun(0, 0.5, hour: 8), caseRun(0, 1)]), 40);
      expect(Xp.total([caseRun(1, 1), caseRun(0, 1)]), 80);
      expect(
        Xp.total([caseRun(0, 1, id: 'case.a'), caseRun(0, 1, id: 'case.b')]),
        80,
      );
    });

    test('a case id never shares XP with an exercise of the same id', () {
      expect(Xp.total([caseRun(0, 1, id: 'x'), answer('x', 0, 1)]), 50);
    });

    test('cases count as practice days', () {
      final s = Streaks.of([answer('a', 2, 1), caseRun(1, 0.5)], today);
      expect(s.current, 2);
    });

    test('case achievements', () {
      expect(Achievements.earned(snapshot(activity: [caseRun(0, 0.5)])), {
        Achievement.firstCase,
      });
      expect(
        Achievements.earned(
          snapshot(activity: [caseRun(0, 0.9, flagged: true)]),
        ),
        isNot(contains(Achievement.safeCase)),
      );
      expect(
        Achievements.earned(snapshot(activity: [caseRun(0, 0.8)])),
        contains(Achievement.safeCase),
      );
    });
  });
}
