import 'clinical_case.dart';
import 'intent_matcher.dart';

enum EventKind { question, exam }

/// One learner action on the examination timeline.
class EncounterEvent {
  const EncounterEvent({
    required this.kind,
    required this.at,
    this.input,
    this.targetId,
    this.match = MatchKind.matched,
    this.repeat = false,
    this.spoken = false,
  });

  factory EncounterEvent.fromJson(Map<String, dynamic> j) => EncounterEvent(
    kind: EventKind.values.byName(j['kind'] as String),
    at: DateTime.parse(j['at'] as String).toLocal(),
    input: j['input'] as String?,
    targetId: j['target'] as String?,
    match: MatchKind.values.byName(j['match'] as String? ?? 'matched'),
    repeat: j['repeat'] as bool? ?? false,
    spoken: j['spoken'] as bool? ?? false,
  );

  final EventKind kind;
  final DateTime at;

  /// What the learner typed or said; null for a guided question or a tap.
  final String? input;

  /// Intent or exam item id; null when the question was not understood.
  final String? targetId;
  final MatchKind match;

  /// A recalled assessment that had already been performed.
  final bool repeat;

  /// The input came from speech recognition (kept for reviewing recognition
  /// quality; never used in scoring).
  final bool spoken;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'at': at.toUtc().toIso8601String(),
    'input': ?input,
    'target': ?targetId,
    if (kind == EventKind.question || input != null) 'match': match.name,
    if (repeat) 'repeat': true,
    if (spoken) 'spoken': true,
  };
}

/// The learner's assessment and plan, editable until submission.
class EncounterDraft {
  const EncounterDraft({
    this.impression = '',
    this.differentials = '',
    this.evidence = const {},
    this.management = const {},
    this.note = const {},
  });

  factory EncounterDraft.fromJson(Map<String, dynamic> j) => EncounterDraft(
    impression: j['impression'] as String? ?? '',
    differentials: j['differentials'] as String? ?? '',
    evidence: {for (final e in j['evidence'] as List? ?? const []) e as String},
    management: {
      for (final m in j['management'] as List? ?? const []) m as String,
    },
    note: {
      for (final s in SoapSection.values)
        if ((j['note'] as Map?)?[s.name] case final String text) s: text,
    },
  );

  final String impression;

  /// Free text; one differential per line or separated by commas.
  final String differentials;

  /// Discovered history intents and exam items the learner cites.
  final Set<String> evidence;
  final Set<String> management;

  /// The learner's SOAP note, by section.
  final Map<SoapSection, String> note;

  List<String> get differentialList => [
    for (final d in differentials.split(RegExp(r'[\n,;]')))
      if (d.trim().isNotEmpty) d.trim(),
  ];

  EncounterDraft copyWith({
    String? impression,
    String? differentials,
    Set<String>? evidence,
    Set<String>? management,
    Map<SoapSection, String>? note,
  }) => EncounterDraft(
    impression: impression ?? this.impression,
    differentials: differentials ?? this.differentials,
    evidence: evidence ?? this.evidence,
    management: management ?? this.management,
    note: note ?? this.note,
  );

  Map<String, dynamic> toJson() => {
    'impression': impression,
    'differentials': differentials,
    'evidence': evidence.toList(),
    'management': management.toList(),
    'note': {for (final e in note.entries) e.key.name: e.value},
  };
}

/// A history question and the simulator's answer. [intent] is null when the
/// question was not understood, and then no case fact is given.
class HistoryExchange {
  const HistoryExchange({
    required this.question,
    required this.match,
    required this.intent,
  });

  final String question;
  final MatchKind match;
  final HistoryIntent? intent;
}

/// An assessment named from memory and its outcome. [item] is null when
/// the case has no such assessment.
class ExamRequest {
  const ExamRequest({
    required this.input,
    required this.match,
    required this.item,
    this.repeat = false,
  });

  final String? input;

  /// Named again after it was already performed.
  final bool repeat;
  final MatchKind match;
  final ExamItem? item;
}

/// A finding the learner has obtained, which can be cited as evidence.
class DiscoveredFinding {
  const DiscoveredFinding({
    required this.id,
    required this.label,
    required this.text,
    required this.abnormal,
  });

  final String id;
  final String label;
  final String text;
  final bool abnormal;
}

/// An encounter with one case (spec §18.3–18.14).
///
/// Holds the case facts and the learner's timeline. Everything the UI shows
/// comes from [exchanges], [performed] and [discovered], which contain only
/// facts the learner asked or assessed for.
class Encounter {
  const Encounter(
    this._case, {
    this.events = const [],
    this.draft = const EncounterDraft(),
    this.difficulty = CaseDifficulty.intermediate,
  });

  factory Encounter.fromJson(ClinicalCase c, Map<String, dynamic> j) =>
      Encounter(
        c,
        events: [
          for (final e in j['events'] as List? ?? const [])
            EncounterEvent.fromJson((e as Map).cast<String, dynamic>()),
        ],
        draft: EncounterDraft.fromJson(
          (j['draft'] as Map?)?.cast<String, dynamic>() ?? const {},
        ),
        difficulty: CaseDifficulty.parse(j['difficulty'] as String?),
      );

  final ClinicalCase _case;
  final List<EncounterEvent> events;
  final EncounterDraft draft;
  final CaseDifficulty difficulty;

  /// Difficulty can change only before the first action.
  bool get started => events.isNotEmpty;

  Encounter withDifficulty(CaseDifficulty d) {
    if (started) throw StateError('Difficulty is fixed once started');
    return Encounter(_case, draft: draft, difficulty: d);
  }

  /// Beginner: suggestions always shown. Intermediate: on request.
  /// Advanced: none.
  bool get offersSuggestions => difficulty != CaseDifficulty.advanced;
  bool get suggestionsShownByDefault => difficulty == CaseDifficulty.beginner;

  /// Advanced learners name assessments from memory.
  bool get examByRecall => difficulty == CaseDifficulty.advanced;

  /// Beginners get a teaching note after each assessment.
  bool get showsTeachingNotes => difficulty == CaseDifficulty.beginner;

  String get caseId => _case.caseId;
  int get caseVersion => _case.version;

  /// Questions offered as guided prompts. Their wording never contains a
  /// finding.
  List<HistoryIntent> get suggestedQuestions =>
      offersSuggestions ? _case.history : const [];

  /// Recognizer vocabulary hints for history questions: the intents'
  /// question words. They contain no findings.
  List<String> get questionPhrases => {
    for (final h in _case.history)
      for (final g in h.keywords)
        for (final k in g) k.replaceAll('*', ''),
  }.toList();

  /// Recognizer hints for naming assessments: every label and alias.
  List<String> get examPhrases => [
    for (final x in _case.exam) ...[x.label, ...x.aliases],
  ];

  /// Assessments listed for choosing; results stay hidden until performed.
  /// Beginners see only relevant ones; advanced learners see none.
  List<ExamItem> get examOptions => switch (difficulty) {
    CaseDifficulty.beginner => [
      for (final x in _case.exam)
        if (x.relevance != Relevance.unnecessary &&
            x.relevance != Relevance.contraindicated)
          x,
    ],
    CaseDifficulty.intermediate => _case.exam,
    CaseDifficulty.advanced => const [],
  };

  /// Treatment and disposition options, in authored order.
  List<ManagementOption> get managementOptions => _case.management;

  /// Asks a history question, typed or [spoken], or a guided one by
  /// [intentId].
  Encounter ask(
    String question,
    DateTime at, {
    String? intentId,
    bool spoken = false,
  }) {
    final IntentMatch m = intentId != null
        ? _guided(intentId)
        : IntentMatcher.match(_case.history, question);
    return _with(
      EncounterEvent(
        kind: EventKind.question,
        at: at,
        input: intentId == null ? question.trim() : null,
        targetId: m.intent?.id,
        match: m.kind,
        spoken: spoken && intentId == null,
      ),
    );
  }

  IntentMatch _guided(String id) {
    final intent = _case.intent(id);
    if (intent == null) throw ArgumentError.value(id, 'intentId');
    return IntentMatch.forIntent(intent);
  }

  Encounter perform(String itemId, DateTime at) {
    if (_case.examItem(itemId) == null) {
      throw ArgumentError.value(itemId, 'itemId');
    }
    if (isPerformed(itemId)) return this;
    return _with(
      EncounterEvent(kind: EventKind.exam, at: at, targetId: itemId),
    );
  }

  /// Performs an assessment named from memory. A name the case does not
  /// know is recorded, and reveals nothing.
  Encounter request(String name, DateTime at, {bool spoken = false}) {
    final m = ExamMatcher.match(_case.exam, name);
    if (m.item != null && isPerformed(m.item!.id)) {
      return _with(
        EncounterEvent(
          kind: EventKind.exam,
          at: at,
          input: name.trim(),
          targetId: m.item!.id,
          match: MatchKind.matched,
          repeat: true,
          spoken: spoken,
        ),
      );
    }
    return _with(
      EncounterEvent(
        kind: EventKind.exam,
        at: at,
        input: name.trim(),
        targetId: m.item?.id,
        match: m.kind,
        spoken: spoken,
      ),
    );
  }

  /// Assessment requests in order, for the free-recall view.
  List<ExamRequest> get examRequests => [
    for (final e in events)
      if (e.kind == EventKind.exam)
        ExamRequest(
          input: e.input,
          match: e.match,
          item: e.targetId == null ? null : _case.examItem(e.targetId!),
          repeat: e.repeat,
        ),
  ];

  Encounter withDraft(EncounterDraft d) =>
      Encounter(_case, events: events, draft: d, difficulty: difficulty);

  Encounter _with(EncounterEvent e) => Encounter(
    _case,
    events: [...events, e],
    draft: draft,
    difficulty: difficulty,
  );

  List<HistoryExchange> get exchanges => [
    for (final e in events)
      if (e.kind == EventKind.question)
        HistoryExchange(
          question: e.input ?? _case.intent(e.targetId!)?.prompt ?? e.targetId!,
          match: e.match,
          intent: e.targetId == null ? null : _case.intent(e.targetId!),
        ),
  ];

  Set<String> get askedIntents => {
    for (final e in events)
      if (e.kind == EventKind.question && e.targetId != null) e.targetId!,
  };

  bool isPerformed(String itemId) =>
      events.any((e) => e.kind == EventKind.exam && e.targetId == itemId);

  /// Performed exam items, in the order they were performed.
  List<ExamItem> get performed => [
    for (final e in events)
      if (e.kind == EventKind.exam && e.targetId != null && !e.repeat)
        ?_case.examItem(e.targetId!),
  ];

  /// Every fact obtained so far, history first, for citing as evidence.
  List<DiscoveredFinding> get discovered => [
    for (final id in askedIntents)
      if (_case.intent(id) case final h?)
        DiscoveredFinding(
          id: h.id,
          label: h.prompt,
          text: h.finding,
          abnormal: h.status == HistoryStatus.present,
        ),
    for (final e in performed)
      DiscoveredFinding(
        id: e.id,
        label: e.label,
        text: e.result,
        abnormal: e.abnormal,
      ),
  ];

  /// Note lines built only from what the learner obtained (history and
  /// exam) and chose (assessment and plan). [impressionLine] and
  /// [differentialsLine] format the assessment lines.
  Map<SoapSection, List<String>> noteFromEncounter({
    required String Function(String impression) impressionLine,
    required String Function(String list) differentialsLine,
  }) => {
    SoapSection.subjective: [
      for (final id in askedIntents) ?_case.intent(id)?.finding,
    ],
    SoapSection.objective: [for (final x in performed) examLine(x)],
    SoapSection.assessment: [
      if (draft.impression.trim().isNotEmpty)
        impressionLine(draft.impression.trim()),
      if (draft.differentialList.isNotEmpty)
        differentialsLine(draft.differentialList.join(', ')),
    ],
    SoapSection.plan: [
      for (final m in _case.management)
        if (draft.management.contains(m.id)) m.label,
    ],
  };

  static String examLine(ExamItem x) => '${x.label}: ${x.result}';

  /// Subjective and objective lines that come from obtained findings, for
  /// telling them apart from learner-entered text.
  Set<String> get obtainedLines => {
    for (final id in askedIntents) ?_case.intent(id)?.finding,
    for (final x in performed) examLine(x),
  };

  /// Adds generated lines that the note does not already contain.
  EncounterDraft filledNote(Map<SoapSection, List<String>> generated) {
    final note = {...draft.note};
    for (final MapEntry(key: s, value: lines) in generated.entries) {
      final existing = (note[s] ?? '').split('\n').map((l) => l.trim()).toSet();
      final add = [
        for (final l in lines)
          if (!existing.contains(l)) l,
      ];
      if (add.isEmpty) continue;
      final current = (note[s] ?? '').trimRight();
      note[s] = [if (current.isNotEmpty) current, ...add].join('\n');
    }
    return draft.copyWith(note: note);
  }

  /// A timeline entry's text: the question asked, or the assessment.
  String describe(EncounterEvent e) => switch (e.kind) {
    EventKind.question =>
      e.input ?? _case.intent(e.targetId ?? '')?.prompt ?? '',
    EventKind.exam =>
      e.targetId == null
          ? e.input ?? ''
          : _case.examItem(e.targetId!)?.label ?? e.targetId!,
  };

  Map<String, dynamic> toJson() => {
    'events': [for (final e in events) e.toJson()],
    'draft': draft.toJson(),
    'difficulty': difficulty.name,
  };
}
