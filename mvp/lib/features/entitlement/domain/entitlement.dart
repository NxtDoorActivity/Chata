enum AccessStatus { trialNotStarted, trialActive, trialExpired, lifetime }

/// Local record of trial and lifetime-purchase state (spec §5). Starting a
/// trial never charges the user. Purchases are not yet connected to the
/// stores; [lifetimePurchasedAt] is only set after store verification.
class Entitlement {
  const Entitlement({this.trialStartedAt, this.lifetimePurchasedAt});

  static const trialLength = Duration(days: 14);

  final DateTime? trialStartedAt;
  final DateTime? lifetimePurchasedAt;

  AccessStatus statusAt(DateTime now) {
    if (lifetimePurchasedAt != null) return AccessStatus.lifetime;
    final start = trialStartedAt;
    if (start == null) return AccessStatus.trialNotStarted;
    return now.isBefore(start.add(trialLength))
        ? AccessStatus.trialActive
        : AccessStatus.trialExpired;
  }

  bool hasFullAccess(DateTime now) => switch (statusAt(now)) {
    AccessStatus.trialActive || AccessStatus.lifetime => true,
    _ => false,
  };

  /// Whole days left, rounded up, so the last partial day reads as 1.
  int trialDaysRemaining(DateTime now) {
    final start = trialStartedAt;
    if (start == null) return trialLength.inDays;
    final left = start.add(trialLength).difference(now);
    if (left.isNegative || left == Duration.zero) return 0;
    return (left.inMinutes / Duration.minutesPerDay).ceil();
  }
}
