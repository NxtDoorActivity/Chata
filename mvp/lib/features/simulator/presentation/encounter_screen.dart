import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/labels.dart';
import '../../../app/router.dart';
import '../../../core/speech/dictation.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learn/domain/exercise_grading.dart';
import '../application/simulator_providers.dart';
import '../domain/clinical_case.dart';
import '../domain/encounter.dart';
import '../domain/intent_matcher.dart';
import 'finding_labels.dart';

/// The simulated patient encounter (spec §18.3–18.11): history, examination,
/// assessment and plan. Findings appear only after the learner asks or
/// assesses for them.
class EncounterScreen extends ConsumerWidget {
  const EncounterScreen({super.key, required this.caseId});

  final String caseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final encounter = ref.watch(encounterProvider(caseId));

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            [
              l.encounterTitle,
              if (encounter.value?.encounter.difficulty case final d?)
                l.difficulty(d.name),
            ].join(' · '),
          ),
          leading: IconButton(
            tooltip: l.commonClose,
            icon: const Icon(Icons.close),
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go(Routes.clinicalCase(caseId)),
          ),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l.encounterTabHistory),
              Tab(text: l.encounterTabExam),
              Tab(text: l.encounterTabAssessment),
              Tab(text: l.encounterTabPlan),
              Tab(text: l.encounterTabNote),
            ],
          ),
        ),
        body: encounter.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l.errorGeneric)),
          data: (s) => ContentWidth(
            child: TabBarView(
              children: [
                _HistoryTab(caseId: caseId, encounter: s.encounter),
                _ExamTab(caseId: caseId, encounter: s.encounter),
                _AssessmentTab(caseId: caseId, encounter: s.encounter),
                _PlanTab(caseId: caseId, encounter: s.encounter),
                _NoteTab(caseId: caseId, encounter: s.encounter),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryTab extends ConsumerStatefulWidget {
  const _HistoryTab({required this.caseId, required this.encounter});

  final String caseId;
  final Encounter encounter;

  @override
  ConsumerState<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends ConsumerState<_HistoryTab> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  void _showLatest() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
  });

  @override
  void initState() {
    super.initState();
    // A resumed conversation opens at its latest answer.
    if (widget.encounter.exchanges.isNotEmpty) _showLatest();
  }

  @override
  void didUpdateWidget(_HistoryTab old) {
    super.didUpdateWidget(old);
    if (widget.encounter.events.length > old.encounter.events.length) {
      _showLatest();
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The question came from speech (the learner may have corrected it).
  bool _spoken = false;
  String? _voiceMessage;

  void _onVoiceMessage(String? m) {
    if (mounted && m != _voiceMessage) setState(() => _voiceMessage = m);
  }

  void _send() {
    final q = _input.text.trim();
    if (q.isEmpty) return;
    final spoken = _spoken;
    _input.clear();
    _spoken = false;
    ref.read(encounterProvider(widget.caseId).notifier).ask(q, spoken: spoken);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final e = widget.encounter;
    final asked = e.askedIntents;
    final remaining = [
      for (final h in e.suggestedQuestions)
        if (!asked.contains(h.id)) h,
    ];

    return Column(
      children: [
        Expanded(
          // Built in full (it stays short) so scrolling to the latest
          // answer lands exactly.
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.encounterHistoryIntro,
                  style: TextStyle(color: t.textSecondary),
                ),
                const SizedBox(height: 12),
                if (remaining.isNotEmpty)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    initiallyExpanded: e.suggestionsShownByDefault,
                    title: Text(
                      e.suggestionsShownByDefault
                          ? l.encounterSuggested
                          : l.encounterShowSuggestions,
                    ),
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final h in remaining)
                            ActionChip(
                              label: Text(h.prompt),
                              onPressed: () => ref
                                  .read(
                                    encounterProvider(widget.caseId).notifier,
                                  )
                                  .ask(h.prompt, intentId: h.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                for (final x in e.exchanges) _Exchange(x),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: l.encounterAskHint,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    DictationButton(
                      controller: _input,
                      replace: true,
                      phrases: e.questionPhrases,
                      onChanged: (_) => _spoken = true,
                      onMessage: _onVoiceMessage,
                    ),
                    IconButton(
                      tooltip: l.encounterAsk,
                      icon: const Icon(Icons.send),
                      onPressed: _send,
                    ),
                  ],
                ),
                if (_voiceMessage case final m?)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      m,
                      style: TextStyle(color: t.textSecondary, fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Exchange extends StatelessWidget {
  const _Exchange(this.x);

  final HistoryExchange x;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final intent = x.intent;
    final (IconData icon, String status) = switch ((x.match, intent?.status)) {
      (MatchKind.matched, HistoryStatus.present) => (
        Icons.check_circle_outline,
        l.historyPresent,
      ),
      (MatchKind.matched, HistoryStatus.absent) => (
        Icons.remove_circle_outline,
        l.historyAbsent,
      ),
      (MatchKind.matched, _) => (Icons.help_outline, l.historyUnknown),
      _ => (Icons.help_outline, l.historyNotUnderstood),
    };
    final reply = intent != null
        ? '“${intent.reply}”'
        : x.match == MatchKind.ambiguous
        ? l.encounterAmbiguous
        : l.encounterUnrecognized;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${l.encounterYou}: ${x.question}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (intent != null)
                    Text(
                      l.encounterPatient,
                      style: TextStyle(color: t.textSecondary, fontSize: 13),
                    ),
                  Text(reply),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(icon, size: 16, color: t.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        status,
                        style: TextStyle(color: t.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamTab extends ConsumerStatefulWidget {
  const _ExamTab({required this.caseId, required this.encounter});

  final String caseId;
  final Encounter encounter;

  @override
  ConsumerState<_ExamTab> createState() => _ExamTabState();
}

class _ExamTabState extends ConsumerState<_ExamTab> {
  String _query = '';

  bool _matches(ExamItem x) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [x.label, ...x.aliases].any((s) => s.toLowerCase().contains(q));
  }

  final _recall = TextEditingController();

  @override
  void dispose() {
    _recall.dispose();
    super.dispose();
  }

  bool _spoken = false;
  String? _voiceMessage;

  void _onVoiceMessage(String? m) {
    if (mounted && m != _voiceMessage) setState(() => _voiceMessage = m);
  }

  void _request() {
    final name = _recall.text.trim();
    if (name.isEmpty) return;
    final spoken = _spoken;
    _recall.clear();
    _spoken = false;
    ref
        .read(encounterProvider(widget.caseId).notifier)
        .request(name, spoken: spoken);
  }

  /// Advanced: assessments are named from memory; nothing is listed.
  Widget _recallView(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final e = widget.encounter;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(l.encounterRecallIntro, style: TextStyle(color: t.textSecondary)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _recall,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _request(),
                decoration: InputDecoration(
                  hintText: l.encounterRecallHint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            DictationButton(
              controller: _recall,
              replace: true,
              phrases: e.examPhrases,
              onChanged: (_) => _spoken = true,
              onMessage: _onVoiceMessage,
            ),
            IconButton(
              tooltip: l.encounterPerform,
              icon: const Icon(Icons.play_arrow),
              onPressed: _request,
            ),
          ],
        ),
        if (_voiceMessage case final m?)
          Semantics(
            liveRegion: true,
            child: Text(
              m,
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
          ),
        const SizedBox(height: 8),
        for (final r in e.examRequests.reversed)
          if (r.item != null && r.repeat)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.replay),
              title: Text(r.item!.label),
              subtitle: Text(l.encounterExamRepeat),
            )
          else if (r.item != null)
            _ExamTile(item: r.item!, performed: true, onPerform: () {})
          else
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.help_outline),
              title: Text(r.input ?? ''),
              subtitle: Text(
                r.match == MatchKind.ambiguous
                    ? l.encounterExamAmbiguous
                    : l.encounterExamUnrecognized,
              ),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.encounter.examByRecall) return _recallView(context);
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final items = widget.encounter.examOptions.where(_matches).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(l.encounterExamIntro, style: TextStyle(color: t.textSecondary)),
        const SizedBox(height: 12),
        TextField(
          decoration: InputDecoration(
            hintText: l.encounterExamSearch,
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            isDense: true,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(l.encounterExamNone),
          ),
        for (final category in ExamCategory.values)
          if (items.where((x) => x.category == category).toList()
              case final group when group.isNotEmpty) ...[
            SectionHeader(examCategoryLabel(l, category)),
            for (final x in group)
              _ExamTile(
                item: x,
                performed: widget.encounter.isPerformed(x.id),
                teachingNote: widget.encounter.showsTeachingNotes
                    ? x.feedback
                    : null,
                onPerform: () => ref
                    .read(encounterProvider(widget.caseId).notifier)
                    .perform(x.id),
              ),
          ],
      ],
    );
  }
}

class _ExamTile extends StatelessWidget {
  const _ExamTile({
    required this.item,
    required this.performed,
    required this.onPerform,
    this.teachingNote,
  });

  final ExamItem item;
  final bool performed;
  final VoidCallback onPerform;

  /// Grading guidance for beginners, shown apart from the clinical finding.
  final String? teachingNote;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    if (!performed) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          FindingKind.notAssessed.icon,
          color: FindingKind.notAssessed.color(t),
        ),
        title: Text(item.label),
        subtitle: Text(l.findingNotAssessed),
        trailing: const Icon(Icons.chevron_right),
        onTap: onPerform,
      );
    }
    final kind = findingKindOf(item);
    final tile = ListTile(
      contentPadding: EdgeInsets.zero,
      leading: kind != null
          ? Icon(kind.icon, color: kind.color(t))
          : Icon(
              item.abnormal ? Icons.error_outline : Icons.check_circle_outline,
              color: item.abnormal ? t.warning : t.findingNormal,
            ),
      title: Text(item.label),
      subtitle: Text(
        [
          findingLabel(l, item),
          item.result,
          if (item.patientResponse case final r?) '“$r”',
        ].join('\n'),
      ),
      isThreeLine: true,
    );
    if (teachingNote == null) return tile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tile,
        Card(
          margin: const EdgeInsets.only(left: 40, bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.school_outlined, size: 18, color: t.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${l.teachingNote}: $teachingNote',
                    style: TextStyle(color: t.textSecondary, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AssessmentTab extends ConsumerStatefulWidget {
  const _AssessmentTab({required this.caseId, required this.encounter});

  final String caseId;
  final Encounter encounter;

  @override
  ConsumerState<_AssessmentTab> createState() => _AssessmentTabState();
}

class _AssessmentTabState extends ConsumerState<_AssessmentTab> {
  late final _impression = TextEditingController(
    text: widget.encounter.draft.impression,
  );
  late final _differentials = TextEditingController(
    text: widget.encounter.draft.differentials,
  );

  @override
  void dispose() {
    _impression.dispose();
    _differentials.dispose();
    super.dispose();
  }

  EncounterController get _controller =>
      ref.read(encounterProvider(widget.caseId).notifier);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final e = widget.encounter;
    final found = e.discovered;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        TextField(
          controller: _impression,
          decoration: InputDecoration(
            labelText: l.encounterImpression,
            hintText: l.encounterImpressionHint,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) =>
              _controller.editDraft((d) => d.copyWith(impression: v)),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _differentials,
          minLines: 3,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: l.encounterDifferentials,
            hintText: l.encounterDifferentialsHint,
            border: const OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
          onChanged: (v) =>
              _controller.editDraft((d) => d.copyWith(differentials: v)),
        ),
        SectionHeader(l.encounterEvidence),
        Text(
          found.isEmpty ? l.encounterEvidenceEmpty : l.encounterEvidenceIntro,
          style: TextStyle(color: t.textSecondary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in found)
              FilterChip(
                label: Text(f.text),
                selected: e.draft.evidence.contains(f.id),
                onSelected: (on) => _controller.editDraft(
                  (d) => d.copyWith(
                    evidence: on
                        ? {...d.evidence, f.id}
                        : ({...d.evidence}..remove(f.id)),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PlanTab extends ConsumerWidget {
  const _PlanTab({required this.caseId, required this.encounter});

  final String caseId;
  final Encounter encounter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final chosen = encounter.draft.management;
    // Authored order would hint at the answer, so options are shuffled
    // the same way every time.
    final options = stableShuffle(encounter.managementOptions, caseId);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(l.encounterPlanIntro, style: TextStyle(color: t.textSecondary)),
        const SizedBox(height: 8),
        for (final m in options)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: chosen.contains(m.id),
            title: Text(m.label),
            onChanged: (on) => ref
                .read(encounterProvider(caseId).notifier)
                .editDraft(
                  (d) => d.copyWith(
                    management: on!
                        ? {...d.management, m.id}
                        : ({...d.management}..remove(m.id)),
                  ),
                ),
          ),
      ],
    );
  }
}

Future<void> _finish(BuildContext context, WidgetRef ref, String caseId) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.encounterFinishTitle),
      content: Text(l.encounterFinishBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(l.encounterFinishConfirm),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final id = await ref.read(encounterProvider(caseId).notifier).submit();
  if (context.mounted) {
    context.pushReplacement(Routes.caseReport(caseId, id));
  }
}

class _NoteTab extends ConsumerStatefulWidget {
  const _NoteTab({required this.caseId, required this.encounter});

  final String caseId;
  final Encounter encounter;

  @override
  ConsumerState<_NoteTab> createState() => _NoteTabState();
}

class _NoteTabState extends ConsumerState<_NoteTab> {
  late final _fields = {
    for (final s in SoapSection.values)
      s: TextEditingController(text: widget.encounter.draft.note[s] ?? ''),
  };

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  EncounterController get _controller =>
      ref.read(encounterProvider(widget.caseId).notifier);

  void _edit(SoapSection s, String text) =>
      _controller.editDraft((d) => d.copyWith(note: {...d.note, s: text}));

  void _fill() {
    final l = AppLocalizations.of(context);
    final e = widget.encounter;
    final draft = e.filledNote(
      e.noteFromEncounter(
        impressionLine: l.noteImpressionLine,
        differentialsLine: l.noteDifferentialsLine,
      ),
    );
    for (final s in SoapSection.values) {
      _fields[s]!.text = draft.note[s] ?? '';
    }
    _controller.editDraft((_) => draft);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(l.noteIntro, style: TextStyle(color: t.textSecondary)),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _fill,
            icon: const Icon(Icons.playlist_add),
            label: Text(l.noteFill),
          ),
        ),
        for (final s in SoapSection.values) ...[
          const SizedBox(height: 16),
          TextField(
            controller: _fields[s],
            minLines: 3,
            maxLines: 10,
            decoration: InputDecoration(
              labelText: soapLabel(l, s),
              border: const OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            onChanged: (v) => _edit(s, v),
          ),
          DictationButton(
            controller: _fields[s]!,
            onChanged: (v) => _edit(s, v),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => _finish(context, ref, widget.caseId),
          child: Text(l.encounterFinish),
        ),
      ],
    );
  }
}
