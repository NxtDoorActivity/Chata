import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mvp_sports_medicine/features/entitlement/domain/entitlement.dart';

import '../support/harness.dart';

void main() {
  testWidgets('first', (tester) async {
    await Harness(entitlement: const Entitlement()).pump(tester);
  });
  testWidgets('debug', (tester) async {
    await Harness(profile: testProfile()).pump(tester);
    final texts = find
        .byType(Text)
        .evaluate()
        .map((e) => (e.widget as Text).data)
        .toList();
    // ignore: avoid_print
    print(texts);
  });
}
