import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_state.dart';
import '../../../app/labels.dart';
import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../entitlement/domain/entitlement.dart';
import '../../learn/application/achievements.dart';
import '../../learn/domain/engagement.dart';
import '../../learn/application/learn_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final profile = ref.watch(profileProvider).value;
    final entitlement = ref.watch(entitlementProvider).value;
    final progress = ref.watch(allProgressProvider).value ?? const [];
    final now = ref.watch(clockProvider)();
    if (profile == null) return const SizedBox.shrink();

    String access() => switch (entitlement?.statusAt(now)) {
      AccessStatus.trialActive => l.accessTrialActive(
        entitlement!.trialDaysRemaining(now),
      ),
      AccessStatus.trialExpired => l.accessTrialExpired,
      AccessStatus.lifetime => l.accessLifetime,
      _ => l.accessNotStarted,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l.navProfile)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            Text(
              l.profession(profile.profession),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              l.learnerStatus(profile.learnerStatus),
              style: TextStyle(color: t.textSecondary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in profile.objectives)
                  Chip(label: Text(l.objective(o))),
              ],
            ),
            SectionHeader(l.profilePerformance),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.profileLessonsCompleted),
              trailing: Text(
                '${progress.where((p) => p.isComplete).length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.insights_outlined, color: t.selection),
              title: Text(l.masteryTitle),
              subtitle: Text(l.masteryEntrySubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Routes.mastery),
            ),
            SectionHeader(l.profileActivity),
            ..._activity(context, ref),
            Text(
              l.profileEngagementNote,
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
            SectionHeader(l.profileAccess),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.verified_outlined, color: t.selection),
              title: Text(access()),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.restorePurchases),
              subtitle: Text(l.accessStoreNotConnected),
              enabled: false,
            ),
            SectionHeader(l.settingsTitle),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.settings_outlined, color: t.selection),
              title: Text(l.settingsTitle),
              subtitle: Text(l.settingsEntrySubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Routes.settings),
            ),
          ],
        ),
      ),
    );
  }
}

/// Engagement metrics, kept apart from demonstrated performance (spec §27).
List<Widget> _activity(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context);
  final t = context.tokens;
  final e = ref.watch(engagementProvider).value;
  final unlocked = ref.watch(achievementsProvider).value?.length ?? 0;
  final value = Theme.of(context).textTheme.titleMedium;
  return [
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l.streakTitle),
      subtitle: Text(
        '${l.streakLongest(e?.streak.longest ?? 0)} · ${l.streakRestNote}',
      ),
      trailing: Text(l.streakDays(e?.streak.current ?? 0), style: value),
    ),
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l.xpTitle),
      trailing: Text(l.xpValue(e?.xp ?? 0), style: value),
    ),
    ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.emoji_events_outlined, color: t.selection),
      title: Text(l.achievementsTitle),
      subtitle: Text(l.achievementsCount(unlocked, Achievement.values.length)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.go(Routes.achievements),
    ),
  ];
}
