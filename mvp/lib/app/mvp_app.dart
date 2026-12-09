import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/onboarding/application/onboarding_controller.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_state.dart';
import 'locales.dart';
import 'router.dart';

class MvpApp extends ConsumerWidget {
  const MvpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final draftLocale = ref.watch(
      onboardingControllerProvider.select((d) => d.localeTag),
    );
    final tag = profile?.interfaceLocale ?? draftLocale;
    final reduceMotion =
        (profile?.reduceMotion ?? false) ||
        WidgetsBinding
            .instance
            .platformDispatcher
            .accessibilityFeatures
            .disableAnimations;
    ThemeData themed(ThemeData t) =>
        reduceMotion ? AppTheme.withReducedMotion(t) : t;

    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: themed(AppTheme.light()),
      darkTheme: themed(AppTheme.dark()),
      themeAnimationDuration: reduceMotion
          ? Duration.zero
          : kThemeAnimationDuration,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: switch (profile?.textScale) {
              final s? => TextScaler.linear(mq.textScaler.scale(1) * s),
              null => mq.textScaler,
            },
            disableAnimations: mq.disableAnimations || reduceMotion,
          ),
          child: child!,
        );
      },
      themeMode: profile?.themeMode ?? ThemeMode.system,
      locale: tag == null ? null : localeFromTag(tag),
      supportedLocales: appLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
