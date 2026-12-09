import 'dart:math' as math;

/// A calendar day in the learner's local time. Reviews are scheduled by day,
/// not by hour, so "due today" means the same thing all day.
extension type const LocalDay._(DateTime _d) {
  factory LocalDay.of(DateTime t) =>
      LocalDay._(DateTime(t.year, t.month, t.day));
  factory LocalDay.parse(String iso) => LocalDay.of(DateTime.parse(iso));

  DateTime get date => _d;
  LocalDay addDays(int n) =>
      LocalDay._(DateTime(_d.year, _d.month, _d.day + n));
  int daysUntil(LocalDay other) => _utc(other._d).difference(_utc(_d)).inDays;
  static DateTime _utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  bool isAfter(LocalDay other) => _d.isAfter(other._d);
  String get iso =>
      '${_d.year.toString().padLeft(4, '0')}-'
      '${_d.month.toString().padLeft(2, '0')}-'
      '${_d.day.toString().padLeft(2, '0')}';
}

/// How a review went, from the exercise score (spec §17 partial credit).
enum ReviewQuality {
  /// Below half credit: treated as forgotten.
  again,

  /// Half credit or more but not full: remembered with difficulty.
  hard,

  /// Full credit.
  good;

  static ReviewQuality fromScore(double score) => score >= 1
      ? good
      : score >= 0.5
      ? hard
      : again;
}

/// Spaced-repetition state for one exercise (the `ReviewSchedule` of the
/// spec's data model).
class ReviewItem {
  const ReviewItem({
    required this.exerciseId,
    required this.lessonId,
    required this.objectiveIds,
    required this.streak,
    required this.intervalDays,
    required this.ease,
    required this.lapses,
    required this.dueOn,
    required this.lastReviewedOn,
    required this.recentScores,
  });

  final String exerciseId;
  final String lessonId;
  final List<String> objectiveIds;

  /// Consecutive successful reviews on separate due days.
  final int streak;
  final int intervalDays;

  /// Growth factor for the interval after a good review.
  final double ease;

  /// Times the item was forgotten after having been learned.
  final int lapses;
  final LocalDay dueOn;
  final LocalDay lastReviewedOn;

  /// Most recent scores, newest last, at most [SpacedRepetition.keepScores].
  final List<double> recentScores;

  bool isDue(LocalDay today) => !dueOn.isAfter(today);

  /// Days past the due date (0 when not overdue).
  int overdueDays(LocalDay today) => math.max(0, dueOn.daysUntil(today));

  double get recentAccuracy => recentScores.isEmpty
      ? 0
      : recentScores.reduce((a, b) => a + b) / recentScores.length;
}

/// Documented, deterministic scheduler (spec §23), a simplified SM-2:
///
/// * First answer: good → due in 1 day, hard → 1 day, again → 1 day
///   (everything new comes back tomorrow).
/// * Due review, good: streak 0 → 1 day, streak 1 → 3 days, then the
///   interval times ease. Ease is unchanged.
/// * Due review, hard: interval × 1.2 (at least +1 day); ease − 0.15.
/// * Again (any time): streak resets, interval 1 day, ease − 0.2, lapse
///   counted if the item had been learned (streak > 0).
/// * Answering before the due date (re-running a lesson) never lengthens
///   the interval; a failure still resets it.
/// * Ease stays within 1.3–2.5; intervals are capped at 180 days.
///
/// Typed and spoken answers are treated identically.
abstract final class SpacedRepetition {
  static const initialEase = 2.5;
  static const minEase = 1.3;
  static const maxIntervalDays = 180;
  static const keepScores = 3;

  static ReviewItem first({
    required String exerciseId,
    required String lessonId,
    required List<String> objectiveIds,
    required double score,
    required LocalDay today,
  }) {
    final q = ReviewQuality.fromScore(score);
    return ReviewItem(
      exerciseId: exerciseId,
      lessonId: lessonId,
      objectiveIds: objectiveIds,
      streak: q == ReviewQuality.again ? 0 : 1,
      intervalDays: 1,
      ease: switch (q) {
        ReviewQuality.good => initialEase,
        ReviewQuality.hard => initialEase - 0.15,
        ReviewQuality.again => initialEase - 0.2,
      },
      lapses: 0,
      dueOn: today.addDays(1),
      lastReviewedOn: today,
      recentScores: [score],
    );
  }

  static ReviewItem next(ReviewItem item, double score, LocalDay today) {
    final q = ReviewQuality.fromScore(score);
    final scores = [...item.recentScores, score];
    final recent = scores.sublist(math.max(0, scores.length - keepScores));

    ReviewItem build({
      required int streak,
      required int interval,
      required double ease,
      int lapses = 0,
    }) {
      final days = interval.clamp(1, maxIntervalDays);
      return ReviewItem(
        exerciseId: item.exerciseId,
        lessonId: item.lessonId,
        objectiveIds: item.objectiveIds,
        streak: streak,
        intervalDays: days,
        ease: ease.clamp(minEase, initialEase),
        lapses: item.lapses + lapses,
        dueOn: today.addDays(days),
        lastReviewedOn: today,
        recentScores: recent,
      );
    }

    if (q == ReviewQuality.again) {
      return build(
        streak: 0,
        interval: 1,
        ease: item.ease - 0.2,
        lapses: item.streak > 0 ? 1 : 0,
      );
    }
    if (!item.isDue(today)) {
      // Early success: keep the schedule, remember the score.
      return ReviewItem(
        exerciseId: item.exerciseId,
        lessonId: item.lessonId,
        objectiveIds: item.objectiveIds,
        streak: item.streak,
        intervalDays: item.intervalDays,
        ease: item.ease,
        lapses: item.lapses,
        dueOn: item.dueOn,
        lastReviewedOn: today,
        recentScores: recent,
      );
    }
    if (q == ReviewQuality.hard) {
      return build(
        streak: item.streak + 1,
        interval: math.max(
          item.intervalDays + 1,
          (item.intervalDays * 1.2).round(),
        ),
        ease: item.ease - 0.15,
      );
    }
    return build(
      streak: item.streak + 1,
      interval: switch (item.streak) {
        0 => 1,
        1 => 3,
        _ => (item.intervalDays * item.ease).round(),
      },
      ease: item.ease,
    );
  }

  /// Due items, most overdue first, then hardest (lowest ease).
  static List<ReviewItem> dueQueue(
    Iterable<ReviewItem> items,
    LocalDay today, {
    int limit = 20,
  }) {
    final due = items.where((i) => i.isDue(today)).toList()
      ..sort((a, b) {
        final byDue = a.dueOn.date.compareTo(b.dueOn.date);
        if (byDue != 0) return byDue;
        final byEase = a.ease.compareTo(b.ease);
        if (byEase != 0) return byEase;
        return a.exerciseId.compareTo(b.exerciseId);
      });
    return due.take(limit).toList();
  }
}
