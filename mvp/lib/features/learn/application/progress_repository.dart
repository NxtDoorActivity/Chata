import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';

class LessonProgress {
  const LessonProgress({
    required this.lessonId,
    required this.nextExerciseIndex,
    required this.exerciseCount,
    required this.correctCount,
    required this.updatedAt,
    this.completedAt,
  });

  final String lessonId;
  final int nextExerciseIndex;
  final int exerciseCount;
  final int correctCount;
  final DateTime updatedAt;
  final DateTime? completedAt;

  bool get isComplete => completedAt != null;
  double get fraction =>
      exerciseCount == 0 ? 0 : nextExerciseIndex / exerciseCount;
}

class ExerciseAttempt {
  const ExerciseAttempt({
    required this.exerciseId,
    required this.lessonId,
    required this.objectiveIds,
    required this.correct,
    required this.answer,
    required this.answeredAt,
    this.score,
    this.inputMode,
  });

  final String exerciseId;
  final String lessonId;
  final List<String> objectiveIds;
  final bool correct;
  final List<String> answer;
  final DateTime answeredAt;

  /// Partial-credit score (0–1) where the exercise awards one.
  final double? score;

  /// How a free-text answer was given, for recognition-quality review.
  /// Grading never depends on it.
  final AnswerInputMode? inputMode;
}

enum AnswerInputMode { typed, voice }

/// Personal learning records. Attempts are kept per learning objective so
/// mastery and spaced repetition (milestone 7) can be computed from them.
abstract interface class ProgressRepository {
  Future<LessonProgress?> lesson(String lessonId);
  Future<List<LessonProgress>> all();

  /// Records an answer and advances the lesson position.
  Future<void> recordAttempt(
    ExerciseAttempt attempt, {
    required int exerciseIndex,
    required int exerciseCount,
  });

  /// Restarts a lesson. Attempt history is kept.
  Future<void> restart(String lessonId);
}

class SqfliteProgressRepository implements ProgressRepository {
  SqfliteProgressRepository(this._db);

  final AppDatabase _db;

  @override
  Future<LessonProgress?> lesson(String lessonId) async {
    final rows = await _db.db.query(
      'user_lesson_progress',
      where: 'lesson_id = ?',
      whereArgs: [lessonId],
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  @override
  Future<List<LessonProgress>> all() async {
    final rows = await _db.db.query(
      'user_lesson_progress',
      orderBy: 'updated_at DESC',
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<void> recordAttempt(
    ExerciseAttempt a, {
    required int exerciseIndex,
    required int exerciseCount,
  }) {
    final now = a.answeredAt.toUtc().toIso8601String();
    return _db.db.transaction((txn) async {
      await txn.insert('user_exercise_attempt', {
        'exercise_id': a.exerciseId,
        'lesson_id': a.lessonId,
        'objective_ids': jsonEncode(a.objectiveIds),
        'correct': a.correct ? 1 : 0,
        'answer': jsonEncode(a.answer),
        'answered_at': now,
        'score': a.score,
        'input_mode': a.inputMode?.name,
      });
      final existing = await txn.query(
        'user_lesson_progress',
        where: 'lesson_id = ?',
        whereArgs: [a.lessonId],
      );
      final next = exerciseIndex + 1;
      final done = next >= exerciseCount;
      if (existing.isEmpty) {
        await txn.insert('user_lesson_progress', {
          'lesson_id': a.lessonId,
          'next_exercise_index': next,
          'exercise_count': exerciseCount,
          'correct_count': a.correct ? 1 : 0,
          'started_at': now,
          'updated_at': now,
          'completed_at': done ? now : null,
        });
      } else {
        final prev = existing.first;
        await txn.update(
          'user_lesson_progress',
          {
            'next_exercise_index': next,
            'exercise_count': exerciseCount,
            'correct_count':
                (prev['correct_count']! as int) + (a.correct ? 1 : 0),
            'updated_at': now,
            'completed_at': done ? (prev['completed_at'] ?? now) : null,
          },
          where: 'lesson_id = ?',
          whereArgs: [a.lessonId],
        );
      }
    });
  }

  @override
  Future<void> restart(String lessonId) => _db.db.update(
    'user_lesson_progress',
    {'next_exercise_index': 0, 'correct_count': 0, 'completed_at': null},
    where: 'lesson_id = ?',
    whereArgs: [lessonId],
    conflictAlgorithm: ConflictAlgorithm.ignore,
  );

  static LessonProgress _fromRow(Map<String, Object?> r) => LessonProgress(
    lessonId: r['lesson_id']! as String,
    nextExerciseIndex: r['next_exercise_index']! as int,
    exerciseCount: r['exercise_count']! as int,
    correctCount: r['correct_count']! as int,
    updatedAt: DateTime.parse(r['updated_at']! as String),
    completedAt: r['completed_at'] == null
        ? null
        : DateTime.parse(r['completed_at']! as String),
  );
}

class InMemoryProgressRepository implements ProgressRepository {
  final _progress = <String, LessonProgress>{};
  final attempts = <ExerciseAttempt>[];

  @override
  Future<LessonProgress?> lesson(String lessonId) async => _progress[lessonId];

  @override
  Future<List<LessonProgress>> all() async =>
      _progress.values.toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  @override
  Future<void> recordAttempt(
    ExerciseAttempt a, {
    required int exerciseIndex,
    required int exerciseCount,
  }) async {
    attempts.add(a);
    final prev = _progress[a.lessonId];
    final next = exerciseIndex + 1;
    _progress[a.lessonId] = LessonProgress(
      lessonId: a.lessonId,
      nextExerciseIndex: next,
      exerciseCount: exerciseCount,
      correctCount: (prev?.correctCount ?? 0) + (a.correct ? 1 : 0),
      updatedAt: a.answeredAt,
      completedAt: next >= exerciseCount
          ? (prev?.completedAt ?? a.answeredAt)
          : null,
    );
  }

  @override
  Future<void> restart(String lessonId) async {
    final p = _progress[lessonId];
    if (p == null) return;
    _progress[lessonId] = LessonProgress(
      lessonId: lessonId,
      nextExerciseIndex: 0,
      exerciseCount: p.exerciseCount,
      correctCount: 0,
      updatedAt: p.updatedAt,
    );
  }
}

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => SqfliteProgressRepository(ref.watch(appDatabaseProvider)),
);
