import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_state.dart';
import '../../../app/labels.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Research hub shell. No publication is shown until retrieval from
/// authorized sources and editorial review exist (spec §22); nothing here
/// is invented to fill the feed.
class ResearchScreen extends ConsumerWidget {
  const ResearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final interests =
        ref.watch(profileProvider).value?.researchInterests ?? const {};

    return Scaffold(
      appBar: AppBar(title: Text(l.navResearch)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            if (interests.isNotEmpty) ...[
              SectionHeader(l.researchInterests),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final i in interests) Chip(label: Text(l.interest(i))),
                ],
              ),
            ],
            EmptyState(
              icon: Icons.menu_book_outlined,
              title: l.researchFeedEmptyTitle,
              message: l.researchFeedEmptyBody,
            ),
            SectionHeader(l.researchLibrary),
            EmptyState(
              icon: Icons.collections_bookmark_outlined,
              title: l.inDevelopment,
              message: l.researchLibraryEmpty,
            ),
          ],
        ),
      ),
    );
  }
}
