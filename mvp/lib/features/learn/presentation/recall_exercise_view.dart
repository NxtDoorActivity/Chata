import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/curriculum.dart';
import '../domain/recall_grading.dart';

/// Typed active recall (spec §17): no answer choices, no suggestions that
/// could reveal the answer, deterministic rubric grading.
class RecallExerciseView extends StatefulWidget {
  const RecallExerciseView({
    super.key,
    required this.exercise,
    required this.isLast,
    required this.onAnswered,
    required this.onNext,
  });

  final RecallExercise exercise;
  final bool isLast;
  final Future<void> Function(String answer, RecallGrade grade) onAnswered;
  final VoidCallback onNext;

  @override
  State<RecallExerciseView> createState() => _RecallExerciseViewState();
}

class _RecallExerciseViewState extends State<RecallExerciseView> {
  final _controller = TextEditingController();
  RecallGrade? _grade;
  bool _saving = false;

  RecallExercise get e => widget.exercise;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final answer = _controller.text.trim();
    if (answer.isEmpty || _grade != null || _saving) return;
    final grade = e.grade(answer);
    setState(() => _saving = true);
    await widget.onAnswered(answer, grade);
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
    final checked = _grade != null;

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
                l.exerciseRecallInstruction,
                style: TextStyle(color: t.textSecondary),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                enabled: !checked,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.none,
                textInputAction: TextInputAction.done,
                minLines: 1,
                maxLines: 3,
                onSubmitted: (_) => _check(),
                decoration: InputDecoration(
                  labelText: l.recallFieldLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_grade case final g?) _feedback(context, g),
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
                  : checked
                  ? widget.onNext
                  : _controller.text.trim().isEmpty
                  ? null
                  : _check,
              child: Text(
                !checked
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

  Widget _feedback(BuildContext context, RecallGrade g) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final (color, icon, title) = switch (g.outcome) {
      AnswerOutcome.correct => (
        t.success,
        Icons.check_circle,
        l.feedbackCorrect,
      ),
      AnswerOutcome.partial => (t.warning, Icons.timelapse, l.feedbackPartial),
      AnswerOutcome.incorrect => (t.error, Icons.info, l.feedbackIncorrect),
    };
    final multi = g.components.length > 1;
    final credited = g.components.where((c) => c.credited).length;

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

    final children = <Widget>[
      Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              multi
                  ? '$title · ${l.recallParts(credited, g.components.length)}'
                  : title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: color,
              ),
            ),
          ),
        ],
      ),
    ];

    if (multi) {
      children.add(const SizedBox(height: 8));
      for (final c in g.components) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(
                  c.credited ? Icons.check : Icons.close,
                  size: 18,
                  color: c.credited ? t.success : t.error,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(c.component.display)),
                Text(
                  c.credited ? l.recallPartFound : l.recallPartMissing,
                  style: TextStyle(color: t.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        );
      }
      if (g.distractorsHit.isNotEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              l.recallExtraPenalty,
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
          ),
        );
      }
    } else {
      final c = g.components.single;
      if (c.credited && c.spellingCorrected) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(l.recallSpelling(c.component.display)),
          ),
        );
      }
      if (!c.credited) {
        children.add(block(l.recallExpected, c.component.display));
        if (c.hedged) {
          children.add(
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l.recallHedged,
                style: TextStyle(color: t.textSecondary, fontSize: 13),
              ),
            ),
          );
        }
      }
      final others = c.component.accepted
          .where((a) => a.toLowerCase() != c.component.display.toLowerCase())
          .toList();
      if (others.isNotEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l.recallAlsoAccepted(others.join(', ')),
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
          ),
        );
      }
    }

    children
      ..add(const SizedBox(height: 10))
      ..add(Text(e.explanation, style: const TextStyle(height: 1.45)));
    for (final d in g.distractorsHit) {
      children.add(block(l.feedbackMisconception, d.feedback));
    }
    if (e.clinicalApplication case final app?) {
      children.add(block(l.feedbackClinical, app));
    }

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
          children: children,
        ),
      ),
    );
  }
}
