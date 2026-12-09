import 'package:material_ui/material_ui.dart';

import '../application/progress_repository.dart';
import '../domain/curriculum.dart';
import '../domain/exercise_grading.dart';
import 'choice_exercise_view.dart';
import 'cloze_exercise_view.dart';
import 'matching_exercise_view.dart';
import 'recall_exercise_view.dart';
import 'sequence_exercise_view.dart';

/// Records one answer: the stored answer strings, whether it was fully
/// correct, the partial-credit score and how a free-text answer was given.
typedef AnswerRecorder = Future<void> Function(
  Exercise exercise,
  List<String> answer,
  bool correct, {
  double? score,
  AnswerInputMode? inputMode,
});

/// The player for any exercise kind, used by lessons and review sessions.
class ExerciseView extends StatelessWidget {
  const ExerciseView({
    super.key,
    required this.exercise,
    required this.isLast,
    required this.onAnswered,
    required this.onNext,
  });

  final Exercise exercise;
  final bool isLast;
  final AnswerRecorder onAnswered;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => switch (exercise) {
    final ChoiceExercise e => ChoiceExerciseView(
      key: ValueKey(e.id),
      exercise: e,
      isLast: isLast,
      onAnswered: (answer, correct) =>
          onAnswered(e, answer.toList()..sort(), correct),
      onNext: onNext,
    ),
    final RecallExercise e => RecallExerciseView(
      key: ValueKey(e.id),
      exercise: e,
      isLast: isLast,
      onAnswered: (answer, grade, mode) => onAnswered(
        e,
        [answer],
        grade.outcome == AnswerOutcome.correct,
        score: grade.score,
        inputMode: mode,
      ),
      onNext: onNext,
    ),
    final MatchingExercise e => MatchingExerciseView(
      key: ValueKey(e.id),
      exercise: e,
      isLast: isLast,
      onAnswered: (answer, grade) => onAnswered(
        e,
        [
          for (final p in e.pairs)
            if (answer[p.id] case final a?) '${p.id}=$a',
        ],
        grade.outcome == AnswerOutcome.correct,
        score: grade.score,
      ),
      onNext: onNext,
    ),
    final SequenceExercise e => SequenceExerciseView(
      key: ValueKey(e.id),
      exercise: e,
      isLast: isLast,
      onAnswered: (order, grade) => onAnswered(
        e,
        order,
        grade.outcome == AnswerOutcome.correct,
        score: grade.score,
      ),
      onNext: onNext,
    ),
    final ClozeExercise e => ClozeExerciseView(
      key: ValueKey(e.id),
      exercise: e,
      isLast: isLast,
      onAnswered: (answers, grade) => onAnswered(
        e,
        [for (final MapEntry(:key, :value) in answers.entries) '$key=$value'],
        grade.outcome == AnswerOutcome.correct,
        score: grade.score,
      ),
      onNext: onNext,
    ),
  };
}
