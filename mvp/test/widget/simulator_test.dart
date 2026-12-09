import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

const _case = 'case.demo.shoulder_volleyball';

Future<Harness> openEncounter(WidgetTester tester) async {
  final h = Harness(profile: testProfile());
  await h.pump(tester, size: const Size(400, 1000));
  await tapText(tester, 'Shoulder pain in a volleyball athlete');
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

    await tapText(tester, 'Suggested questions');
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
    await reveal(tester, 'Finish and see report');
    await tapText(tester, 'Finish and see report');
    await tapText(tester, 'Submit');

    expect(find.text('Performance report'), findsOneWidget);
    expect(find.textContaining('does not establish clinical'), findsOneWidget);
    expect(find.textContaining('Unsafe action chosen'), findsOneWidget);
    expect(find.textContaining('capped at 50%'), findsOneWidget);
    await reveal(tester, 'subacromial impingement · Accepted');

    final done = (await h.cases.completed(_case)).single;
    expect(done.safetyFlagged, isTrue);
    expect(done.score, lessThanOrEqualTo(0.5));
    expect(await h.cases.active(_case), isNull);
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
