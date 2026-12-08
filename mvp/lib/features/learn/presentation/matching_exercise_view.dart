import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/curriculum.dart';
import '../domain/exercise_grading.dart';
import 'exercise_frame.dart';

/// Matching: tap an answer, then tap the item it belongs to, or long-press
/// and drag the answer onto the item. Tapping a filled item returns its
/// answer to the tray. Both paths work without drag gestures (accessibility).
class MatchingExerciseView extends StatefulWidget {
  const MatchingExerciseView({
    super.key,
    required this.exercise,
    required this.isLast,
    required this.onAnswered,
    required this.onNext,
  });

  final MatchingExercise exercise;
  final bool isLast;
  final Future<void> Function(Map<String, String> answer, MatchGrade grade)
  onAnswered;
  final VoidCallback onNext;

  @override
  State<MatchingExerciseView> createState() => _MatchingExerciseViewState();
}

class _MatchingExerciseViewState extends State<MatchingExerciseView> {
  late final List<ChoiceOption> _answers = widget.exercise.answers;
  final _assigned = <String, String>{}; // pair id -> answer id
  String? _selected;
  MatchGrade? _grade;
  bool _saving = false;

  MatchingExercise get e => widget.exercise;
  bool get _checked => _grade != null;

  String _text(String answerId) =>
      _answers.firstWhere((a) => a.id == answerId).text;

  void _place(String pairId, String answerId) {
    setState(() {
      _assigned.removeWhere((_, a) => a == answerId);
      _assigned[pairId] = answerId;
      _selected = null;
    });
  }

  void _tapSlot(String pairId) {
    if (_checked) return;
    if (_selected case final a?) {
      _place(pairId, a);
    } else if (_assigned.containsKey(pairId)) {
      setState(() => _assigned.remove(pairId));
    }
  }

  Future<void> _check() async {
    final grade = e.grade(_assigned);
    setState(() => _saving = true);
    await widget.onAnswered(Map.of(_assigned), grade);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _grade = grade;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final tray = [
      for (final a in _answers)
        if (!_assigned.containsValue(a.id)) a,
    ];

    return ExerciseFrame(
      prompt: e.prompt,
      instruction: l.exerciseMatchInstruction,
      checked: _checked,
      canCheck: _assigned.length == e.pairs.length,
      saving: _saving,
      isLast: widget.isLast,
      onCheck: _check,
      onNext: widget.onNext,
      children: [
        for (final p in e.pairs) _slot(context, p),
        if (!_checked && tray.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            l.matchAnswersHeading,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: t.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final a in tray) _chip(context, a)],
          ),
        ],
        if (_grade case final g?)
          FeedbackCard(
            outcome: g.outcome,
            summary: l.itemsCorrect(g.correctPairIds.length, e.pairs.length),
            details: [
              if (g.outcome != AnswerOutcome.correct) ...[
                const SizedBox(height: 10),
                Text(
                  l.matchCorrectMatches,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                for (final p in e.pairs)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('${p.prompt} → ${p.answer}'),
                  ),
              ],
            ],
            explanation: e.explanation,
            misconceptions: g.misconceptions,
            clinicalApplication: e.clinicalApplication,
          ),
      ],
    );
  }

  Widget _chip(BuildContext context, ChoiceOption a) {
    final selected = _selected == a.id;
    final chip = ChoiceChip(
      label: Text(a.text),
      selected: selected,
      onSelected: (_) => setState(() => _selected = selected ? null : a.id),
    );
    return LongPressDraggable<String>(
      data: a.id,
      feedback: Material(
        color: Colors.transparent,
        child: Chip(label: Text(a.text)),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: chip),
      child: chip,
    );
  }

  Widget _slot(BuildContext context, MatchPair p) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final answerId = _assigned[p.id];
    final correct = _grade?.correctPairIds.contains(p.id);

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !_checked,
      onAcceptWithDetails: (d) => _place(p.id, d.data),
      builder: (context, candidates, _) {
        final hovering = candidates.isNotEmpty;
        final border = switch (correct) {
          true => t.success,
          false => t.error,
          null =>
            hovering || (_selected != null && answerId == null)
                ? t.selection
                : t.border,
        };
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: t.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: border, width: hovering ? 2 : 1),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _checked ? null : () => _tapSlot(p.id),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.prompt,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            answerId == null
                                ? (_selected == null
                                      ? l.matchEmptySlot
                                      : l.matchPlaceHere)
                                : _text(answerId),
                            style: TextStyle(
                              color: answerId == null ? t.textSecondary : null,
                            ),
                          ),
                        ),
                        if (correct != null) ResultMark(correct: correct),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
