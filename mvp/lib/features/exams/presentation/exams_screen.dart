import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/exam_providers.dart';
import '../domain/exam_blueprint.dart';
import '../domain/exam_result.dart';
import '../domain/exam_session.dart';
import 'exam_labels.dart';
import 'exam_widgets.dart';

/// Days after which a new baseline is suggested.
const reassessAfterDays = 28;

class ExamsScreen extends ConsumerWidget {
  const ExamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final blueprint = ref.watch(examBlueprintProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.navExams)),
      body: ContentWidth(
        child: blueprint.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l.errorGeneric)),
          data: (b) => b == null
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  children: [
                    EmptyState(
                      icon: Icons.assignment_outlined,
                      title: l.inDevelopment,
                      message: l.examsNoBlueprint,
                    ),
                  ],
                )
              : _Hub(b),
        ),
      ),
    );
  }
}

class _Hub extends ConsumerWidget {
  const _Hub(this.b);

  final ExamBlueprint b;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final active = ref.watch(activeExamProvider(b.id)).value;
    final history = ref.watch(examHistoryProvider(b.id)).value ?? const [];
    final bank = ref.watch(examBankProvider).value ?? const {};
    final hasDemo = bank.values.any((q) => q.blueprintId == b.id && q.isDemo);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        Text(b.name, style: Theme.of(context).textTheme.headlineSmall),
        if (!b.verified) ...[
          const SizedBox(height: 12),
          StatusPill(l.examsBlueprintPending),
        ],
        if (hasDemo) ...[
          const SizedBox(height: 8),
          StatusPill(l.examsDemoBank, icon: Icons.science_outlined),
        ],
        if (active != null) ...[
          const SizedBox(height: 20),
          _ResumeCard(active),
        ],
        if (b.baseline != null) ...[
          const SizedBox(height: 20),
          _BaselineCard(b, history),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => context.push(Routes.examSetup()),
          icon: const Icon(Icons.add),
          label: Text(l.examsNewExam),
        ),
        if (history.isNotEmpty) ...[
          _Progress(b, history),
          SectionHeader(l.examsHistory),
          for (final e in history) _HistoryTile(b, e),
        ] else if (b.domains.isNotEmpty) ...[
          SectionHeader(l.examsDomains),
          for (final d in b.domains)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: t.selection.withValues(alpha: 0.12),
                child: Text(
                  '${d.number}',
                  style: TextStyle(color: t.selection),
                ),
              ),
              title: Text(d.title),
            ),
        ],
        const SizedBox(height: 24),
        Text(
          l.examsDisclaimer,
          style: TextStyle(color: t.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}

class _ResumeCard extends ConsumerWidget {
  const _ResumeCard(this.s);

  final ExamSession s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.examsResumeTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${s.isBaseline ? l.examsKindBaseline : l.examsKindPractice} · '
              '${l.examsResumeBody(s.answeredCount, s.questionIds.length)}',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: () => context.push(Routes.examSession(s.id)),
                  child: Text(l.examsResume),
                ),
                TextButton(
                  onPressed: () async {
                    if (await confirm(
                      context,
                      l.examsDiscardConfirm,
                      l.examsDiscard,
                    )) {
                      await ref.read(examLauncherProvider).discard(s);
                    }
                  },
                  child: Text(l.examsDiscard),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BaselineCard extends ConsumerWidget {
  const _BaselineCard(this.b, this.history);

  final ExamBlueprint b;
  final List<ScoredExam> history;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final base = b.baseline!;
    final original = originalBaseline(history);
    final latest = history.where((e) => e.session.isBaseline).firstOrNull;
    final days = latest == null
        ? null
        : ref
              .watch(clockProvider)()
              .difference(latest.session.submittedAt!)
              .inDays;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag_outlined, color: t.selection),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.examsBaselineTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l.examsBaselineBody(base.questionCount, base.perDomain)),
            const SizedBox(height: 8),
            if (original == null)
              Text(
                l.examsBaselineRecommended,
                style: TextStyle(color: t.textSecondary),
              )
            else ...[
              Text(
                l.examsBaselineOriginal(
                  percent(original.result.fraction),
                  DateFormat.yMMMd().format(original.session.submittedAt!),
                ),
              ),
              if (days != null && days >= reassessAfterDays) ...[
                const SizedBox(height: 8),
                Text(
                  l.examsBaselineReassess(days),
                  style: TextStyle(color: t.textSecondary),
                ),
              ],
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (original == null)
                  FilledButton(
                    onPressed: () => startBaseline(context, ref, b),
                    child: Text(l.examsBaselineStart),
                  )
                else ...[
                  OutlinedButton(
                    onPressed: () =>
                        context.push(Routes.examResult(original.session.id)),
                    child: Text(l.examsOriginalBaseline),
                  ),
                  TextButton(
                    onPressed: () => startBaseline(context, ref, b),
                    child: Text(l.examsBaselineRetake),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Accuracy per domain across every submitted exam, with the original
/// baseline beside it, and the weakest domain to practise next.
class _Progress extends StatelessWidget {
  const _Progress(this.b, this.history);

  final ExamBlueprint b;
  final List<ScoredExam> history;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final original = originalBaseline(history);
    final totals = <String, (int, int)>{};
    for (final e in history) {
      for (final d in e.result.byDomain) {
        final (c, n) = totals[d.id] ?? (0, 0);
        totals[d.id] = (c + d.correct, n + d.total);
      }
    }
    final scores = [
      for (final d in b.domains)
        if (totals[d.id] case (final c, final n)) GroupScore(d.id, c, n),
    ];
    final weakest =
        ([...scores]..sort((a, b) {
              final c = a.fraction.compareTo(b.fraction);
              return c != 0 ? c : a.id.compareTo(b.id);
            }))
            .where((s) => s.fraction < StudyPlan.threshold)
            .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (weakest != null) ...[
          SectionHeader(l.examsFocusNext),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(Icons.track_changes),
              title: Text(domainLabel(b, weakest.id)),
              subtitle: Text(
                l.examsDomainProgress(percent(weakest.fraction), weakest.total),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(
                Routes.examSetup(format: 'domain', domain: weakest.id),
              ),
            ),
          ),
        ],
        SectionHeader(l.examsProgressByDomain),
        for (final s in scores)
          ScoreRow(
            label: domainLabel(b, s.id),
            score: s,
            trailing: switch (original?.result.domain(s.id)) {
              final base? => Text(
                l.examsDomainBaseline(percent(base.fraction)),
                style: const TextStyle(fontSize: 13),
              ),
              null => null,
            },
          ),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile(this.b, this.e);

  final ExamBlueprint b;
  final ScoredExam e;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = e.session;
    final format = b.format(s.spec.formatId);
    final kind = s.isBaseline
        ? l.examsKindBaseline
        : [
            if (format != null) formatLabel(l, format),
            s.isStudy ? l.examsModeStudy : l.examsModeExam,
          ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(s.isBaseline ? Icons.flag_outlined : Icons.quiz_outlined),
      title: Text(kind),
      subtitle: Text(
        '${DateFormat.yMMMd().format(s.submittedAt!)} · '
        '${l.examsHistoryItem(percent(e.result.fraction), e.result.correct, e.result.total)}',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(Routes.examResult(s.id)),
    );
  }
}

Future<bool> confirm(
  BuildContext context,
  String message,
  String action,
) async {
  final l = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(l.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

/// Starts a session for [spec], asking first if one is in progress.
Future<void> startExam(
  BuildContext context,
  WidgetRef ref,
  ExamBlueprint b,
  ExamSpec spec, {
  bool replace = false,
}) async {
  final l = AppLocalizations.of(context);
  final active = await ref.read(activeExamProvider(b.id).future);
  if (active != null && context.mounted) {
    if (!await confirm(context, l.examsReplaceConfirm, l.examsStart)) return;
  }
  final s = await ref.read(examLauncherProvider).start(b, spec);
  if (!context.mounted) return;
  if (s == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.examsNoQuestions)));
    return;
  }
  replace
      ? context.pushReplacement(Routes.examSession(s.id))
      : context.push(Routes.examSession(s.id));
}

Future<void> startBaseline(
  BuildContext context,
  WidgetRef ref,
  ExamBlueprint b,
) => startExam(
  context,
  ref,
  b,
  ExamSpec(
    kind: ExamKind.baseline,
    mode: ExamMode.exam,
    formatId: 'baseline',
    questionCount: b.baseline!.questionCount,
  ),
);
