import 'package:material_ui/material_ui.dart';

import '../../../core/theme/mvp_tokens.dart';
import '../../../core/widgets/mvp_wordmark.dart';
import '../../../core/widgets/section.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Shown when the free trial has ended (spec §5). All personal data is kept.
/// The purchase button stays disabled until store purchases and server-side
/// verification are implemented (milestone 8).
class AccessScreen extends StatelessWidget {
  const AccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 520,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                const MvpLogoTile(size: 56),
                const SizedBox(height: 28),
                Text(
                  l.accessExpiredTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(l.accessExpiredBody, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 12),
                Text(l.onbTrialAfter, style: TextStyle(color: t.textSecondary)),
                const Spacer(),
                Text(l.accessOneTime, style: TextStyle(color: t.textSecondary)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: null,
                    child: Text(l.accessUnlock),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: null,
                    child: Text(l.restorePurchases),
                  ),
                ),
                const SizedBox(height: 12),
                StatusPill(l.accessStoreNotConnected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
