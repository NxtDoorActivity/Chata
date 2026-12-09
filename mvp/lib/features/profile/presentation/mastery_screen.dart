import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learn/application/review_providers.dart';
import '../../learn/domain/mastery.dart';

String masteryLabel(AppLocalizations l, MasteryLevel level) => switch (level) {
  MasteryLevel.unassessed => l.masteryUnassessed,
  MasteryLevel.developing => l.masteryDeveloping,
  MasteryLevel.proficient => l.masteryProficient,
  MasteryLevel.strong => l.masteryStrong,
  MasteryLevel.mastered => l.masteryMastered,
};

/// Mastery by learning objective (spec §23, §27). Shows demonstrated
/// performance only; engagement metrics live elsewhere.
class MasteryScreen extends ConsumerWidget {
  const MasteryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final mastery = ref.watch(masteryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.masteryTitle)),
      body: ContentWidth(
        child: mastery.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l.errorGeneric)),
          data: (lessons) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                l.masteryIntro,
                style: TextStyle(color: t.textSecondary, height: 1.45),
              ),
              if (lessons.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(l.masteryEmpty),
                ),
              for (final lm in lessons)
                if (lm.objectives.isNotEmpty) ...[
                  SectionHeader(lm.lesson.title),
                  for (final (objective, m) in lm.objectives)
                    _ObjectiveRow(text: objective.text, mastery: m),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ObjectiveRow extends StatelessWidget {
  const _ObjectiveRow({required this.text, required this.mastery});

  final String text;
  final ObjectiveMastery mastery;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final label = masteryLabel(l, mastery.level);
    final details = [
      l.masteryAnswered(mastery.attemptedCount, mastery.itemCount),
      if (mastery.caseCount > 0) l.masteryCases(mastery.caseCount),
      if (mastery.examCount > 0) l.masteryExams(mastery.examCount),
      if (mastery.decayed) l.masteryOverdue,
    ].join(' · ');

    return Semantics(
      label: '$text. $label. $details',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: const TextStyle(height: 1.35)),
                  const SizedBox(height: 4),
                  Text(
                    details,
                    style: TextStyle(color: t.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _LevelDots(level: mastery.level),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Four dots filled up to the level: position, not colour, carries meaning.
class _LevelDots extends StatelessWidget {
  const _LevelDots({required this.level});

  final MasteryLevel level;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i < MasteryLevel.values.length; i++)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Icon(
              i <= level.index ? Icons.circle : Icons.circle_outlined,
              size: 12,
              color: i <= level.index ? t.selection : t.textSecondary,
            ),
          ),
      ],
    );
  }
}
