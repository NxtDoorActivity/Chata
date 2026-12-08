import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/curriculum.dart';

/// Multiple-choice and multiple-select exercise with explanatory feedback
/// (spec §14): why the answer is right, misconceptions for chosen wrong
/// options and the clinical application.
class ChoiceExerciseView extends StatefulWidget {
  const ChoiceExerciseView({
    super.key,
    required this.exercise,
    required this.isLast,
    required this.onAnswered,
    required this.onNext,
  });

  final ChoiceExercise exercise;
  final bool isLast;
  final Future<void> Function(Set<String> answer, bool correct) onAnswered;
  final VoidCallback onNext;

  @override
  State<ChoiceExerciseView> createState() => _ChoiceExerciseViewState();
}

class _ChoiceExerciseViewState extends State<ChoiceExerciseView> {
  final _selected = <String>{};
  bool? _correct;
  bool _saving = false;

  ChoiceExercise get e => widget.exercise;
  bool get _checked => _correct != null;

  void _toggle(String id) {
    if (_checked) return;
    setState(() {
      if (e.multiSelect) {
        _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
      } else {
        _selected
          ..clear()
          ..add(id);
      }
    });
  }

  Future<void> _check() async {
    final correct = e.isCorrect(_selected);
    setState(() => _saving = true);
    await widget.onAnswered(Set.of(_selected), correct);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _correct = correct;
    });
  }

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
                e.prompt,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(height: 1.35),
              ),
              const SizedBox(height: 8),
              Text(
                e.multiSelect ? l.exerciseSelectAll : l.exerciseSelectOne,
                style: TextStyle(color: t.textSecondary),
              ),
              const SizedBox(height: 20),
              for (final o in e.options) _option(context, o),
              if (_checked) _feedback(context),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving
                  ? null
                  : _checked
                  ? widget.onNext
                  : _selected.isEmpty
                  ? null
                  : _check,
              child: Text(
                !_checked
                    ? l.check
                    : widget.isLast
                    ? l.finish
                    : l.next,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _option(BuildContext context, ChoiceOption o) {
    final t = context.tokens;
    final selected = _selected.contains(o.id);
    final isAnswer = e.correctOptionIds.contains(o.id);

    // After checking, show the outcome with an icon as well as colour.
    Color border = selected ? t.selection : t.border;
    IconData? trailing;
    String? semantic;
    if (_checked) {
      if (isAnswer) {
        border = t.success;
        trailing = Icons.check_circle;
        semantic = AppLocalizations.of(context).feedbackCorrect;
      } else if (selected) {
        border = t.error;
        trailing = Icons.cancel;
        semantic = AppLocalizations.of(context).feedbackIncorrect;
      }
    }
    final leading = e.multiSelect
        ? (selected ? Icons.check_box : Icons.check_box_outline_blank)
        : (selected ? Icons.radio_button_checked : Icons.radio_button_off);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        button: !_checked,
        child: Material(
          color: selected ? t.selection.withValues(alpha: 0.08) : t.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: border,
              width: selected || _checked && isAnswer ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _checked ? null : () => _toggle(o.id),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    leading,
                    color: selected ? t.selection : t.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(o.text, style: const TextStyle(fontSize: 16)),
                  ),
                  if (trailing != null)
                    Icon(trailing, color: border, semanticLabel: semantic),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _feedback(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final correct = _correct!;
    final wrongPicks = _selected
        .where((id) => !e.correctOptionIds.contains(id))
        .map((id) => e.misconceptions[id])
        .whereType<String>()
        .toList();
    final answerText = e.options
        .where((o) => e.correctOptionIds.contains(o.id))
        .map((o) => o.text)
        .join('; ');

    Widget block(String title, String body) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(height: 1.45)),
        ],
      ),
    );

    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: correct ? t.success : t.error),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  correct ? Icons.check_circle : Icons.info,
                  color: correct ? t.success : t.error,
                ),
                const SizedBox(width: 8),
                Text(
                  correct ? l.feedbackCorrect : l.feedbackIncorrect,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: correct ? t.success : t.error,
                  ),
                ),
              ],
            ),
            if (!correct)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  l.feedbackCorrectAnswer(answerText),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            const SizedBox(height: 8),
            Text(e.explanation, style: const TextStyle(height: 1.45)),
            for (final m in wrongPicks) block(l.feedbackMisconception, m),
            if (e.clinicalApplication case final app?)
              block(l.feedbackClinical, app),
          ],
        ),
      ),
    );
  }
}
