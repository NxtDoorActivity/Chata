import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mvp_sports_medicine/core/speech/speech_service.dart';
import 'package:mvp_sports_medicine/features/learn/domain/engagement.dart';

import '../support/harness.dart';

const _case = 'case.demo.shoulder_volleyball';

Future<Harness> openEncounter(WidgetTester tester, {String? level}) async {
  final h = Harness(profile: testProfile());
  await h.pump(tester, size: const Size(400, 1000));
  await tapText(tester, 'Shoulder pain in a volleyball athlete');
  if (level != null) {
    await reveal(tester, level);
    await tapText(tester, level);
  }
  await reveal(tester, 'Begin evaluation');
  await tapText(tester, 'Begin evaluation');
  return h;
}

Future<void> ask(WidgetTester tester, String question) async {
  await tester.enterText(find.byType(TextField), question);
  await tester.tap(find.byTooltip('Ask'));
  await settle(tester);
}

void main() {
  testWidgets('history answers only what is asked', (tester) async {
    final h = await openEncounter(tester);
    expect(find.textContaining('three weeks'), findsNothing);

    await ask(tester, 'When did this start?');
    expect(find.textContaining('About three weeks ago'), findsOneWidget);
    expect(find.text('Reported'), findsOneWidget);

    await ask(tester, 'Do you smoke?');
    expect(find.textContaining("can't answer that"), findsOneWidget);
    expect(find.text('Not understood'), findsOneWidget);

    // Beginner (the case's level) shows suggestions without asking.
    await tapText(tester, 'Any numbness or tingling in your arm or hand?');
    expect(find.textContaining('nothing like that'), findsOneWidget);
    expect(find.text('Denied'), findsOneWidget);

    final saved = (await h.cases.active(_case))!;
    expect(saved.state['events'], hasLength(3));
  });

  testWidgets('examination results appear only once performed', (tester) async {
    await openEncounter(tester);
    await tapText(tester, 'Examination');
    expect(find.textContaining('Point tenderness'), findsNothing);
    expect(find.text('Not assessed'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'supraspinatus');
    await settle(tester);
    expect(find.text('AC joint'), findsNothing);
    await tapText(tester, 'Greater tubercle (supraspinatus insertion)');
    expect(find.textContaining('Point tenderness'), findsWidgets);
    expect(find.textContaining('exactly where it hurts'), findsOneWidget);
    expect(find.textContaining('Positive'), findsNothing);
  });

  testWidgets('a submitted evaluation shows a report with safety issues', (
    tester,
  ) async {
    final h = await openEncounter(tester);
    await ask(tester, 'Has your training changed recently?');

    await tapText(tester, 'Examination');
    await tester.enterText(find.byType(TextField), 'hawkins');
    await settle(tester);
    await tapText(tester, 'Hawkins–Kennedy test');

    await tapText(tester, 'Assessment');
    await tester.enterText(
      find.widgetWithText(TextField, 'Primary impression'),
      'subacromial impingement',
    );
    await settle(tester);
    await tapText(tester, 'Positive: reproduces lateral shoulder pain.');

    await tapText(tester, 'Plan');
    await tapText(
      tester,
      'Return to full hitting today and play through the pain',
    );
    await tapText(tester, 'Note');
    await tapText(tester, 'Fill from my examination');
    expect(
      find.textContaining('Hawkins–Kennedy test: Positive'),
      findsOneWidget,
    );
    expect(find.textContaining("Neer's test"), findsNothing);
    await reveal(tester, 'Finish and see report');
    await tapText(tester, 'Finish and see report');
    await tapText(tester, 'Submit');

    expect(find.text('Performance report'), findsOneWidget);
    expect(find.textContaining('does not establish clinical'), findsOneWidget);
    expect(find.textContaining('Unsafe action chosen'), findsOneWidget);
    expect(find.textContaining('capped at 50%'), findsOneWidget);
    await reveal(tester, 'subacromial impingement · Accepted');
    await reveal(tester, 'Your note');
    await reveal(tester, 'From your examination');
    await reveal(tester, 'Not documented');

    final score = (await h.cases.completed(_case)).single.score!;
    await reveal(tester, 'Progress');
    await reveal(tester, '+${10 + (30 * score).round()} XP');
    await reveal(
      tester,
      'Identify the primary actions of each rotator cuff muscle.',
    );
    expect(find.text('Unassessed → Developing'), findsWidgets);
    await reveal(tester, 'Recommended lessons');
    expect(h.achievements.store.keys, contains(Achievement.firstCase));

    final done = (await h.cases.completed(_case)).single;
    expect(done.safetyFlagged, isTrue);
    expect(done.score, lessThanOrEqualTo(0.5));
    expect(await h.cases.active(_case), isNull);
  });

  testWidgets('a note section can be dictated after the notice', (
    tester,
  ) async {
    final h = await openEncounter(tester);
    h.speech.script = ['athlete reports', 'athlete reports shoulder pain'];
    await tapText(tester, 'Note');
    await tester.enterText(
      find.widgetWithText(TextField, 'Subjective'),
      'Volleyball athlete.',
    );
    await tapText(tester, 'Dictate');
    await tapText(tester, 'Continue');

    final field = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Subjective'),
    );
    expect(
      field.controller!.text,
      'Volleyball athlete.\nathlete reports shoulder pain',
    );
    final saved = (await h.cases.active(_case))!;
    expect(
      (saved.state['draft'] as Map)['note']['subjective'],
      'Volleyball athlete.\nathlete reports shoulder pain',
    );
  });

  testWidgets('beginners get a teaching note apart from the finding', (
    tester,
  ) async {
    await openEncounter(tester);
    expect(find.text('Evaluation · Beginner'), findsOneWidget);
    await tapText(tester, 'Examination');
    await tester.enterText(find.byType(TextField), 'bicipital');
    await settle(tester);
    await tapText(tester, 'Bicipital groove');
    expect(find.textContaining('Not tender.'), findsOneWidget);
    expect(find.textContaining('Teaching note: A non-tender'), findsOneWidget);
  });

  testWidgets('intermediate hides suggestions until asked', (tester) async {
    await openEncounter(tester, level: 'Intermediate');
    expect(find.text('Show suggested questions'), findsOneWidget);
    expect(find.text('Where exactly does it hurt?'), findsNothing);
    await tapText(tester, 'Show suggested questions');
    expect(find.text('Where exactly does it hurt?'), findsOneWidget);
  });

  testWidgets('advanced: no suggestions, assessments named from memory', (
    tester,
  ) async {
    final h = await openEncounter(tester, level: 'Advanced');
    expect(find.text('Evaluation · Advanced'), findsOneWidget);
    expect(find.textContaining('suggested questions'), findsNothing);

    await tapText(tester, 'Examination');
    expect(find.text('Bicipital groove'), findsNothing);
    Future<void> perform(String name) async {
      await tester.enterText(find.byType(TextField), name);
      await tester.tap(find.byTooltip('Perform'));
      await settle(tester);
    }

    await perform('Lachman test');
    expect(find.textContaining("isn't available in this case"), findsOneWidget);
    await perform('hawkins');
    expect(find.textContaining('Positive: reproduces'), findsOneWidget);
    expect(find.textContaining('Teaching note'), findsNothing);

    final saved = (await h.cases.active(_case))!;
    expect(saved.difficulty.name, 'advanced');
  });

  testWidgets('history questions can be spoken, checked, then asked', (
    tester,
  ) async {
    final h = await openEncounter(tester);
    h.speech.script = ['where does', 'where does it hurt'];
    await tester.tap(find.byTooltip('Dictate'));
    await settle(tester);
    await tapText(tester, 'Continue');

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'where does it hurt');
    expect(find.textContaining('outside of my shoulder'), findsNothing);
    expect(h.speech.phrases, contains('where'));

    await tester.tap(find.byTooltip('Ask'));
    await settle(tester);
    expect(find.textContaining('outside of my shoulder'), findsOneWidget);

    await ask(tester, 'Any numbness?');
    final events = (await h.cases.active(_case))!.state['events'] as List;
    expect(
      [for (final e in events) (e as Map)['spoken'] ?? false],
      [true, false],
    );
  });

  testWidgets('a recognition failure is shown and nothing is asked', (
    tester,
  ) async {
    final h = await openEncounter(tester);
    h.speech.initFailure = SpeechFailure.permissionDenied;
    await tester.tap(find.byTooltip('Dictate'));
    await settle(tester);
    await tapText(tester, 'Continue');
    expect(find.textContaining('Microphone'), findsOneWidget);
    expect(await h.cases.active(_case), isNull);
  });

  testWidgets('advanced assessments can be named aloud', (tester) async {
    final h = await openEncounter(tester, level: 'Advanced');
    await tapText(tester, 'Examination');
    h.speech.script = ['hawkins'];
    await tester.tap(find.byTooltip('Dictate').last);
    await settle(tester);
    await tapText(tester, 'Continue');
    await tester.tap(find.byTooltip('Perform'));
    await settle(tester);
    expect(find.textContaining('Positive: reproduces'), findsOneWidget);
    expect(h.speech.phrases, contains('Hawkins–Kennedy test'));
    final events = (await h.cases.active(_case))!.state['events'] as List;
    expect((events.single as Map)['spoken'], isTrue);
  });

  testWidgets('an unfinished evaluation can be resumed', (tester) async {
    await openEncounter(tester);
    await ask(tester, 'Where does it hurt?');
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);

    await reveal(tester, 'Resume evaluation');
    await tapText(tester, 'Resume evaluation');
    expect(find.textContaining('outside of my shoulder'), findsOneWidget);
  });
}
