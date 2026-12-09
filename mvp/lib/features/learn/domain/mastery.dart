import 'spaced_repetition.dart';

/// Mastery levels of spec §23, lowest first.
enum MasteryLevel { unassessed, developing, proficient, strong, mastered }

/// Mastery of one learning objective (the spec's `MasteryRecord`). Derived
/// from review state, never from XP or time spent, so it is computed rather
/// than stored.
class ObjectiveMastery {
  const ObjectiveMastery({
    required this.objectiveId,
    required this.level,
    required this.itemCount,
    required this.attemptedCount,
    required this.accuracy,
    required this.decayed,
    this.caseCount = 0,
    this.examCount = 0,
  });

  final String objectiveId;
  final MasteryLevel level;

  /// Exercises that practise this objective, and how many were answered.
  final int itemCount;
  final int attemptedCount;

  /// Mean of each answered exercise's recent scores and each case score.
  final double accuracy;

  /// The level was lowered one step because an item is long overdue.
  final bool decayed;

  /// Completed clinical cases that apply this objective.
  final int caseCount;

  /// Exam questions answered that test this objective.
  final int examCount;
}

/// Rules (all thresholds documented and tested):
///
/// * Unassessed: no exercise answered and no case completed for it yet.
/// * Developing: answered, but not every exercise answered or recent
///   accuracy below 60%.
/// * Proficient: every exercise answered, recent accuracy ≥ 60%.
/// * Strong: accuracy ≥ 80% and every exercise recalled successfully on at
///   least two separate days (streak ≥ 2: retained across a spaced gap).
/// * Mastered: accuracy ≥ 90% and every exercise at an interval of 21 days
///   or more (retained over about three weeks).
/// * Decay: if any exercise is overdue by more than its own interval, the
///   level drops one step (never below Developing) until it is reviewed.
/// * Clinical cases: each case applying the objective adds its latest score
///   to the accuracy as one more item. Cases cannot replace answering every
///   exercise or retention across days, so cases alone give at most
///   Developing (DECISIONS D-023).
/// * Exam questions: the latest outcome of each question testing the
///   objective counts the same way, with the same limit (D-025).
abstract final class Mastery {
  static const proficientAccuracy = 0.6;
  static const strongAccuracy = 0.8;
  static const masteredAccuracy = 0.9;
  static const strongStreak = 2;
  static const masteredIntervalDays = 21;

  static ObjectiveMastery of({
    required String objectiveId,
    required int itemCount,
    required List<ReviewItem> items,
    required LocalDay today,
    List<double> caseScores = const [],
    List<double> examScores = const [],
  }) {
    final scores = [
      for (final i in items) i.recentAccuracy,
      ...caseScores,
      ...examScores,
    ];
    if (scores.isEmpty) {
      return ObjectiveMastery(
        objectiveId: objectiveId,
        level: MasteryLevel.unassessed,
        itemCount: itemCount,
        attemptedCount: 0,
        accuracy: 0,
        decayed: false,
      );
    }
    final accuracy = scores.reduce((a, b) => a + b) / scores.length;
    final complete = items.isNotEmpty && items.length >= itemCount;

    var level = MasteryLevel.developing;
    if (complete && accuracy >= proficientAccuracy) {
      level = MasteryLevel.proficient;
      if (accuracy >= strongAccuracy &&
          items.every((i) => i.streak >= strongStreak)) {
        level = MasteryLevel.strong;
        if (accuracy >= masteredAccuracy &&
            items.every((i) => i.intervalDays >= masteredIntervalDays)) {
          level = MasteryLevel.mastered;
        }
      }
    }

    final decayed =
        level.index > MasteryLevel.developing.index &&
        items.any((i) => i.overdueDays(today) > i.intervalDays);
    if (decayed) level = MasteryLevel.values[level.index - 1];

    return ObjectiveMastery(
      objectiveId: objectiveId,
      level: level,
      itemCount: itemCount,
      attemptedCount: items.length,
      accuracy: accuracy,
      decayed: decayed,
      caseCount: caseScores.length,
      examCount: examScores.length,
    );
  }
}
