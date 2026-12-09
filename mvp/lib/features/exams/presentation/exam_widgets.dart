import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/exam_result.dart';
import 'exam_labels.dart';

/// A labelled score with a bar and the percentage in text, so the result
/// never depends on colour.
class ScoreRow extends StatelessWidget {
  const ScoreRow({
    super.key,
    required this.label,
    required this.score,
    this.trailing,
  });

  final String label;
  final GroupScore score;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final p = percent(score.fraction);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(label)),
              const SizedBox(width: 12),
              Text(
                l.examsResultPercent(p),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: score.fraction,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              color: t.selection,
              backgroundColor: t.border,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.examsResultScore(score.correct, score.total),
                  style: TextStyle(color: t.textSecondary, fontSize: 13),
                ),
              ),
              ?trailing,
            ],
          ),
        ],
      ),
    );
  }
}

/// Up, down or level, with the before and after percentages in text.
class ChangeLabel extends StatelessWidget {
  const ChangeLabel(this.before, this.after, {super.key});

  final double before;
  final double after;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final b = percent(before);
    final a = percent(after);
    final (icon, color) = a > b
        ? (Icons.trending_up, t.success)
        : a < b
        ? (Icons.trending_down, t.error)
        : (Icons.trending_flat, t.textSecondary);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text(l.examsChange(b, a), style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
