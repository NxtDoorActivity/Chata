import 'curriculum.dart';
import 'mastery.dart';
import 'spaced_repetition.dart';

enum RecommendationKind {
  /// Spaced reviews are due.
  review,

  /// An objective the learner has answered but is struggling with.
  strengthen,

  /// A lesson started but not finished.
  continueLesson,

  /// The next lesson not yet started, in curriculum order.
  startLesson,
}

class Recommendation {
  const Recommendation._(
    this.kind, {
    required this.priority,
    this.lesson,
    this.objective,
    this.dueCount = 0,
  });

  final RecommendationKind kind;
  final Lesson? lesson;
  final LearningObjective? objective;
  final int dueCount;
  final int priority;
}

/// What the learner told us in onboarding that changes emphasis (spec §9,
/// §23): students lean towards lessons and weak topics, professionals
/// towards refreshers; an exam within [examSoonDays] moves weak topics and
/// reviews forward.
class LearnerContext {
  const LearnerContext({
    required this.isStudent,
    required this.preparingForExam,
    required this.examDate,
  });

  final bool isStudent;
  final bool preparingForExam;
  final LocalDay? examDate;

  int? daysToExam(LocalDay today) {
    final d = examDate;
    if (d == null || !preparingForExam) return null;
    final n = today.daysUntil(d);
    return n < 0 ? null : n;
  }
}

class LessonState {
  const LessonState({
    required this.lesson,
    required this.started,
    required this.complete,
    required this.objectives,
    this.lastActivity,
  });

  final Lesson lesson;
  final bool started;
  final bool complete;
  final DateTime? lastActivity;
  final List<(LearningObjective, ObjectiveMastery)> objectives;
}

/// Deterministic study recommendations. Rules (documented and tested):
///
/// * Review: when exercises are due. Priority 100 for professionals, 80 for
///   students.
/// * Strengthen: each objective answered at Developing level with recent
///   accuracy below 60%, weakest first, at most two. Priority 90 for
///   students, 70 for professionals.
/// * Continue: the most recently active unfinished lesson. Priority 85.
/// * Start: the first lesson in curriculum order not yet started. Priority
///   60 for students, 50 for professionals.
/// * Exam within 30 days (certification objective set): review and
///   strengthen +20.
///
/// Ties keep the order above. At most [limit] items are returned.
abstract final class Recommender {
  static const examSoonDays = 30;
  static const weakAccuracy = 0.6;
  static const maxStrengthen = 2;

  static List<Recommendation> recommend({
    required List<LessonState> lessons,
    required int dueReviews,
    required LearnerContext learner,
    required LocalDay today,
    int limit = 3,
  }) {
    final student = learner.isStudent;
    final daysToExam = learner.daysToExam(today);
    final examBoost = daysToExam != null && daysToExam <= examSoonDays ? 20 : 0;

    final out = <Recommendation>[];
    if (dueReviews > 0) {
      out.add(
        Recommendation._(
          RecommendationKind.review,
          priority: (student ? 80 : 100) + examBoost,
          dueCount: dueReviews,
        ),
      );
    }

    final weak = [
      for (final s in lessons)
        for (final (o, m) in s.objectives)
          if (m.level == MasteryLevel.developing &&
              m.attemptedCount > 0 &&
              m.accuracy < weakAccuracy)
            (s.lesson, o, m),
    ]..sort((a, b) => a.$3.accuracy.compareTo(b.$3.accuracy));
    for (final (lesson, o, _) in weak.take(maxStrengthen)) {
      out.add(
        Recommendation._(
          RecommendationKind.strengthen,
          priority: (student ? 90 : 70) + examBoost,
          lesson: lesson,
          objective: o,
        ),
      );
    }

    final unfinished = lessons.where((s) => s.started && !s.complete).toList()
      ..sort(
        (a, b) => (b.lastActivity ?? DateTime(0)).compareTo(
          a.lastActivity ?? DateTime(0),
        ),
      );
    if (unfinished.firstOrNull case final s?) {
      out.add(
        Recommendation._(
          RecommendationKind.continueLesson,
          priority: 85,
          lesson: s.lesson,
        ),
      );
    }

    if (lessons.where((s) => !s.started).firstOrNull case final s?) {
      out.add(
        Recommendation._(
          RecommendationKind.startLesson,
          priority: student ? 60 : 50,
          lesson: s.lesson,
        ),
      );
    }

    // Stable sort: equal priorities keep rule order.
    final indexed = out.indexed.toList()
      ..sort((a, b) {
        final byPriority = b.$2.priority.compareTo(a.$2.priority);
        return byPriority != 0 ? byPriority : a.$1.compareTo(b.$1);
      });
    return [for (final (_, r) in indexed.take(limit)) r];
  }
}
