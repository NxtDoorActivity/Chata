import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../core/theme/mvp_colors.dart';
import '../../core/widgets/mvp_wordmark.dart';
import '../../l10n/generated/app_localizations.dart';

/// Shown while content installs and local state loads. The router moves on
/// as soon as both are ready.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boot = ref.watch(bootstrapProvider);
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: MvpBrand.midnightNavy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MvpWordmark(size: 96),
            if (boot.hasError) ...[
              const SizedBox(height: 32),
              Text(
                l.errorGeneric,
                style: const TextStyle(color: MvpBrand.coolGray),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: MvpBrand.creamGold,
                  side: const BorderSide(color: MvpBrand.creamGold),
                ),
                onPressed: () => ref.invalidate(bootstrapProvider),
                child: Text(l.commonRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
