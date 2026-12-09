import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Why voice input could not produce a transcript. None of these affect
/// grading: the learner can always type instead (spec §17).
enum SpeechFailure { unavailable, permissionDenied, noSpeech, failed }

/// Speech-to-text used for voice recall. The app keeps no audio: the
/// platform recognizer returns text only.
abstract interface class SpeechService {
  /// Prepares the recognizer and asks for microphone and speech permission
  /// the first time. Returns a failure, or null when ready.
  Future<SpeechFailure?> initialize();

  /// Listens in [localeId] (e.g. `en_US`) and reports the running transcript.
  /// [phrases] are vocabulary hints for terminology (used where the platform
  /// supports them). [onDone] is called once when listening ends for any
  /// reason, with a failure when nothing usable was recognised.
  Future<void> listen({
    required String localeId,
    List<String> phrases,
    required void Function(String words, bool isFinal) onResult,
    required void Function(SpeechFailure? failure) onDone,
  });

  Future<void> stop();
  Future<void> cancel();
}

/// Recognizer locale for a content locale. Latin American Spanish has no
/// single platform locale; Mexican Spanish is the closest widely available.
String speechLocaleFor(String contentLocale) => switch (contentLocale) {
  'es-419' => 'es_MX',
  _ => contentLocale.replaceAll('-', '_'),
};

final speechServiceProvider = Provider<SpeechService>(
  (ref) => PlatformSpeechService(),
);

/// Platform recognizers through `speech_to_text`. On-device recognition is
/// requested; iOS then refuses rather than sending audio to a server, while
/// Android uses its on-device recognizer when one exists and otherwise the
/// system speech service, which may process audio online. The voice notice
/// discloses this.
class PlatformSpeechService implements SpeechService {
  final _stt = SpeechToText();
  void Function(SpeechFailure?)? _onDone;
  bool _heard = false;

  void _finish(SpeechFailure? failure) {
    final done = _onDone;
    _onDone = null;
    done?.call(failure);
  }

  @override
  Future<SpeechFailure?> initialize() async {
    try {
      final ok = await _stt.initialize(
        onError: (SpeechRecognitionError e) => _finish(_map(e.errorMsg)),
        onStatus: (status) {
          if (status == SpeechToText.doneStatus) {
            _finish(_heard ? null : SpeechFailure.noSpeech);
          }
        },
      );
      if (ok) return null;
      return await _stt.hasPermission
          ? SpeechFailure.unavailable
          : SpeechFailure.permissionDenied;
    } on Exception {
      return SpeechFailure.unavailable;
    }
  }

  static SpeechFailure _map(String code) => switch (code) {
    'error_permission' ||
    'error_insufficient_permissions' => SpeechFailure.permissionDenied,
    'error_no_match' || 'error_speech_timeout' => SpeechFailure.noSpeech,
    'error_language_not_supported' ||
    'error_language_unavailable' ||
    'error_server_disconnected' => SpeechFailure.unavailable,
    _ => SpeechFailure.failed,
  };

  @override
  Future<void> listen({
    required String localeId,
    List<String> phrases = const [],
    required void Function(String words, bool isFinal) onResult,
    required void Function(SpeechFailure? failure) onDone,
  }) async {
    _onDone = onDone;
    _heard = false;
    try {
      await _stt.listen(
        onResult: (r) {
          if (r.recognizedWords.trim().isNotEmpty) _heard = true;
          onResult(r.recognizedWords, r.finalResult);
        },
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          onDevice: true,
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.search,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
          contextualPhrases: phrases.isEmpty ? null : phrases,
        ),
      );
    } on Exception {
      _finish(SpeechFailure.failed);
    }
  }

  @override
  Future<void> stop() => _stt.stop();

  @override
  Future<void> cancel() async {
    _onDone = null;
    await _stt.cancel();
  }
}
