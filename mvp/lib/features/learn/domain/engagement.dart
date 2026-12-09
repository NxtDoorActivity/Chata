import 'dart:math' as math;

import 'curriculum.dart';
import 'mastery.dart';
import 'spaced_repetition.dart';

/// One answer, as engagement rules need it.
class ActivityRecord {
  const ActivityRecord({
    required this.exerciseId,
    required this.answeredAt,
    required this.score,
  });

  final String exerciseId;
  final DateTime answeredAt;
  final double score;

  LocalDay get day => LocalDay.of(answeredAt.toLocal());
}

/// XP measures activity, never clinical proficiency (spec §15). Rules:
///
/// * Each exercise earns XP at most once per day, so re-running a lesson
///   does not farm XP.
/// * That day's best answer earns 2 XP for practising plus up to 8 XP in
///   proportion to its score (10 for a fully correct answer).
/// * XP is never taken away.
abstract final class Xp {
  static const perAnswer = 2;
  static const perFullScore = 8;

  static int total(Iterable<ActivityRecord> activity) {
    final best = <(String, String), double>{};
    for (final a in activity) {
      final key = (a.exerciseId, a.day.iso);
      best[key] = math.max(best[key] ?? 0, a.score);
    }
    return best.values.fold(
      0,
      (sum, s) => sum + perAnswer + (perFullScore * s.clamp(0, 1)).round(),
    );
  }
}

class Streak {
  const Streak({required this.current, required this.longest});

  /// Practice days in the run that is still open (0 if it has ended).
  final int current;
  final int longest;
}

/// Streaks count practice days. One rest day between practice days does
/// not break a streak, so a break is not punished (spec §15); the rest day
/// itself is not counted.
abstract final class Streaks {
  static const maxGapDays = 2;

  static Streak of(Iterable<ActivityRecord> activity, LocalDay today) {
    final days = {for (final a in activity) a.day.iso}.toList()..sort();
    if (days.isEmpty) return const Streak(current: 0, longest: 0);
    var run = 1, longest = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = LocalDay.parse(days[i - 1])
          .daysUntil(LocalDay.parse(days[i]));
      run = gap <= maxGapDays ? run + 1 : 1;
      longest = math.max(longest, run);
    }
    final sinceLast = LocalDay.parse(days.last).daysUntil(today);
    return Streak(current: sinceLast <= maxGapDays ? run : 0, longest: longest);
  }
}

/// Achievements are either engagement (activity) or performance
/// (demonstrated learning); the profile shows them apart (spec §27).
enum AchievementGroup { engagement, performance }

enum Achievement {
  firstAnswer(AchievementGroup.engagement),
  streak3(AchievementGroup.engagement),
  streak7(AchievementGroup.engagement),
  streak30(AchievementGroup.engagement),
  xp500(AchievementGroup.engagement),
  lessonComplete(AchievementGroup.performance),
  spacedPractice(AchievementGroup.performance),
  objectiveStrong(AchievementGroup.performance),
  objectiveMastered(AchievementGroup.performance);

  const Achievement(this.group);
  final AchievementGroup group;
}

/// Everything achievement rules look at.
class EngagementSnapshot {
  const EngagementSnapshot({
    required this.activity,
    required this.lessons,
    required this.masteryLevels,
    required this.today,
  });

  final List<ActivityRecord> activity;
  final List<Lesson> lessons;
  final List<MasteryLevel> masteryLevels;
  final LocalDay today;
}

/// Conditions for each achievement. Once unlocked, an achievement is kept
/// even if the condition later stops holding (e.g. mastery decays).
abstract final class Achievements {
  static const spacedPracticeCount = 10;

  static Set<Achievement> earned(EngagementSnapshot s) {
    final streak = Streaks.of(s.activity, s.today);
    final answered = {for (final a in s.activity) a.exerciseId};

    // Answers given on a later day than the exercise was first answered.
    final firstDay = <String, String>{};
    for (final a in [
      ...s.activity,
    ]..sort((x, y) => x.answeredAt.compareTo(y.answeredAt))) {
      firstDay.putIfAbsent(a.exerciseId, () => a.day.iso);
    }
    final spaced = {
      for (final a in s.activity)
        if (a.day.iso != firstDay[a.exerciseId]) (a.exerciseId, a.day.iso),
    }.length;

    return {
      if (s.activity.isNotEmpty) Achievement.firstAnswer,
      if (streak.longest >= 3) Achievement.streak3,
      if (streak.longest >= 7) Achievement.streak7,
      if (streak.longest >= 30) Achievement.streak30,
      if (Xp.total(s.activity) >= 500) Achievement.xp500,
      if (s.lessons.any(
        (l) =>
            l.exercises.isNotEmpty &&
            l.exercises.every((e) => answered.contains(e.id)),
      ))
        Achievement.lessonComplete,
      if (spaced >= spacedPracticeCount) Achievement.spacedPractice,
      if (s.masteryLevels.any((m) => m.index >= MasteryLevel.strong.index))
        Achievement.objectiveStrong,
      if (s.masteryLevels.contains(MasteryLevel.mastered))
        Achievement.objectiveMastered,
    };
  }
}
