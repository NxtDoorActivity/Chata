import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/learn_providers.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final subjects = ref.watch(subjectsProvider);
    final lessons = ref.watch(lessonsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l.subjectsTitle)),
      body: subjects.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.errorGeneric)),
        data: (list) => ContentWidth(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            itemCount: list.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, i) {
              final s = list[i];
              final count = lessons.where((x) => x.subjectId == s.id).length;
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                title: Text(s.title),
                subtitle: Text(
                  l.subjectLessons(count),
                  style: TextStyle(color: context.tokens.textSecondary),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(Routes.subject(s.id)),
              );
            },
          ),
        ),
      ),
    );
  }
}

class SubjectDetailScreen extends ConsumerWidget {
  const SubjectDetailScreen({super.key, required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final subject = ref
        .watch(subjectsProvider)
        .value
        ?.where((s) => s.id == subjectId)
        .firstOrNull;
    final lessons = (ref.watch(lessonsProvider).value ?? const [])
        .where((x) => x.subjectId == subjectId)
        .toList();
    final progress = {
      for (final p in ref.watch(allProgressProvider).value ?? const [])
        p.lessonId: p,
    };

    return Scaffold(
      appBar: AppBar(title: Text(subject?.title ?? '')),
      body: ContentWidth(
        child: lessons.isEmpty
            ? EmptyState(
                icon: Icons.construction_outlined,
                title: l.inDevelopment,
                message: l.subjectLessons(0),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  for (final lesson in lessons)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          title: Text(lesson.title),
                          subtitle: Text(
                            '${lesson.unit} · ${lesson.chapter} · '
                            '${l.minutesShort(lesson.estimatedMinutes)}',
                          ),
                          trailing: Icon(
                            progress[lesson.id]?.isComplete ?? false
                                ? Icons.check_circle
                                : Icons.play_circle_outline,
                            color: context.tokens.selection,
                            semanticLabel:
                                progress[lesson.id]?.isComplete ?? false
                                ? l.lessonComplete
                                : l.start,
                          ),
                          onTap: () => context.push(Routes.lesson(lesson.id)),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
