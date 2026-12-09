import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/exam_providers.dart';
import '../domain/exam_blueprint.dart';
import '../domain/exam_question.dart';
import '../domain/exam_result.dart';
import 'exam_labels.dart';
import 'exam_widgets.dart';

enum _Filter { all, incorrect, flagged }

/// Results after submission (spec §20.4): raw percentages by domain,
/// subject, region, skill and objective, time, a study plan, comparison
/// with the original baseline and every question with its explanation.
class ExamResultScreen extends ConsumerStatefulWidget {
  const ExamResultScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends ConsumerState<ExamResultScreen> {
  var _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final blueprints = ref.watch(allExamBlueprintsProvider).value;
    final submitted = ref.watch(submittedExamsProvider).value;
    final labels = ref.watch(examLabelsProvider).value;
    final testlets = ref.watch(examTestletsProvider).value ?? const {};
    final session = submitted
        ?.where((s) => s.id == widget.sessionId)
        .firstOrNull;
    final b = blueprints
        ?.where((b) => b.id == session?.blueprintId)
        .firstOrNull;
    final history = b == null
        ? null
        : ref.watch(examHistoryProvider(b.id)).value;
    final scored = history
        ?.where((e) => e.session.id == widget.sessionId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.examsResultTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.exams),
        ),
      ),
      body: ContentWidth(
        child: scored == null || b == null || labels == null
            ? const Center(child: CircularProgressIndicator())
            : _body(
                context,
                b,
                scored,
                originalBaseline(history!),
                labels,
                testlets,
              ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    ExamBlueprint b,
    ScoredExam e,
    ScoredExam? original,
    ExamLabels labels,
    Map<String, ExamTestlet> testlets,
  ) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final r = e.result;
    final s = e.session;
    final format = b.format(s.spec.formatId);
    final plan = StudyPlan.from(r);
    final outcomes = [
      for (final (i, o) in r.outcomes.indexed)
        if (switch (_filter) {
          _Filter.all => true,
          _Filter.incorrect => !o.correct,
          _Filter.flagged => o.flagged,
        })
          (i, o),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          [
            if (s.isBaseline) l.examsKindBaseline,
            if (!s.isBaseline && format != null) formatLabel(l, format),
            if (!s.isBaseline) s.isStudy ? l.examsModeStudy : l.examsModeExam,
            DateFormat.yMMMd().format(s.submittedAt!),
          ].join(' · '),
          style: TextStyle(color: t.textSecondary),
        ),
        const SizedBox(height: 8),
        Text(
          l.examsResultPercent(percent(r.fraction)),
          style: Theme.of(context).textTheme.displaySmall,
        ),
        Text(l.examsResultScore(r.correct, r.total)),
        const SizedBox(height: 8),
        Text(l.examsResultTime(clockTime(r.elapsedSeconds))),
        if (r.secondsPerAnswer case final pace?)
          Text(l.examsResultPace(clockTime(pace))),
        if (r.missing > 0) ...[
          const SizedBox(height: 8),
          Text(l.examsMissing(r.missing)),
        ],
        const SizedBox(height: 12),
        StatusPill(l.examsResultNotScaled),

        if (original != null && original.session.id != s.id) ...[
          SectionHeader(l.examsVsBaseline),
          for (final c in compareDomains(original.result, r))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(domainLabel(b, c.domainId))),
                  const SizedBox(width: 12),
                  ChangeLabel(c.before, c.after),
                ],
              ),
            ),
        ],

        SectionHeader(l.examsStudyPlan),
        if (plan.isEmpty)
          Text(l.examsStudyPlanEmpty)
        else
          for (final step in plan) _StudyStepCard(b, step, labels),

        SectionHeader(l.examsByDomain),
        for (final d in r.byDomain)
          ScoreRow(label: domainLabel(b, d.id), score: d),
        for (final (title, groups, name) in [
          (l.examsBySubject, r.bySubject, labels.subject),
          (
            l.examsByRegion,
            r.byRegion,
            (String id) => tagLabel(b, 'region', id),
          ),
          (l.examsBySkill, r.bySkill, (String id) => tagLabel(b, 'skill', id)),
          (l.examsByObjective, r.byObjective, labels.objective),
          (
            l.examsByTestlet,
            r.byTestlet,
            (String id) => testlets[id]?.title ?? id,
          ),
        ])
          if (groups.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(title),
              children: [
                for (final g in groups) ScoreRow(label: name(g.id), score: g),
              ],
            ),

        SectionHeader(l.examsQuestions),
        Wrap(
          spacing: 8,
          children: [
            for (final (f, label) in [
              (_Filter.all, l.examsFilterAll),
              (_Filter.incorrect, l.examsFilterIncorrect),
              (_Filter.flagged, l.examsFilterFlagged),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final (i, o) in outcomes)
          _OutcomeCard(i + 1, o, testlets[o.question.testletId]),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.go(Routes.exams),
          child: Text(l.examsDone),
        ),
        const SizedBox(height: 16),
        Text(
          l.examsDisclaimer,
          style: TextStyle(color: t.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}

class _StudyStepCard extends StatelessWidget {
  const _StudyStepCard(this.b, this.step, this.labels);

  final ExamBlueprint b;
  final StudyStep step;
  final ExamLabels labels;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lessons = labels.lessonsFor(step.objectiveIds);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ScoreRow(label: domainLabel(b, step.domainId), score: step.score),
            if (lessons.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                l.examsStudyLessons,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              for (final lesson in lessons)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(lesson.title),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.lesson(lesson.id)),
                ),
            ],
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => context.push(
                Routes.examSetup(format: 'domain', domain: step.domainId),
              ),
              child: Text(l.examsPractiseDomain),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutcomeCard extends StatelessWidget {
  const _OutcomeCard(this.number, this.o, this.testlet);

  final int number;
  final QuestionOutcome o;
  final ExamTestlet? testlet;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final q = o.question;
    final (icon, color, verdict) = o.correct
        ? (Icons.check_circle, t.success, l.feedbackCorrect)
        : !o.answered
        ? (Icons.remove_circle_outline, t.textSecondary, l.examsNoAnswer)
        : (Icons.cancel, t.error, l.feedbackIncorrect);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${l.examsQuestionNumber(number)} · $verdict',
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
                if (o.flagged) ...[
                  const Icon(Icons.flag, size: 18),
                  const SizedBox(width: 4),
                  Text(l.examsFlagged, style: const TextStyle(fontSize: 12)),
                ],
              ],
            ),
            const SizedBox(height: 8),
            if (testlet case final t?) ...[
              Text(
                '${l.examsScenario} · ${t.title}',
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 4),
            ],
            Text(q.stem),
            const SizedBox(height: 8),
            if (o.answered)
              Text(l.examsYourAnswer(q.optionById(o.chosen!)?.text ?? '—')),
            if (!o.correct)
              Text(
                l.examsCorrectAnswer(q.optionById(q.answer)!.text),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            const SizedBox(height: 8),
            Text(
              l.examsExplanation,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(q.explanation),
            const SizedBox(height: 8),
            Text(
              l.examsReferences,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              q.references.isEmpty
                  ? l.examsReferencesPending
                  : q.references.join('\n'),
              style: TextStyle(color: t.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
