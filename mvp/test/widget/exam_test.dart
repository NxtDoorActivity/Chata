import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mvp_sports_medicine/features/exams/domain/exam_session.dart';

import '../support/harness.dart';

Future<Harness> openExams(WidgetTester tester) async {
  final h = Harness(profile: testProfile());
  await h.pump(tester);
  await tapText(tester, 'Exams');
  return h;
}

/// Taps the first answer option on screen.
Future<void> answerFirst(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.radio_button_unchecked).first);
  await settle(tester);
}

Future<void> startQuick(WidgetTester tester, {required String mode}) async {
  await tapText(tester, 'New practice exam');
  await tapText(tester, 'Quick');
  await tapText(tester, mode);
  await tapText(tester, 'Start');
}

void main() {
  testWidgets('the baseline needs acknowledgment and shows results only '
      'after submission', (tester) async {
    final h = await openExams(tester);
    expect(find.textContaining('Recommended first'), findsOneWidget);
    expect(find.textContaining('demo content'), findsOneWidget);

    await tapText(tester, 'Start baseline');
    expect(find.text('Before you begin'), findsOneWidget);
    expect(
      find.textContaining('refrain from using outside resources'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Begin'))
          .onPressed,
      isNull,
    );
    await tapText(
      tester,
      'I understand and will answer without outside resources',
    );
    await tapText(tester, 'Begin');

    expect(find.text('Question 1 of 31'), findsOneWidget);
    expect(find.text('Show hint'), findsNothing);
    await answerFirst(tester);
    expect(find.text('Check answer'), findsNothing);
    expect(find.text('Explanation'), findsNothing);
    expect(find.text('Correct'), findsNothing);

    await tester.tap(find.byTooltip('Flag for review'));
    await settle(tester);
    expect(find.text('Flagged'), findsOneWidget);

    await tapText(tester, 'Next');
    expect(find.text('Question 2 of 31'), findsOneWidget);

    await tester.tap(find.byTooltip('All questions'));
    await settle(tester);
    expect(
      find.bySemanticsLabel(RegExp('Question 1, Answered, Flagged')),
      findsOneWidget,
    );
    await tapText(tester, 'Review and submit');
    expect(find.text('1 of 31 questions answered.'), findsOneWidget);
    expect(find.textContaining('30 unanswered questions'), findsOneWidget);
    expect(find.text('1 question is still flagged.'), findsOneWidget);
    await tapText(tester, 'Submit');

    expect(find.text('Results'), findsOneWidget);
    expect(
      find.textContaining('not an official BOC scaled score'),
      findsOneWidget,
    );
    await reveal(tester, 'Your study plan');
    expect(find.text('Your study plan'), findsOneWidget);
    final saved = (await h.exams.submitted()).single;
    expect(saved.isBaseline, true);
    expect(saved.acknowledgedAt, testNow);

    await reveal(tester, 'Incorrect');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Flagged'));
    await settle(tester);
    expect(find.textContaining('Question 1 ·'), findsOneWidget);
    expect(find.textContaining('Question 2 ·'), findsNothing);
    await tapText(tester, 'Done');
    expect(find.textContaining('Original baseline:'), findsOneWidget);
    expect(find.text('Retake baseline'), findsOneWidget);
  });

  testWidgets('study mode explains each answer and locks it', (tester) async {
    final h = await openExams(tester);
    await startQuick(tester, mode: 'Study');
    expect(find.text('Question 1 of 10'), findsOneWidget);

    await answerFirst(tester);
    await tapText(tester, 'Check answer');
    expect(find.text('Explanation'), findsOneWidget);
    expect(find.textContaining('No references yet'), findsOneWidget);
    expect(find.text('Correct answer'), findsOneWidget);

    final s = (await h.exams.active('blueprint.boc'))!;
    final id = s.questionIds.first;
    expect(s.checked, {id});
    final before = s.answers[id];
    await tester.tap(find.byIcon(Icons.radio_button_unchecked).first);
    await settle(tester);
    expect((await h.exams.active('blueprint.boc'))!.answers[id], before);
  });

  testWidgets('exam mode gives no feedback and lets answers be cleared', (
    tester,
  ) async {
    final h = await openExams(tester);
    await startQuick(tester, mode: 'Exam');
    await answerFirst(tester);
    expect(find.text('Check answer'), findsNothing);
    expect(find.text('Explanation'), findsNothing);
    await tapText(tester, 'Clear answer');
    expect((await h.exams.active('blueprint.boc'))!.answers, isEmpty);
  });

  testWidgets('a domain exam explains a short demo bank', (tester) async {
    await openExams(tester);
    await tapText(tester, 'New practice exam');
    await tapText(tester, 'Single domain');
    await reveal(tester, 'Start');
    final start = find.widgetWithText(FilledButton, 'Start');
    expect(tester.widget<FilledButton>(start).onPressed, isNull);

    await tapText(tester, '3. Critical Incident Management');
    expect(
      find.textContaining('has 8 questions for this choice'),
      findsOneWidget,
    );
    await tapText(tester, 'Start');
    expect(find.text('Question 1 of 8'), findsOneWidget);
  });

  testWidgets('a timed exam is submitted when time runs out', (tester) async {
    final h = await openExams(tester);
    await tapText(tester, 'New practice exam');
    await tapText(tester, 'Quick');
    await tapText(tester, 'Timed');
    expect(find.textContaining('10 minutes for 10 questions'), findsOneWidget);
    await tapText(tester, 'Start');

    final s = (await h.exams.active('blueprint.boc'))!;
    expect(s.spec.timeLimitSeconds, 600);
    expect(find.text('10:00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('9:59'), findsOneWidget);

    for (var i = 0; i < 600; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
    expect(find.text('Results'), findsOneWidget);
    expect(
      find.text('Time is up, so your exam was submitted.'),
      findsOneWidget,
    );
    expect((await h.exams.submitted()).single.elapsedSeconds, 600);
  });

  testWidgets('an unfinished exam can be resumed or discarded', (tester) async {
    final h = await openExams(tester);
    await startQuick(tester, mode: 'Exam');
    await answerFirst(tester);
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tester.pageBack();
    await settle(tester);
    await tester.fling(
      find.byType(Scrollable).hitTestable().first,
      const Offset(0, 2000),
      3000,
    );
    await settle(tester);

    expect(find.text('Exam in progress'), findsOneWidget);
    expect(find.textContaining('1 of 10 answered'), findsOneWidget);
    await tapText(tester, 'Resume');
    expect(find.text('Question 3 of 10'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);

    await tapText(tester, 'Discard');
    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await settle(tester);
    expect(find.text('Exam in progress'), findsNothing);
    expect(await h.exams.active('blueprint.boc'), isNull);
  });

  testWidgets('results compare with the original baseline', (tester) async {
    final h = Harness(profile: testProfile());
    // An original baseline with everything wrong.
    final base = ExamSession(
      id: 'base',
      blueprintId: 'blueprint.boc',
      spec: const ExamSpec(
        kind: ExamKind.baseline,
        mode: ExamMode.exam,
        formatId: 'baseline',
        questionCount: 100,
      ),
      questionIds: const ['examq.boc.demo.001'],
      optionOrders: const {
        'examq.boc.demo.001': ['a', 'b', 'c', 'd'],
      },
      startedAt: testNow.subtract(const Duration(days: 30)),
      updatedAt: testNow.subtract(const Duration(days: 30)),
      answers: const {'examq.boc.demo.001': 'a'},
      acknowledgedAt: testNow.subtract(const Duration(days: 30)),
      submittedAt: testNow.subtract(const Duration(days: 30)),
    );
    await h.exams.save(base);
    await h.pump(tester);
    await tapText(tester, 'Exams');
    expect(
      find.textContaining('30 days since your last baseline'),
      findsOneWidget,
    );
    await reveal(tester, 'Focus next');
    expect(find.text('Focus next'), findsOneWidget);

    await startQuick(tester, mode: 'Exam');
    final s = (await h.exams.active('blueprint.boc'))!;
    for (final (i, id) in s.questionIds.indexed) {
      await h.exams.save(s.answer(id, 'b', testNow).goTo(i, testNow));
    }
    await tester.tap(find.byTooltip('All questions'));
    await settle(tester);
    await tapText(tester, 'Review and submit');
    await tapText(tester, 'Submit');
    await reveal(tester, 'Compared with your original baseline');
    expect(find.text('Compared with your original baseline'), findsOneWidget);
  });

  testWidgets('a clinical testlet shows its scenario with each question', (
    tester,
  ) async {
    final h = await openExams(tester);
    await tapText(tester, 'New practice exam');
    await tapText(tester, 'Clinical testlets');
    await reveal(tester, 'Start');
    expect(find.textContaining('Scenarios are kept whole'), findsOneWidget);
    await tapText(tester, 'Start');

    expect(find.text('Question 1 of 6'), findsOneWidget);
    expect(find.textContaining('Clinical scenario · '), findsOneWidget);
    expect(find.text('Question 1 of 3 in this scenario'), findsOneWidget);
    final first = find.textContaining('Clinical scenario · ');
    final title = (tester.widget<Text>(first).data)!;

    await tapText(tester, 'Next');
    expect(find.text(title), findsOneWidget, reason: 'same scenario');
    expect(find.text('Question 2 of 3 in this scenario'), findsOneWidget);

    final s = (await h.exams.active('blueprint.boc'))!;
    expect(s.spec.testletsOnly, true);
  });

  testWidgets('a custom exam can be limited to chosen subjects', (
    tester,
  ) async {
    final h = await openExams(tester);
    await tapText(tester, 'New practice exam');
    await tapText(tester, 'Custom');
    await reveal(tester, 'Pharmacology');
    final chip = find.widgetWithText(FilterChip, 'Pharmacology');
    await tester.ensureVisible(chip);
    await settle(tester);
    await tester.tap(chip);
    await settle(tester);
    await reveal(tester, 'Start');
    expect(
      find.textContaining('has 1 question for this choice'),
      findsOneWidget,
    );
    await tapText(tester, 'Start');
    final s = (await h.exams.active('blueprint.boc'))!;
    expect(s.spec.subjectIds, ['pharmacology']);
    expect(s.questionIds, ['examq.boc.demo.019']);
  });
}
