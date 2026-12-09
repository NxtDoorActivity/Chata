import 'dart:math' as math;

import '../../learn/domain/exercise_grading.dart' show stableShuffle;
import 'exam_blueprint.dart';
import 'exam_question.dart';

enum ExamKind {
  baseline,
  practice;

  static ExamKind parse(String? v) =>
      values.where((k) => k.name == v).firstOrNull ?? practice;
}

/// Study mode gives feedback per question; exam mode gives none until
/// submission (spec §20.3). The baseline is always exam mode.
enum ExamMode {
  study,
  exam;

  static ExamMode parse(String? v) =>
      values.where((m) => m.name == v).firstOrNull ?? exam;
}

/// What the learner asked for.
class ExamSpec {
  const ExamSpec({
    required this.kind,
    required this.mode,
    required this.formatId,
    required this.questionCount,
    this.domainIds = const [],
    this.timeLimitSeconds,
  });

  factory ExamSpec.fromJson(Map<String, dynamic> j) => ExamSpec(
    kind: ExamKind.parse(j['kind'] as String?),
    mode: ExamMode.parse(j['mode'] as String?),
    formatId: j['formatId'] as String,
    questionCount: j['questionCount'] as int,
    domainIds: [...?(j['domainIds'] as List?)?.cast<String>()],
    timeLimitSeconds: j['timeLimitSeconds'] as int?,
  );

  final ExamKind kind;
  final ExamMode mode;
  final String formatId;
  final int questionCount;

  /// Empty means every domain.
  final List<String> domainIds;

  /// Null means untimed.
  final int? timeLimitSeconds;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'mode': mode.name,
    'formatId': formatId,
    'questionCount': questionCount,
    if (domainIds.isNotEmpty) 'domainIds': domainIds,
    'timeLimitSeconds': ?timeLimitSeconds,
  };
}

/// Picks and orders questions for a spec. Deterministic for a given seed;
/// the result is stored with the session, so resuming never re-draws.
abstract final class ExamAssembler {
  /// Questions of [bank] that fit [spec] at all.
  static List<ExamQuestion> pool(
    ExamSpec spec,
    ExamBlueprint blueprint,
    List<ExamQuestion> bank,
  ) => [
    for (final q in bank)
      if (q.blueprintId == blueprint.id &&
          (spec.domainIds.isEmpty || spec.domainIds.contains(q.domainId)))
        q,
  ];

  static ({List<String> questionIds, Map<String, List<String>> optionOrders})
  assemble(
    ExamSpec spec,
    ExamBlueprint blueprint,
    List<ExamQuestion> bank,
    String seed,
  ) {
    final byDomain = <String, List<ExamQuestion>>{};
    for (final q in pool(spec, blueprint, bank)) {
      (byDomain[q.domainId] ??= []).add(q);
    }
    for (final e in byDomain.entries) {
      e.value
        ..sort((a, b) => a.id.compareTo(b.id))
        ..setAll(0, stableShuffle(e.value, '$seed/${e.key}'));
    }
    final domains = [
      for (final d in blueprint.domains)
        if (byDomain.containsKey(d.id)) d,
    ];

    final quotas = spec.kind == ExamKind.baseline
        ? {
            for (final d in domains)
              d.id: math.min(
                blueprint.baseline?.perDomain ?? 0,
                byDomain[d.id]!.length,
              ),
          }
        : _quotas(spec.questionCount, domains, byDomain);

    final chosen = [
      for (final d in domains) ...byDomain[d.id]!.take(quotas[d.id] ?? 0),
    ];
    final ordered = chosen.length > 1
        ? stableShuffle(chosen, '$seed/order')
        : chosen;
    return (
      questionIds: [for (final q in ordered) q.id],
      optionOrders: {
        for (final q in ordered)
          q.id: [
            for (final o in stableShuffle(q.options, '$seed/${q.id}')) o.id,
          ],
      },
    );
  }

  /// Splits [count] across domains by blueprint weight (equal when weights
  /// are not configured), largest remainder first, then moves any share a
  /// domain cannot fill to domains with questions to spare.
  static Map<String, int> _quotas(
    int count,
    List<ExamDomain> domains,
    Map<String, List<ExamQuestion>> byDomain,
  ) {
    if (domains.isEmpty) return const {};
    final weighted = domains.every((d) => d.weight != null);
    final weights = [for (final d in domains) weighted ? d.weight! : 1.0];
    final sum = weights.reduce((a, b) => a + b);
    final exact = [for (final w in weights) count * w / sum];
    final quotas = [for (final e in exact) e.floor()];
    final byRemainder = List.generate(domains.length, (i) => i)
      ..sort((a, b) => (exact[b] - quotas[b]).compareTo(exact[a] - quotas[a]));
    final leftover = count - quotas.fold(0, (s, q) => s + q);
    for (var k = 0; k < leftover; k++) {
      quotas[byRemainder[k % domains.length]]++;
    }
    var spare = 0;
    for (var i = 0; i < domains.length; i++) {
      final available = byDomain[domains[i].id]!.length;
      if (quotas[i] > available) {
        spare += quotas[i] - available;
        quotas[i] = available;
      }
    }
    for (var i = 0; spare > 0 && i < domains.length; i++) {
      final room = byDomain[domains[i].id]!.length - quotas[i];
      final add = math.min(room, spare);
      quotas[i] += add;
      spare -= add;
    }
    return {for (var i = 0; i < domains.length; i++) domains[i].id: quotas[i]};
  }
}

/// One sitting of an exam. Immutable; every change returns a new session.
class ExamSession {
  const ExamSession({
    required this.id,
    required this.blueprintId,
    required this.spec,
    required this.questionIds,
    required this.optionOrders,
    required this.startedAt,
    required this.updatedAt,
    this.answers = const {},
    this.flagged = const {},
    this.checked = const {},
    this.hinted = const {},
    this.index = 0,
    this.elapsedSeconds = 0,
    this.questionSeconds = const {},
    this.acknowledgedAt,
    this.submittedAt,
  });

  factory ExamSession.fromJson(Map<String, dynamic> j) {
    DateTime? time(String k) =>
        j[k] == null ? null : DateTime.parse(j[k] as String).toLocal();
    Set<String> set(String k) => {...?(j[k] as List?)?.cast<String>()};
    return ExamSession(
      id: j['id'] as String,
      blueprintId: j['blueprintId'] as String,
      spec: ExamSpec.fromJson((j['spec'] as Map).cast()),
      questionIds: (j['questionIds'] as List).cast<String>(),
      optionOrders: {
        for (final e in (j['optionOrders'] as Map).entries)
          e.key as String: (e.value as List).cast<String>(),
      },
      startedAt: time('startedAt')!,
      updatedAt: time('updatedAt')!,
      answers: (j['answers'] as Map? ?? const {}).cast<String, String>(),
      flagged: set('flagged'),
      checked: set('checked'),
      hinted: set('hinted'),
      index: j['index'] as int? ?? 0,
      elapsedSeconds: j['elapsedSeconds'] as int? ?? 0,
      questionSeconds: (j['questionSeconds'] as Map? ?? const {})
          .cast<String, int>(),
      acknowledgedAt: time('acknowledgedAt'),
      submittedAt: time('submittedAt'),
    );
  }

  final String id;
  final String blueprintId;
  final ExamSpec spec;
  final List<String> questionIds;
  final Map<String, List<String>> optionOrders;
  final DateTime startedAt;
  final DateTime updatedAt;

  /// Question id to chosen option id.
  final Map<String, String> answers;
  final Set<String> flagged;

  /// Study mode: questions whose answer has been checked and is locked.
  final Set<String> checked;
  final Set<String> hinted;
  final int index;

  /// Time spent with the exam open, in total and per question.
  final int elapsedSeconds;
  final Map<String, int> questionSeconds;

  /// When the learner acknowledged the baseline integrity statement.
  final DateTime? acknowledgedAt;
  final DateTime? submittedAt;

  bool get isSubmitted => submittedAt != null;
  bool get isBaseline => spec.kind == ExamKind.baseline;
  bool get isStudy => spec.mode == ExamMode.study;

  /// Hints are offered only in study mode, never in the baseline.
  bool get allowsHints => isStudy && !isBaseline;
  bool get needsAcknowledgment => isBaseline && acknowledgedAt == null;

  /// Fewer questions than asked for, because the bank is too small.
  int get shortfall => math.max(0, requestedCount - questionIds.length);
  int get requestedCount => spec.questionCount;

  String get currentId => questionIds[index];
  int get answeredCount => answers.length;
  List<String> get unanswered => [
    for (final q in questionIds)
      if (!answers.containsKey(q)) q,
  ];

  int? get remainingSeconds => spec.timeLimitSeconds == null
      ? null
      : math.max(0, spec.timeLimitSeconds! - elapsedSeconds);
  bool get timeUp => remainingSeconds == 0;

  bool canChange(String questionId) =>
      !isSubmitted && !needsAcknowledgment && !checked.contains(questionId);

  ExamSession _copy({
    DateTime? updatedAt,
    Map<String, String>? answers,
    Set<String>? flagged,
    Set<String>? checked,
    Set<String>? hinted,
    int? index,
    int? elapsedSeconds,
    Map<String, int>? questionSeconds,
    DateTime? acknowledgedAt,
    DateTime? submittedAt,
  }) => ExamSession(
    id: id,
    blueprintId: blueprintId,
    spec: spec,
    questionIds: questionIds,
    optionOrders: optionOrders,
    startedAt: startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    answers: answers ?? this.answers,
    flagged: flagged ?? this.flagged,
    checked: checked ?? this.checked,
    hinted: hinted ?? this.hinted,
    index: index ?? this.index,
    elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    questionSeconds: questionSeconds ?? this.questionSeconds,
    acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
    submittedAt: submittedAt ?? this.submittedAt,
  );

  ExamSession acknowledge(DateTime now) => acknowledgedAt != null
      ? this
      : _copy(acknowledgedAt: now, updatedAt: now);

  ExamSession answer(String questionId, String optionId, DateTime now) {
    if (!canChange(questionId) ||
        !(optionOrders[questionId]?.contains(optionId) ?? false)) {
      return this;
    }
    return _copy(answers: {...answers, questionId: optionId}, updatedAt: now);
  }

  ExamSession clear(String questionId, DateTime now) =>
      !canChange(questionId) || !answers.containsKey(questionId)
      ? this
      : _copy(answers: {...answers}..remove(questionId), updatedAt: now);

  ExamSession toggleFlag(String questionId, DateTime now) => isSubmitted
      ? this
      : _copy(
          flagged: flagged.contains(questionId)
              ? ({...flagged}..remove(questionId))
              : {...flagged, questionId},
          updatedAt: now,
        );

  /// Study mode only: locks the answer and reveals feedback for it.
  ExamSession check(String questionId, DateTime now) =>
      !isStudy || isSubmitted || !answers.containsKey(questionId)
      ? this
      : _copy(checked: {...checked, questionId}, updatedAt: now);

  ExamSession showHint(String questionId, DateTime now) =>
      !allowsHints || isSubmitted
      ? this
      : _copy(hinted: {...hinted, questionId}, updatedAt: now);

  ExamSession goTo(int i, DateTime now) =>
      i < 0 || i >= questionIds.length || i == index
      ? this
      : _copy(index: i, updatedAt: now);

  /// Adds open time to the total and to the current question.
  ExamSession tick(int seconds, DateTime now) =>
      isSubmitted || needsAcknowledgment || seconds <= 0
      ? this
      : _copy(
          elapsedSeconds: elapsedSeconds + seconds,
          questionSeconds: {
            ...questionSeconds,
            currentId: (questionSeconds[currentId] ?? 0) + seconds,
          },
          updatedAt: now,
        );

  ExamSession submit(DateTime now) =>
      isSubmitted ? this : _copy(submittedAt: now, updatedAt: now);

  Map<String, dynamic> toJson() => {
    'id': id,
    'blueprintId': blueprintId,
    'spec': spec.toJson(),
    'questionIds': questionIds,
    'optionOrders': optionOrders,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'answers': answers,
    'flagged': flagged.toList(),
    'checked': checked.toList(),
    'hinted': hinted.toList(),
    'index': index,
    'elapsedSeconds': elapsedSeconds,
    'questionSeconds': questionSeconds,
    'acknowledgedAt': ?acknowledgedAt?.toUtc().toIso8601String(),
    'submittedAt': ?submittedAt?.toUtc().toIso8601String(),
  };
}
