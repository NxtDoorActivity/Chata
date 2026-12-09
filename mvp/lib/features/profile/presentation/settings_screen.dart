import 'dart:convert';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_state.dart';
import '../../../app/labels.dart';
import '../../../app/locales.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../content/data/content_repository.dart';
import '../../learn/application/achievements.dart';
import '../../learn/application/learn_providers.dart';
import '../../learn/domain/curriculum.dart';
import '../../onboarding/application/onboarding_controller.dart';
import '../data/personal_data.dart';
import '../domain/user_profile.dart';

/// Text size choices; null follows the system.
const textScales = <double?>[null, 1.15, 1.3, 1.5];

/// Daily goal choices, in minutes.
const dailyGoals = [5, 10, 15, 20, 30];

final installedPackagesProvider = FutureProvider<List<InstalledPackage>>((
  ref,
) async {
  await ref.watch(bootstrapProvider.future);
  return ref.watch(contentRepositoryProvider).installedPackages();
});

/// All settings of spec §27 that this build supports.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final profile = ref.watch(profileProvider).value;
    if (profile == null) {
      return Scaffold(appBar: AppBar(title: Text(l.settingsTitle)));
    }
    final c = ref.read(profileProvider.notifier);
    Future<void> edit(UserProfile Function(UserProfile p) f) => c.edit(f);
    final note = TextStyle(color: t.textSecondary, fontSize: 13);
    final packages = ref.watch(installedPackagesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            SectionHeader(l.settingsLearning),
            _Choice<Profession>(
              title: l.settingsProfession,
              values: Profession.values,
              label: l.profession,
              selected: profile.profession,
              onSelected: (p) => edit((x) => x.copyWith(profession: p)),
            ),
            _Choice<String>(
              title: l.settingsRegion,
              values: regionCodes,
              label: l.region,
              selected: profile.region,
              onSelected: (r) => edit((x) => x.copyWith(region: r)),
            ),
            _Choice<int>(
              title: l.settingsDailyGoal,
              values: dailyGoals,
              label: l.settingsDailyGoalValue,
              selected: profile.dailyGoalMinutes,
              onSelected: (m) => edit((x) => x.copyWith(dailyGoalMinutes: m)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.settingsExamDate),
              subtitle: Text(
                profile.examDate == null
                    ? l.settingsExamDateNone
                    : DateFormat.yMMMd().format(profile.examDate!),
              ),
              trailing: profile.examDate == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      tooltip: l.settingsExamDateClear,
                      icon: const Icon(Icons.clear),
                      onPressed: () =>
                          edit((x) => x.copyWith(examDate: () => null)),
                    ),
              onTap: () async {
                final now = ref.read(clockProvider)();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: profile.examDate ?? now,
                  firstDate: DateTime(now.year, now.month, now.day),
                  lastDate: DateTime(now.year + 3),
                );
                if (picked != null) {
                  await edit((x) => x.copyWith(examDate: () => picked));
                }
              },
            ),

            SectionHeader(l.settingsLanguages),
            _Choice<String>(
              title: l.settingsAppLanguage,
              values: supportedLocaleTags,
              label: (tag) => localeNativeNames[tag]!,
              selected: profile.interfaceLocale,
              onSelected: (tag) =>
                  edit((x) => x.copyWith(interfaceLocale: tag)),
            ),
            _Choice<String?>(
              title: l.settingsContentLanguage,
              values: [null, ...supportedLocaleTags],
              label: (tag) =>
                  tag == null ? l.settingsSameAsApp : localeNativeNames[tag]!,
              selected: profile.contentLocale,
              onSelected: (tag) =>
                  edit((x) => x.copyWith(contentLocale: () => tag)),
            ),
            _Choice<String?>(
              title: l.settingsSpeechLanguage,
              values: [null, ...supportedLocaleTags],
              label: (tag) => tag == null
                  ? l.settingsSameAsContent
                  : localeNativeNames[tag]!,
              selected: profile.speechLocale,
              onSelected: (tag) =>
                  edit((x) => x.copyWith(speechLocale: () => tag)),
            ),
            Text(l.settingsLanguagesNote, style: note),

            SectionHeader(l.settingsAppearance),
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
                  edit((p) => p.copyWith(themeMode: s.first)),
            ),

            SectionHeader(l.settingsAccessibility),
            Text(l.settingsTextSize),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in textScales)
                  ChoiceChip(
                    label: Text(
                      s == null
                          ? l.settingsTextSizeSystem
                          : '${(s * 100).round()}%',
                    ),
                    selected: profile.textScale == s,
                    onSelected: (_) =>
                        edit((p) => p.copyWith(textScale: () => s)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l.settingsTextSizeHelp, style: note),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.settingsReduceMotion),
              subtitle: Text(l.settingsReduceMotionHelp),
              value: profile.reduceMotion,
              onChanged: (v) => edit((p) => p.copyWith(reduceMotion: v)),
            ),
            Text(l.settingsVoiceAlternative, style: note),

            SectionHeader(l.settingsNotifications),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.notifyDailyCase),
              value: profile.notifyDailyCase,
              onChanged: (v) => edit((p) => p.copyWith(notifyDailyCase: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.notifyDailyEvidence),
              value: profile.notifyDailyEvidence,
              onChanged: (v) => edit((p) => p.copyWith(notifyDailyEvidence: v)),
            ),
            Text(l.notificationsPendingNote, style: note),

            SectionHeader(l.settingsPrivacy),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.mic_none),
              title: Text(l.settingsVoiceProcessing),
              subtitle: Text(
                profile.speechNoticeAcceptedAt == null
                    ? l.settingsVoiceNotAccepted
                    : l.settingsVoiceAccepted(
                        DateFormat.yMMMd().format(
                          profile.speechNoticeAcceptedAt!,
                        ),
                      ),
              ),
              trailing: profile.speechNoticeAcceptedAt == null
                  ? null
                  : TextButton(
                      onPressed: () async {
                        await edit(
                          (p) => p.copyWith(speechNoticeAcceptedAt: () => null),
                        );
                        if (context.mounted) {
                          _snack(context, l.settingsVoiceWithdrawn);
                        }
                      },
                      child: Text(l.settingsVoiceWithdraw),
                    ),
            ),
            const SizedBox(height: 8),
            Text(l.settingsLocalData, style: note),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _export(context, ref),
              icon: const Icon(Icons.download_outlined),
              label: Text(l.settingsExport),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: t.error),
              onPressed: () => _delete(context, ref),
              icon: const Icon(Icons.delete_outline),
              label: Text(l.settingsDelete),
            ),

            SectionHeader(l.settingsDownloads),
            for (final p in packages)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(p.id),
                subtitle: Text(
                  l.settingsPackage(p.version, p.itemCount, p.channel),
                ),
              ),
            Text(l.settingsDownloadsNote, style: note),

            SectionHeader(l.settingsAccount),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.restorePurchases),
              subtitle: Text(l.accessStoreNotConnected),
              enabled: false,
            ),
            Text(l.settingsAccountNote, style: note),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () async {
                ref.read(onboardingControllerProvider.notifier).reset();
                await c.resetOnboarding();
              },
              child: Text(l.settingsRedoOnboarding),
            ),
            const SizedBox(height: 6),
            Text(
              l.settingsRedoOnboardingBody,
              textAlign: TextAlign.center,
              style: note,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final data = await ref.read(personalDataRepositoryProvider).export();
    final json = const JsonEncoder.withIndent('  ').convert(data);
    final rows = data.values.fold(0, (s, r) => s + r.length);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.settingsExportTitle),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.settingsExportBody(data.length, rows)),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: SelectableText(
                    json,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(l.commonClose),
          ),
          FilledButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (c.mounted) {
                Navigator.pop(c);
                _snack(context, l.settingsCopied);
              }
            },
            child: Text(l.settingsCopy),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.settingsDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.settingsDeleteAction),
          ),
        ],
      ),
    );
    if (!(ok ?? false)) return;
    await ref.read(personalDataRepositoryProvider).deleteLearningData();
    ref
      ..read(progressVersionProvider.notifier).bump()
      ..invalidate(allProgressProvider)
      ..invalidate(achievementsProvider);
    if (context.mounted) _snack(context, l.settingsDeleted);
  }
}

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// A setting that opens a list of choices in a sheet.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.values,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<T> values;
  final String Function(T) label;
  final T selected;
  final void Function(T) onSelected;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    subtitle: Text(label(selected)),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => showModalBottomSheet<void>(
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
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final v in values)
                    ListTile(
                      title: Text(label(v)),
                      leading: Icon(
                        v == selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                      ),
                      selected: v == selected,
                      onTap: () {
                        Navigator.of(sheet).pop();
                        onSelected(v);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
