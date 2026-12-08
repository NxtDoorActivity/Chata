# MVP: Sports Medicine

*Better knowledge. Better care.*

A cross-platform (iOS, iPadOS, Android) Flutter app for athletic trainers and physiotherapists: interactive lessons, a clinical simulator, certification preparation and an evidence-based research hub. The product specification is [docs/PRODUCT_REQUIREMENTS.md](docs/PRODUCT_REQUIREMENTS.md); progress against it is in [docs/REQUIREMENTS_TRACKER.md](docs/REQUIREMENTS_TRACKER.md).

**Status: milestone 1 (foundation).** All content is unreviewed demonstration content and is blocked from production builds. This is not a release candidate.

## Setup

Requires Flutter 3.50 (Dart 3.14) or later.

```sh
cd mvp
flutter pub get          # also generates lib/l10n/generated
flutter analyze
flutter test
flutter run              # needs an iOS simulator/device or Android emulator/device
```

Build channels select which content a build may install:

```sh
flutter run --dart-define=MVP_BUILD_CHANNEL=development   # default: demo + draft content
flutter build appbundle --dart-define=MVP_BUILD_CHANNEL=production   # published content only
```

No API keys or services are needed at this stage.

## Layout

```
lib/
  app/          app widget, router, shell, global state, labels, locales
  core/         theme tokens, database + migrations, shared widgets, errors, clock
  features/     one folder per feature: domain / application / data / presentation
  l10n/         ARB files (generated code in l10n/generated)
assets/content/ bundled content packages (demo, config)
test/           unit/, widget/, support/
docs/           specification and engineering documents
```

## Documents

[Architecture](docs/ARCHITECTURE.md) · [Design system](docs/DESIGN_SYSTEM.md) · [Roadmap](docs/ROADMAP.md) · [Content schema](docs/CONTENT_SCHEMA.md) · [Clinical simulator](docs/CLINICAL_SIMULATOR.md) · [Research system](docs/RESEARCH_SYSTEM.md) · [Localization](docs/LOCALIZATION.md) · [Offline](docs/OFFLINE_ARCHITECTURE.md) · [Security](docs/SECURITY.md) · [Testing](docs/TESTING.md) · [Decisions](docs/DECISIONS.md) · [Cost estimates](docs/COST_ESTIMATES.md) · [Changelog](docs/CHANGELOG.md)

MVP is an educational tool. It is not a diagnostic service, not a medical record system and not an official certification provider. Trademark clearance for the name and logo has not been obtained.
