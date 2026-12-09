import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/exam_providers.dart';
import '../domain/exam_question.dart';
import '../domain/exam_session.dart';
import 'exam_labels.dart';

/// Takes one exam session: questions, navigation, flags, timer and, in
/// study mode, per-question feedback (spec §20.2, §20.3).
class ExamSessionScreen extends ConsumerStatefulWidget {
  const ExamSessionScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<ExamSessionScreen> createState() => _ExamSessionScreenState();
}

class _ExamSessionScreenState extends ConsumerState<ExamSessionScreen>
    with WidgetsBindingObserver {
  Timer? _timer;
  var _foreground = true;
  var _submitting = false;

  ExamController get _controller =>
      ref.read(examControllerProvider(widget.sessionId).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) _controller.flush();
  }

  /// Time counts only while the exam is open and in the foreground.
  Future<void> _tick() async {
    final s = ref.read(examControllerProvider(widget.sessionId)).value;
    if (!_foreground || _submitting || s == null || s.isSubmitted) return;
    await _controller.tick();
    if (!mounted) return;
    final next = ref.read(examControllerProvider(widget.sessionId)).value;
    if (next != null && next.timeUp) {
      final l = AppLocalizations.of(context);
      await _submit();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.examsTimeUp)));
      }
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    _submitting = true;
    await _controller.submit();
    if (mounted) {
      context.pushReplacement(Routes.examResult(widget.sessionId));
    }
  }

  Future<void> _confirmSubmit(ExamSession s) async {
    final l = AppLocalizations.of(context);
    final unanswered = s.unanswered.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.examsSubmitTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.examsSubmitBody(s.answeredCount, s.questionIds.length)),
            if (unanswered > 0) ...[
              const SizedBox(height: 8),
              Text(l.examsSubmitUnanswered(unanswered)),
            ],
            if (s.flagged.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l.examsSubmitFlagged(s.flagged.length)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.examsKeepWorking),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.examsSubmit),
          ),
        ],
      ),
    );
    if (ok ?? false) await _submit();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(examControllerProvider(widget.sessionId));
    final bank = ref.watch(examBankProvider).value;

    return PopScope(
      onPopInvokedWithResult: (_, _) => _controller.flush(),
      child: switch ((session, bank)) {
        (AsyncData(value: final s), final bank?) when s.isSubmitted =>
          _Submitted(s, bank),
        (AsyncData(value: final s), _) when s.needsAcknowledgment =>
          _Acknowledge(onBegin: _controller.acknowledge),
        (AsyncData(value: final s), final bank?) => _Question(
          session: s,
          question: bank[s.currentId],
          testlet: switch (bank[s.currentId]?.testletId) {
            final id? => ref.watch(examTestletsProvider).value?[id],
            null => null,
          },
          onSubmit: () => _confirmSubmit(s),
        ),
        (AsyncError(), _) => Scaffold(
          appBar: AppBar(),
          body: Center(child: Text(l.errorGeneric)),
        ),
        _ => Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()),
        ),
      },
    );
  }
}

/// Opened after submission, for example from a stale link.
class _Submitted extends StatelessWidget {
  const _Submitted(this.s, this.bank);

  final ExamSession s;
  final Map<String, ExamQuestion> bank;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: FilledButton(
          onPressed: () => context.pushReplacement(Routes.examResult(s.id)),
          child: Text(l.examsResultTitle),
        ),
      ),
    );
  }
}

/// The baseline integrity statement, which must be acknowledged before the
/// first question is shown (spec §20.1).
class _Acknowledge extends StatefulWidget {
  const _Acknowledge({required this.onBegin});

  final Future<void> Function() onBegin;

  @override
  State<_Acknowledge> createState() => _AcknowledgeState();
}

class _AcknowledgeState extends State<_Acknowledge> {
  var _agreed = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.examsBaselineTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(
              l.examsIntegrityTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(
              l.examsIntegrityStatement,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _agreed,
              onChanged: (v) => setState(() => _agreed = v ?? false),
              title: Text(l.examsIntegrityAgree),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _agreed ? widget.onBegin : null,
              child: Text(l.examsBegin),
            ),
          ],
        ),
      ),
    );
  }
}

class _Question extends ConsumerWidget {
  const _Question({
    required this.session,
    required this.question,
    required this.onSubmit,
    this.testlet,
  });

  final ExamSession session;
  final ExamQuestion? question;
  final VoidCallback onSubmit;
  final ExamTestlet? testlet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final s = session;
    final c = ref.read(examControllerProvider(s.id).notifier);
    final q = question;
    final id = s.currentId;
    final chosen = s.answers[id];
    final checked = s.checked.contains(id);
    final flagged = s.flagged.contains(id);
    final last = s.index == s.questionIds.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.examsQuestionOf(s.index + 1, s.questionIds.length)),
        actions: [
          _TimerLabel(s),
          IconButton(
            tooltip: flagged ? l.examsUnflag : l.examsFlag,
            isSelected: flagged,
            icon: const Icon(Icons.outlined_flag),
            selectedIcon: const Icon(Icons.flag),
            onPressed: () => c.toggleFlag(id),
          ),
          IconButton(
            tooltip: l.examsNavigator,
            icon: const Icon(Icons.grid_view),
            onPressed: () => _showNavigator(context, ref, s, onSubmit),
          ),
        ],
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            ExcludeSemantics(
              child: LinearProgressIndicator(
                value: s.answeredCount / s.questionIds.length,
                color: t.selection,
                backgroundColor: t.border,
              ),
            ),
            if (flagged) ...[
              const SizedBox(height: 12),
              StatusPill(l.examsFlagged, icon: Icons.flag),
            ],
            const SizedBox(height: 16),
            if (q == null)
              Text(l.errorGeneric)
            else ...[
              if (testlet case final t?) ...[
                _Panel(
                  icon: Icons.assignment_ind_outlined,
                  title: '${l.examsScenario} · ${t.title}',
                  body: t.scenario,
                ),
                const SizedBox(height: 8),
                Text(
                  l.examsScenarioPart(
                    t.questionIds.indexOf(q.id) + 1,
                    t.questionIds.length,
                  ),
                  style: TextStyle(color: context.tokens.textSecondary),
                ),
                const SizedBox(height: 12),
              ],
              Text(q.stem, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              for (final (i, optionId) in s.optionOrders[id]!.indexed)
                if (q.optionById(optionId) case final o?)
                  _OptionTile(
                    letter: String.fromCharCode(65 + i),
                    text: o.text,
                    selected: chosen == o.id,
                    enabled: s.canChange(id),
                    verdict: !checked
                        ? null
                        : o.id == q.answer
                        ? true
                        : chosen == o.id
                        ? false
                        : null,
                    onTap: () => c.answer(id, o.id),
                  ),
              if (!s.isStudy && chosen != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () => c.clear(id),
                    child: Text(l.examsClearAnswer),
                  ),
                ),
              if (s.allowsHints && q.hint != null && !checked) ...[
                const SizedBox(height: 8),
                if (s.hinted.contains(id))
                  _Panel(
                    icon: Icons.lightbulb_outline,
                    title: l.examsHintLabel,
                    body: q.hint!,
                  )
                else
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => c.showHint(id),
                      icon: const Icon(Icons.lightbulb_outline),
                      label: Text(l.examsHint),
                    ),
                  ),
              ],
              if (checked) ...[
                const SizedBox(height: 8),
                _Feedback(q, chosen: chosen!),
              ],
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: s.index == 0 ? null : () => c.goTo(s.index - 1),
                  child: Text(l.examsPrevious),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: s.isStudy && chosen != null && !checked
                    ? FilledButton(
                        onPressed: () => c.check(id),
                        child: Text(l.examsCheck),
                      )
                    : last
                    ? FilledButton(
                        onPressed: onSubmit,
                        child: Text(l.examsReview),
                      )
                    : FilledButton(
                        onPressed: () => c.goTo(s.index + 1),
                        child: Text(l.examsNext),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerLabel extends StatelessWidget {
  const _TimerLabel(this.s);

  final ExamSession s;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final remaining = s.remainingSeconds;
    final text = remaining == null
        ? l.examsTimeElapsed(clockTime(s.elapsedSeconds))
        : l.examsTimeRemaining(clockTime(remaining));
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              remaining == null ? Icons.timer_outlined : Icons.hourglass_bottom,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(
              remaining == null
                  ? clockTime(s.elapsedSeconds)
                  : clockTime(remaining),
              semanticsLabel: text,
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.text,
    required this.selected,
    required this.enabled,
    required this.verdict,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final bool enabled;

  /// After checking: true for the correct answer, false for a wrong choice.
  final bool? verdict;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final color = switch (verdict) {
      true => t.success,
      false => t.error,
      null => selected ? t.selection : t.border,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color, width: selected ? 2 : 1),
            ),
            child: Row(
              children: [
                Icon(switch (verdict) {
                  true => Icons.check_circle,
                  false => Icons.cancel,
                  null =>
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                }, color: color),
                const SizedBox(width: 12),
                Text(
                  '$letter. ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Expanded(child: Text(text)),
                if (verdict != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    verdict! ? l.examsCorrectOption : l.examsYourChoice,
                    style: TextStyle(color: color, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback(this.q, {required this.chosen});

  final ExamQuestion q;
  final String chosen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final correct = chosen == q.answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              correct ? Icons.check_circle : Icons.info,
              color: correct ? t.success : t.error,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                correct ? l.feedbackCorrect : l.feedbackIncorrect,
                style: TextStyle(
                  color: correct ? t.success : t.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        if (!correct) ...[
          const SizedBox(height: 4),
          Text(l.examsCorrectAnswer(q.optionById(q.answer)!.text)),
        ],
        const SizedBox(height: 12),
        _Panel(
          icon: Icons.menu_book_outlined,
          title: l.examsExplanation,
          body: q.explanation,
        ),
        const SizedBox(height: 8),
        _Panel(
          icon: Icons.format_quote_outlined,
          title: l.examsReferences,
          body: q.references.isEmpty
              ? l.examsReferencesPending
              : q.references.join('\n'),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: t.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(body),
        ],
      ),
    );
  }
}

void _showNavigator(
  BuildContext context,
  WidgetRef ref,
  ExamSession s,
  VoidCallback onSubmit,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => Consumer(
      builder: (context, ref, _) {
        final l = AppLocalizations.of(context);
        final t = context.tokens;
        final live = ref.watch(examControllerProvider(s.id)).value ?? s;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.examsNavigator,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    _Legend(Icons.check_circle_outline, l.examsAnswered),
                    _Legend(Icons.radio_button_unchecked, l.examsUnanswered),
                    _Legend(Icons.flag, l.examsFlagged),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (i, q) in live.questionIds.indexed)
                          _NavCell(
                            number: i + 1,
                            answered: live.answers.containsKey(q),
                            flagged: live.flagged.contains(q),
                            current: i == live.index,
                            color: t.selection,
                            onTap: () {
                              ref
                                  .read(examControllerProvider(s.id).notifier)
                                  .goTo(i);
                              Navigator.pop(sheet);
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(sheet);
                    onSubmit();
                  },
                  child: Text(l.examsReview),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(icon, size: 16), const SizedBox(width: 4), Text(label)],
  );
}

class _NavCell extends StatelessWidget {
  const _NavCell({
    required this.number,
    required this.answered,
    required this.flagged,
    required this.current,
    required this.color,
    required this.onTap,
  });

  final int number;
  final bool answered;
  final bool flagged;
  final bool current;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = [
      l.examsQuestionNumber(number),
      answered ? l.examsAnswered : l.examsUnanswered,
      if (flagged) l.examsFlagged,
      if (current) l.examsCurrent,
    ].join(', ');
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: current ? 3 : 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$number',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    answered
                        ? Icons.check_circle_outline
                        : Icons.radio_button_unchecked,
                    size: 14,
                  ),
                  if (flagged) const Icon(Icons.flag, size: 14),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
