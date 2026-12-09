import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../app/app_state.dart';
import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../../content/data/content_repository.dart';
import '../../learn/application/learn_providers.dart';
import '../domain/case_report.dart';
import '../domain/clinical_case.dart';
import '../domain/encounter.dart';

/// One run of a case. [state] is the encounter's timeline and draft.
class CaseSession {
  const CaseSession({
    required this.id,
    required this.caseId,
    required this.caseVersion,
    required this.startedAt,
    required this.updatedAt,
    required this.state,
    this.completedAt,
    this.score,
    this.safetyFlagged,
  });

  final String id;
  final String caseId;
  final int caseVersion;
  final DateTime startedAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final Map<String, dynamic> state;
  final double? score;
  final bool? safetyFlagged;

  bool get isComplete => completedAt != null;

  CaseDifficulty get difficulty =>
      CaseDifficulty.parse(state['difficulty'] as String?);
}

abstract interface class CaseSessionRepository {
  /// The latest unfinished session for a case.
  Future<CaseSession?> active(String caseId);
  Future<CaseSession?> session(String id);
  Future<List<CaseSession>> completed(String caseId);
  Future<void> save(CaseSession s);
}

class SqfliteCaseSessionRepository implements CaseSessionRepository {
  SqfliteCaseSessionRepository(this._db);

  final AppDatabase _db;

  CaseSession _fromRow(Map<String, Object?> r) => CaseSession(
    id: r['id']! as String,
    caseId: r['case_id']! as String,
    caseVersion: r['case_version']! as int,
    startedAt: DateTime.parse(r['started_at']! as String).toLocal(),
    updatedAt: DateTime.parse(r['updated_at']! as String).toLocal(),
    completedAt: r['completed_at'] == null
        ? null
        : DateTime.parse(r['completed_at']! as String).toLocal(),
    state: (jsonDecode(r['state']! as String) as Map).cast<String, dynamic>(),
    score: (r['score'] as num?)?.toDouble(),
    safetyFlagged: r['safety_flagged'] == null
        ? null
        : r['safety_flagged'] == 1,
  );

  @override
  Future<CaseSession?> active(String caseId) async {
    final rows = await _db.db.query(
      'user_case_session',
      where: 'case_id = ? AND completed_at IS NULL',
      whereArgs: [caseId],
      orderBy: 'updated_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.single);
  }

  @override
  Future<CaseSession?> session(String id) async {
    final rows = await _db.db.query(
      'user_case_session',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : _fromRow(rows.single);
  }

  @override
  Future<List<CaseSession>> completed(String caseId) async => [
    for (final r in await _db.db.query(
      'user_case_session',
      where: 'case_id = ? AND completed_at IS NOT NULL',
      whereArgs: [caseId],
      orderBy: 'completed_at DESC',
    ))
      _fromRow(r),
  ];

  @override
  Future<void> save(CaseSession s) => _db.db.insert('user_case_session', {
    'id': s.id,
    'case_id': s.caseId,
    'case_version': s.caseVersion,
    'started_at': s.startedAt.toUtc().toIso8601String(),
    'updated_at': s.updatedAt.toUtc().toIso8601String(),
    'completed_at': s.completedAt?.toUtc().toIso8601String(),
    'state': jsonEncode(s.state),
    'score': s.score,
    'safety_flagged': s.safetyFlagged == null
        ? null
        : (s.safetyFlagged! ? 1 : 0),
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}

class InMemoryCaseSessionRepository implements CaseSessionRepository {
  final sessions = <String, CaseSession>{};

  @override
  Future<CaseSession?> active(String caseId) async =>
      (sessions.values
              .where((s) => s.caseId == caseId && !s.isComplete)
              .toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)))
          .firstOrNull;

  @override
  Future<CaseSession?> session(String id) async => sessions[id];

  @override
  Future<List<CaseSession>> completed(String caseId) async =>
      sessions.values.where((s) => s.caseId == caseId && s.isComplete).toList()
        ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

  @override
  Future<void> save(CaseSession s) async => sessions[s.id] = s;
}

final caseSessionRepositoryProvider = Provider<CaseSessionRepository>(
  (ref) => SqfliteCaseSessionRepository(ref.watch(appDatabaseProvider)),
);

/// The hidden facts for a case intro id, or null if none are installed.
final clinicalCaseProvider = FutureProvider.family<ClinicalCase?, String>((
  ref,
  caseId,
) async {
  await ref.watch(bootstrapProvider.future);
  final items = await ref
      .watch(contentRepositoryProvider)
      .itemsOfType('clinicalCase', locale: ref.watch(contentLocaleProvider));
  final item = items.where((i) => i.payload['caseId'] == caseId).firstOrNull;
  return item == null ? null : ClinicalCase.fromContent(item);
});

/// Completed runs of a case, newest first.
final caseHistoryProvider = FutureProvider.family<List<CaseSession>, String>(
  (ref, caseId) => ref.watch(caseSessionRepositoryProvider).completed(caseId),
);

final activeCaseSessionProvider = FutureProvider.family<CaseSession?, String>(
  (ref, caseId) => ref.watch(caseSessionRepositoryProvider).active(caseId),
);

/// The difficulty chosen on the case intro for the next new session; null
/// means the case's own level.
class ChosenDifficulty extends Notifier<CaseDifficulty?> {
  ChosenDifficulty(this.caseId);

  final String caseId;

  @override
  CaseDifficulty? build() => null;

  void choose(CaseDifficulty d) => state = d;
}

final chosenDifficultyProvider =
    NotifierProvider.family<ChosenDifficulty, CaseDifficulty?, String>(
      ChosenDifficulty.new,
    );

class EncounterSession {
  const EncounterSession(this.session, this.encounter);

  final CaseSession session;
  final Encounter encounter;
}

/// Runs an encounter for one case: resumes the unfinished session or
/// starts a new one, and saves after every action.
class EncounterController extends AsyncNotifier<EncounterSession> {
  EncounterController(this.caseId);

  final String caseId;

  @override
  Future<EncounterSession> build() async {
    final c = await ref.read(clinicalCaseProvider(caseId).future);
    if (c == null) throw StateError('No case facts for $caseId');
    final active = await ref.read(caseSessionRepositoryProvider).active(caseId);
    if (active != null && active.caseVersion == c.version) {
      return EncounterSession(active, Encounter.fromJson(c, active.state));
    }
    final intro = await ref.read(clinicalCaseIntroProvider(caseId).future);
    final difficulty =
        ref.read(chosenDifficultyProvider(caseId)) ??
        CaseDifficulty.parse(intro?.difficulty);
    final now = ref.read(clockProvider)();
    return EncounterSession(
      CaseSession(
        id: '$caseId@${now.microsecondsSinceEpoch}',
        caseId: caseId,
        caseVersion: c.version,
        startedAt: now,
        updatedAt: now,
        state: {'difficulty': difficulty.name},
      ),
      Encounter(c, difficulty: difficulty),
    );
  }

  Future<void> _apply(Encounter Function(Encounter e, DateTime now) f) async {
    final current = state.requireValue;
    final now = ref.read(clockProvider)();
    final e = f(current.encounter, now);
    final s = CaseSession(
      id: current.session.id,
      caseId: caseId,
      caseVersion: current.session.caseVersion,
      startedAt: current.session.startedAt,
      updatedAt: now,
      state: e.toJson(),
    );
    state = AsyncData(EncounterSession(s, e));
    await ref.read(caseSessionRepositoryProvider).save(s);
    ref.invalidate(activeCaseSessionProvider(caseId));
  }

  Future<void> ask(String question, {String? intentId}) =>
      _apply((e, now) => e.ask(question, now, intentId: intentId));

  Future<void> perform(String itemId) =>
      _apply((e, now) => e.perform(itemId, now));

  Future<void> request(String name) => _apply((e, now) => e.request(name, now));

  Future<void> editDraft(EncounterDraft Function(EncounterDraft d) f) =>
      _apply((e, _) => e.withDraft(f(e.draft)));

  /// Scores and closes the session. Returns its id for the report.
  Future<String> submit() async {
    final current = state.requireValue;
    final c = (await ref.read(clinicalCaseProvider(caseId).future))!;
    final report = CaseScorer.score(c, current.encounter);
    final now = ref.read(clockProvider)();
    final s = CaseSession(
      id: current.session.id,
      caseId: caseId,
      caseVersion: current.session.caseVersion,
      startedAt: current.session.startedAt,
      updatedAt: now,
      completedAt: now,
      state: current.encounter.toJson(),
      score: report.overall,
      safetyFlagged: report.capped,
    );
    await ref.read(caseSessionRepositoryProvider).save(s);
    ref
      ..invalidate(activeCaseSessionProvider(caseId))
      ..invalidate(caseHistoryProvider(caseId));
    return s.id;
  }
}

final encounterProvider = AsyncNotifierProvider.autoDispose
    .family<EncounterController, EncounterSession, String>(
      EncounterController.new,
    );

class CaseReportView {
  const CaseReportView(this.session, this.encounter, this.report);

  final CaseSession session;
  final Encounter encounter;
  final CaseReport report;
}

/// The report for a completed session, recomputed from its timeline.
final caseReportProvider = FutureProvider.family<CaseReportView?, String>((
  ref,
  sessionId,
) async {
  final s = await ref.watch(caseSessionRepositoryProvider).session(sessionId);
  if (s == null || !s.isComplete) return null;
  final c = await ref.watch(clinicalCaseProvider(s.caseId).future);
  if (c == null || c.version != s.caseVersion) return null;
  final e = Encounter.fromJson(c, s.state);
  return CaseReportView(s, e, CaseScorer.score(c, e));
});
