import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mvp_sports_medicine/core/speech/speech_service.dart';
import 'package:mvp_sports_medicine/features/learn/application/progress_repository.dart';

import '../support/harness.dart';

const _lesson = 'lesson.anatomy.shoulder.rotator_cuff';

/// Opens the teres minor innervation recall exercise (6 of 7).
Future<Harness> openRecall(
  WidgetTester tester, {
  DateTime? noticeAccepted,
  void Function(Harness h)? configure,
}) async {
  final h = Harness(
    profile: testProfile().copyWith(
      speechNoticeAcceptedAt: () => noticeAccepted,
    ),
  );
  configure?.call(h);
  await resumeAt(h, _lesson, 5, 7);
  await h.pump(tester);
  await tapText(tester, 'Resume');
  expect(find.text('Exercise 6 of 7'), findsOneWidget);
  return h;
}

String fieldText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  testWidgets('first voice answer shows the notice, then fills the field', (
    tester,
  ) async {
    final h = await openRecall(
      tester,
      configure: (h) => h.speech.script = ['axillary', 'axillary nerve'],
    );

    await tapText(tester, 'Answer by voice');
    expect(find.text('Voice answers'), findsOneWidget);
    expect(find.textContaining('does not record or keep audio'), findsOne);
    await tapText(tester, 'Continue');

    expect((await h.profiles.load())!.speechNoticeAcceptedAt, testNow);
    expect(h.speech.localeId, 'en_US');
    // Vocabulary hints cover right and wrong answers alike.
    expect(h.speech.phrases, containsAll(['axillary nerve', 'radial nerve']));
    expect(fieldText(tester), 'axillary nerve');
    expect(
      find.text(
        'Check the transcript and correct it if needed before checking.',
      ),
      findsOneWidget,
    );
    expect(find.text('Speak again'), findsOneWidget);

    await tapText(tester, 'Check');
    expect(find.text('Correct'), findsWidgets);
    final a = h.progress.attempts.last;
    expect(a.exerciseId, 'ex.rc.recall_teres_minor_nerve');
    expect(a.answer, ['axillary nerve']);
    expect(a.score, 1);
    expect(a.inputMode, AnswerInputMode.voice);
  });

  testWidgets('a misrecognised transcript can be corrected before checking', (
    tester,
  ) async {
    final h = await openRecall(
      tester,
      noticeAccepted: testNow,
      configure: (h) => h.speech.script = ['auxiliary nerve'],
    );
    await tapText(tester, 'Answer by voice');
    expect(find.text('Voice answers'), findsNothing);
    expect(fieldText(tester), 'auxiliary nerve');

    await tester.enterText(find.byType(TextField), 'axillary nerve');
    await tester.pump();
    await tapText(tester, 'Check');
    expect(h.progress.attempts.last.correct, isTrue);
    expect(h.progress.attempts.last.inputMode, AnswerInputMode.voice);
  });

  testWidgets('declining the notice starts nothing', (tester) async {
    final h = await openRecall(tester);
    await tapText(tester, 'Answer by voice');
    await tapText(tester, 'Not now');
    expect(h.speech.initializeCalls, 0);
    expect((await h.profiles.load())!.speechNoticeAcceptedAt, isNull);
    expect(h.progress.attempts.where((a) => a.exerciseId != 'seed'), isEmpty);
  });

  testWidgets('declined permission falls back to typing without penalty', (
    tester,
  ) async {
    final h = await openRecall(
      tester,
      noticeAccepted: testNow,
      configure: (h) => h.speech.initFailure = SpeechFailure.permissionDenied,
    );
    await tapText(tester, 'Answer by voice');
    expect(find.textContaining('access was declined'), findsOneWidget);
    expect(h.progress.attempts.where((a) => a.exerciseId != 'seed'), isEmpty);

    await tester.enterText(find.byType(TextField), 'axillary');
    await tester.pump();
    await tapText(tester, 'Check');
    expect(h.progress.attempts.last.correct, isTrue);
    expect(h.progress.attempts.last.inputMode, AnswerInputMode.typed);
  });

  testWidgets('nothing recognised asks to retry or type', (tester) async {
    await openRecall(
      tester,
      noticeAccepted: testNow,
      configure: (h) => h.speech.endFailure = SpeechFailure.noSpeech,
    );
    await tapText(tester, 'Answer by voice');
    expect(
      find.text('Nothing was recognised. Try again or type your answer.'),
      findsOneWidget,
    );
    expect(fieldText(tester), isEmpty);
    expect(find.text('Answer by voice'), findsOneWidget);
  });

  testWidgets('unsupported language explains the typed alternative', (
    tester,
  ) async {
    await openRecall(
      tester,
      noticeAccepted: testNow,
      configure: (h) => h.speech.initFailure = SpeechFailure.unavailable,
    );
    await tapText(tester, 'Answer by voice');
    expect(find.textContaining('type your answer instead'), findsOneWidget);
  });

  test('speech locales follow the content locale', () {
    expect(speechLocaleFor('en-US'), 'en_US');
    expect(speechLocaleFor('pt-BR'), 'pt_BR');
    expect(speechLocaleFor('es-419'), 'es_MX');
    expect(speechLocaleFor('zh-CN'), 'zh_CN');
  });
}
