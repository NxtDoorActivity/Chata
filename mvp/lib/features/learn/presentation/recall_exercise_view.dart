import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_state.dart';
import '../../../core/speech/speech_service.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/learn_providers.dart';
import '../application/progress_repository.dart';
import '../domain/curriculum.dart';
import '../domain/recall_grading.dart';

/// Typed active recall (spec §17): no answer choices, no suggestions that
/// could reveal the answer, deterministic rubric grading. Voice input fills
/// the same text field, so the learner sees and can correct the transcript,
/// and spoken and typed answers are graded identically.
class RecallExerciseView extends ConsumerStatefulWidget {
  const RecallExerciseView({
    super.key,
    required this.exercise,
    required this.isLast,
    required this.onAnswered,
    required this.onNext,
  });

  final RecallExercise exercise;
  final bool isLast;
  final Future<void> Function(
    String answer,
    RecallGrade grade,
    AnswerInputMode mode,
  )
  onAnswered;
  final VoidCallback onNext;

  @override
  ConsumerState<RecallExerciseView> createState() => _RecallExerciseViewState();
}

class _RecallExerciseViewState extends ConsumerState<RecallExerciseView> {
  final _controller = TextEditingController();
  RecallGrade? _grade;
  bool _saving = false;
  bool _listening = false;
  bool _usedVoice = false;
  SpeechFailure? _speechFailure;
  SpeechService? _speech;

  RecallExercise get e => widget.exercise;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    if (_listening) _speech?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Shows the processing notice once, before the first microphone use.
  Future<bool> _confirmNotice() async {
    final profile = ref.read(profileProvider).value;
    if (profile == null) return false;
    if (profile.speechNoticeAcceptedAt != null) return true;
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.mic_none),
        title: Text(l.voiceNoticeTitle),
        content: Text(l.voiceNoticeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.voiceNoticeDecline),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.voiceNoticeAccept),
          ),
        ],
      ),
    );
    if (ok != true) return false;
    final now = ref.read(clockProvider)();
    await ref
        .read(profileProvider.notifier)
        .edit((p) => p.copyWith(speechNoticeAcceptedAt: now));
    return true;
  }

  Future<void> _startVoice() async {
    if (_listening || _grade != null) return;
    if (!await _confirmNotice() || !mounted) return;
    final speech = ref.read(speechServiceProvider);
    _speech = speech;
    setState(() => _speechFailure = null);
    final failure = await speech.initialize();
    if (!mounted) return;
    if (failure != null) {
      setState(() => _speechFailure = failure);
      return;
    }
    final before = _controller.text;
    setState(() => _listening = true);
    await speech.listen(
      localeId: speechLocaleFor(ref.read(contentLocaleProvider)),
      phrases: [
        for (final c in e.rubric.components) ...[c.display, ...c.accepted],
        for (final d in e.rubric.distractors) ...d.forms,
      ],
      onResult: (words, _) {
        if (!mounted || words.trim().isEmpty) return;
        _controller.text = words;
        _usedVoice = true;
      },
      onDone: (failure) {
        if (!mounted) return;
        setState(() {
          _listening = false;
          if (failure != null && _controller.text == before) {
            _speechFailure = failure;
          }
        });
      },
    );
  }

  Future<void> _stopVoice() async {
    await _speech?.stop();
    if (mounted) setState(() => _listening = false);
  }

  Future<void> _check() async {
    final answer = _controller.text.trim();
    if (answer.isEmpty || _grade != null || _saving) return;
    final grade = e.grade(answer);
    setState(() => _saving = true);
    if (_listening) await _speech?.cancel();
    _listening = false;
    await widget.onAnswered(
      answer,
      grade,
      _usedVoice ? AnswerInputMode.voice : AnswerInputMode.typed,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _grade = grade;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final checked = _grade != null;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            children: [
              Text(
                e.prompt,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(height: 1.35),
              ),
              const SizedBox(height: 8),
              Text(
                l.exerciseRecallInstruction,
                style: TextStyle(color: t.textSecondary),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                enabled: !checked,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.none,
                textInputAction: TextInputAction.done,
                minLines: 1,
                maxLines: 3,
                onSubmitted: (_) => _check(),
                decoration: InputDecoration(
                  labelText: l.recallFieldLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (!checked) _voiceControls(context),
              if (_grade case final g?) _feedback(context, g),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving
                  ? null
                  : checked
                  ? widget.onNext
                  : _controller.text.trim().isEmpty
                  ? null
                  : _check,
              child: Text(
                !checked
                    ? l.check
                    : widget.isLast
                    ? l.finish
                    : l.next,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _feedback(BuildContext context, RecallGrade g) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final (color, icon, title) = switch (g.outcome) {
      AnswerOutcome.correct => (
        t.success,
        Icons.check_circle,
        l.feedbackCorrect,
      ),
      AnswerOutcome.partial => (t.warning, Icons.timelapse, l.feedbackPartial),
      AnswerOutcome.incorrect => (t.error, Icons.info, l.feedbackIncorrect),
    };
    final multi = g.components.length > 1;
    final credited = g.components.where((c) => c.credited).length;

    Widget block(String heading, String body) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(height: 1.45)),
        ],
      ),
    );

    final children = <Widget>[
      Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              multi
                  ? '$title · ${l.recallParts(credited, g.components.length)}'
                  : title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: color,
              ),
            ),
          ),
        ],
      ),
    ];

    if (multi) {
      children.add(const SizedBox(height: 8));
      for (final c in g.components) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(
                  c.credited ? Icons.check : Icons.close,
                  size: 18,
                  color: c.credited ? t.success : t.error,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(c.component.display)),
                Text(
                  c.credited ? l.recallPartFound : l.recallPartMissing,
                  style: TextStyle(color: t.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        );
      }
      if (g.distractorsHit.isNotEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              l.recallExtraPenalty,
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
          ),
        );
      }
    } else {
      final c = g.components.single;
      if (c.credited && c.spellingCorrected) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(l.recallSpelling(c.component.display)),
          ),
        );
      }
      if (!c.credited) {
        children.add(block(l.recallExpected, c.component.display));
        if (c.hedged) {
          children.add(
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l.recallHedged,
                style: TextStyle(color: t.textSecondary, fontSize: 13),
              ),
            ),
          );
        }
      }
      final others = c.component.accepted
          .where((a) => a.toLowerCase() != c.component.display.toLowerCase())
          .toList();
      if (others.isNotEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l.recallAlsoAccepted(others.join(', ')),
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
          ),
        );
      }
    }

    children
      ..add(const SizedBox(height: 10))
      ..add(Text(e.explanation, style: const TextStyle(height: 1.45)));
    for (final d in g.distractorsHit) {
      children.add(block(l.feedbackMisconception, d.feedback));
    }
    if (e.clinicalApplication case final app?) {
      children.add(block(l.feedbackClinical, app));
    }

    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  Widget _voiceControls(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final message = switch (_speechFailure) {
      SpeechFailure.unavailable => l.voiceUnavailable,
      SpeechFailure.permissionDenied => l.voicePermissionDenied,
      SpeechFailure.noSpeech => l.voiceNoSpeech,
      SpeechFailure.failed => l.voiceFailed,
      null =>
        _listening
            ? l.voiceListening
            : _usedVoice
            ? l.voiceReviewTranscript
            : null,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _listening
              ? FilledButton.tonalIcon(
                  onPressed: _stopVoice,
                  icon: const Icon(Icons.stop),
                  label: Text(l.voiceStop),
                )
              : OutlinedButton.icon(
                  onPressed: _saving ? null : _startVoice,
                  icon: const Icon(Icons.mic_none),
                  label: Text(_usedVoice ? l.voiceRetry : l.voiceStart),
                ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: TextStyle(color: t.textSecondary, fontSize: 13),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
