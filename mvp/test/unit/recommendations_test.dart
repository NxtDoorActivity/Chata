import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/features/learn/domain/curriculum.dart';
import 'package:mvp_sports_medicine/features/learn/domain/mastery.dart';
import 'package:mvp_sports_medicine/features/learn/domain/recommendations.dart';
import 'package:mvp_sports_medicine/features/learn/domain/spaced_repetition.dart';

final today = LocalDay.of(DateTime(2026, 12, 9));

Lesson lesson(String id) => Lesson(
  id: id,
  subjectId: 's',
  unit: 'u',
  chapter: 'c',
  title: id,
  estimatedMinutes: 5,
  stage: LearningStage.learn,
  introduction: '',
  objectives: const [],
  exercises: const [],
  isDemo: true,
);

(LearningObjective, ObjectiveMastery) objective(
  String id,
  MasteryLevel level, {
  double accuracy = 0,
  int attempted = 1,
}) => (
  LearningObjective(id, 'Objective $id'),
  ObjectiveMastery(
    objectiveId: id,
    level: level,
    itemCount: 2,
    attemptedCount: attempted,
    accuracy: accuracy,
    decayed: false,
  ),
);

LessonState state(
  String id, {
  bool started = false,
  bool complete = false,
  DateTime? last,
  List<(LearningObjective, ObjectiveMastery)> objectives = const [],
}) => LessonState(
  lesson: lesson(id),
  started: started,
  complete: complete,
  lastActivity: last,
  objectives: objectives,
);

const student = LearnerContext(
  isStudent: true,
  preparingForExam: false,
  examDate: null,
);
const professional = LearnerContext(
  isStudent: false,
  preparingForExam: false,
  examDate: null,
);

List<String> describe(List<Recommendation> rs) => [
  for (final r in rs)
    switch (r.kind) {
      RecommendationKind.review => 'review ${r.dueCount}',
      RecommendationKind.strengthen => 'strengthen ${r.objective!.id}',
      RecommendationKind.continueLesson => 'continue ${r.lesson!.id}',
      RecommendationKind.startLesson => 'start ${r.lesson!.id}',
    },
];

void main() {
  final lessons = [
    state(
      'a',
      started: true,
      complete: true,
      objectives: [
        objective('a1', MasteryLevel.developing, accuracy: 0.2),
        objective('a2', MasteryLevel.proficient, accuracy: 0.8),
      ],
    ),
    state(
      'b',
      started: true,
      last: DateTime(2026, 12, 8),
      objectives: [
        objective('b1', MasteryLevel.developing, accuracy: 0.5),
        objective('b2', MasteryLevel.developing, accuracy: 0.4),
      ],
    ),
    state('c'),
    state('d'),
  ];

  test('a new learner is pointed at the first lesson', () {
    final r = Recommender.recommend(
      lessons: [state('a'), state('b')],
      dueReviews: 0,
      learner: student,
      today: today,
    );
    expect(describe(r), ['start a']);
  });

  test('students: weak topics, then continue, then reviews', () {
    final r = Recommender.recommend(
      lessons: lessons,
      dueReviews: 4,
      learner: student,
      today: today,
      limit: 10,
    );
    expect(describe(r), [
      'strengthen a1',
      'strengthen b2',
      'continue b',
      'review 4',
      'start c',
    ]);
  });

  test('professionals: reviews first, then continue, then weak topics', () {
    final r = Recommender.recommend(
      lessons: lessons,
      dueReviews: 4,
      learner: professional,
      today: today,
      limit: 10,
    );
    expect(describe(r), [
      'review 4',
      'continue b',
      'strengthen a1',
      'strengthen b2',
      'start c',
    ]);
  });

  test('an exam within 30 days moves weak topics and reviews forward', () {
    LearnerContext exam(int days) => LearnerContext(
      isStudent: false,
      preparingForExam: true,
      examDate: today.addDays(days),
    );
    final soon = Recommender.recommend(
      lessons: lessons,
      dueReviews: 4,
      learner: exam(10),
      today: today,
      limit: 10,
    );
    expect(describe(soon).take(3), [
      'review 4',
      'strengthen a1',
      'strengthen b2',
    ]);
    final later = Recommender.recommend(
      lessons: lessons,
      dueReviews: 4,
      learner: exam(60),
      today: today,
      limit: 10,
    );
    expect(describe(later)[1], 'continue b');
    expect(exam(10).daysToExam(today), 10);
    expect(exam(-1).daysToExam(today), isNull);
  });

  test('the exam date only counts when preparing for certification', () {
    final r = LearnerContext(
      isStudent: true,
      preparingForExam: false,
      examDate: today.addDays(5),
    );
    expect(r.daysToExam(today), isNull);
  });

  test('only weak, answered objectives are strengthened; at most two', () {
    final r = Recommender.recommend(
      lessons: [
        state(
          'x',
          started: true,
          complete: true,
          objectives: [
            objective('ok', MasteryLevel.developing, accuracy: 0.9),
            objective('new', MasteryLevel.unassessed, attempted: 0),
            objective('w1', MasteryLevel.developing, accuracy: 0.1),
            objective('w2', MasteryLevel.developing, accuracy: 0.3),
            objective('w3', MasteryLevel.developing, accuracy: 0.5),
          ],
        ),
      ],
      dueReviews: 0,
      learner: student,
      today: today,
      limit: 10,
    );
    expect(describe(r), ['strengthen w1', 'strengthen w2']);
  });

  test('continue picks the most recently active unfinished lesson', () {
    final r = Recommender.recommend(
      lessons: [
        state('old', started: true, last: DateTime(2026, 12, 1)),
        state('recent', started: true, last: DateTime(2026, 12, 8)),
      ],
      dueReviews: 0,
      learner: student,
      today: today,
    );
    expect(describe(r), ['continue recent']);
  });

  test('the limit caps the list', () {
    final r = Recommender.recommend(
      lessons: lessons,
      dueReviews: 4,
      learner: student,
      today: today,
    );
    expect(r, hasLength(3));
  });
}
