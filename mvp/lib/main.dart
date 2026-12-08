import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'app/mvp_app.dart';
import 'core/database/app_database.dart';
import 'core/errors/error_reporter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorReporter.install();

  final db = await AppDatabase.open(
    factory: databaseFactory,
    path: p.join(await getDatabasesPath(), 'mvp.db'),
  );

  runApp(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const MvpApp(),
    ),
  );
}
