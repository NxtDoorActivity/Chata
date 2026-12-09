import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../exams/application/exam_providers.dart';
import '../../exams/presentation/exams_screen.dart' show reassessAfterDays;
import '../../learn/application/achievements.dart';
import '../../learn/application/learn_providers.dart';
import '../../learn/application/review_providers.dart';
import '../../learn/domain/engagement.dart';
import '../../learn/domain/spaced_repetition.dart';
import '../../simulator/application/simulator_providers.dart';

/// One in-app update. Updates are derived from the learner's own state
/// each time, so they are never stale and need no storage (DECISIONS
/// D-027).
sealed class InboxItem {
  const InboxItem();
}

class ReviewsDue extends InboxItem {
  const ReviewsDue(this.count);
  final int count;
}

class DailyCaseReady extends InboxItem {
  const DailyCaseReady(this.caseId, this.title);
  final String caseId;
  final String title;
}

class CaseInProgress extends InboxItem {
  const CaseInProgress(this.caseId, this.title);
  final String caseId;
  final String title;
}

class ExamInProgress extends InboxItem {
  const ExamInProgress(this.sessionId, this.answered, this.total);
  final String sessionId;
  final int answered;
  final int total;
}

class BaselineAvailable extends InboxItem {
  const BaselineAvailable({required this.reassess});

  /// A baseline was taken long enough ago to suggest a new one.
  final bool reassess;
}

class AchievementUnlocked extends InboxItem {
  const AchievementUnlocked(this.achievement, this.at);
  final Achievement achievement;
  final DateTime at;
}

/// How long a new achievement stays in the list.
const achievementNewsDays = 7;

final inboxProvider = FutureProvider<List<InboxItem>>((ref) async {
  final now = ref.watch(clockProvider)();
  final today = LocalDay.of(now);
  final items = <InboxItem>[];

  final unfinishedExam = <InboxItem>[];
  if (await ref.watch(examBlueprintProvider.future) case final b?) {
    if (await ref.watch(activeExamProvider(b.id).future) case final s?) {
      unfinishedExam.add(
        ExamInProgress(s.id, s.answeredCount, s.questionIds.length),
      );
    }
    if (b.baseline != null) {
      final baselines = [
        for (final e in await ref.watch(examHistoryProvider(b.id).future))
          if (e.session.isBaseline) e.session,
      ];
      if (baselines.isEmpty) {
        items.add(const BaselineAvailable(reassess: false));
      } else if (now.difference(baselines.first.submittedAt!).inDays >=
          reassessAfterDays) {
        items.add(const BaselineAvailable(reassess: true));
      }
    }
  }

  final due = (await ref.watch(reviewQueueProvider.future)).due.length;
  final daily = (await ref.watch(dailyItemsProvider.future)).clinicalCase;
  final inProgress = <InboxItem>[];
  if (daily != null) {
    final active = await ref.watch(activeCaseSessionProvider(daily.id).future);
    final doneToday = (await ref.watch(
      completedCasesProvider.future,
    )).any((s) => s.caseId == daily.id && LocalDay.of(s.completedAt!) == today);
    if (active != null) {
      inProgress.add(CaseInProgress(daily.id, daily.title));
    } else if (!doneToday) {
      items.insert(0, DailyCaseReady(daily.id, daily.title));
    }
  }

  final achievements = await ref.watch(achievementsProvider.future);
  final recent = [
    for (final MapEntry(key: a, value: at) in achievements.entries)
      if (now.difference(at).inDays < achievementNewsDays)
        AchievementUnlocked(a, at),
  ]..sort((a, b) => b.at.compareTo(a.at));

  return [
    if (due > 0) ReviewsDue(due),
    ...inProgress,
    ...unfinishedExam,
    ...items,
    ...recent,
  ];
});
