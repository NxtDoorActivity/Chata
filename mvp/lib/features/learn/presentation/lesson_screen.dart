import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/learn_providers.dart';
import '../application/progress_repository.dart';
import '../domain/curriculum.dart';
import '../domain/recall_grading.dart';
import 'choice_exercise_view.dart';
import 'cloze_exercise_view.dart';
import 'matching_exercise_view.dart';
import 'recall_exercise_view.dart';
import 'sequence_exercise_view.dart';

class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lesson = ref.watch(lessonProvider(lessonId));
    return lesson.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l.errorGeneric)),
      ),
      data: (lesson) => lesson == null
          ? Scaffold(
              appBar: AppBar(),
              body: Center(child: Text(l.lessonNotFound)),
            )
          : _LessonPlayer(lesson: lesson),
    );
  }
}

enum _Phase { loading, intro, exercise, complete }

class _LessonPlayer extends ConsumerStatefulWidget {
  const _LessonPlayer({required this.lesson});

  final Lesson lesson;

  @override
  ConsumerState<_LessonPlayer> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends ConsumerState<_LessonPlayer> {
  _Phase _phase = _Phase.loading;
  int _index = 0;
  int _correct = 0;

  Lesson get lesson => widget.lesson;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final p = await ref.read(progressRepositoryProvider).lesson(lesson.id);
    if (!mounted) return;
    setState(() {
      if (p != null && !p.isComplete && p.nextExerciseIndex > 0) {
        _index = p.nextExerciseIndex.clamp(0, lesson.exercises.length - 1);
        _correct = p.correctCount;
        _phase = _Phase.exercise;
      } else {
        _phase = _Phase.intro;
      }
    });
  }

  Future<void> _begin() async {
    await ref.read(progressRepositoryProvider).restart(lesson.id);
    setState(() {
      _index = 0;
      _correct = 0;
      _phase = _Phase.exercise;
    });
  }

  Future<void> _answered(
    Exercise e,
    List<String> answer,
    bool correct, {
    double? score,
    AnswerInputMode? inputMode,
  }) async {
    await ref
        .read(progressRepositoryProvider)
        .recordAttempt(
          ExerciseAttempt(
            exerciseId: e.id,
            lessonId: lesson.id,
            objectiveIds: e.objectiveIds,
            correct: correct,
            answer: answer,
            answeredAt: ref.read(clockProvider)(),
            score: score,
            inputMode: inputMode,
          ),
          exerciseIndex: _index,
          exerciseCount: lesson.exercises.length,
        );
    ref.read(progressVersionProvider.notifier).bump();
    if (correct) _correct++;
  }

  void _next() {
    setState(() {
      if (_index + 1 >= lesson.exercises.length) {
        _phase = _Phase.complete;
      } else {
        _index++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final total = lesson.exercises.length;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.commonClose,
          icon: const Icon(Icons.close),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.learn),
        ),
        title: _phase == _Phase.exercise
            ? Text(
                l.exerciseCount(_index + 1, total),
                style: Theme.of(context).textTheme.labelLarge,
              )
            : null,
        bottom: _phase == _Phase.exercise
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(value: _index / total),
              )
            : null,
      ),
      body: SafeArea(
        child: ContentWidth(
          child: switch (_phase) {
            _Phase.loading => const Center(child: CircularProgressIndicator()),
            _Phase.intro => _Intro(lesson: lesson, onBegin: _begin),
            _Phase.exercise => switch (lesson.exercises[_index]) {
              final ChoiceExercise e => ChoiceExerciseView(
                key: ValueKey(e.id),
                exercise: e,
                isLast: _index + 1 == total,
                onAnswered: (answer, correct) =>
                    _answered(e, answer.toList()..sort(), correct),
                onNext: _next,
              ),
              final RecallExercise e => RecallExerciseView(
                key: ValueKey(e.id),
                exercise: e,
                isLast: _index + 1 == total,
                onAnswered: (answer, grade, mode) => _answered(
                  e,
                  [answer],
                  grade.outcome == AnswerOutcome.correct,
                  score: grade.score,
                  inputMode: mode,
                ),
                onNext: _next,
              ),
              final MatchingExercise e => MatchingExerciseView(
                key: ValueKey(e.id),
                exercise: e,
                isLast: _index + 1 == total,
                onAnswered: (answer, grade) => _answered(
                  e,
                  [
                    for (final p in e.pairs)
                      if (answer[p.id] case final a?) '${p.id}=$a',
                  ],
                  grade.outcome == AnswerOutcome.correct,
                  score: grade.score,
                ),
                onNext: _next,
              ),
              final SequenceExercise e => SequenceExerciseView(
                key: ValueKey(e.id),
                exercise: e,
                isLast: _index + 1 == total,
                onAnswered: (order, grade) => _answered(
                  e,
                  order,
                  grade.outcome == AnswerOutcome.correct,
                  score: grade.score,
                ),
                onNext: _next,
              ),
              final ClozeExercise e => ClozeExerciseView(
                key: ValueKey(e.id),
                exercise: e,
                isLast: _index + 1 == total,
                onAnswered: (answers, grade) => _answered(
                  e,
                  [
                    for (final MapEntry(:key, :value) in answers.entries)
                      '$key=$value',
                  ],
                  grade.outcome == AnswerOutcome.correct,
                  score: grade.score,
                ),
                onNext: _next,
              ),
            },
            _Phase.complete => _Complete(
              correct: _correct,
              total: total,
              onRestart: _begin,
            ),
          },
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.lesson, required this.onBegin});

  final Lesson lesson;
  final VoidCallback onBegin;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(
          '${lesson.unit} · ${lesson.chapter}',
          style: TextStyle(color: t.textSecondary),
        ),
        const SizedBox(height: 8),
        Text(lesson.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          l.minutesShort(lesson.estimatedMinutes),
          style: TextStyle(color: t.textSecondary),
        ),
        if (lesson.isDemo) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: StatusPill(l.demoContentLabel),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          lesson.introduction,
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
        SectionHeader(l.lessonObjectives),
        for (final o in lesson.objectives)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.flag_outlined, size: 20, color: t.selection),
                const SizedBox(width: 10),
                Expanded(child: Text(o.text)),
              ],
            ),
          ),
        const SizedBox(height: 24),
        FilledButton(onPressed: onBegin, child: Text(l.lessonBegin)),
      ],
    );
  }
}

class _Complete extends StatelessWidget {
  const _Complete({
    required this.correct,
    required this.total,
    required this.onRestart,
  });

  final int correct;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
      children: [
        Icon(Icons.check_circle_outline, size: 56, color: t.success),
        const SizedBox(height: 16),
        Text(
          l.lessonComplete,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          l.lessonScore(correct, total),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 16),
        Text(
          l.lessonMasteryNote,
          textAlign: TextAlign.center,
          style: TextStyle(color: t.textSecondary),
        ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.learn),
          child: Text(l.backToLearn),
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: onRestart, child: Text(l.restartLesson)),
      ],
    );
  }
}
