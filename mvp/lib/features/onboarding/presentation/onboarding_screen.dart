import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_state.dart';
import '../../../app/labels.dart';
import '../../../app/locales.dart';
import '../../../core/theme/mvp_colors.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/mvp_wordmark.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learn/domain/curriculum.dart';
import '../../profile/domain/user_profile.dart';
import '../application/onboarding_controller.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(onboardingControllerProvider);
    if (draft.step == OnboardingStep.welcome) return const _WelcomeView();

    final l = AppLocalizations.of(context);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final total = OnboardingStep.values.length - 1;
    final isLast = draft.step == OnboardingStep.trial;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: controller.back,
        ),
        title: Text(
          l.onbStepOf(draft.step.index, total),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: draft.step.index / total),
        ),
      ),
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 560,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: _StepBody(step: draft.step),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: !draft.canContinue
                        ? null
                        : isLast
                        ? () => _finish(ref)
                        : controller.next,
                    child: Text(isLast ? l.onbTrialStart : l.commonContinue),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _finish(WidgetRef ref) async {
    final now = ref.read(clockProvider)();
    final profile = ref
        .read(onboardingControllerProvider.notifier)
        .toProfile(now);
    // Trial first, so the router never sees a profile without access state.
    await ref.read(entitlementProvider.notifier).startTrial();
    await ref.read(profileProvider.notifier).save(profile);
  }
}

class _WelcomeView extends ConsumerWidget {
  const _WelcomeView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: MvpBrand.midnightNavy,
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 560,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),
                const MvpWordmark(size: 72),
                const SizedBox(height: 32),
                Text(
                  l.welcomeTitle,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: MvpBrand.coolGray),
                ),
                const SizedBox(height: 12),
                Text(
                  l.welcomeBody,
                  style: const TextStyle(
                    color: Color(0xFFB6C4D2),
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.tagline,
                  style: const TextStyle(
                    color: MvpBrand.creamGold,
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: MvpBrand.creamGold,
                      foregroundColor: MvpBrand.midnightNavy,
                    ),
                    onPressed: ref
                        .read(onboardingControllerProvider.notifier)
                        .next,
                    child: Text(l.welcomeStart),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepBody extends ConsumerWidget {
  const _StepBody({required this.step});

  final OnboardingStep step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final d = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);

    Widget page(String title, String? body, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ),
        if (body != null) ...[
          const SizedBox(height: 8),
          Text(body, style: TextStyle(color: context.tokens.textSecondary)),
        ],
        const SizedBox(height: 24),
        ...children,
      ],
    );

    switch (step) {
      case OnboardingStep.welcome:
        return const SizedBox.shrink();
      case OnboardingStep.language:
        return page(l.onbLanguageTitle, l.onbLanguageBody, [
          for (final tag in supportedLocaleTags)
            _ChoiceTile(
              label: localeNativeNames[tag]!,
              selected: d.localeTag == tag,
              onTap: () => c.update((d) => d.copyWith(localeTag: tag)),
            ),
        ]);
      case OnboardingStep.region:
        return page(l.onbRegionTitle, l.onbRegionBody, [
          for (final MapEntry(:key, :value) in regions.entries)
            _ChoiceTile(
              label: value,
              selected: d.region == key,
              onTap: () => c.update((d) => d.copyWith(region: key)),
            ),
        ]);
      case OnboardingStep.profession:
        return page(l.onbProfessionTitle, l.onbProfessionBody, [
          for (final p in Profession.values)
            _ChoiceTile(
              label: l.profession(p),
              selected: d.profession == p,
              onTap: () => c.update((d) => d.copyWith(profession: p)),
            ),
        ]);
      case OnboardingStep.status:
        return page(l.onbStatusTitle, null, [
          for (final s in LearnerStatus.values)
            _ChoiceTile(
              label: l.learnerStatus(s),
              selected: d.learnerStatus == s,
              onTap: () => c.update((d) => d.copyWith(learnerStatus: s)),
            ),
        ]);
      case OnboardingStep.objectives:
        return page(l.onbObjectivesTitle, l.onbObjectivesBody, [
          for (final o in LearningObjectiveKind.values)
            _ChoiceTile(
              label: l.objective(o),
              multi: true,
              selected: d.objectives.contains(o),
              onTap: () => c.update(
                (d) => d.copyWith(objectives: _toggle(d.objectives, o)),
              ),
            ),
        ]);
      case OnboardingStep.examDate:
        final date = d.examDate;
        return page(l.onbExamDateTitle, l.onbExamDateBody, [
          _ChoiceTile(
            label: date == null
                ? l.onbExamDatePick
                : l.onbExamDateSelected(
                    DateFormat.yMMMMd(
                      Localizations.localeOf(context).toString(),
                    ).format(date),
                  ),
            selected: date != null,
            icon: Icons.event,
            onTap: () async {
              final now = ref.read(clockProvider)();
              final picked = await showDatePicker(
                context: context,
                firstDate: now,
                lastDate: now.add(const Duration(days: 365 * 3)),
                initialDate: date ?? now.add(const Duration(days: 90)),
              );
              if (picked != null) {
                c.update((d) => d.copyWith(examDate: () => picked));
              }
            },
          ),
          _ChoiceTile(
            label: l.onbExamDateNone,
            selected: date == null,
            onTap: () => c.update((d) => d.copyWith(examDate: () => null)),
          ),
        ]);
      case OnboardingStep.dailyGoal:
        return page(l.onbGoalTitle, l.onbGoalBody, [
          for (final m in dailyGoalChoices)
            _ChoiceTile(
              label: l.goalMinutes(m),
              selected: d.dailyGoalMinutes == m,
              onTap: () => c.update((d) => d.copyWith(dailyGoalMinutes: m)),
            ),
        ]);
      case OnboardingStep.interests:
        return page(l.onbInterestsTitle, l.onbInterestsBody, [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in ResearchInterest.values)
                FilterChip(
                  label: Text(l.interest(i)),
                  selected: d.interests.contains(i),
                  onSelected: (_) => c.update(
                    (d) => d.copyWith(interests: _toggle(d.interests, i)),
                  ),
                ),
            ],
          ),
        ]);
      case OnboardingStep.notifications:
        return page(l.onbNotificationsTitle, l.onbNotificationsBody, [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.notifyDailyCase),
            value: d.notifyDailyCase,
            onChanged: (v) => c.update((d) => d.copyWith(notifyDailyCase: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.notifyDailyEvidence),
            value: d.notifyDailyEvidence,
            onChanged: (v) =>
                c.update((d) => d.copyWith(notifyDailyEvidence: v)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.notifyTime),
            trailing: Text(d.notifyTime),
            onTap: () async {
              final parts = d.notifyTime.split(':').map(int.parse).toList();
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(hour: parts[0], minute: parts[1]),
              );
              if (picked != null) {
                final hh = picked.hour.toString().padLeft(2, '0');
                final mm = picked.minute.toString().padLeft(2, '0');
                c.update((d) => d.copyWith(notifyTime: '$hh:$mm'));
              }
            },
          ),
          const SizedBox(height: 8),
          StatusPill(l.notificationsPendingNote),
        ]);
      case OnboardingStep.trial:
        return page(l.onbTrialTitle, null, [
          _Bullet(icon: Icons.lock_open, text: l.onbTrialBody),
          _Bullet(icon: Icons.all_inclusive, text: l.onbTrialAfter),
          _Bullet(icon: Icons.bookmark_border, text: l.onbTrialProgressKept),
        ]);
    }
  }

  static Set<T> _toggle<T>(Set<T> s, T v) =>
      s.contains(v) ? ({...s}..remove(v)) : {...s, v};
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.multi = false,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool multi;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final indicator = multi
        ? (selected ? Icons.check_box : Icons.check_box_outline_blank)
        : (selected ? Icons.radio_button_checked : Icons.radio_button_off);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? t.selection.withValues(alpha: 0.10) : t.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected ? t.selection : t.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: t.textSecondary),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(label, style: const TextStyle(fontSize: 16)),
                  ),
                  Icon(
                    indicator,
                    color: selected ? t.selection : t.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.tokens.selection),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
