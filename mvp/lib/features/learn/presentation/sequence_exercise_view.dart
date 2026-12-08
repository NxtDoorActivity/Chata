import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/curriculum.dart';
import '../domain/exercise_grading.dart';
import 'exercise_frame.dart';

/// Sequencing: drag items into order, or use the move buttons (which also
/// serve screen-reader and switch users).
class SequenceExerciseView extends StatefulWidget {
  const SequenceExerciseView({
    super.key,
    required this.exercise,
    required this.isLast,
    required this.onAnswered,
    required this.onNext,
  });

  final SequenceExercise exercise;
  final bool isLast;
  final Future<void> Function(List<String> order, SequenceGrade grade)
  onAnswered;
  final VoidCallback onNext;

  @override
  State<SequenceExerciseView> createState() => _SequenceExerciseViewState();
}

class _SequenceExerciseViewState extends State<SequenceExerciseView> {
  late final List<ChoiceOption> _order = widget.exercise.initialOrder;
  SequenceGrade? _grade;
  bool _saving = false;

  SequenceExercise get e => widget.exercise;
  bool get _checked => _grade != null;

  void _move(int from, int to) {
    if (_checked || to < 0 || to >= _order.length) return;
    setState(() => _order.insert(to, _order.removeAt(from)));
  }

  Future<void> _check() async {
    final ids = [for (final o in _order) o.id];
    final grade = e.grade(ids);
    setState(() => _saving = true);
    await widget.onAnswered(ids, grade);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _grade = grade;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final placed = _grade?.inPlace.where((x) => x).length;

    return ExerciseFrame(
      prompt: e.prompt,
      instruction: l.exerciseSequenceInstruction,
      checked: _checked,
      canCheck: true,
      saving: _saving,
      isLast: widget.isLast,
      onCheck: _check,
      onNext: widget.onNext,
      children: [
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: _order.length,
          onReorderItem: _move,
          itemBuilder: (context, i) => _row(context, i),
        ),
        if (_grade case final g?)
          FeedbackCard(
            outcome: g.outcome,
            summary: l.itemsInPlace(placed!, e.items.length),
            details: [
              if (g.outcome != AnswerOutcome.correct) ...[
                const SizedBox(height: 10),
                Text(
                  l.sequenceCorrectOrder,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                for (var i = 0; i < e.items.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('${i + 1}. ${e.items[i].text}'),
                  ),
              ],
            ],
            explanation: e.explanation,
            clinicalApplication: e.clinicalApplication,
          ),
      ],
    );
  }

  Widget _row(BuildContext context, int i) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final item = _order[i];
    final inPlace = _grade?.inPlace[i];

    final card = Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: switch (inPlace) {
            true => t.success,
            false => t.error,
            null => t.border,
          },
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '${i + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: t.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: Text(item.text, style: const TextStyle(fontSize: 16)),
            ),
            if (inPlace != null)
              Padding(
                padding: const EdgeInsets.all(10),
                child: ResultMark(correct: inPlace),
              )
            else ...[
              IconButton(
                tooltip: l.sequenceMoveUp,
                icon: const Icon(Icons.arrow_upward),
                onPressed: i == 0 ? null : () => _move(i, i - 1),
              ),
              IconButton(
                tooltip: l.sequenceMoveDown,
                icon: const Icon(Icons.arrow_downward),
                onPressed: i == _order.length - 1
                    ? null
                    : () => _move(i, i + 1),
              ),
              ReorderableDragStartListener(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(Icons.drag_handle, color: t.textSecondary),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Padding(
      key: ValueKey(item.id),
      padding: const EdgeInsets.only(bottom: 10),
      child: _checked
          ? card
          : ReorderableDelayedDragStartListener(index: i, child: card),
    );
  }
}
