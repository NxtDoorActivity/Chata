import 'dart:ui';

import '../features/profile/domain/user_profile.dart';

Locale localeFromTag(String tag) {
  final parts = tag.split('-');
  return Locale(parts.first, parts.length > 1 ? parts[1] : null);
}

String tagFromLocale(Locale l) => l.countryCode == null
    ? l.languageCode
    : '${l.languageCode}-${l.countryCode}';

final appLocales = [for (final t in supportedLocaleTags) localeFromTag(t)];

/// Language names in their own language, so they need no translation.
const localeNativeNames = <String, String>{
  'en-US': 'English (United States)',
  'es-419': 'Español (Latinoamérica)',
  'es-ES': 'Español (España)',
  'pt-BR': 'Português (Brasil)',
  'fr-FR': 'Français',
  'it-IT': 'Italiano',
  'de-DE': 'Deutsch',
  'ja-JP': '日本語',
  'zh-CN': '简体中文',
};

/// Best launch locale for a device locale, falling back to en-US.
String matchSupportedTag(Locale device) {
  final exact = tagFromLocale(device);
  if (supportedLocaleTags.contains(exact)) return exact;
  if (device.languageCode == 'es') {
    return device.countryCode == 'ES' ? 'es-ES' : 'es-419';
  }
  return supportedLocaleTags.firstWhere(
    (t) => t.startsWith('${device.languageCode}-'),
    orElse: () => 'en-US',
  );
}

/// Regions offered during onboarding. Names are English for now; localized
/// region names are tracked in LOCALIZATION.md.
const regions = <String, String>{
  'US': 'United States',
  'CA': 'Canada',
  'MX': 'Mexico',
  'BR': 'Brazil',
  'AR': 'Argentina',
  'CO': 'Colombia',
  'CL': 'Chile',
  'ES': 'Spain',
  'GB': 'United Kingdom',
  'IE': 'Ireland',
  'FR': 'France',
  'IT': 'Italy',
  'DE': 'Germany',
  'JP': 'Japan',
  'CN': 'China',
  'AU': 'Australia',
  'NZ': 'New Zealand',
  'OTHER': 'Other',
};
