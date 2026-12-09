import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_state.dart';
import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/mvp_wordmark.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learn/application/review_providers.dart';
import '../../learn/application/learn_providers.dart';

/// Default view of the Learn tab (spec §9): header, Continue Learning and
/// Today. Detailed statistics live in Profile and Exams.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final greeting = now.hour < 12
        ? l.greetingMorning
        : now.hour < 18
        ? l.greetingAfternoon
        : l.greetingEvening;
    final date = DateFormat.MMMMEEEEd(
      Localizations.localeOf(context).toString(),
    ).format(now);
    final cont = ref.watch(continueLearningProvider);
    final daily = ref.watch(dailyItemsProvider);
    final review = ref.watch(reviewQueueProvider).value;
    final isStudent =
        ref.watch(profileProvider).value?.learnerStatus.isStudent ?? true;

    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Row(
                children: [
                  const MvpLogoTile(size: 40),
                  const Spacer(),
                  IconButton(
                    tooltip: l.notificationsTooltip,
                    icon: const Icon(Icons.notifications_none),
                    onPressed: () => _showNotifications(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(date, style: TextStyle(color: context.tokens.textSecondary)),
              const SizedBox(height: 4),
              Semantics(
                header: true,
                child: Text(
                  greeting,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              SectionHeader(l.continueLearning),
              cont.when(
                data: (c) => c == null
                    ? EmptyState(
                        icon: Icons.school_outlined,
                        title: l.inDevelopment,
                        message: l.subjectLessons(0),
                      )
                    : _ContinueCard(
                        item: c,
                        subtitle: isStudent
                            ? l.recommendedStudent
                            : l.recommendedProfessional,
                      ),
                loading: () => const _CardPlaceholder(),
                error: (_, _) => Text(l.errorGeneric),
              ),
              SectionHeader(l.today),
              daily.when(
                data: (d) => Column(
                  children: [
                    if (d.clinicalCase case final c?)
                      _TodayTile(
                        icon: Icons.personal_injury_outlined,
                        label: l.dailyCase,
                        title: c.title,
                        subtitle:
                            '${c.topic} · ${l.minutesShort(c.estimatedMinutes)}',
                        isDemo: c.isDemo,
                        onTap: () => context.push(Routes.clinicalCase(c.id)),
                      ),
                    const SizedBox(height: 12),
                    if (d.evidence case final e?)
                      _TodayTile(
                        icon: Icons.insights_outlined,
                        label: l.dailyEvidence,
                        title: e.title,
                        subtitle:
                            '${l.navResearch} · ${l.minutesShort(e.estimatedMinutes)}',
                        isDemo: e.isDemo,
                        onTap: () => context.push(Routes.lesson(e.id)),
                      ),
                    if (review case final q? when q.due.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _TodayTile(
                        icon: Icons.replay_outlined,
                        label: l.reviewTitle,
                        title: l.reviewDueCount(q.due.length),
                        subtitle: l.reviewTileBody,
                        isDemo: false,
                        onTap: () => context.push(Routes.review),
                      ),
                    ],
                  ],
                ),
                loading: () => const _CardPlaceholder(),
                error: (_, _) => Text(l.errorGeneric),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.go(Routes.subjects),
                  icon: const Icon(Icons.grid_view_outlined),
                  label: Text(l.browseSubjects),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: EmptyState(
          icon: Icons.notifications_none,
          title: l.notificationsEmptyTitle,
          message: l.notificationsEmptyBody,
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.item, required this.subtitle});

  final ContinueLearning item;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final p = item.progress;
    final total = item.lesson.exercises.length;
    final done = p == null || p.isComplete ? 0 : p.nextExerciseIndex;
    final started = done > 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.subject?.title ?? subtitle,
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              item.lesson.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Semantics(
              label: l.lessonProgress(done, total),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.lessonProgress(done, total),
              style: TextStyle(color: t.textSecondary, fontSize: 13),
            ),
            if (item.lesson.isDemo) ...[
              const SizedBox(height: 12),
              StatusPill(l.demoContentLabel),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.push(Routes.lesson(item.lesson.id)),
              child: Text(started ? l.resume : l.start),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayTile extends StatelessWidget {
  const _TodayTile({
    required this.icon,
    required this.label,
    required this.title,
    required this.subtitle,
    required this.isDemo,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String title;
  final String subtitle;
  final bool isDemo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: t.selection.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: t.selection),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w600,
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(color: t.textSecondary, fontSize: 13),
                    ),
                    if (isDemo) ...[
                      const SizedBox(height: 8),
                      StatusPill(l.demoContentLabel),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: t.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardPlaceholder extends StatelessWidget {
  const _CardPlaceholder();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 120,
    child: Center(child: CircularProgressIndicator()),
  );
}
