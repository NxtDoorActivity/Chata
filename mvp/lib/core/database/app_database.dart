import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'migrations.dart';

/// Thin wrapper over the local SQLite database. Repositories receive it
/// through [appDatabaseProvider], overridden at startup in `main.dart`.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static Future<AppDatabase> open({
    required DatabaseFactory factory,
    required String path,
  }) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => _migrate(db, 0, version),
        onUpgrade: _migrate,
      ),
    );
    return AppDatabase._(db);
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    await db.transaction((txn) async {
      for (var v = from + 1; v <= to; v++) {
        final steps = migrations[v];
        if (steps == null) {
          throw StateError('Missing migration for schema version $v');
        }
        for (final sql in steps) {
          await txn.execute(sql);
        }
      }
    });
  }

  Future<void> close() => db.close();
}

final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('Overridden in main()'),
);
