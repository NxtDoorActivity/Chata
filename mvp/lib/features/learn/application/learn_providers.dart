import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../core/time/clock.dart';
import '../../content/data/content_repository.dart';
import '../../content/domain/content.dart';
import '../domain/curriculum.dart';
import 'progress_repository.dart';

/// Content language: the learner's choice, or the interface language
/// (spec §24).
final contentLocaleProvider = Provider<String>(
  (ref) =>
      ref.watch(profileProvider).value?.effectiveContentLocale ??
      ContentLocale.fallback,
);

/// Speech-recognition language: the learner's choice, or the content
/// language.
final speechLanguageProvider = Provider<String>(
  (ref) =>
      ref.watch(profileProvider).value?.effectiveSpeechLocale ??
      ContentLocale.fallback,
);

final currentProfessionProvider = Provider<Profession>(
  (ref) =>
      ref.watch(profileProvider).value?.profession ??
      Profession.athleticTraining,
);

/// Subjects of the current profession's curriculum, in curriculum order.
final subjectsProvider = FutureProvider<List<Subject>>((ref) async {
  await ref.watch(bootstrapProvider.future);
  final repo = ref.watch(contentRepositoryProvider);
  final locale = ref.watch(contentLocaleProvider);
  final profession = ref.watch(currentProfessionProvider);
  final curriculum = await repo.item(
    'curriculum.${profession.wire}',
    locale: locale,
  );
  if (curriculum == null) return const [];
  final subjects = {
    for (final i in await repo.itemsOfType('subject', locale: locale))
      i.payload['subjectId'] as String: Subject.fromContent(i),
  };
  return [
    for (final id in curriculum.payload['subjectIds'] as List) ?subjects[id],
  ];
});

/// The current profession's lessons in curriculum order: by subject order,
/// then unit, chapter and id.
final lessonsProvider = FutureProvider<List<Lesson>>((ref) async {
  await ref.watch(bootstrapProvider.future);
  final repo = ref.watch(contentRepositoryProvider);
  final locale = ref.watch(contentLocaleProvider);
  final profession = ref.watch(currentProfessionProvider);
  final subjectOrder = {
    for (final (i, s) in (await ref.watch(subjectsProvider.future)).indexed)
      s.id: i,
  };
  int rank(Lesson l) => subjectOrder[l.subjectId] ?? subjectOrder.length;
  return [
    for (final i in await repo.itemsOfType('lesson', locale: locale))
      if ((i.payload['professions'] as List).contains(profession.wire))
        Lesson.fromContent(i),
  ]..sort((a, b) {
    for (final c in [
      rank(a).compareTo(rank(b)),
      a.unit.compareTo(b.unit),
      a.chapter.compareTo(b.chapter),
      a.id.compareTo(b.id),
    ]) {
      if (c != 0) return c;
    }
    return 0;
  });
});

final lessonProvider = FutureProvider.family<Lesson?, String>((ref, id) async {
  await ref.watch(bootstrapProvider.future);
  final item = await ref
      .watch(contentRepositoryProvider)
      .item(id, locale: ref.watch(contentLocaleProvider));
  return item == null ? null : Lesson.fromContent(item);
});

final clinicalCaseIntroProvider =
    FutureProvider.family<ClinicalCaseIntro?, String>((ref, id) async {
      await ref.watch(bootstrapProvider.future);
      final item = await ref
          .watch(contentRepositoryProvider)
          .item(id, locale: ref.watch(contentLocaleProvider));
      return item == null ? null : ClinicalCaseIntro.fromContent(item);
    });

/// Bumped after progress is written so dependent views refresh.
final progressVersionProvider = NotifierProvider<ProgressVersion, int>(
  ProgressVersion.new,
);

class ProgressVersion extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final allProgressProvider = FutureProvider<List<LessonProgress>>((ref) {
  ref.watch(progressVersionProvider);
  return ref.watch(progressRepositoryProvider).all();
});

class ContinueLearning {
  const ContinueLearning({
    required this.lesson,
    required this.subject,
    required this.progress,
  });

  final Lesson lesson;
  final Subject? subject;
  final LessonProgress? progress;
}

/// The most recently touched unfinished lesson, else the first lesson not
/// yet completed, else the first lesson.
final continueLearningProvider = FutureProvider<ContinueLearning?>((ref) async {
  final lessons = await ref.watch(lessonsProvider.future);
  if (lessons.isEmpty) return null;
  final subjects = await ref.watch(subjectsProvider.future);
  final progress = {
    for (final p in await ref.watch(allProgressProvider.future)) p.lessonId: p,
  };
  final byId = {for (final l in lessons) l.id: l};
  Lesson? pick;
  for (final p in progress.values) {
    if (!p.isComplete && byId.containsKey(p.lessonId)) {
      pick = byId[p.lessonId];
      break;
    }
  }
  pick ??= lessons
      .where((l) => !(progress[l.id]?.isComplete ?? false))
      .firstOrNull;
  pick ??= lessons.first;
  return ContinueLearning(
    lesson: pick,
    subject: subjects.where((s) => s.id == pick!.subjectId).firstOrNull,
    progress: progress[pick.id],
  );
});

class DailyItems {
  const DailyItems({required this.clinicalCase, required this.evidence});
  final ClinicalCaseIntro? clinicalCase;
  final Lesson? evidence;
}

/// Picks today's case and evidence item from the schedule by local day.
final dailyItemsProvider = FutureProvider<DailyItems>((ref) async {
  await ref.watch(bootstrapProvider.future);
  final repo = ref.watch(contentRepositoryProvider);
  final locale = ref.watch(contentLocaleProvider);
  final schedule = await repo.item('daily.schedule', locale: locale);
  if (schedule == null) {
    return const DailyItems(clinicalCase: null, evidence: null);
  }
  final now = ref.watch(clockProvider)();
  final day = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(2026)).inDays;
  T? pick<T>(List ids) => ids.isEmpty ? null : ids[day % ids.length] as T;
  final caseId = pick<String>(schedule.payload['clinicalCaseIds'] as List);
  final evidenceId = pick<String>(
    schedule.payload['evidenceLessonIds'] as List,
  );
  return DailyItems(
    clinicalCase: caseId == null
        ? null
        : await ref.watch(clinicalCaseIntroProvider(caseId).future),
    evidence: evidenceId == null
        ? null
        : await ref.watch(lessonProvider(evidenceId).future),
  );
});
