import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_state.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../content/data/content_repository.dart';
import '../../learn/application/learn_providers.dart';
import '../domain/exam_blueprint.dart';

final examBlueprintProvider = FutureProvider<ExamBlueprint?>((ref) async {
  await ref.watch(bootstrapProvider.future);
  final profession = ref.watch(currentProfessionProvider);
  final items = await ref
      .watch(contentRepositoryProvider)
      .itemsOfType('examBlueprint', locale: ref.watch(contentLocaleProvider));
  return items
      .map(ExamBlueprint.fromContent)
      .where((b) => b.profession == profession)
      .firstOrNull;
});

class ExamsScreen extends ConsumerWidget {
  const ExamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final blueprint = ref.watch(examBlueprintProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.navExams)),
      body: ContentWidth(
        child: blueprint.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l.errorGeneric)),
          data: (b) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: b == null
                ? [
                    EmptyState(
                      icon: Icons.assignment_outlined,
                      title: l.inDevelopment,
                      message: l.examsNoBlueprint,
                    ),
                  ]
                : _content(context, b),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, ExamBlueprint b) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return [
      Text(b.name, style: Theme.of(context).textTheme.headlineSmall),
      if (!b.verified) ...[
        const SizedBox(height: 12),
        StatusPill(l.examsBlueprintPending),
      ],
      if (b.baseline case final base?) ...[
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Icon(Icons.flag_outlined, color: t.selection),
            title: Text(l.examsBaselineTitle),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.examsBaselineBody(base.questionCount, base.perDomain)),
                  const SizedBox(height: 8),
                  StatusPill(l.inDevelopment, icon: Icons.construction),
                ],
              ),
            ),
          ),
        ),
      ],
      if (b.domains.isNotEmpty) ...[
        SectionHeader(l.examsDomains),
        for (final d in b.domains)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: 16,
              backgroundColor: t.selection.withValues(alpha: 0.12),
              child: Text('${d.number}', style: TextStyle(color: t.selection)),
            ),
            title: Text(d.title),
          ),
      ],
      SectionHeader(l.examsPracticeFormats),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final f in b.formats)
            Chip(label: Text(l.examsFormatQuestions(f.questionCount))),
        ],
      ),
      const SizedBox(height: 24),
      Text(
        l.examsDisclaimer,
        style: TextStyle(color: t.textSecondary, fontSize: 13),
      ),
    ];
  }
}
