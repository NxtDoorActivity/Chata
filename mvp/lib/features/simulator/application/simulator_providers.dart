import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../app/app_state.dart';
import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../../content/data/content_repository.dart';
import '../../learn/application/learn_providers.dart';
import '../../learn/application/achievements.dart';
import '../../learn/application/review_providers.dart';
import '../../learn/domain/curriculum.dart';
import '../../learn/domain/engagement.dart';
import '../../learn/domain/mastery.dart';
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

  /// Every completed session of every case.
  Future<List<CaseSession>> allCompleted();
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
  Future<List<CaseSession>> allCompleted() async => [
    for (final r in await _db.db.query(
      'user_case_session',
      where: 'completed_at IS NOT NULL',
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
  Future<List<CaseSession>> allCompleted() async =>
      sessions.values.where((s) => s.isComplete).toList()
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

/// Every installed case's facts.
final allCasesProvider = FutureProvider<List<ClinicalCase>>((ref) async {
  await ref.watch(bootstrapProvider.future);
  return [
    for (final i
        in await ref
            .watch(contentRepositoryProvider)
            .itemsOfType(
              'clinicalCase',
              locale: ref.watch(contentLocaleProvider),
            ))
      ClinicalCase.fromContent(i),
  ];
});

final completedCasesProvider = FutureProvider<List<CaseSession>>((ref) {
  ref.watch(progressVersionProvider);
  return ref.watch(caseSessionRepositoryProvider).allCompleted();
});

/// Completed cases as activity, for XP, streaks and achievements.
final caseActivityProvider = FutureProvider<List<ActivityRecord>>(
  (ref) async => [
    for (final s in await ref.watch(completedCasesProvider.future))
      ActivityRecord(
        exerciseId: s.caseId,
        answeredAt: s.completedAt!,
        score: s.score ?? 0,
        kind: ActivityKind.clinicalCase,
        safetyFlagged: s.safetyFlagged ?? false,
      ),
  ],
);

/// Each case's latest score, listed under every objective it applies
/// (DECISIONS D-023).
final caseEvidenceProvider = FutureProvider<Map<String, List<double>>>((
  ref,
) async {
  final latest = <String, double>{};
  for (final s in await ref.watch(completedCasesProvider.future)) {
    latest.putIfAbsent(s.caseId, () => s.score ?? 0);
  }
  final evidence = <String, List<double>>{};
  for (final c in await ref.watch(allCasesProvider.future)) {
    final score = latest[c.caseId];
    if (score == null) continue;
    for (final o in c.objectiveIds) {
      (evidence[o] ??= []).add(score);
    }
  }
  return evidence;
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

  Future<void> ask(String question, {String? intentId, bool spoken = false}) =>
      _apply(
        (e, now) => e.ask(question, now, intentId: intentId, spoken: spoken),
      );

  Future<void> perform(String itemId) =>
      _apply((e, now) => e.perform(itemId, now));

  Future<void> request(String name, {bool spoken = false}) =>
      _apply((e, now) => e.request(name, now, spoken: spoken));

  Future<void> editDraft(EncounterDraft Function(EncounterDraft d) f) =>
      _apply((e, _) => e.withDraft(f(e.draft)));

  Future<(int, Map<String, MasteryLevel>)> _progress(ClinicalCase c) async {
    final xp = Xp.total(await ref.read(activityProvider.future));
    final levels = {
      for (final l in await ref.read(masteryProvider.future))
        for (final (o, m) in l.objectives)
          if (c.objectiveIds.contains(o.id)) o.id: m.level,
    };
    return (xp, levels);
  }

  /// Scores and closes the session, then records what it changed: XP
  /// earned, mastery before and after for the case's objectives, and
  /// lessons to revisit. Returns the session id for the report.
  Future<String> submit() async {
    final current = state.requireValue;
    final c = (await ref.read(clinicalCaseProvider(caseId).future))!;
    final report = CaseScorer.score(c, current.encounter);
    final (xpBefore, before) = await _progress(c);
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
    final repo = ref.read(caseSessionRepositoryProvider);
    await repo.save(s);
    ref.read(progressVersionProvider.notifier).bump();

    final (xpAfter, after) = await _progress(c);
    final lessons = await ref.read(allLessonsProvider.future);
    final progress = CaseProgress(
      xp: xpAfter - xpBefore,
      mastery: [
        for (final MapEntry(key: id, value: level) in after.entries)
          MasteryChange(id, before[id] ?? MasteryLevel.unassessed, level),
      ],
      recommendedLessonIds: [
        for (final l in lessons)
          if (l.objectives.any(
            (o) =>
                (after[o.id]?.index ?? MasteryLevel.proficient.index) <
                MasteryLevel.proficient.index,
          ))
            l.id,
      ],
    );
    await repo.save(
      CaseSession(
        id: s.id,
        caseId: s.caseId,
        caseVersion: s.caseVersion,
        startedAt: s.startedAt,
        updatedAt: s.updatedAt,
        completedAt: s.completedAt,
        state: {...s.state, 'progress': progress.toJson()},
        score: s.score,
        safetyFlagged: s.safetyFlagged,
      ),
    );
    await ref.read(achievementsProvider.notifier).sync();
    ref
      ..invalidate(activeCaseSessionProvider(caseId))
      ..invalidate(caseHistoryProvider(caseId))
      ..invalidate(completedCasesProvider);
    return s.id;
  }
}

final encounterProvider = AsyncNotifierProvider.autoDispose
    .family<EncounterController, EncounterSession, String>(
      EncounterController.new,
    );

class MasteryChange {
  const MasteryChange(this.objectiveId, this.before, this.after);

  final String objectiveId;
  final MasteryLevel before;
  final MasteryLevel after;
}

/// What a completed case changed in the learner's progress, recorded at
/// submission because mastery moves on afterwards.
class CaseProgress {
  const CaseProgress({
    required this.xp,
    required this.mastery,
    required this.recommendedLessonIds,
  });

  factory CaseProgress.fromJson(Map<String, dynamic> j) => CaseProgress(
    xp: j['xp'] as int,
    mastery: [
      for (final m in j['mastery'] as List)
        MasteryChange(
          (m as Map)['objective'] as String,
          MasteryLevel.values.byName(m['before'] as String),
          MasteryLevel.values.byName(m['after'] as String),
        ),
    ],
    recommendedLessonIds: [
      for (final id in j['recommended'] as List) id as String,
    ],
  );

  final int xp;
  final List<MasteryChange> mastery;
  final List<String> recommendedLessonIds;

  Map<String, dynamic> toJson() => {
    'xp': xp,
    'mastery': [
      for (final m in mastery)
        {
          'objective': m.objectiveId,
          'before': m.before.name,
          'after': m.after.name,
        },
    ],
    'recommended': recommendedLessonIds,
  };
}

class CaseReportView {
  const CaseReportView(
    this.session,
    this.encounter,
    this.report, {
    this.progress,
    this.objectives = const {},
    this.lessons = const [],
  });

  final CaseSession session;
  final Encounter encounter;
  final CaseReport report;
  final CaseProgress? progress;

  /// Objective texts by id, for the mastery lines.
  final Map<String, String> objectives;
  final List<Lesson> lessons;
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
  final progress = switch (s.state['progress']) {
    final Map<String, dynamic> p => CaseProgress.fromJson(p),
    _ => null,
  };
  final lessons = await ref.watch(allLessonsProvider.future);
  return CaseReportView(
    s,
    e,
    CaseScorer.score(c, e),
    progress: progress,
    objectives: {
      for (final l in lessons)
        for (final o in l.objectives) o.id: o.text,
    },
    lessons: [
      for (final id in progress?.recommendedLessonIds ?? const <String>[])
        ?lessons.where((l) => l.id == id).firstOrNull,
    ],
  );
});
