import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/curriculum.dart';
import '../domain/exercise_grading.dart';
import 'exercise_frame.dart';

/// Fill in the blank: the passage shows numbered gaps and each gap has its
/// own text field. No suggestions that could reveal the answer.
class ClozeExerciseView extends StatefulWidget {
  const ClozeExerciseView({
    super.key,
    required this.exercise,
    required this.isLast,
    required this.onAnswered,
    required this.onNext,
  });

  final ClozeExercise exercise;
  final bool isLast;
  final Future<void> Function(Map<String, String> answers, ClozeGrade grade)
  onAnswered;
  final VoidCallback onNext;

  @override
  State<ClozeExerciseView> createState() => _ClozeExerciseViewState();
}

class _ClozeExerciseViewState extends State<ClozeExerciseView> {
  late final List<String> _blankIds = widget.exercise.blankOrder;
  late final Map<String, TextEditingController> _fields = {
    for (final id in _blankIds) id: TextEditingController(),
  };
  ClozeGrade? _grade;
  bool _saving = false;

  ClozeExercise get e => widget.exercise;
  bool get _checked => _grade != null;

  @override
  void initState() {
    super.initState();
    for (final c in _fields.values) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _check() async {
    final answers = {for (final id in _blankIds) id: _fields[id]!.text.trim()};
    final grade = e.grade(answers);
    setState(() => _saving = true);
    await widget.onAnswered(answers, grade);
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
    final number = {
      for (var i = 0; i < _blankIds.length; i++) _blankIds[i]: i + 1,
    };
    final credited = _grade?.blanks.values
        .where((g) => g.outcome == AnswerOutcome.correct)
        .length;

    final passage = Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 17, height: 1.6),
        children: [
          for (final s in e.segments)
            if (!s.isBlank)
              TextSpan(text: s.value)
            else
              TextSpan(
                text: _checked
                    ? '[${e.blanks[s.value]!.components.single.display}]'
                    : '(${number[s.value]}) ______',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _checked ? null : t.selection,
                ),
              ),
        ],
      ),
    );

    return ExerciseFrame(
      prompt: e.prompt,
      instruction: l.exerciseClozeInstruction,
      checked: _checked,
      canCheck: _fields.values.any((c) => c.text.trim().isNotEmpty),
      saving: _saving,
      isLast: widget.isLast,
      onCheck: _check,
      onNext: widget.onNext,
      children: [
        passage,
        const SizedBox(height: 20),
        for (final id in _blankIds)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _fields[id],
              enabled: !_checked,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: id == _blankIds.last
                  ? TextInputAction.done
                  : TextInputAction.next,
              decoration: InputDecoration(
                labelText: l.clozeBlankLabel(number[id]!),
                border: const OutlineInputBorder(),
                suffixIcon: _grade == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.all(12),
                        child: ResultMark(
                          correct:
                              _grade!.blanks[id]!.outcome ==
                              AnswerOutcome.correct,
                        ),
                      ),
              ),
            ),
          ),
        if (_grade case final g?)
          FeedbackCard(
            outcome: g.outcome,
            summary: _blankIds.length > 1
                ? l.itemsCorrect(credited!, _blankIds.length)
                : null,
            details: [
              for (final id in _blankIds)
                if (g.blanks[id]!.components.single case final c)
                  if (!c.credited)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        l.clozeExpected(number[id]!, c.component.display),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    )
                  else if (c.spellingCorrected)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(l.recallSpelling(c.component.display)),
                    ),
            ],
            explanation: e.explanation,
            misconceptions: [
              for (final id in _blankIds)
                for (final d in g.blanks[id]!.distractorsHit) d.feedback,
            ],
            clinicalApplication: e.clinicalApplication,
          ),
      ],
    );
  }
}
