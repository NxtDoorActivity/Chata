import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learn/application/achievements.dart';
import '../../learn/application/learn_providers.dart';
import '../../learn/application/progress_repository.dart';
import '../../learn/application/review_providers.dart';
import '../../learn/domain/curriculum.dart';
import '../../learn/domain/spaced_repetition.dart';
import '../../learn/presentation/exercise_view.dart';

String formatDay(BuildContext context, LocalDay day) =>
    DateFormat.MMMMd(Localizations.localeOf(context).toString())
        .format(day.date);

/// A spaced-review session (spec §23): the exercises due today, taken from
/// any lesson. Answers update the schedule but not lesson positions.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  // The queue is fixed when the session starts, so answering an item does
  // not reorder the remaining ones.
  List<ReviewEntry>? _queue;
  int _index = 0;
  int _correct = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    ref.read(reviewQueueProvider.future).then((q) {
      if (mounted) setState(() => _queue = q.due);
    });
  }

  Future<void> _answered(
    Exercise e,
    List<String> answer,
    bool correct, {
    double? score,
    AnswerInputMode? inputMode,
  }) async {
    final entry = _queue![_index];
    await ref
        .read(progressRepositoryProvider)
        .recordReview(
          ExerciseAttempt(
            exerciseId: e.id,
            lessonId: entry.lesson.id,
            objectiveIds: e.objectiveIds,
            correct: correct,
            answer: answer,
            answeredAt: ref.read(clockProvider)(),
            score: score,
            inputMode: inputMode,
          ),
        );
    ref.read(progressVersionProvider.notifier).bump();
    await ref.read(achievementsProvider.notifier).sync();
    if (correct) _correct++;
  }

  void _next() => setState(() {
    if (_index + 1 >= _queue!.length) {
      _done = true;
    } else {
      _index++;
    }
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final queue = _queue;

    final Widget body;
    if (queue == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (queue.isEmpty || _done) {
      final next = ref.watch(reviewQueueProvider).value?.nextDue;
      body = Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              queue.isEmpty ? Icons.event_available : Icons.check_circle,
              size: 40,
              color: t.selection,
            ),
            const SizedBox(height: 16),
            Text(
              queue.isEmpty ? l.reviewNothingDue : l.reviewComplete,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (queue.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l.reviewSummary(_correct, queue.length)),
            ],
            if (next != null) ...[
              const SizedBox(height: 8),
              Text(
                l.reviewNextDue(formatDay(context, next)),
                style: TextStyle(color: t.textSecondary),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.pop(),
                child: Text(l.reviewDone),
              ),
            ),
          ],
        ),
      );
    } else {
      final entry = queue[_index];
      body = Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  entry.lesson.title,
                  style: TextStyle(color: t.textSecondary, fontSize: 13),
                ),
                if (entry.lesson.isDemo) StatusPill(l.demoContentLabel),
              ],
            ),
          ),
          Expanded(
            child: ExerciseView(
              exercise: entry.exercise,
              isLast: _index + 1 == queue.length,
              onAnswered: _answered,
              onNext: _next,
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          queue != null && queue.isNotEmpty && !_done
              ? l.reviewProgress(_index + 1, queue.length)
              : l.reviewTitle,
        ),
      ),
      body: SafeArea(child: ContentWidth(child: body)),
    );
  }
}
