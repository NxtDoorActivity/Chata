import '../../content/domain/content.dart';
import '../../learn/domain/recall_grading.dart';

/// What the patient's answer to a history question establishes (spec §18.3).
enum HistoryStatus { present, absent, patientUnknown }

/// How much an assessment or question matters for this case, as set by the
/// case's reviewed rubric.
enum Relevance { key, supporting, routine, unnecessary, contraindicated }

enum ExamCategory { observation, palpation, rom, strength, specialTest, neuro }

/// Palpation outcomes (spec §18.5). Other categories are normal or abnormal.
enum PalpationFinding { pointTender, diffuseTender, alteredSensation, normal }

enum ManagementKind { appropriate, acceptable, unnecessary, unsafe }

enum SoapSection { subjective, objective, assessment, plan }

/// How much guidance an encounter gives (spec §18.13). Findings are the
/// same at every level; only prompts and how assessments are chosen differ.
enum CaseDifficulty {
  beginner,
  intermediate,
  advanced;

  static CaseDifficulty parse(String? name) =>
      values.asNameMap()[name] ?? intermediate;
}

T _enum<T extends Enum>(List<T> values, Object? name, T fallback) =>
    name == null ? fallback : values.byName(name as String);

List<String> _strings(Object? list) => [
  for (final s in list as List? ?? const []) s as String,
];

List<Map<String, dynamic>> _maps(Object? list) => [
  for (final m in list as List? ?? const []) (m as Map).cast<String, dynamic>(),
];

/// A history question the case can answer, with its predetermined reply.
class HistoryIntent {
  const HistoryIntent({
    required this.id,
    required this.prompt,
    required this.keywords,
    required this.status,
    required this.reply,
    required this.finding,
    required this.relevance,
    required this.redFlag,
  });

  factory HistoryIntent.fromJson(Map<String, dynamic> j) => HistoryIntent(
    id: j['id'] as String,
    prompt: j['prompt'] as String,
    keywords: [for (final g in j['keywords'] as List) _strings(g)],
    status: _enum(HistoryStatus.values, j['status'], HistoryStatus.present),
    reply: j['reply'] as String,
    finding: j['finding'] as String,
    relevance: _enum(Relevance.values, j['relevance'], Relevance.routine),
    redFlag: j['redFlag'] as bool? ?? false,
  );

  final String id;

  /// Suggested wording, offered as a guided question.
  final String prompt;

  /// Groups of keywords; a question matches when every group has a word in
  /// it. A trailing `*` matches any ending ("swell*").
  final List<List<String>> keywords;
  final HistoryStatus status;

  /// What the patient says.
  final String reply;

  /// The clinical fact, phrased for documentation and the report.
  final String finding;
  final Relevance relevance;

  /// Screens for a red flag; not asking it is reported under safety.
  final bool redFlag;
}

/// One assessment the learner can perform, with its predetermined result.
class ExamItem {
  const ExamItem({
    required this.id,
    required this.category,
    required this.label,
    required this.aliases,
    required this.result,
    required this.abnormal,
    required this.palpation,
    required this.patientResponse,
    required this.relevance,
    required this.feedback,
  });

  factory ExamItem.fromJson(Map<String, dynamic> j) {
    final palpation = j['palpation'] == null
        ? null
        : PalpationFinding.values.byName(j['palpation'] as String);
    return ExamItem(
      id: j['id'] as String,
      category: ExamCategory.values.byName(j['category'] as String),
      label: j['label'] as String,
      aliases: _strings(j['aliases']),
      result: j['result'] as String,
      abnormal:
          j['abnormal'] as bool? ??
          (palpation != null && palpation != PalpationFinding.normal),
      palpation: palpation,
      patientResponse: j['patientResponse'] as String?,
      relevance: _enum(Relevance.values, j['relevance'], Relevance.routine),
      feedback: j['feedback'] as String?,
    );
  }

  final String id;
  final ExamCategory category;
  final String label;

  /// Other names, for searching.
  final List<String> aliases;

  /// The finding shown once performed.
  final String result;
  final bool abnormal;

  /// Set for palpation items.
  final PalpationFinding? palpation;
  final String? patientResponse;
  final Relevance relevance;

  /// Teaching note for the report.
  final String? feedback;
}

/// A primary impression the case accepts (credit 1), partly accepts, or
/// knows to be wrong (credit 0), with feedback for each.
class Impression {
  const Impression({
    required this.id,
    required this.display,
    required this.accepted,
    required this.credit,
    required this.feedback,
  });

  factory Impression.fromJson(Map<String, dynamic> j) => Impression(
    id: j['id'] as String,
    display: j['display'] as String,
    accepted: _strings(j['accepted']),
    credit: (j['credit'] as num).toDouble(),
    feedback: j['feedback'] as String,
  );

  final String id;
  final String display;
  final List<String> accepted;
  final double credit;
  final String feedback;
}

class Differential {
  const Differential({
    required this.id,
    required this.display,
    required this.accepted,
    required this.plausible,
    required this.feedback,
  });

  factory Differential.fromJson(Map<String, dynamic> j) => Differential(
    id: j['id'] as String,
    display: j['display'] as String,
    accepted: _strings(j['accepted']),
    plausible: j['plausible'] as bool,
    feedback: j['feedback'] as String,
  );

  final String id;
  final String display;
  final List<String> accepted;

  /// Reasonable to consider for this presentation.
  final bool plausible;
  final String feedback;
}

class ManagementOption {
  const ManagementOption({
    required this.id,
    required this.label,
    required this.kind,
    required this.safetyCritical,
    required this.feedback,
  });

  factory ManagementOption.fromJson(Map<String, dynamic> j) => ManagementOption(
    id: j['id'] as String,
    label: j['label'] as String,
    kind: ManagementKind.values.byName(j['kind'] as String),
    safetyCritical: j['safetyCritical'] as bool? ?? false,
    feedback: j['feedback'] as String,
  );

  final String id;
  final String label;
  final ManagementKind kind;

  /// Must be chosen; leaving it out is a safety issue.
  final bool safetyCritical;
  final String feedback;
}

/// A fact a good note documents in one section (spec §18.12).
class DocumentationItem {
  const DocumentationItem({
    required this.id,
    required this.section,
    required this.display,
    required this.accepted,
    this.keywords = const [],
    this.conflicts = const [],
    this.source,
  });

  factory DocumentationItem.fromJson(Map<String, dynamic> j) =>
      DocumentationItem(
        id: j['id'] as String,
        section: SoapSection.values.byName(j['section'] as String),
        display: j['display'] as String,
        accepted: _strings(j['accepted']),
        keywords: [
          for (final g in j['keywords'] as List? ?? const []) _strings(g),
        ],
        conflicts: _strings(j['conflicts']),
        source: j['source'] as String?,
      );

  final String id;
  final SoapSection section;
  final String display;

  /// Phrases that document it.
  final List<String> accepted;

  /// Alternatively, keyword groups that must all appear in one clause
  /// ("Hawkins–Kennedy, Neer's and empty can tests positive"), unless the
  /// clause also has a [conflicts] word, in which case it is not credited.
  final List<List<String>> keywords;
  final List<String> conflicts;

  /// The history intent or exam item it comes from. Documenting it without
  /// having obtained it is flagged.
  final String? source;
}

/// A statement that contradicts the case, with feedback.
class InaccurateStatement {
  const InaccurateStatement({
    required this.section,
    required this.forms,
    required this.feedback,
  });

  factory InaccurateStatement.fromJson(Map<String, dynamic> j) =>
      InaccurateStatement(
        section: SoapSection.values.byName(j['section'] as String),
        forms: _strings(j['forms']),
        feedback: j['feedback'] as String,
      );

  final SoapSection section;
  final List<String> forms;
  final String feedback;
}

class DocumentationRubric {
  const DocumentationRubric({
    this.items = const [],
    this.inaccurate = const [],
    this.example = const {},
  });

  factory DocumentationRubric.fromJson(Map<String, dynamic>? j) => j == null
      ? const DocumentationRubric()
      : DocumentationRubric(
          items: [
            for (final i in _maps(j['items'])) DocumentationItem.fromJson(i),
          ],
          inaccurate: [
            for (final i in _maps(j['inaccurate']))
              InaccurateStatement.fromJson(i),
          ],
          example: {
            for (final s in SoapSection.values)
              if ((j['example'] as Map?)?[s.name] case final String text)
                s: text,
          },
        );

  final List<DocumentationItem> items;
  final List<InaccurateStatement> inaccurate;

  /// The approved example note, shown after submission.
  final Map<SoapSection, String> example;

  bool get isEmpty => items.isEmpty;
}

/// Section weights for the overall score, and the cap applied when a safety
/// issue occurs.
class CaseScoring {
  const CaseScoring({
    this.history = 20,
    this.exam = 25,
    this.reasoning = 30,
    this.management = 25,
    this.documentation = 15,
    this.safetyCap = 0.5,
    this.differentialsExpected = 2,
  });

  factory CaseScoring.fromJson(Map<String, dynamic>? j) => j == null
      ? const CaseScoring()
      : CaseScoring(
          history: (j['history'] as num?)?.toDouble() ?? 20,
          exam: (j['exam'] as num?)?.toDouble() ?? 25,
          reasoning: (j['reasoning'] as num?)?.toDouble() ?? 30,
          management: (j['management'] as num?)?.toDouble() ?? 25,
          documentation: (j['documentation'] as num?)?.toDouble() ?? 15,
          safetyCap: (j['safetyCap'] as num?)?.toDouble() ?? 0.5,
          differentialsExpected: j['differentialsExpected'] as int? ?? 2,
        );

  final double history;
  final double exam;
  final double reasoning;
  final double management;

  /// Used only when the case has a documentation rubric.
  final double documentation;
  final double safetyCap;
  final int differentialsExpected;
}

/// The hidden facts of a clinical case (spec §18.16). Kept apart from
/// [ClinicalCaseIntro] so presenting screens never hold findings; only the
/// encounter engine reads this, and the UI sees a fact only after the
/// matching question or assessment.
class ClinicalCase {
  const ClinicalCase({
    required this.id,
    required this.caseId,
    required this.version,
    required this.isDemo,
    this.objectiveIds = const [],
    required this.history,
    required this.exam,
    required this.impressions,
    required this.impressionIgnoreWords,
    required this.differentials,
    required this.keyEvidence,
    required this.management,
    required this.scoring,
    required this.documentation,
    required this.summary,
  });

  factory ClinicalCase.fromContent(ContentItem item) {
    final p = item.payload;
    final reasoning = (p['reasoning'] as Map).cast<String, dynamic>();
    return ClinicalCase(
      id: item.id,
      caseId: p['caseId'] as String,
      version: item.version,
      isDemo: item.isDemo,
      objectiveIds: _strings(p['objectiveIds']),
      history: [for (final h in _maps(p['history'])) HistoryIntent.fromJson(h)],
      exam: [for (final e in _maps(p['exam'])) ExamItem.fromJson(e)],
      impressions: [
        for (final i in _maps(reasoning['impressions'])) Impression.fromJson(i),
      ],
      impressionIgnoreWords: _strings(reasoning['ignoreWords']),
      differentials: [
        for (final d in _maps(reasoning['differentials']))
          Differential.fromJson(d),
      ],
      keyEvidence: _strings(reasoning['keyEvidence']).toSet(),
      management: [
        for (final m in _maps(p['management'])) ManagementOption.fromJson(m),
      ],
      scoring: CaseScoring.fromJson(
        (p['scoring'] as Map?)?.cast<String, dynamic>(),
      ),
      documentation: DocumentationRubric.fromJson(
        (p['documentation'] as Map?)?.cast<String, dynamic>(),
      ),
      summary: p['summary'] as String,
    );
  }

  /// Content item id of these facts.
  final String id;

  /// The [ClinicalCaseIntro] these facts belong to.
  final String caseId;
  final int version;
  final bool isDemo;

  /// Lesson learning objectives the case applies; results feed their
  /// mastery. Kept with the facts because they can hint at the diagnosis.
  final List<String> objectiveIds;
  final List<HistoryIntent> history;
  final List<ExamItem> exam;
  final List<Impression> impressions;
  final List<String> impressionIgnoreWords;
  final List<Differential> differentials;

  /// History intent and exam item ids that support the expected impression.
  final Set<String> keyEvidence;
  final List<ManagementOption> management;
  final CaseScoring scoring;
  final DocumentationRubric documentation;

  /// Teaching summary, shown only in the report.
  final String summary;

  HistoryIntent? intent(String id) =>
      history.where((h) => h.id == id).firstOrNull;
  ExamItem? examItem(String id) => exam.where((e) => e.id == id).firstOrNull;

  /// Rubric for one impression: the others are its distractors, so the
  /// closest match wins and naming two scores neither (no hedging).
  AnswerRubric impressionRubric(Impression i) => AnswerRubric(
    id: i.id,
    components: [
      AnswerComponent(id: i.id, display: i.display, accepted: i.accepted),
    ],
    distractors: [
      for (final o in impressions)
        if (o.id != i.id) Distractor(forms: o.accepted, feedback: o.feedback),
    ],
    ignoreWords: impressionIgnoreWords,
  );
}
