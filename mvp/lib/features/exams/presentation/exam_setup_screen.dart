import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/exam_providers.dart';
import '../domain/exam_blueprint.dart';
import '../domain/exam_question.dart';
import '../domain/exam_session.dart';
import 'exam_labels.dart';
import 'exams_screen.dart';

/// Counts offered for a custom exam.
const customCounts = [5, 10, 20, 50, 100];

/// Builds a practice exam (spec §20.2): format, domains, mode and timing.
class ExamSetupScreen extends ConsumerStatefulWidget {
  const ExamSetupScreen({super.key, this.format, this.domain});

  final String? format;
  final String? domain;

  @override
  ConsumerState<ExamSetupScreen> createState() => _ExamSetupScreenState();
}

class _ExamSetupScreenState extends ConsumerState<ExamSetupScreen> {
  String? _format;
  final _domains = <String>{};
  final _subjects = <String>{};
  int _customCount = 10;
  var _mode = ExamMode.study;
  var _timed = false;

  @override
  void initState() {
    super.initState();
    _format = widget.format;
    if (widget.domain case final d?) _domains.add(d);
  }

  /// The format's own limit when configured, else draft practice timing.
  int? _limit(ExamBlueprint b, ExamFormat f, int count) =>
      f.timeLimitMinutes != null
      ? f.timeLimitMinutes! * 60
      : b.practiceSecondsPerQuestion == null
      ? null
      : count * b.practiceSecondsPerQuestion!;

  ExamSpec _spec(ExamBlueprint b, ExamFormat f) {
    final count = f.custom ? _customCount : f.questionCount;
    return ExamSpec(
      kind: ExamKind.practice,
      mode: _mode,
      formatId: f.id,
      questionCount: count,
      domainIds: f.singleDomain || f.custom ? _domains.toList() : const [],
      subjectIds: f.custom ? _subjects.toList() : const [],
      timeLimitSeconds: _timed ? _limit(b, f, count) : null,
      testletsOnly: f.testletsOnly,
    );
  }

  /// Subjects that have questions for this blueprint, by name.
  List<(String, String)> _subjectChoices(
    ExamBlueprint b,
    Map<String, ExamQuestion> bank,
    ExamLabels labels,
  ) => [
    for (final id in {
      for (final q in bank.values)
        if (q.blueprintId == b.id) q.subjectId,
    })
      (id, labels.subject(id)),
  ]..sort((a, b) => a.$2.compareTo(b.$2));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final b = ref.watch(examBlueprintProvider).value;
    final bank = ref.watch(examBankProvider).value;
    final testlets = ref.watch(examTestletsProvider).value;
    final labels = ref.watch(examLabelsProvider).value;
    if (b == null || bank == null || testlets == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final t = context.tokens;
    final formats = b.formats;
    final f = b.format(_format ?? '') ?? formats.first;
    if (f.singleDomain && _domains.length > 1) {
      final keep = _domains.first;
      _domains
        ..clear()
        ..add(keep);
    }
    final needsDomain = f.singleDomain && _domains.isEmpty;
    final spec = _spec(b, f);
    final pool = ExamAssembler.pool(
      spec,
      b,
      bank.values.toList(),
      testlets: testlets,
    );
    final available = pool.length;
    final hasTestlets = pool.any((q) => q.testletId != null);

    return Scaffold(
      appBar: AppBar(title: Text(l.examsNewExam)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            SectionHeader(l.examsPracticeFormats),
            RadioGroup<String>(
              groupValue: f.id,
              onChanged: (v) => setState(() => _format = v),
              child: Column(
                children: [
                  for (final x in formats)
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      value: x.id,
                      title: Text(formatLabel(l, x)),
                      subtitle: x.custom
                          ? null
                          : Text(
                              x.testletsOnly
                                  ? '${l.examsFormatQuestions(x.questionCount)} · '
                                        '${l.examsFormatTestletsHelp}'
                                  : l.examsFormatQuestions(x.questionCount),
                            ),
                    ),
                ],
              ),
            ),
            if (f.singleDomain || f.custom) ...[
              SectionHeader(
                f.singleDomain ? l.examsChooseDomain : l.examsChooseDomains,
              ),
              if (f.singleDomain)
                RadioGroup<String>(
                  groupValue: _domains.firstOrNull,
                  onChanged: (v) => setState(
                    () => _domains
                      ..clear()
                      ..add(v!),
                  ),
                  child: Column(
                    children: [
                      for (final d in b.domains)
                        RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          value: d.id,
                          title: Text(domainLabel(b, d.id)),
                        ),
                    ],
                  ),
                )
              else
                for (final d in b.domains)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _domains.contains(d.id),
                    onChanged: (v) => setState(
                      () => v! ? _domains.add(d.id) : _domains.remove(d.id),
                    ),
                    title: Text(domainLabel(b, d.id)),
                  ),
            ],
            if (f.custom && labels != null) ...[
              SectionHeader(l.examsChooseSubjects),
              Text(
                l.examsSubjectsHelp,
                style: TextStyle(color: t.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (id, name) in _subjectChoices(b, bank, labels))
                    FilterChip(
                      label: Text(name),
                      selected: _subjects.contains(id),
                      onSelected: (v) => setState(
                        () => v ? _subjects.add(id) : _subjects.remove(id),
                      ),
                    ),
                ],
              ),
            ],
            if (f.custom) ...[
              SectionHeader(l.examsQuestionCount),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in customCounts)
                    ChoiceChip(
                      label: Text('$c'),
                      selected: _customCount == c,
                      onSelected: (_) => setState(() => _customCount = c),
                    ),
                ],
              ),
            ],
            SectionHeader(l.examsMode),
            SegmentedButton<ExamMode>(
              segments: [
                ButtonSegment(
                  value: ExamMode.study,
                  label: Text(l.examsModeStudy),
                  icon: const Icon(Icons.school_outlined),
                ),
                ButtonSegment(
                  value: ExamMode.exam,
                  label: Text(l.examsModeExam),
                  icon: const Icon(Icons.assignment_outlined),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.single),
            ),
            const SizedBox(height: 8),
            Text(
              _mode == ExamMode.study
                  ? l.examsModeStudyHelp
                  : l.examsModeExamHelp,
              style: TextStyle(color: t.textSecondary),
            ),
            if (_limit(b, f, spec.questionCount) case final limit?)
              SwitchListTile(
                contentPadding: const EdgeInsets.only(top: 12),
                value: _timed,
                onChanged: (v) => setState(() => _timed = v),
                title: Text(l.examsTimed),
                subtitle: Text(
                  l.examsTimedHelp((limit / 60).ceil(), spec.questionCount),
                ),
              ),
            const SizedBox(height: 16),
            if (!needsDomain && available == 0)
              Text(l.examsNoQuestions)
            else if (!needsDomain && available < spec.questionCount)
              _Note(l.examsShortfall(available, spec.questionCount))
            else if (!needsDomain && hasTestlets)
              _Note(l.examsTestletRounding),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: needsDomain || available == 0
                  ? null
                  : () => startExam(context, ref, b, spec, replace: true),
              child: Text(l.examsStart),
            ),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.info_outline, size: 20, color: context.tokens.textSecondary),
      const SizedBox(width: 8),
      Expanded(child: Text(text)),
    ],
  );
}
