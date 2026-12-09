import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../features/learn/application/learn_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../theme/mvp_tokens.dart';
import '../time/clock.dart';
import 'speech_service.dart';

/// Shows the speech processing notice once, before the first microphone use
/// (DECISIONS D-015). Returns whether the learner accepted it.
Future<bool> confirmSpeechNotice(BuildContext context, WidgetRef ref) async {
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
      .edit((p) => p.copyWith(speechNoticeAcceptedAt: () => now));
  return true;
}

/// A microphone button that appends dictated text to [controller] on a new
/// line, or replaces it with [replace]. The text stays editable; nothing is
/// stored but the text itself.
class DictationButton extends ConsumerStatefulWidget {
  const DictationButton({
    super.key,
    required this.controller,
    required this.onChanged,
    this.phrases = const [],
    this.replace = false,
    this.onMessage,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// Vocabulary hints for the recognizer.
  final List<String> phrases;

  /// Replace the field's text instead of adding a line.
  final bool replace;

  /// When set, the button is a compact icon and status messages (listening,
  /// failures) go here for the parent to show.
  final ValueChanged<String?>? onMessage;

  @override
  ConsumerState<DictationButton> createState() => _DictationButtonState();
}

class _DictationButtonState extends ConsumerState<DictationButton> {
  bool _listening = false;
  SpeechFailure? _failure;
  SpeechService? _speech;

  @override
  void dispose() {
    if (_listening) _speech?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    if (!await confirmSpeechNotice(context, ref) || !mounted) return;
    final speech = ref.read(speechServiceProvider);
    _speech = speech;
    setState(() => _failure = null);
    final failure = await speech.initialize();
    if (!mounted) return;
    if (failure != null) {
      setState(() => _failure = failure);
      return;
    }
    final before = widget.controller.text;
    final prefix = widget.replace || before.trim().isEmpty
        ? ''
        : '${before.trimRight()}\n';
    var heard = false;
    setState(() => _listening = true);
    await speech.listen(
      localeId: speechLocaleFor(ref.read(speechLanguageProvider)),
      phrases: widget.phrases,
      onResult: (words, _) {
        if (!mounted || words.trim().isEmpty) return;
        heard = true;
        widget.controller.text = '$prefix${words.trim()}';
        widget.onChanged(widget.controller.text);
      },
      onDone: (failure) {
        if (!mounted) return;
        setState(() {
          _listening = false;
          if (failure != null && !heard) _failure = failure;
        });
      },
    );
  }

  Future<void> _stop() async {
    await _speech?.stop();
    if (mounted) setState(() => _listening = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final message = switch (_failure) {
      SpeechFailure.unavailable => l.voiceUnavailable,
      SpeechFailure.permissionDenied => l.voicePermissionDenied,
      SpeechFailure.noSpeech => l.voiceNoSpeech,
      SpeechFailure.failed => l.voiceFailed,
      null => _listening ? l.voiceListening : null,
    };
    if (widget.onMessage case final report?) {
      WidgetsBinding.instance.addPostFrameCallback((_) => report(message));
      return _listening
          ? IconButton(
              tooltip: l.voiceStop,
              icon: const Icon(Icons.stop),
              onPressed: _stop,
            )
          : IconButton(
              tooltip: l.dictate,
              icon: const Icon(Icons.mic_none),
              onPressed: _start,
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _listening
            ? TextButton.icon(
                onPressed: _stop,
                icon: const Icon(Icons.stop),
                label: Text(l.voiceStop),
              )
            : TextButton.icon(
                onPressed: _start,
                icon: const Icon(Icons.mic_none),
                label: Text(l.dictate),
              ),
        if (message != null)
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: TextStyle(
                color: context.tokens.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }
}
