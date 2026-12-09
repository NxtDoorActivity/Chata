import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/labels.dart';
import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/simulator_providers.dart';
import '../domain/case_report.dart';
import '../domain/clinical_case.dart';
import '../domain/encounter.dart';
import '../../profile/presentation/mastery_screen.dart';
import 'finding_labels.dart';

int _pct(double v) => (v * 100).round();

/// Post-case performance report (spec §18.15). Missed findings are shown
/// here only because the case is over.
class CaseReportScreen extends ConsumerWidget {
  const CaseReportScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(caseReportProvider(sessionId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l.reportTitle),
        leading: IconButton(
          tooltip: l.commonClose,
          icon: const Icon(Icons.close),
          onPressed: () => context.go(Routes.practice),
        ),
      ),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.errorGeneric)),
        data: (v) => v == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l.reportUnavailable),
                ),
              )
            : ContentWidth(child: _Report(v)),
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report(this.v);

  final CaseReportView v;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final r = v.report;
    final secondary = TextStyle(color: t.textSecondary);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(
          l.reportLevel(l.difficulty(v.encounter.difficulty.name)),
          style: secondary,
        ),
        const SizedBox(height: 8),
        Text(l.reportOverall, style: secondary),
        Text(
          l.percent(_pct(r.overall)),
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 4),
        Text(l.reportDisclaimer, style: secondary),
        if (r.safety.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber, color: t.error),
                      const SizedBox(width: 8),
                      Text(
                        l.reportSafety,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  if (r.capped) ...[
                    const SizedBox(height: 8),
                    Text(l.reportSafetyCapped(l.percent(_pct(r.safetyCap)))),
                  ],
                  for (final s in r.safety)
                    _Line(
                      icon: Icons.warning_amber,
                      title: '${safetyLabel(l, s.kind)}: ${s.label}',
                      detail: s.feedback,
                    ),
                ],
              ),
            ),
          ),
        ],
        SectionHeader(l.reportSections),
        for (final s in r.sections)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(sectionLabel(l, s.section))),
                    Text(l.percent(_pct(s.score))),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(value: s.score),
              ],
            ),
          ),
        SectionHeader(l.reportImpression),
        _impression(l, r.impression),
        SectionHeader(l.reportDifferentials),
        ..._group(l.reportDifferentialsNamed, Icons.check, [
          for (final d in r.differentials.plausibleNamed) (d.display, null),
        ]),
        ..._group(l.reportDifferentialsMissed, Icons.add_circle_outline, [
          for (final d in r.differentials.plausibleMissed)
            (d.display, d.feedback),
        ]),
        ..._group(l.reportDifferentialsUnlikely, Icons.remove_circle_outline, [
          for (final d in r.differentials.unlikelyNamed)
            (d.display, d.feedback),
        ]),
        ..._group(l.reportDifferentialsUnmatched, Icons.help_outline, [
          for (final d in r.differentials.unmatched) (d, null),
        ]),
        SectionHeader(l.reportEvidence),
        ..._group(l.reportEvidenceCited, Icons.check, [
          for (final e in r.evidenceCited) (e, null),
        ]),
        ..._group(l.reportEvidenceMissed, Icons.add_circle_outline, [
          for (final e in r.evidenceMissed) (e, null),
        ]),
        ..._group(l.reportMissedHistory, Icons.add_circle_outline, [
          for (final h in r.missedHistory) (h.prompt, h.finding),
        ]),
        ..._group(l.reportMissedExam, Icons.add_circle_outline, [
          for (final x in r.missedExam) (x.label, x.feedback ?? x.result),
        ]),
        ..._group(l.reportUnnecessary, Icons.remove_circle_outline, [
          for (final x in r.unnecessaryExam) (x.label, x.feedback),
        ]),
        SectionHeader(l.reportManagement),
        for (final m in r.management)
          if (m.chosen || m.option.kind == ManagementKind.appropriate)
            _Line(
              icon: m.chosen ? Icons.check_box : Icons.check_box_outline_blank,
              title: m.option.label,
              detail:
                  '${m.chosen ? l.managementChosen : l.managementNotChosen} · '
                  '${managementKindLabel(l, m.option.kind)}\n${m.option.feedback}',
            ),
        if (r.documentation case final d?) ..._documentation(l, d),
        if (v.progress case final p?) ..._progress(context, l, p),
        SectionHeader(l.reportSummary),
        Text(r.summary, style: const TextStyle(height: 1.5)),
        const SizedBox(height: 16),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(l.reportTimeline),
          children: [
            for (final e in v.encounter.events)
              _Line(
                icon: e.kind == EventKind.question
                    ? Icons.chat_bubble_outline
                    : Icons.medical_services_outlined,
                title: v.encounter.describe(e),
                detail: DateFormat.Hm().format(e.at),
              ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.go(Routes.practice),
          child: Text(l.reportDone),
        ),
      ],
    );
  }

  List<Widget> _progress(
    BuildContext context,
    AppLocalizations l,
    CaseProgress p,
  ) => [
    SectionHeader(l.reportProgress),
    _Line(
      icon: Icons.bolt,
      title: p.xp > 0 ? l.reportXpEarned(p.xp) : l.reportXpNone,
      detail: l.reportXpNote,
    ),
    for (final m in p.mastery)
      _Line(
        icon: m.after.index > m.before.index
            ? Icons.trending_up
            : m.after.index < m.before.index
            ? Icons.trending_down
            : Icons.trending_flat,
        title: v.objectives[m.objectiveId] ?? m.objectiveId,
        detail: l.reportMasteryChange(
          masteryLabel(l, m.before),
          masteryLabel(l, m.after),
        ),
      ),
    if (v.lessons.isNotEmpty) ...[
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Text(
          l.reportRecommended,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      for (final lesson in v.lessons)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.menu_book_outlined),
          title: Text(lesson.title),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go(Routes.lesson(lesson.id)),
        ),
    ],
  ];

  List<Widget> _documentation(AppLocalizations l, DocumentationResult d) => [
    SectionHeader(l.reportNote),
    if (d.isEmpty) Text(l.reportNoteEmpty),
    for (final s in SoapSection.values)
      if (d.note[s]!.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 2),
          child: Text(
            soapLabel(l, s),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        for (final line in d.note[s]!)
          s == SoapSection.subjective || s == SoapSection.objective
              ? _Line(
                  icon: line.fromExamination
                      ? Icons.assignment_turned_in_outlined
                      : Icons.edit_outlined,
                  title: line.text,
                  detail: line.fromExamination
                      ? l.noteFromExam
                      : l.noteAddedByYou,
                )
              : _Line(icon: Icons.notes, title: line.text),
      ],
    ..._group(l.reportNoteUnassessed, Icons.warning_amber, [
      for (final i in d.unassessed) (i.display, l.reportNoteUnassessedDetail),
    ]),
    ..._group(l.reportNoteInaccurate, Icons.cancel_outlined, [
      for (final i in d.inaccurate) (i.forms.first, i.feedback),
    ]),
    ..._group(l.reportNoteMissing, Icons.add_circle_outline, [
      for (final i in d.missing) (i.display, soapLabel(l, i.section)),
    ]),
    if (d.example.isNotEmpty)
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(l.reportNoteExample),
        children: [
          for (final MapEntry(key: s, value: text) in d.example.entries)
            _Line(icon: Icons.notes, title: soapLabel(l, s), detail: text),
        ],
      ),
  ];

  Widget _impression(AppLocalizations l, ImpressionResult i) {
    final (IconData icon, String status) = i.credit >= 1
        ? (Icons.check_circle_outline, l.reportImpressionAccepted)
        : i.credit > 0
        ? (Icons.timelapse, l.reportImpressionPartial)
        : (Icons.cancel_outlined, l.reportImpressionNotAccepted);
    return _Line(
      icon: icon,
      title:
          '${i.answer.trim().isEmpty ? l.reportNoAnswer : i.answer.trim()} · $status',
      detail: [
        if (i.hedged) l.reportImpressionHedged,
        ?i.matched?.feedback,
        if (i.credit < 1 && i.expected.isNotEmpty)
          l.reportExpected(i.expected.first.display),
      ].join('\n'),
    );
  }

  List<Widget> _group(
    String title,
    IconData icon,
    List<(String, String?)> lines,
  ) => lines.isEmpty
      ? const []
      : [
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          for (final (t, d) in lines) _Line(icon: icon, title: t, detail: d),
        ];
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.title, this.detail});

  final IconData icon;
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: t.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                if (detail case final d? when d.isNotEmpty)
                  Text(d, style: TextStyle(color: t.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
