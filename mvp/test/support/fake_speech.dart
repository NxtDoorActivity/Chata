import 'package:mvp_sports_medicine/core/speech/speech_service.dart';

/// Scripted recognizer: [initFailure] is returned by initialize; [script]
/// is replayed as partial then final results when listening starts, and
/// [endFailure] is reported when it ends.
class FakeSpeechService implements SpeechService {
  SpeechFailure? initFailure;
  List<String> script = const [];
  SpeechFailure? endFailure;

  int initializeCalls = 0;
  String? localeId;
  List<String> phrases = const [];
  bool cancelled = false;

  @override
  Future<SpeechFailure?> initialize() async {
    initializeCalls++;
    return initFailure;
  }

  @override
  Future<void> listen({
    required String localeId,
    List<String> phrases = const [],
    required void Function(String words, bool isFinal) onResult,
    required void Function(SpeechFailure? failure) onDone,
  }) async {
    this.localeId = localeId;
    this.phrases = phrases;
    for (var i = 0; i < script.length; i++) {
      onResult(script[i], i == script.length - 1);
    }
    onDone(endFailure);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async => cancelled = true;
}
