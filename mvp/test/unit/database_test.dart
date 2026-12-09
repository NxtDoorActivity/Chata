import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/core/database/app_database.dart';
import 'package:mvp_sports_medicine/core/database/migrations.dart';
import 'package:mvp_sports_medicine/features/content/data/content_repository.dart';
import 'package:mvp_sports_medicine/features/content/domain/content.dart';
import 'package:mvp_sports_medicine/features/entitlement/data/entitlement_repository.dart';
import 'package:mvp_sports_medicine/features/learn/application/achievements.dart';
import 'package:mvp_sports_medicine/features/learn/application/progress_repository.dart';
import 'package:mvp_sports_medicine/features/learn/domain/curriculum.dart';
import 'package:mvp_sports_medicine/features/learn/domain/engagement.dart';
import 'package:mvp_sports_medicine/features/learn/domain/spaced_repetition.dart';
import 'package:mvp_sports_medicine/features/profile/data/profile_repository.dart';
import 'package:mvp_sports_medicine/features/profile/domain/user_profile.dart';
import 'package:mvp_sports_medicine/features/simulator/application/simulator_providers.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/harness.dart';

void main() {
  sqfliteFfiInit();
  late AppDatabase db;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });
  tearDown(() => db.close());

  test('schema is created at the current version', () async {
    expect(await db.db.getVersion(), schemaVersion);
    final tables = (await db.db.query(
      'sqlite_master',
      where: "type = 'table'",
    )).map((r) => r['name']).toSet();
    expect(
      tables,
      containsAll([
        'content_item',
        'content_package',
        'user_profile',
        'user_entitlement',
        'user_lesson_progress',
        'user_exercise_attempt',
        'user_review_item',
        'user_achievement',
        'user_case_session',
        'user_exam_session',
      ]),
    );
  });

  test('every schema version has a migration', () {
    for (var v = 1; v <= schemaVersion; v++) {
      expect(migrations[v], isNotEmpty, reason: 'version $v');
    }
  });

  test('a version 1 database upgrades and keeps its attempts', () async {
    final dir = await Directory.systemTemp.createTemp('mvp_db');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'v1.db');
    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          for (final sql in migrations[1]!) {
            await db.execute(sql);
          }
        },
      ),
    );
    final columns = (await v1.rawQuery(
      'PRAGMA table_info(user_exercise_attempt)',
    )).map((r) => r['name'] as String).toList();
    final row = {
      for (final c in columns)
        if (c != 'id') c: c == 'correct' ? 1 : 'x',
    };
    await v1.insert('user_exercise_attempt', row);
    await v1.close();

    final upgraded = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: path,
    );
    addTearDown(upgraded.close);
    expect(await upgraded.db.getVersion(), schemaVersion);
    final rows = await upgraded.db.query('user_exercise_attempt');
    expect(rows, hasLength(1));
    expect(rows.single.containsKey('score'), isTrue);
    expect(rows.single['score'], isNull);
  });

  test('profile round-trips', () async {
    final repo = SqfliteProfileRepository(db, () => testNow);
    expect(await repo.load(), isNull);
    final p = testProfile(
      profession: Profession.physiotherapy,
      locale: 'pt-BR',
    );
    await repo.save(p);
    final loaded = (await repo.load())!;
    expect(loaded.profession, Profession.physiotherapy);
    expect(loaded.interfaceLocale, 'pt-BR');
    expect(loaded.objectives, p.objectives);
    expect(loaded.researchInterests, p.researchInterests);
    expect(loaded.learnerStatus, LearnerStatus.undergraduate);
  });

  test('voice notice and answer input mode are stored', () async {
    final profiles = SqfliteProfileRepository(db, () => testNow);
    await profiles.save(
      testProfile().copyWith(speechNoticeAcceptedAt: testNow),
    );
    expect((await profiles.load())!.speechNoticeAcceptedAt, testNow.toUtc());

    await SqfliteProgressRepository(db).recordAttempt(
      ExerciseAttempt(
        exerciseId: 'ex.rc.recall_teres_minor_nerve',
        lessonId: 'lesson.anatomy.shoulder.rotator_cuff',
        objectiveIds: const ['lo.anatomy.rc.innervation'],
        correct: true,
        answer: const ['axillary nerve'],
        answeredAt: testNow,
        score: 1,
        inputMode: AnswerInputMode.voice,
      ),
      exerciseIndex: 5,
      exerciseCount: 7,
    );
    final row = (await db.db.query('user_exercise_attempt')).single;
    expect(row['input_mode'], 'voice');
  });

  test(
    'answers schedule reviews; review answers leave lessons alone',
    () async {
      final repo = SqfliteProgressRepository(db);
      ExerciseAttempt attempt(DateTime at, {bool correct = true}) =>
          ExerciseAttempt(
            exerciseId: 'ex.rc.infraspinatus_nerve',
            lessonId: 'lesson.anatomy.shoulder.rotator_cuff',
            objectiveIds: const ['lo.anatomy.rc.innervation'],
            correct: correct,
            answer: const ['b'],
            answeredAt: at,
          );

      await repo.recordAttempt(
        attempt(testNow),
        exerciseIndex: 1,
        exerciseCount: 7,
      );
      var item = (await repo.reviewItems()).single;
      expect(item.dueOn, LocalDay.of(testNow).addDays(1));
      expect(item.streak, 1);
      expect(item.objectiveIds, ['lo.anatomy.rc.innervation']);

      final tomorrow = testNow.add(const Duration(days: 1));
      await repo.recordReview(attempt(tomorrow));
      item = (await repo.reviewItems()).single;
      expect(item.intervalDays, 3);
      expect(item.dueOn, LocalDay.of(tomorrow).addDays(3));
      expect(item.recentScores, [1, 1]);

      final lesson = (await repo.lesson(
        'lesson.anatomy.shoulder.rotator_cuff',
      ))!;
      expect(lesson.nextExerciseIndex, 2);
      expect(lesson.correctCount, 1);
      expect(await db.db.query('user_exercise_attempt'), hasLength(2));
    },
  );

  test('activity lists attempts; achievements unlock once', () async {
    await SqfliteProgressRepository(db).recordReview(
      ExerciseAttempt(
        exerciseId: 'ex.a',
        lessonId: 'lesson.a',
        objectiveIds: const [],
        correct: false,
        score: 0.5,
        answer: const ['x'],
        answeredAt: testNow,
      ),
    );
    final record = (await SqfliteProgressRepository(db).activity()).single;
    expect(record.exerciseId, 'ex.a');
    expect(record.score, 0.5);
    expect(record.answeredAt, testNow);

    final repo = SqfliteAchievementRepository(db);
    await repo.unlock([Achievement.firstAnswer], testNow);
    final later = testNow.add(const Duration(days: 2));
    await repo.unlock([Achievement.firstAnswer, Achievement.streak3], later);
    expect(await repo.unlocked(), {
      Achievement.firstAnswer: testNow,
      Achievement.streak3: later,
    });
  });

  test('case sessions resume and complete', () async {
    final repo = SqfliteCaseSessionRepository(db);
    CaseSession session({DateTime? completedAt}) => CaseSession(
      id: 'case.a@1',
      caseId: 'case.a',
      caseVersion: 1,
      startedAt: testNow,
      updatedAt: testNow,
      completedAt: completedAt,
      state: const {
        'events': [
          {'kind': 'exam', 'at': '2026-12-08T09:30:00.000Z', 'target': 'x.a'},
        ],
      },
      score: completedAt == null ? null : 0.75,
      safetyFlagged: completedAt == null ? null : false,
    );

    await repo.save(session());
    final active = (await repo.active('case.a'))!;
    expect(active.state['events'], hasLength(1));
    expect(active.startedAt, testNow);
    expect(await repo.completed('case.a'), isEmpty);

    await repo.save(session(completedAt: testNow));
    expect(await repo.active('case.a'), isNull);
    final done = (await repo.completed('case.a')).single;
    expect(done.score, 0.75);
    expect(done.safetyFlagged, isFalse);
    expect((await repo.session('case.a@1'))!.isComplete, isTrue);
    expect((await repo.allCompleted()).single.id, 'case.a@1');
  });

  test('trial start is recorded once', () async {
    final repo = SqfliteEntitlementRepository(db);
    final first = await repo.startTrial(testNow);
    final second = await repo.startTrial(testNow.add(const Duration(days: 3)));
    expect(second.trialStartedAt, first.trialStartedAt);
  });

  test('content import is versioned and respects the release policy', () async {
    final repo = SqfliteContentRepository(db, () => testNow);
    final pkg = loadPackage('assets/content/demo/demo_content_v1.json');
    expect(await repo.importPackage(pkg, BuildChannel.production), 0);
    final installed = await repo.importPackage(
      ContentPackage(
        id: 'demo.core',
        version: pkg.version + 1,
        channel: 'demo',
        items: pkg.items,
      ),
      BuildChannel.development,
    );
    expect(installed, pkg.items.length);
    // Same version again is a no-op.
    expect(
      await repo.importPackage(
        ContentPackage(
          id: 'demo.core',
          version: pkg.version + 1,
          channel: 'demo',
          items: pkg.items,
        ),
        BuildChannel.development,
      ),
      0,
    );
    final lessons = await repo.itemsOfType('lesson', locale: 'fr-FR');
    expect(lessons, isNotEmpty);
    expect(lessons.every((l) => l.locale == 'en-US'), isTrue);
  });

  test('progress records attempts and survives content removal', () async {
    final progress = SqfliteProgressRepository(db);
    final content = SqfliteContentRepository(db, () => testNow);
    await content.importPackage(
      loadPackage('assets/content/demo/demo_content_v1.json'),
      BuildChannel.development,
    );
    for (var i = 0; i < 2; i++) {
      await progress.recordAttempt(
        ExerciseAttempt(
          exerciseId: 'ex$i',
          lessonId: 'lesson.a',
          objectiveIds: const ['lo.1'],
          correct: i == 0,
          answer: const ['a'],
          answeredAt: testNow,
        ),
        exerciseIndex: i,
        exerciseCount: 2,
      );
    }
    final p = (await progress.lesson('lesson.a'))!;
    expect(p.isComplete, isTrue);
    expect(p.correctCount, 1);

    await db.db.delete('content_item');
    expect(await progress.lesson('lesson.a'), isNotNull);
    expect(await db.db.query('user_exercise_attempt'), hasLength(2));

    await progress.restart('lesson.a');
    final restarted = (await progress.lesson('lesson.a'))!;
    expect(restarted.isComplete, isFalse);
    expect(restarted.nextExerciseIndex, 0);
    expect(await db.db.query('user_exercise_attempt'), hasLength(2));
  });
}
