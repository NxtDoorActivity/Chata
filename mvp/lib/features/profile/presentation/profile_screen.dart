import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_state.dart';
import '../../../app/labels.dart';
import '../../../app/locales.dart';
import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../entitlement/domain/entitlement.dart';
import '../../learn/application/achievements.dart';
import '../../learn/domain/engagement.dart';
import '../../learn/application/learn_providers.dart';
import '../../learn/domain/curriculum.dart';
import '../../onboarding/application/onboarding_controller.dart';
import '../domain/user_profile.dart';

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
    final controller = ref.read(profileProvider.notifier);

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
            Text(l.settingsAppearance),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l.appearanceSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l.appearanceLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l.appearanceDark),
                ),
              ],
              selected: {profile.themeMode},
              onSelectionChanged: (s) =>
                  controller.edit((p) => p.copyWith(themeMode: s.first)),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.settingsLanguage),
              subtitle: Text(localeNativeNames[profile.interfaceLocale] ?? ''),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pick<String>(
                context,
                title: l.settingsLanguage,
                values: supportedLocaleTags,
                label: (t) => localeNativeNames[t]!,
                selected: profile.interfaceLocale,
                onSelected: (tag) =>
                    controller.edit((p) => p.copyWith(interfaceLocale: tag)),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.settingsProfession),
              subtitle: Text(l.profession(profile.profession)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pick<Profession>(
                context,
                title: l.settingsProfession,
                values: Profession.values,
                label: l.profession,
                selected: profile.profession,
                onSelected: (p) =>
                    controller.edit((x) => x.copyWith(profession: p)),
              ),
            ),
            SectionHeader(l.settingsNotifications),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.notifyDailyCase),
              value: profile.notifyDailyCase,
              onChanged: (v) =>
                  controller.edit((p) => p.copyWith(notifyDailyCase: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.notifyDailyEvidence),
              value: profile.notifyDailyEvidence,
              onChanged: (v) =>
                  controller.edit((p) => p.copyWith(notifyDailyEvidence: v)),
            ),
            Text(
              l.notificationsPendingNote,
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () async {
                ref.read(onboardingControllerProvider.notifier).reset();
                await controller.resetOnboarding();
              },
              child: Text(l.settingsRedoOnboarding),
            ),
            const SizedBox(height: 6),
            Text(
              l.settingsRedoOnboardingBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  void _pick<T>(
    BuildContext context, {
    required String title,
    required List<T> values,
    required String Function(T) label,
    required T selected,
    required void Function(T) onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(title, style: Theme.of(sheet).textTheme.titleMedium),
            ),
            Flexible(
              child: RadioGroup<T>(
                groupValue: selected,
                onChanged: (v) {
                  if (v == null) return;
                  Navigator.of(sheet).pop();
                  onSelected(v);
                },
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final v in values)
                      RadioListTile<T>(value: v, title: Text(label(v))),
                  ],
                ),
              ),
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
