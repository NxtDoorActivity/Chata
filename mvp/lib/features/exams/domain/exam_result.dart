import 'exam_blueprint.dart';
import 'exam_question.dart';
import 'exam_session.dart';

/// Correct answers out of questions for one group (a domain, subject,
/// region, skill or learning objective). Unanswered questions count as
/// incorrect.
class GroupScore {
  const GroupScore(this.id, this.correct, this.total);

  final String id;
  final int correct;
  final int total;

  double get fraction => total == 0 ? 0 : correct / total;
}

class QuestionOutcome {
  const QuestionOutcome({
    required this.question,
    required this.chosen,
    required this.flagged,
    required this.seconds,
  });

  final ExamQuestion question;
  final String? chosen;
  final bool flagged;
  final int seconds;

  bool get answered => chosen != null;
  bool get correct => chosen == question.answer;
}

/// Raw percentage results (spec §20.4). These are never scaled scores and
/// predict nothing about the official examination.
class ExamResult {
  const ExamResult({
    required this.outcomes,
    required this.byDomain,
    required this.bySubject,
    required this.byRegion,
    required this.bySkill,
    required this.byObjective,
    required this.byTestlet,
    required this.elapsedSeconds,
    required this.missing,
  });

  /// In the order the questions were asked.
  final List<QuestionOutcome> outcomes;

  /// In blueprint order; domains without questions are left out.
  final List<GroupScore> byDomain;

  /// Weakest first, then by id.
  final List<GroupScore> bySubject;
  final List<GroupScore> byRegion;
  final List<GroupScore> bySkill;
  final List<GroupScore> byObjective;
  final List<GroupScore> byTestlet;
  final int elapsedSeconds;

  /// Questions in the session no longer in the bank; not scored.
  final int missing;

  int get total => outcomes.length;
  int get correct => outcomes.where((o) => o.correct).length;
  int get unanswered => outcomes.where((o) => !o.answered).length;
  double get fraction => total == 0 ? 0 : correct / total;

  int? get secondsPerAnswer {
    final answered = total - unanswered;
    return answered == 0 ? null : elapsedSeconds ~/ answered;
  }

  GroupScore? domain(String id) =>
      byDomain.where((d) => d.id == id).firstOrNull;
}

abstract final class ExamScorer {
  static ExamResult score(
    ExamSession session,
    ExamBlueprint blueprint,
    Map<String, ExamQuestion> bank,
  ) {
    final outcomes = [
      for (final id in session.questionIds)
        if (bank[id] case final q?)
          QuestionOutcome(
            question: q,
            chosen: session.answers[id],
            flagged: session.flagged.contains(id),
            seconds: session.questionSeconds[id] ?? 0,
          ),
    ];

    List<GroupScore> group(Iterable<String> Function(ExamQuestion) keys) {
      final correct = <String, int>{};
      final total = <String, int>{};
      for (final o in outcomes) {
        for (final k in keys(o.question)) {
          total[k] = (total[k] ?? 0) + 1;
          if (o.correct) correct[k] = (correct[k] ?? 0) + 1;
        }
      }
      return [
        for (final k in total.keys) GroupScore(k, correct[k] ?? 0, total[k]!),
      ]..sort((a, b) {
        final c = a.fraction.compareTo(b.fraction);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    }

    final domains = {
      for (final g in group((q) => [q.domainId])) g.id: g,
    };
    return ExamResult(
      outcomes: outcomes,
      byDomain: [for (final d in blueprint.domains) ?domains[d.id]],
      bySubject: group((q) => [q.subjectId]),
      byRegion: group((q) => [?q.region]),
      bySkill: group((q) => [?q.skill]),
      byObjective: group((q) => q.objectiveIds),
      byTestlet: group((q) => [?q.testletId]),
      elapsedSeconds: session.elapsedSeconds,
      missing: session.questionIds.length - outcomes.length,
    );
  }
}

/// One step of a study plan: a domain to work on, the practice to do and
/// the lessons that teach what was missed.
class StudyStep {
  const StudyStep({
    required this.domainId,
    required this.score,
    required this.objectiveIds,
  });

  final String domainId;
  final GroupScore score;

  /// Learning objectives of the questions missed in this domain.
  final List<String> objectiveIds;
}

/// A plan from a result, weakest domain first (spec §20.1). Only domains
/// below [threshold] get a step. Deterministic; no AI.
abstract final class StudyPlan {
  static const threshold = 0.8;

  static List<StudyStep> from(ExamResult result) => [
    for (final d
        in [...result.byDomain]..sort((a, b) {
          final c = a.fraction.compareTo(b.fraction);
          return c != 0 ? c : a.id.compareTo(b.id);
        }))
      if (d.fraction < threshold)
        StudyStep(
          domainId: d.id,
          score: d,
          objectiveIds: {
            for (final o in result.outcomes)
              if (!o.correct && o.question.domainId == d.id)
                ...o.question.objectiveIds,
          }.toList(),
        ),
  ];
}

/// Change per domain from an earlier result, such as the original baseline.
class DomainChange {
  const DomainChange(this.domainId, this.before, this.after);

  final String domainId;
  final double before;
  final double after;

  double get delta => after - before;
}

List<DomainChange> compareDomains(ExamResult before, ExamResult after) => [
  for (final d in after.byDomain)
    if (before.domain(d.id) case final b?)
      DomainChange(d.id, b.fraction, d.fraction),
];
