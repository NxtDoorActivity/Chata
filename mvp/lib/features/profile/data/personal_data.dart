import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../exams/application/exam_providers.dart';
import '../../learn/application/achievements.dart';
import '../../learn/application/progress_repository.dart';
import '../../simulator/application/simulator_providers.dart';

/// Tables of learning records. Deleting them keeps the profile and the
/// access record, so a learner cannot restart the trial this way.
const learningTables = [
  'user_lesson_progress',
  'user_exercise_attempt',
  'user_review_item',
  'user_achievement',
  'user_case_session',
  'user_exam_session',
];

/// Export and deletion of the learner's own records (spec §33). All data
/// is on this device; there is no account yet.
abstract interface class PersonalDataRepository {
  /// Every personal table, row by row.
  Future<Map<String, List<Map<String, Object?>>>> export();

  /// Deletes every learning record in [learningTables].
  Future<void> deleteLearningData();
}

class SqlitePersonalDataRepository implements PersonalDataRepository {
  SqlitePersonalDataRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Map<String, List<Map<String, Object?>>>> export() async {
    final tables = await _db.db.query(
      'sqlite_master',
      columns: ['name'],
      where: "type = 'table' AND name LIKE 'user_%'",
      orderBy: 'name',
    );
    return {
      for (final t in tables)
        t['name']! as String: await _db.db.query(t['name']! as String),
    };
  }

  @override
  Future<void> deleteLearningData() => _db.db.transaction((txn) async {
    for (final t in learningTables) {
      await txn.delete(t);
    }
  });
}

class InMemoryPersonalDataRepository implements PersonalDataRepository {
  InMemoryPersonalDataRepository({
    required this.progress,
    required this.achievements,
    required this.cases,
    required this.exams,
  });

  final InMemoryProgressRepository progress;
  final InMemoryAchievementRepository achievements;
  final InMemoryCaseSessionRepository cases;
  final InMemoryExamSessionRepository exams;

  @override
  Future<Map<String, List<Map<String, Object?>>>> export() async => {
    'user_exercise_attempt': [
      for (final a in progress.attempts) {'exercise_id': a.exerciseId},
    ],
    'user_case_session': [
      for (final s in cases.sessions.values) {'id': s.id},
    ],
    'user_exam_session': [
      for (final s in exams.sessions.values) {'id': s.id},
    ],
  };

  @override
  Future<void> deleteLearningData() async {
    progress.clear();
    achievements.store.clear();
    cases.sessions.clear();
    exams.sessions.clear();
  }
}

final personalDataRepositoryProvider = Provider<PersonalDataRepository>(
  (ref) => SqlitePersonalDataRepository(ref.watch(appDatabaseProvider)),
);
