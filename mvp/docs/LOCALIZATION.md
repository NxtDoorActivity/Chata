# Localization

## Launch locales (§24)

en-US, es-419, es-ES, pt-BR, fr-FR, it-IT, de-DE, ja-JP, zh-CN. Defined in `supportedLocaleTags` (`lib/features/profile/domain/user_profile.dart`). Device locales map to the closest launch locale (`matchSupportedTag`; e.g. es-MX → es-419, pt-PT → pt-BR, anything unsupported → en-US).

## Interface strings

- ARB files in `lib/l10n/`; `app_en.arb` is the template. Code is generated into `lib/l10n/generated/` by `flutter pub get` / `flutter gen-l10n`.
- Files: `app_en`, `app_es` (Latin American Spanish, base for es-419), `app_es_ES` (Spain overrides), `app_pt` (Brazilian Portuguese), `app_fr`, `app_it`, `app_de`, `app_ja`, `app_zh` (Simplified).
- **Current state:** about 30 core strings (navigation, onboarding titles, greetings, dashboard headings) are drafted in each language. They are machine-assisted drafts, **not reviewed** by native-speaking professionals. All other strings fall back to English. The exact list of missing keys per locale is generated into `lib/l10n/untranslated.json`.
- Language names are shown in their own language and need no translation. Region names are stored as codes and named in the app language (drafts, not reviewed).

## Content

Content items carry a `locale`; lookups prefer the user's locale and fall back to en-US. Only English demo content exists. Medical translations must be reviewed before they can be published (§24); the release policy already blocks non-published items in production builds.

## Language preferences

Interface, content and speech recognition languages are separate settings (D-027): content follows the interface language unless set (`contentLocaleProvider`), and speech follows content unless set (`speechLanguageProvider`, mapped by `speechLocaleFor`; es-419 uses es-MX). The anatomical terminology language is still planned and waits for anatomy content. Voice recall in ja-JP and zh-CN also needs a word splitter for the grader (D-013).

## Terminology

Regional medical terms (e.g. physiotherapy vs physical therapy vs kinesiología) belong in reviewed glossaries per locale, used by answer dictionaries (milestone 3).
