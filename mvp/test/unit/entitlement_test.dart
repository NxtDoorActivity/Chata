import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/features/entitlement/data/entitlement_repository.dart';
import 'package:mvp_sports_medicine/features/entitlement/domain/entitlement.dart';

void main() {
  final start = DateTime.utc(2026, 1, 1, 12);

  test('no trial before onboarding finishes', () {
    const e = Entitlement();
    expect(e.statusAt(start), AccessStatus.trialNotStarted);
    expect(e.hasFullAccess(start), isFalse);
    expect(e.trialDaysRemaining(start), 14);
  });

  test('trial gives full access for exactly 14 days', () {
    final e = Entitlement(trialStartedAt: start);
    expect(e.statusAt(start), AccessStatus.trialActive);
    expect(e.trialDaysRemaining(start), 14);
    final lastMinute = start.add(const Duration(days: 14, minutes: -1));
    expect(e.hasFullAccess(lastMinute), isTrue);
    expect(e.trialDaysRemaining(lastMinute), 1);
    final end = start.add(Entitlement.trialLength);
    expect(e.statusAt(end), AccessStatus.trialExpired);
    expect(e.hasFullAccess(end), isFalse);
    expect(e.trialDaysRemaining(end), 0);
  });

  test('lifetime purchase overrides an expired trial', () {
    final e = Entitlement(
      trialStartedAt: start,
      lifetimePurchasedAt: start.add(const Duration(days: 30)),
    );
    expect(
      e.statusAt(start.add(const Duration(days: 400))),
      AccessStatus.lifetime,
    );
  });

  test('starting the trial twice keeps the original start date', () async {
    final repo = InMemoryEntitlementRepository();
    await repo.startTrial(start);
    final again = await repo.startTrial(start.add(const Duration(days: 20)));
    expect(again.trialStartedAt, start);
  });
}
