import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/exercise_grading.dart';

/// Prompt, instruction, exercise body and the Check / Next button shared by
/// the structured exercise types.
class ExerciseFrame extends StatelessWidget {
  const ExerciseFrame({
    super.key,
    required this.prompt,
    required this.instruction,
    required this.children,
    required this.checked,
    required this.canCheck,
    required this.saving,
    required this.isLast,
    required this.onCheck,
    required this.onNext,
  });

  final String prompt;
  final String instruction;
  final List<Widget> children;
  final bool checked;
  final bool canCheck;
  final bool saving;
  final bool isLast;
  final VoidCallback onCheck;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            children: [
              Text(
                prompt,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(height: 1.35),
              ),
              const SizedBox(height: 8),
              Text(instruction, style: TextStyle(color: t.textSecondary)),
              const SizedBox(height: 20),
              ...children,
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: saving
                  ? null
                  : checked
                  ? onNext
                  : canCheck
                  ? onCheck
                  : null,
              child: Text(
                !checked
                    ? l.check
                    : isLast
                    ? l.finish
                    : l.next,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Outcome header, details, explanation, misconceptions and clinical
/// application. Outcome is shown by icon and text, not colour alone.
class FeedbackCard extends StatelessWidget {
  const FeedbackCard({
    super.key,
    required this.outcome,
    required this.explanation,
    this.summary,
    this.details = const [],
    this.misconceptions = const [],
    this.clinicalApplication,
  });

  final AnswerOutcome outcome;
  final String? summary;
  final List<Widget> details;
  final String explanation;
  final List<String> misconceptions;
  final String? clinicalApplication;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final (color, icon, title) = switch (outcome) {
      AnswerOutcome.correct => (
        t.success,
        Icons.check_circle,
        l.feedbackCorrect,
      ),
      AnswerOutcome.partial => (t.warning, Icons.timelapse, l.feedbackPartial),
      AnswerOutcome.incorrect => (t.error, Icons.info, l.feedbackIncorrect),
    };

    Widget block(String heading, String body) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(height: 1.45)),
        ],
      ),
    );

    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    summary == null ? title : '$title · $summary',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            ...details,
            const SizedBox(height: 10),
            Text(explanation, style: const TextStyle(height: 1.45)),
            for (final m in misconceptions) block(l.feedbackMisconception, m),
            if (clinicalApplication case final app?)
              block(l.feedbackClinical, app),
          ],
        ),
      ),
    );
  }
}

/// A ✓ / ✗ mark with a text label for screen readers.
class ResultMark extends StatelessWidget {
  const ResultMark({super.key, required this.correct, this.size = 20});

  final bool correct;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return Icon(
      correct ? Icons.check_circle : Icons.cancel,
      size: size,
      color: correct ? t.success : t.error,
      semanticLabel: correct ? l.feedbackCorrect : l.feedbackIncorrect,
    );
  }
}
