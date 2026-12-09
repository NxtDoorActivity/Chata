import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learn/application/learn_providers.dart';
import '../../../app/app_state.dart';
import '../../learn/application/review_providers.dart';
import '../../learn/domain/recommendations.dart';
import '../../learn/domain/spaced_repetition.dart';
import '../../profile/domain/user_profile.dart';
import 'review_screen.dart';

class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final daily = ref.watch(dailyItemsProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l.navPractice)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            ..._recommended(context, ref),
            SectionHeader(l.practiceReviewTitle),
            _ReviewCard(queue: ref.watch(reviewQueueProvider).value),
            if (daily?.clinicalCase case final c?) ...[
              SectionHeader(l.dailyCase),
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const Icon(Icons.personal_injury_outlined),
                  title: Text(c.title),
                  subtitle: Text(
                    '${c.topic} · ${l.minutesShort(c.estimatedMinutes)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(Routes.clinicalCase(c.id)),
                ),
              ),
            ],
            _FeatureCard(
              icon: Icons.medical_services_outlined,
              title: l.practiceSimulatorTitle,
              body: l.practiceSimulatorBody,
            ),
          ],
        ),
      ),
    );
  }
}

/// Up to three recommendations. Due reviews have their own card below, so
/// they are not repeated here.
List<Widget> _recommended(BuildContext context, WidgetRef ref) {
  final l = AppLocalizations.of(context);
  final t = context.tokens;
  final recs = [
    for (final r in ref.watch(recommendationsProvider).value ?? const [])
      if (r.kind != RecommendationKind.review) r,
  ].take(3).toList();
  if (recs.isEmpty) return const [];

  final profile = ref.watch(profileProvider).value;
  final exam = profile?.examDate;
  final days =
      exam != null &&
          (profile?.objectives.contains(LearningObjectiveKind.certification) ??
              false)
      ? ref.watch(todayProvider).daysUntil(LocalDay.of(exam))
      : null;

  return [
    SectionHeader(l.recommendedTitle),
    if (days != null && days >= 0 && days <= Recommender.examSoonDays)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          l.recommendedExamSoon(days),
          style: TextStyle(color: t.textSecondary, fontSize: 13),
        ),
      ),
    Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, r) in recs.indexed) ...[
            if (i > 0) const Divider(height: 1),
            _RecommendationTile(r),
          ],
        ],
      ),
    ),
  ];
}

class _RecommendationTile extends StatelessWidget {
  const _RecommendationTile(this.r);

  final Recommendation r;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lesson = r.lesson!;
    final (icon, title, subtitle) = switch (r.kind) {
      RecommendationKind.strengthen => (
        Icons.fitness_center_outlined,
        r.objective!.text,
        l.recommendedStrengthen(lesson.title),
      ),
      RecommendationKind.continueLesson => (
        Icons.play_circle_outline,
        lesson.title,
        l.recommendedContinue,
      ),
      _ => (Icons.school_outlined, lesson.title, l.recommendedStart),
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Icon(icon, color: context.tokens.selection),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(Routes.lesson(lesson.id)),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: context.tokens.selection),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: TextStyle(color: context.tokens.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    StatusPill(l.inDevelopment, icon: Icons.construction),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.queue});

  final ReviewQueue? queue;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final q = queue;
    final due = q?.due.length ?? 0;
    final String body;
    if (q == null) {
      body = '';
    } else if (due > 0) {
      body = l.reviewTileBody;
    } else if (q.nextDue case final next?) {
      body =
          '${l.reviewNothingDue} ${l.reviewNextDue(formatDay(context, next))}';
    } else {
      body = l.reviewEmpty;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.replay_outlined, color: t.selection),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    due > 0 ? l.reviewDueCount(due) : l.reviewTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(body, style: TextStyle(color: t.textSecondary, height: 1.4)),
            if (due > 0) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.push(Routes.review),
                child: Text(l.reviewStart),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
