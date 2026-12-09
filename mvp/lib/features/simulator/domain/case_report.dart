import '../../learn/domain/recall_grading.dart';
import 'clinical_case.dart';
import 'encounter.dart';
import 'intent_matcher.dart';

enum ReportSection { history, exam, reasoning, management, documentation }

enum SafetyIssueKind {
  unsafeAction,
  contraindicatedAssessment,
  missedCritical,
  missedRedFlag,
}

class SafetyIssue {
  const SafetyIssue(this.kind, this.label, this.feedback);

  final SafetyIssueKind kind;
  final String label;
  final String? feedback;

  /// Unsafe or contraindicated acts and missed critical actions cap the
  /// overall score; a missed red-flag question is reported without a cap.
  bool get capsScore => kind != SafetyIssueKind.missedRedFlag;
}

class SectionScore {
  const SectionScore(this.section, this.score, this.weight);

  final ReportSection section;

  /// 0–1.
  final double score;
  final double weight;
}

class ImpressionResult {
  const ImpressionResult({
    required this.answer,
    required this.credit,
    required this.matched,
    required this.hedged,
    required this.expected,
  });

  final String answer;
  final double credit;

  /// The impression the answer matched, if any.
  final Impression? matched;

  /// The answer named more than one impression.
  final bool hedged;

  /// Fully accepted impressions, shown after submission.
  final List<Impression> expected;
}

class DifferentialResult {
  const DifferentialResult({
    required this.plausibleNamed,
    required this.unlikelyNamed,
    required this.plausibleMissed,
    required this.unmatched,
    required this.score,
  });

  final List<Differential> plausibleNamed;
  final List<Differential> unlikelyNamed;
  final List<Differential> plausibleMissed;

  /// Entries that match nothing the case knows; neither credited nor judged.
  final List<String> unmatched;
  final double score;
}

class NoteLine {
  const NoteLine(this.text, {required this.fromExamination});

  final String text;

  /// Matches a finding the learner obtained, as generated; otherwise the
  /// learner wrote or changed it.
  final bool fromExamination;
}

class DocumentationResult {
  const DocumentationResult({
    required this.note,
    required this.documented,
    required this.missing,
    required this.inaccurate,
    required this.unassessed,
    required this.example,
    required this.score,
  });

  final Map<SoapSection, List<NoteLine>> note;
  final List<DocumentationItem> documented;
  final List<DocumentationItem> missing;
  final List<InaccurateStatement> inaccurate;

  /// Findings written in the note that the learner never obtained.
  final List<DocumentationItem> unassessed;
  final Map<SoapSection, String> example;
  final double score;

  bool get isEmpty => note.values.every((l) => l.isEmpty);
}

class ManagementLine {
  const ManagementLine(this.option, this.chosen);

  final ManagementOption option;
  final bool chosen;
}

/// The post-case performance report (spec §18.15). Computed from the case's
/// rubric and the learner's timeline, so it is the same every time.
class CaseReport {
  const CaseReport({
    required this.overall,
    required this.sections,
    required this.safety,
    required this.impression,
    required this.differentials,
    required this.evidenceCited,
    required this.evidenceMissed,
    required this.missedHistory,
    required this.missedExam,
    required this.unnecessaryExam,
    required this.management,
    required this.summary,
    required this.safetyCap,
    this.documentation,
  });

  /// 0–1, after any safety cap.
  final double overall;
  final List<SectionScore> sections;
  final List<SafetyIssue> safety;
  final ImpressionResult impression;
  final DifferentialResult differentials;

  /// Key evidence the learner cited.
  final List<String> evidenceCited;

  /// Key evidence not cited, as labels (revealed now the case is over).
  final List<String> evidenceMissed;
  final List<HistoryIntent> missedHistory;
  final List<ExamItem> missedExam;
  final List<ExamItem> unnecessaryExam;
  final List<ManagementLine> management;
  final String summary;

  /// The most the overall score can be when a safety issue caps it.
  final double safetyCap;

  /// Null when the case has no documentation rubric.
  final DocumentationResult? documentation;

  bool get capped => safety.any((s) => s.capsScore);

  double section(ReportSection s) =>
      sections.firstWhere((x) => x.section == s).score;
}

/// Scores a submitted encounter. Rules (DECISIONS D-020):
/// - History and exam: key items count 1, supporting 0.5; routine and
///   unnecessary items earn nothing and cost nothing.
/// - Reasoning: impression 50%, differentials 25%, cited key evidence 25%.
/// - Management: share of appropriate options chosen, less 0.25 for each
///   unnecessary one; acceptable options are neutral.
/// - An unsafe option, a contraindicated assessment or a missed
///   safety-critical option caps the overall score.
abstract final class CaseScorer {
  static CaseReport score(ClinicalCase c, Encounter e) {
    final asked = e.askedIntents;
    final performedIds = {for (final x in e.performed) x.id};
    final draft = e.draft;

    double coverage<T>(
      Iterable<T> items,
      Relevance Function(T) relevance,
      bool Function(T) done,
    ) {
      var total = 0.0, got = 0.0;
      for (final i in items) {
        final w = switch (relevance(i)) {
          Relevance.key => 1.0,
          Relevance.supporting => 0.5,
          _ => 0.0,
        };
        total += w;
        if (done(i)) got += w;
      }
      return total == 0 ? 1 : got / total;
    }

    final history = coverage(
      c.history,
      (h) => h.relevance,
      (h) => asked.contains(h.id),
    );
    final exam = coverage(
      c.exam,
      (x) => x.relevance,
      (x) => performedIds.contains(x.id),
    );

    final impression = _impression(c, draft.impression);
    final differentials = _differentials(c, draft.differentialList);
    final discovered = {...asked, ...performedIds};
    final cited = c.keyEvidence.intersection(
      draft.evidence.intersection(discovered),
    );
    final evidenceScore = c.keyEvidence.isEmpty
        ? 1.0
        : cited.length / c.keyEvidence.length;
    final reasoning =
        impression.credit * 0.5 +
        differentials.score * 0.25 +
        evidenceScore * 0.25;

    final appropriate = c.management.where(
      (m) => m.kind == ManagementKind.appropriate,
    );
    final chosen = draft.management;
    final unnecessaryChosen = c.management
        .where(
          (m) => m.kind == ManagementKind.unnecessary && chosen.contains(m.id),
        )
        .length;
    final management = appropriate.isEmpty
        ? 1.0
        : (appropriate.where((m) => chosen.contains(m.id)).length /
                      appropriate.length -
                  0.25 * unnecessaryChosen)
              .clamp(0.0, 1.0);

    final safety = [
      for (final m in c.management)
        if (m.kind == ManagementKind.unsafe && chosen.contains(m.id))
          SafetyIssue(SafetyIssueKind.unsafeAction, m.label, m.feedback),
      for (final x in e.performed)
        if (x.relevance == Relevance.contraindicated)
          SafetyIssue(
            SafetyIssueKind.contraindicatedAssessment,
            x.label,
            x.feedback,
          ),
      for (final m in c.management)
        if (m.safetyCritical && !chosen.contains(m.id))
          SafetyIssue(SafetyIssueKind.missedCritical, m.label, m.feedback),
      for (final h in c.history)
        if (h.redFlag && !asked.contains(h.id))
          SafetyIssue(SafetyIssueKind.missedRedFlag, h.prompt, h.finding),
    ];

    final documentation = c.documentation.isEmpty
        ? null
        : _documentation(c, e, discovered);

    final s = c.scoring;
    final sections = [
      SectionScore(ReportSection.history, history, s.history),
      SectionScore(ReportSection.exam, exam, s.exam),
      SectionScore(ReportSection.reasoning, reasoning, s.reasoning),
      SectionScore(ReportSection.management, management, s.management),
      if (documentation != null)
        SectionScore(
          ReportSection.documentation,
          documentation.score,
          s.documentation,
        ),
    ];
    final weights = sections.fold(0.0, (a, x) => a + x.weight);
    var overall =
        sections.fold(0.0, (a, x) => a + x.score * x.weight) / weights;
    if (safety.any((i) => i.capsScore) && overall > s.safetyCap) {
      overall = s.safetyCap;
    }

    String labelOf(String id) =>
        c.intent(id)?.finding ?? c.examItem(id)?.label ?? id;

    return CaseReport(
      overall: overall,
      sections: sections,
      safety: safety,
      impression: impression,
      differentials: differentials,
      evidenceCited: [for (final id in cited) labelOf(id)],
      evidenceMissed: [
        for (final id in c.keyEvidence)
          if (!cited.contains(id)) labelOf(id),
      ],
      missedHistory: [
        for (final h in c.history)
          if (h.relevance == Relevance.key && !asked.contains(h.id)) h,
      ],
      missedExam: [
        for (final x in c.exam)
          if (x.relevance == Relevance.key && !performedIds.contains(x.id)) x,
      ],
      unnecessaryExam: [
        for (final x in e.performed)
          if (x.relevance == Relevance.unnecessary) x,
      ],
      management: [
        for (final m in c.management) ManagementLine(m, chosen.contains(m.id)),
      ],
      summary: c.summary,
      safetyCap: s.safetyCap,
      documentation: documentation,
    );
  }

  /// Note text split into clauses, so a phrase never spans two sentences.
  static List<String> _clauses(String text) => [
    for (final c in text.split(RegExp(r'[.;\n]')))
      if (c.trim().isNotEmpty) c,
  ];

  static bool _says(String text, List<String> forms) => _clauses(text).any(
    (clause) =>
        RecallGrader.grade(
          AnswerRubric(
            id: 'note',
            components: [
              AnswerComponent(id: 'f', display: forms.first, accepted: forms),
            ],
          ),
          clause,
        ).score ==
        1,
  );

  static bool _documents(String text, DocumentationItem item) {
    if (_says(text, item.accepted)) return true;
    if (item.keywords.isEmpty) return false;
    return _clauses(text).any(
      (clause) =>
          IntentMatcher.mentionsAll(clause, item.keywords) &&
          !IntentMatcher.mentionsAny(clause, item.conflicts),
    );
  }

  /// Documentation: the share of rubric items documented, less 0.25 for
  /// each inaccurate statement and each finding documented without having
  /// been obtained (spec §18.12).
  static DocumentationResult _documentation(
    ClinicalCase c,
    Encounter e,
    Set<String> discovered,
  ) {
    final note = e.draft.note;
    final rubric = c.documentation;
    final obtained = e.obtainedLines;
    final documented = <DocumentationItem>[];
    final missing = <DocumentationItem>[];
    final unassessed = <DocumentationItem>[];
    for (final item in rubric.items) {
      final said = _documents(note[item.section] ?? '', item);
      if (!said) {
        missing.add(item);
      } else if (item.source != null && !discovered.contains(item.source)) {
        unassessed.add(item);
      } else {
        documented.add(item);
      }
    }
    final inaccurate = [
      for (final i in rubric.inaccurate)
        if (_says(note[i.section] ?? '', i.forms)) i,
    ];
    final lines = {
      for (final s in SoapSection.values)
        s: [
          for (final l in (note[s] ?? '').split('\n'))
            if (l.trim().isNotEmpty)
              NoteLine(
                l.trim(),
                fromExamination:
                    (s == SoapSection.subjective ||
                        s == SoapSection.objective) &&
                    obtained.contains(l.trim()),
              ),
        ],
    };
    final empty = lines.values.every((l) => l.isEmpty);
    return DocumentationResult(
      note: lines,
      documented: documented,
      missing: missing,
      inaccurate: inaccurate,
      unassessed: unassessed,
      example: rubric.example,
      score: empty || rubric.items.isEmpty
          ? 0
          : (documented.length / rubric.items.length -
                    0.25 * (inaccurate.length + unassessed.length))
                .clamp(0.0, 1.0),
    );
  }

  static ImpressionResult _impression(ClinicalCase c, String answer) {
    final expected = [
      for (final i in c.impressions)
        if (i.credit >= 1) i,
    ];
    Impression? matched;
    var hedged = false;
    for (final i in c.impressions) {
      final g = RecallGrader.grade(c.impressionRubric(i), answer);
      if (g.components.single.matchedText == null) continue;
      if (g.components.single.hedged) {
        hedged = true;
        continue;
      }
      matched = i;
      break;
    }
    return ImpressionResult(
      answer: answer,
      credit: hedged || matched == null ? 0 : matched.credit,
      matched: hedged ? null : matched,
      hedged: hedged,
      expected: expected,
    );
  }

  static DifferentialResult _differentials(
    ClinicalCase c,
    List<String> entries,
  ) {
    final named = <Differential>{};
    final unmatched = <String>[];
    for (final entry in entries) {
      final hit = c.differentials.where((d) {
        final g = RecallGrader.grade(
          AnswerRubric(
            id: d.id,
            components: [
              AnswerComponent(
                id: d.id,
                display: d.display,
                accepted: d.accepted,
              ),
            ],
            ignoreWords: c.impressionIgnoreWords,
          ),
          entry,
        );
        return g.score == 1;
      }).firstOrNull;
      if (hit == null) {
        unmatched.add(entry);
      } else {
        named.add(hit);
      }
    }
    final plausible = c.differentials.where((d) => d.plausible).toList();
    final plausibleNamed = [
      for (final d in plausible)
        if (named.contains(d)) d,
    ];
    final expected = c.scoring.differentialsExpected.clamp(0, plausible.length);
    return DifferentialResult(
      plausibleNamed: plausibleNamed,
      unlikelyNamed: [
        for (final d in named)
          if (!d.plausible) d,
      ],
      plausibleMissed: [
        for (final d in plausible)
          if (!named.contains(d)) d,
      ],
      unmatched: unmatched,
      score: expected == 0
          ? 1
          : (plausibleNamed.length / expected).clamp(0.0, 1.0),
    );
  }
}
