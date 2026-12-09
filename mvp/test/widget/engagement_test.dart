import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mvp_sports_medicine/features/learn/domain/engagement.dart';

import '../support/harness.dart';

void main() {
  testWidgets('a first answer starts the streak and unlocks an achievement', (
    tester,
  ) async {
    final h = Harness(profile: testProfile());
    await h.pump(tester);
    await tapText(tester, 'Start');
    await tapText(tester, 'Begin');
    await tapText(tester, 'Supraspinatus');
    await tapText(tester, 'Check');
    expect(h.achievements.store.keys, contains(Achievement.firstAnswer));

    await tester.tap(find.byIcon(Icons.close));
    await settle(tester);
    await tapText(tester, 'Profile');
    await reveal(tester, 'Practice streak');
    expect(find.text('1 day'), findsOneWidget);
    expect(find.text('10 XP'), findsOneWidget);

    await reveal(tester, 'Achievements');
    expect(find.textContaining('1 of 9 unlocked'), findsOneWidget);
    await tapText(tester, 'Achievements');
    expect(find.text('First answer'), findsOneWidget);
    expect(find.textContaining('Not yet unlocked'), findsWidgets);
    expect(find.textContaining('Unlocked '), findsOneWidget);
  });

  testWidgets('performance is shown apart from activity', (tester) async {
    final h = Harness(profile: testProfile());
    await h.pump(tester);
    await tapText(tester, 'Profile');
    expect(find.text('Demonstrated performance'), findsOneWidget);
    await reveal(tester, 'Activity');
    expect(find.text('None'), findsOneWidget);
    expect(find.text('0 XP'), findsOneWidget);
  });
}
