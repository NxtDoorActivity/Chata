import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../content/data/content_repository.dart';
import '../../learn/application/learn_providers.dart';
import '../../learn/application/review_providers.dart';
import '../../learn/domain/curriculum.dart';
import '../domain/exam_blueprint.dart';

/// Names for the ids exam analytics group by.
class ExamLabels {
  const ExamLabels({
    required this.subjects,
    required this.objectives,
    required this.lessons,
  });

  final Map<String, String> subjects;
  final Map<String, String> objectives;
  final List<Lesson> lessons;

  String subject(String id) => subjects[id] ?? id;
  String objective(String id) => objectives[id] ?? id;

  /// Lessons that teach any of [objectiveIds], in curriculum order.
  List<Lesson> lessonsFor(Iterable<String> objectiveIds) => [
    for (final l in lessons)
      if (l.objectives.any((o) => objectiveIds.contains(o.id))) l,
  ];
}

final examLabelsProvider = FutureProvider<ExamLabels>((ref) async {
  await ref.watch(bootstrapProvider.future);
  final subjects = await ref
      .watch(contentRepositoryProvider)
      .itemsOfType('subject', locale: ref.watch(contentLocaleProvider));
  final lessons = await ref.watch(allLessonsProvider.future);
  return ExamLabels(
    subjects: {
      for (final s in subjects.map(Subject.fromContent)) s.id: s.title,
    },
    objectives: {
      for (final l in lessons)
        for (final o in l.objectives) o.id: o.text,
    },
    lessons: lessons,
  );
});

String formatLabel(AppLocalizations l, ExamFormat f) => switch (f.id) {
  'quick' => l.examsFormatQuick,
  'short' => l.examsFormatShort,
  'domain' => l.examsFormatDomain,
  'mixed' => l.examsFormatMixed,
  'full' => l.examsFormatFull,
  'testlets' => l.examsFormatTestlets,
  _ => l.examsFormatCustom,
};

String domainLabel(ExamBlueprint b, String id) {
  final d = b.domain(id);
  return d == null ? id : '${d.number}. ${d.title}';
}

String tagLabel(ExamBlueprint b, String kind, String id) =>
    b.tagLabels[kind]?[id] ?? id;

int percent(double fraction) => (fraction * 100).round();

/// `m:ss`, or `h:mm:ss` from an hour.
String clockTime(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}
