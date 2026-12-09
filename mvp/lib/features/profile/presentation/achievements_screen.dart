import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learn/application/achievements.dart';
import '../../learn/domain/engagement.dart';

(String, String) achievementText(
  AppLocalizations l,
  Achievement a,
) => switch (a) {
  Achievement.firstAnswer => (
    l.achievementFirstAnswer,
    l.achievementFirstAnswerDesc,
  ),
  Achievement.streak3 => (l.achievementStreak3, l.achievementStreak3Desc),
  Achievement.streak7 => (l.achievementStreak7, l.achievementStreak7Desc),
  Achievement.streak30 => (l.achievementStreak30, l.achievementStreak30Desc),
  Achievement.xp500 => (l.achievementXp500, l.achievementXp500Desc),
  Achievement.lessonComplete => (
    l.achievementLessonComplete,
    l.achievementLessonCompleteDesc,
  ),
  Achievement.spacedPractice => (
    l.achievementSpacedPractice,
    l.achievementSpacedPracticeDesc,
  ),
  Achievement.objectiveStrong => (
    l.achievementObjectiveStrong,
    l.achievementObjectiveStrongDesc,
  ),
  Achievement.objectiveMastered => (
    l.achievementObjectiveMastered,
    l.achievementObjectiveMasteredDesc,
  ),
  Achievement.firstCase => (l.achievementFirstCase, l.achievementFirstCaseDesc),
  Achievement.safeCase => (l.achievementSafeCase, l.achievementSafeCaseDesc),
};

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final unlocked = ref.watch(achievementsProvider).value ?? const {};
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toString());

    Widget row(Achievement a) {
      final (title, description) = achievementText(l, a);
      final at = unlocked[a];
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          at != null ? Icons.emoji_events : Icons.lock_outline,
          color: at != null ? t.selection : t.textSecondary,
        ),
        title: Text(title),
        subtitle: Text(
          '$description\n${at != null ? l.achievementUnlocked(date.format(at)) : l.achievementLocked}',
        ),
        isThreeLine: true,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.achievementsTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(
              l.achievementsIntro,
              style: TextStyle(color: t.textSecondary, height: 1.45),
            ),
            for (final group in [
              AchievementGroup.performance,
              AchievementGroup.engagement,
            ]) ...[
              SectionHeader(
                group == AchievementGroup.performance
                    ? l.achievementsPerformance
                    : l.achievementsEngagement,
              ),
              for (final a in Achievement.values)
                if (a.group == group) row(a),
            ],
          ],
        ),
      ),
    );
  }
}
