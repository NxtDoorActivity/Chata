import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../app/app_state.dart';
import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../../content/data/content_repository.dart';
import '../../learn/application/achievements.dart';
import '../../learn/application/learn_providers.dart';
import '../../learn/domain/engagement.dart';
import '../domain/exam_blueprint.dart';
import '../domain/exam_question.dart';
import '../domain/exam_result.dart';
import '../domain/exam_session.dart';

abstract interface class ExamSessionRepository {
  /// The latest unsubmitted session for a blueprint.
  Future<ExamSession?> active(String blueprintId);
  Future<ExamSession?> session(String id);

  /// Submitted sessions, newest first; every blueprint when null.
  Future<List<ExamSession>> submitted([String? blueprintId]);
  Future<void> save(ExamSession s, {int? correct, int? total});

  /// Removes an unsubmitted session. Submitted sessions are kept, so the
  /// original baseline is never lost.
  Future<void> discard(String id);
}

class SqfliteExamSessionRepository implements ExamSessionRepository {
  SqfliteExamSessionRepository(this._db);

  final AppDatabase _db;

  ExamSession _fromRow(Map<String, Object?> r) => ExamSession.fromJson(
    (jsonDecode(r['state']! as String) as Map).cast<String, dynamic>(),
  );

  @override
  Future<ExamSession?> active(String blueprintId) async {
    final rows = await _db.db.query(
      'user_exam_session',
      where: 'blueprint_id = ? AND submitted_at IS NULL',
      whereArgs: [blueprintId],
      orderBy: 'updated_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.single);
  }

  @override
  Future<ExamSession?> session(String id) async {
    final rows = await _db.db.query(
      'user_exam_session',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : _fromRow(rows.single);
  }

  @override
  Future<List<ExamSession>> submitted([String? blueprintId]) async => [
    for (final r in await _db.db.query(
      'user_exam_session',
      where: blueprintId == null
          ? 'submitted_at IS NOT NULL'
          : 'blueprint_id = ? AND submitted_at IS NOT NULL',
      whereArgs: [?blueprintId],
      orderBy: 'submitted_at DESC',
    ))
      _fromRow(r),
  ];

  @override
  Future<void> save(ExamSession s, {int? correct, int? total}) =>
      _db.db.insert('user_exam_session', {
        'id': s.id,
        'blueprint_id': s.blueprintId,
        'kind': s.spec.kind.name,
        'mode': s.spec.mode.name,
        'started_at': s.startedAt.toUtc().toIso8601String(),
        'updated_at': s.updatedAt.toUtc().toIso8601String(),
        'submitted_at': s.submittedAt?.toUtc().toIso8601String(),
        'state': jsonEncode(s.toJson()),
        'correct': correct,
        'total': total,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> discard(String id) => _db.db.delete(
    'user_exam_session',
    where: 'id = ? AND submitted_at IS NULL',
    whereArgs: [id],
  );
}

class InMemoryExamSessionRepository implements ExamSessionRepository {
  final sessions = <String, ExamSession>{};

  @override
  Future<ExamSession?> active(String blueprintId) async =>
      (sessions.values
              .where((s) => s.blueprintId == blueprintId && !s.isSubmitted)
              .toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)))
          .firstOrNull;

  @override
  Future<ExamSession?> session(String id) async => sessions[id];

  @override
  Future<List<ExamSession>> submitted([String? blueprintId]) async =>
      sessions.values
          .where(
            (s) =>
                s.isSubmitted &&
                (blueprintId == null || s.blueprintId == blueprintId),
          )
          .toList()
        ..sort((a, b) => b.submittedAt!.compareTo(a.submittedAt!));

  @override
  Future<void> save(ExamSession s, {int? correct, int? total}) async =>
      sessions[s.id] = s;

  @override
  Future<void> discard(String id) async {
    if (sessions[id]?.isSubmitted == false) sessions.remove(id);
  }
}

final examSessionRepositoryProvider = Provider<ExamSessionRepository>(
  (ref) => SqfliteExamSessionRepository(ref.watch(appDatabaseProvider)),
);

final allExamBlueprintsProvider = FutureProvider<List<ExamBlueprint>>((
  ref,
) async {
  await ref.watch(bootstrapProvider.future);
  return [
    for (final i
        in await ref
            .watch(contentRepositoryProvider)
            .itemsOfType(
              'examBlueprint',
              locale: ref.watch(contentLocaleProvider),
            ))
      ExamBlueprint.fromContent(i),
  ];
});

/// The blueprint for the learner's profession.
final examBlueprintProvider = FutureProvider<ExamBlueprint?>((ref) async {
  final profession = ref.watch(currentProfessionProvider);
  return (await ref.watch(allExamBlueprintsProvider.future))
      .where((b) => b.profession == profession)
      .firstOrNull;
});

/// Every installed exam question, by id.
final examBankProvider = FutureProvider<Map<String, ExamQuestion>>((ref) async {
  await ref.watch(bootstrapProvider.future);
  return {
    for (final i
        in await ref
            .watch(contentRepositoryProvider)
            .itemsOfType(
              'examQuestion',
              locale: ref.watch(contentLocaleProvider),
            ))
      i.id: ExamQuestion.fromContent(i),
  };
});

/// Every installed clinical testlet, by id.
final examTestletsProvider = FutureProvider<Map<String, ExamTestlet>>((
  ref,
) async {
  await ref.watch(bootstrapProvider.future);
  return {
    for (final i
        in await ref
            .watch(contentRepositoryProvider)
            .itemsOfType(
              'examTestlet',
              locale: ref.watch(contentLocaleProvider),
            ))
      i.id: ExamTestlet.fromContent(i),
  };
});

final activeExamProvider = FutureProvider.family<ExamSession?, String>((
  ref,
  blueprintId,
) {
  ref.watch(progressVersionProvider);
  return ref.watch(examSessionRepositoryProvider).active(blueprintId);
});

final submittedExamsProvider = FutureProvider<List<ExamSession>>((ref) {
  ref.watch(progressVersionProvider);
  return ref.watch(examSessionRepositoryProvider).submitted();
});

/// A submitted session with its result, scored against the current bank.
class ScoredExam {
  const ScoredExam(this.session, this.result);

  final ExamSession session;
  final ExamResult result;
}

/// Submitted exams for a blueprint, newest first.
final examHistoryProvider = FutureProvider.family<List<ScoredExam>, String>((
  ref,
  blueprintId,
) async {
  final blueprint = (await ref.watch(allExamBlueprintsProvider.future))
      .where((b) => b.id == blueprintId)
      .firstOrNull;
  if (blueprint == null) return const [];
  final bank = await ref.watch(examBankProvider.future);
  return [
    for (final s in await ref.watch(submittedExamsProvider.future))
      if (s.blueprintId == blueprintId)
        ScoredExam(s, ExamScorer.score(s, blueprint, bank)),
  ];
});

/// The first baseline ever submitted. Kept unchanged for comparison
/// (spec §20.1).
ScoredExam? originalBaseline(List<ScoredExam> history) =>
    history.lastWhereOrNull((e) => e.session.isBaseline);

extension<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) test) {
    for (var i = length - 1; i >= 0; i--) {
      if (test(this[i])) return this[i];
    }
    return null;
  }
}

/// Each answered question of a submitted exam, for XP and streaks.
final examActivityProvider = FutureProvider<List<ActivityRecord>>((ref) async {
  final bank = await ref.watch(examBankProvider.future);
  return [
    for (final s in await ref.watch(submittedExamsProvider.future))
      for (final MapEntry(key: id, value: chosen) in s.answers.entries)
        if (bank[id] case final q?)
          ActivityRecord(
            exerciseId: id,
            answeredAt: s.submittedAt!,
            score: q.answer == chosen ? 1 : 0,
            kind: ActivityKind.examQuestion,
          ),
  ];
});

/// The latest outcome of every exam question answered, listed under each
/// learning objective it tests (DECISIONS D-025).
final examEvidenceProvider = FutureProvider<Map<String, List<double>>>((
  ref,
) async {
  final bank = await ref.watch(examBankProvider.future);
  final latest = <String, double>{};
  for (final s in await ref.watch(submittedExamsProvider.future)) {
    for (final MapEntry(key: id, value: chosen) in s.answers.entries) {
      latest.putIfAbsent(id, () => bank[id]?.answer == chosen ? 1 : 0);
    }
  }
  final evidence = <String, List<double>>{};
  for (final MapEntry(key: id, value: score) in latest.entries) {
    for (final o in bank[id]?.objectiveIds ?? const <String>[]) {
      (evidence[o] ??= []).add(score);
    }
  }
  return evidence;
});

/// Starts new sessions.
class ExamLauncher {
  ExamLauncher(this._ref);

  final Ref _ref;

  /// Draws questions for [spec] and saves the new session, discarding any
  /// unsubmitted one for the same blueprint. Returns null when the bank has
  /// no questions for the spec.
  Future<ExamSession?> start(ExamBlueprint blueprint, ExamSpec spec) async {
    final repo = _ref.read(examSessionRepositoryProvider);
    final bank = (await _ref.read(examBankProvider.future)).values.toList();
    final now = _ref.read(clockProvider)();
    final id = '${blueprint.id}@${now.microsecondsSinceEpoch}';
    final drawn = ExamAssembler.assemble(
      spec,
      blueprint,
      bank,
      id,
      testlets: await _ref.read(examTestletsProvider.future),
    );
    if (drawn.questionIds.isEmpty) return null;
    if (await repo.active(blueprint.id) case final old?) {
      await repo.discard(old.id);
    }
    final session = ExamSession(
      id: id,
      blueprintId: blueprint.id,
      spec: spec,
      questionIds: drawn.questionIds,
      optionOrders: drawn.optionOrders,
      startedAt: now,
      updatedAt: now,
    );
    await repo.save(session);
    _ref.invalidate(activeExamProvider(blueprint.id));
    return session;
  }

  Future<void> discard(ExamSession s) async {
    await _ref.read(examSessionRepositoryProvider).discard(s.id);
    _ref.invalidate(activeExamProvider(s.blueprintId));
  }
}

final examLauncherProvider = Provider(ExamLauncher.new);

/// Runs one session, saving after every change. Open time is saved every
/// [ExamController.saveEverySeconds] and whenever anything else changes.
class ExamController extends AsyncNotifier<ExamSession> {
  ExamController(this.sessionId);

  static const saveEverySeconds = 10;

  final String sessionId;
  int _unsavedSeconds = 0;

  @override
  Future<ExamSession> build() async {
    final s = await ref.read(examSessionRepositoryProvider).session(sessionId);
    if (s == null) throw StateError('No exam session $sessionId');
    return s;
  }

  Future<void> _apply(
    ExamSession Function(ExamSession s, DateTime now) f, {
    bool save = true,
  }) async {
    final current = state.requireValue;
    final next = f(current, ref.read(clockProvider)());
    if (identical(next, current)) return;
    state = AsyncData(next);
    if (save) {
      _unsavedSeconds = 0;
      await ref.read(examSessionRepositoryProvider).save(next);
    }
  }

  Future<void> acknowledge() => _apply((s, now) => s.acknowledge(now));
  Future<void> answer(String q, String option) =>
      _apply((s, now) => s.answer(q, option, now));
  Future<void> clear(String q) => _apply((s, now) => s.clear(q, now));
  Future<void> toggleFlag(String q) => _apply((s, now) => s.toggleFlag(q, now));
  Future<void> check(String q) => _apply((s, now) => s.check(q, now));
  Future<void> showHint(String q) => _apply((s, now) => s.showHint(q, now));
  Future<void> goTo(int i) => _apply((s, now) => s.goTo(i, now));

  /// Adds open time; saves once enough has built up.
  Future<void> tick([int seconds = 1]) {
    _unsavedSeconds += seconds;
    return _apply(
      (s, now) => s.tick(seconds, now),
      save: _unsavedSeconds >= saveEverySeconds,
    );
  }

  /// Saves any open time not yet saved, such as when the screen closes.
  Future<void> flush() async {
    if (_unsavedSeconds == 0 || !state.hasValue) return;
    _unsavedSeconds = 0;
    await ref.read(examSessionRepositoryProvider).save(state.requireValue);
  }

  Future<void> submit() async {
    final now = ref.read(clockProvider)();
    final s = state.requireValue.submit(now);
    final blueprint = (await ref.read(allExamBlueprintsProvider.future))
        .firstWhere((b) => b.id == s.blueprintId);
    final result = ExamScorer.score(
      s,
      blueprint,
      await ref.read(examBankProvider.future),
    );
    _unsavedSeconds = 0;
    state = AsyncData(s);
    await ref
        .read(examSessionRepositoryProvider)
        .save(s, correct: result.correct, total: result.total);
    ref.read(progressVersionProvider.notifier).bump();
    await ref.read(achievementsProvider.notifier).sync();
  }
}

final examControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ExamController, ExamSession, String>(ExamController.new);
