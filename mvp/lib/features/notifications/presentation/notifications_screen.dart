import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../profile/presentation/achievements_screen.dart';
import '../application/inbox.dart';

/// In-app notification center (spec §28): what needs attention now, each
/// opening where it leads. Device notifications are not connected yet.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final inbox = ref.watch(inboxProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.notificationsTitle)),
      body: ContentWidth(
        child: inbox.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l.errorGeneric)),
          data: (items) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              if (items.isEmpty)
                EmptyState(
                  icon: Icons.notifications_none,
                  title: l.notificationsEmptyTitle,
                  message: l.notificationsEmptyBody,
                )
              else
                for (final i in items) _Tile(i),
              const SizedBox(height: 24),
              Text(
                l.notificationsInAppNote,
                style: TextStyle(color: t.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.item);

  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (icon, title, body, route) = switch (item) {
      ReviewsDue(:final count) => (
        Icons.replay_outlined,
        l.reviewDueCount(count),
        l.inboxReviewsBody,
        Routes.review,
      ),
      DailyCaseReady(:final caseId, :final title) => (
        Icons.personal_injury_outlined,
        title,
        l.inboxDailyCaseBody,
        Routes.clinicalCase(caseId),
      ),
      CaseInProgress(:final caseId, :final title) => (
        Icons.pending_actions_outlined,
        l.inboxCaseInProgress(title),
        l.inboxCaseInProgressBody,
        Routes.clinicalCase(caseId),
      ),
      ExamInProgress(:final sessionId, :final answered, :final total) => (
        Icons.assignment_outlined,
        l.examsResumeTitle,
        l.inboxExamInProgressBody(answered, total),
        Routes.examSession(sessionId),
      ),
      BaselineAvailable(:final reassess) => (
        Icons.flag_outlined,
        reassess ? l.inboxReassessTitle : l.inboxBaselineTitle,
        l.inboxBaselineBody,
        Routes.exams,
      ),
      AchievementUnlocked(:final achievement) => (
        Icons.emoji_events_outlined,
        l.inboxAchievementTitle(achievementText(l, achievement).$1),
        achievementText(l, achievement).$2,
        Routes.achievements,
      ),
    };
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, color: context.tokens.selection),
        title: Text(title),
        subtitle: Text(body),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => route == Routes.exams || route == Routes.achievements
            ? context.go(route)
            : context.push(route),
      ),
    );
  }
}
