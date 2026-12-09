import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../learn/application/learn_providers.dart';
import '../../learn/application/review_providers.dart';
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
