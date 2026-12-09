import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../core/time/clock.dart';
import '../../content/data/content_repository.dart';
import '../domain/curriculum.dart';
import '../../profile/domain/user_profile.dart';
import '../domain/mastery.dart';
import '../domain/recommendations.dart';
import '../domain/spaced_repetition.dart';
import 'learn_providers.dart';
import '../../exams/application/exam_providers.dart';
import '../../simulator/application/simulator_providers.dart';
import 'progress_repository.dart';

final todayProvider = Provider<LocalDay>(
  (ref) => LocalDay.of(ref.watch(clockProvider)()),
);

final reviewItemsProvider = FutureProvider<List<ReviewItem>>((ref) {
  ref.watch(progressVersionProvider);
  return ref.watch(progressRepositoryProvider).reviewItems();
});

/// Every installed lesson in the content language, whatever the profession,
/// so items learned before a profession change can still be reviewed.
final allLessonsProvider = FutureProvider<List<Lesson>>((ref) async {
  await ref.watch(bootstrapProvider.future);
  final repo = ref.watch(contentRepositoryProvider);
  final locale = ref.watch(contentLocaleProvider);
  return [
    for (final i in await repo.itemsOfType('lesson', locale: locale))
      Lesson.fromContent(i),
  ];
});

class ReviewEntry {
  const ReviewEntry(this.lesson, this.exercise, this.item);
  final Lesson lesson;
  final Exercise exercise;
  final ReviewItem item;
}

class ReviewQueue {
  const ReviewQueue({required this.due, required this.nextDue});

  /// Due exercises in review order (capped per session).
  final List<ReviewEntry> due;

  /// Earliest future due day when nothing is due now.
  final LocalDay? nextDue;
}

/// Due exercises that still exist in the installed content. Items whose
/// exercise was removed by a content update are skipped, not deleted.
final reviewQueueProvider = FutureProvider<ReviewQueue>((ref) async {
  final items = await ref.watch(reviewItemsProvider.future);
  final lessons = await ref.watch(allLessonsProvider.future);
  final today = ref.watch(todayProvider);
  final byExercise = {
    for (final l in lessons)
      for (final e in l.exercises) e.id: (l, e),
  };
  final known = items.where((i) => byExercise.containsKey(i.exerciseId));
  final due = [
    for (final i in SpacedRepetition.dueQueue(known, today))
      ReviewEntry(
        byExercise[i.exerciseId]!.$1,
        byExercise[i.exerciseId]!.$2,
        i,
      ),
  ];
  LocalDay? next;
  if (due.isEmpty) {
    for (final i in known) {
      if (next == null || next.isAfter(i.dueOn)) next = i.dueOn;
    }
  }
  return ReviewQueue(due: due, nextDue: next);
});

class LessonMastery {
  const LessonMastery(this.lesson, this.objectives);
  final Lesson lesson;
  final List<(LearningObjective, ObjectiveMastery)> objectives;
}

/// Mastery per learning objective for the current profession's lessons.
final masteryProvider = FutureProvider<List<LessonMastery>>((ref) async {
  final lessons = await ref.watch(lessonsProvider.future);
  final items = {
    for (final i in await ref.watch(reviewItemsProvider.future))
      i.exerciseId: i,
  };
  final today = ref.watch(todayProvider);
  final cases = await ref.watch(caseEvidenceProvider.future);
  final exams = await ref.watch(examEvidenceProvider.future);
  return [
    for (final lesson in lessons)
      LessonMastery(lesson, [
        for (final o in lesson.objectives)
          if (lesson.exercises.where((e) => e.objectiveIds.contains(o.id))
              case final exercises when exercises.isNotEmpty)
            (
              o,
              Mastery.of(
                objectiveId: o.id,
                itemCount: exercises.length,
                items: [for (final e in exercises) ?items[e.id]],
                today: today,
                caseScores: cases[o.id] ?? const [],
                examScores: exams[o.id] ?? const [],
              ),
            ),
      ]),
  ];
});

/// Study recommendations for Practice (spec §9, §23).
final recommendationsProvider = FutureProvider<List<Recommendation>>((
  ref,
) async {
  final mastery = await ref.watch(masteryProvider.future);
  final progress = {
    for (final p in await ref.watch(allProgressProvider.future)) p.lessonId: p,
  };
  final queue = await ref.watch(reviewQueueProvider.future);
  final profile = ref.watch(profileProvider).value;
  final exam = profile?.examDate;
  return Recommender.recommend(
    lessons: [
      for (final m in mastery)
        LessonState(
          lesson: m.lesson,
          started: progress.containsKey(m.lesson.id),
          complete: progress[m.lesson.id]?.isComplete ?? false,
          lastActivity: progress[m.lesson.id]?.updatedAt,
          objectives: m.objectives,
        ),
    ],
    dueReviews: queue.due.length,
    learner: LearnerContext(
      isStudent: profile?.learnerStatus.isStudent ?? true,
      preparingForExam:
          profile?.objectives.contains(LearningObjectiveKind.certification) ??
          false,
      examDate: exam == null ? null : LocalDay.of(exam),
    ),
    today: ref.watch(todayProvider),
    // One more than Practice shows, since due reviews have their own card.
    limit: 4,
  );
});
