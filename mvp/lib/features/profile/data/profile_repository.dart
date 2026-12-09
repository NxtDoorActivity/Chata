import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../../learn/domain/curriculum.dart';
import '../domain/user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> load();
  Future<void> save(UserProfile profile);
  Future<void> clear();
}

class SqfliteProfileRepository implements ProfileRepository {
  SqfliteProfileRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<UserProfile?> load() async {
    final rows = await _db.db.query('user_profile', where: 'id = 1');
    if (rows.isEmpty) return null;
    final r = rows.first;
    List<String> list(String col) =>
        (jsonDecode(r[col]! as String) as List).cast<String>();
    final exam = r['exam_date'] as String?;
    return UserProfile(
      interfaceLocale: r['interface_locale']! as String,
      region: r['region']! as String,
      profession: Profession.parse(r['profession']! as String),
      learnerStatus: LearnerStatus.values.byName(
        r['learner_status']! as String,
      ),
      objectives: {
        for (final o in list('objectives'))
          LearningObjectiveKind.values.byName(o),
      },
      examDate: exam == null ? null : DateTime.parse(exam),
      dailyGoalMinutes: r['daily_goal_minutes']! as int,
      researchInterests: {
        for (final i in list('research_interests'))
          ResearchInterest.values.byName(i),
      },
      notifyDailyCase: r['notify_daily_case'] == 1,
      notifyDailyEvidence: r['notify_daily_evidence'] == 1,
      notifyTime: r['notify_time']! as String,
      themeMode: ThemeMode.values.byName(r['theme_mode']! as String),
      onboardingCompletedAt: DateTime.parse(
        r['onboarding_completed_at']! as String,
      ),
      speechNoticeAcceptedAt: switch (r['speech_notice_accepted_at']) {
        final String s => DateTime.parse(s),
        _ => null,
      },
      contentLocale: r['content_locale'] as String?,
      speechLocale: r['speech_locale'] as String?,
      textScale: (r['text_scale'] as num?)?.toDouble(),
      reduceMotion: r['reduce_motion'] == 1,
    );
  }

  @override
  Future<void> save(UserProfile p) async {
    await _db.db.insert('user_profile', {
      'id': 1,
      'interface_locale': p.interfaceLocale,
      'region': p.region,
      'profession': p.profession.wire,
      'learner_status': p.learnerStatus.name,
      'objectives': jsonEncode([for (final o in p.objectives) o.name]),
      'exam_date': p.examDate?.toIso8601String(),
      'daily_goal_minutes': p.dailyGoalMinutes,
      'research_interests': jsonEncode([
        for (final i in p.researchInterests) i.name,
      ]),
      'notify_daily_case': p.notifyDailyCase ? 1 : 0,
      'notify_daily_evidence': p.notifyDailyEvidence ? 1 : 0,
      'notify_time': p.notifyTime,
      'theme_mode': p.themeMode.name,
      'onboarding_completed_at': p.onboardingCompletedAt
          .toUtc()
          .toIso8601String(),
      'speech_notice_accepted_at': p.speechNoticeAcceptedAt
          ?.toUtc()
          .toIso8601String(),
      'content_locale': p.contentLocale,
      'speech_locale': p.speechLocale,
      'text_scale': p.textScale,
      'reduce_motion': p.reduceMotion ? 1 : 0,
      'updated_at': _clock().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> clear() => _db.db.delete('user_profile');
}

class InMemoryProfileRepository implements ProfileRepository {
  InMemoryProfileRepository([this._profile]);

  UserProfile? _profile;

  @override
  Future<UserProfile?> load() async => _profile;

  @override
  Future<void> save(UserProfile profile) async => _profile = profile;

  @override
  Future<void> clear() async => _profile = null;
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SqfliteProfileRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);
