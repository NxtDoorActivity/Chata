import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../domain/engagement.dart';
import 'learn_providers.dart';
import 'progress_repository.dart';
import '../../exams/application/exam_providers.dart';
import '../../simulator/application/simulator_providers.dart';
import 'review_providers.dart';

/// Unlocked achievements with the time each was first earned. Kept
/// forever: nothing is taken away for a break (spec §15).
abstract interface class AchievementRepository {
  Future<Map<Achievement, DateTime>> unlocked();
  Future<void> unlock(Iterable<Achievement> achievements, DateTime at);
}

class SqfliteAchievementRepository implements AchievementRepository {
  SqfliteAchievementRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Map<Achievement, DateTime>> unlocked() async => {
    for (final r in await _db.db.query('user_achievement'))
      ?Achievement.values.asNameMap()[r['id']]: DateTime.parse(
        r['unlocked_at']! as String,
      ).toLocal(),
  };

  @override
  Future<void> unlock(Iterable<Achievement> achievements, DateTime at) async {
    final batch = _db.db.batch();
    for (final a in achievements) {
      batch.insert('user_achievement', {
        'id': a.name,
        'unlocked_at': at.toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  }
}

class InMemoryAchievementRepository implements AchievementRepository {
  final store = <Achievement, DateTime>{};

  @override
  Future<Map<Achievement, DateTime>> unlocked() async => Map.of(store);

  @override
  Future<void> unlock(Iterable<Achievement> achievements, DateTime at) async {
    for (final a in achievements) {
      store.putIfAbsent(a, () => at);
    }
  }
}

final achievementRepositoryProvider = Provider<AchievementRepository>(
  (ref) => SqfliteAchievementRepository(ref.watch(appDatabaseProvider)),
);

class AchievementsController extends AsyncNotifier<Map<Achievement, DateTime>> {
  @override
  Future<Map<Achievement, DateTime>> build() =>
      ref.read(achievementRepositoryProvider).unlocked();

  /// Unlocks whatever is newly earned. Called after each answer.
  Future<void> sync() async {
    final repo = ref.read(achievementRepositoryProvider);
    final have = await repo.unlocked();
    final earned = Achievements.earned(
      EngagementSnapshot(
        activity: await ref.read(activityProvider.future),
        lessons: await ref.read(allLessonsProvider.future),
        masteryLevels: [
          for (final l in await ref.read(masteryProvider.future))
            for (final (_, m) in l.objectives) m.level,
        ],
        today: ref.read(todayProvider),
      ),
    );
    final fresh = earned.difference(have.keys.toSet());
    if (fresh.isNotEmpty) {
      await repo.unlock(fresh, ref.read(clockProvider)());
    }
    state = AsyncData(await repo.unlocked());
  }
}

final achievementsProvider =
    AsyncNotifierProvider<AchievementsController, Map<Achievement, DateTime>>(
      AchievementsController.new,
    );

class EngagementSummary {
  const EngagementSummary({required this.xp, required this.streak});
  final int xp;
  final Streak streak;
}

/// Exercise answers and completed clinical cases.
final activityProvider = FutureProvider<List<ActivityRecord>>((ref) async {
  ref.watch(progressVersionProvider);
  return [
    ...await ref.watch(progressRepositoryProvider).activity(),
    ...await ref.watch(caseActivityProvider.future),
    ...await ref.watch(examActivityProvider.future),
  ];
});

final engagementProvider = FutureProvider<EngagementSummary>((ref) async {
  final activity = await ref.watch(activityProvider.future);
  return EngagementSummary(
    xp: Xp.total(activity),
    streak: Streaks.of(activity, ref.watch(todayProvider)),
  );
});
