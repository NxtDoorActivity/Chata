import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/entitlement.dart';

abstract interface class EntitlementRepository {
  Future<Entitlement> load();

  /// Records the trial start once; later calls keep the original date.
  Future<Entitlement> startTrial(DateTime now);
}

class SqfliteEntitlementRepository implements EntitlementRepository {
  SqfliteEntitlementRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Entitlement> load() async {
    final rows = await _db.db.query('user_entitlement', where: 'id = 1');
    if (rows.isEmpty) return const Entitlement();
    DateTime? d(String c) =>
        rows.first[c] == null ? null : DateTime.parse(rows.first[c]! as String);
    return Entitlement(
      trialStartedAt: d('trial_started_at'),
      lifetimePurchasedAt: d('lifetime_purchased_at'),
    );
  }

  @override
  Future<Entitlement> startTrial(DateTime now) async {
    await _db.db.insert('user_entitlement', {
      'id': 1,
      'trial_started_at': now.toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    return load();
  }
}

class InMemoryEntitlementRepository implements EntitlementRepository {
  InMemoryEntitlementRepository([this._value = const Entitlement()]);

  Entitlement _value;

  @override
  Future<Entitlement> load() async => _value;

  @override
  Future<Entitlement> startTrial(DateTime now) async {
    if (_value.trialStartedAt == null) {
      _value = Entitlement(
        trialStartedAt: now,
        lifetimePurchasedAt: _value.lifetimePurchasedAt,
      );
    }
    return _value;
  }
}

final entitlementRepositoryProvider = Provider<EntitlementRepository>(
  (ref) => SqfliteEntitlementRepository(ref.watch(appDatabaseProvider)),
);
