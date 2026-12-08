# Testing

Run from `mvp/`:

```sh
flutter analyze
flutter test
```

Results at milestone 1 (2026-12-08, Flutter 3.50.2, Linux container): `flutter analyze` — no issues; `flutter test` — **81 tests passed**.

## Suites

| File | Covers |
|---|---|
| `test/unit/entitlement_test.dart` | Trial start, 14-day boundary, days remaining, lifetime override, trial recorded once |
| `test/unit/content_test.dart` | Release policy (production installs only published), demo package fully labelled, 18/29 subject curricula, exercise answer-key validity, case intro has no diagnosis/findings, grading, BOC blueprint, locale fallback |
| `test/unit/database_test.dart` | Real SQLite via FFI: schema/migrations, profile round-trip, trial recorded once, versioned import, progress survives content deletion, restart keeps attempt history |
| `test/unit/theme_contrast_test.dart` | WCAG AA contrast for all text tokens in both themes; finding icons distinct |
| `test/unit/onboarding_controller_test.dart` | Required vs optional steps, notifications opt-in, locale matching |
| `test/widget/app_flow_test.dart` | Full onboarding to dashboard; dashboard content; all five tabs; profession-specific subjects; lesson answer, feedback and recorded attempt; case intro without diagnosis; expired trial; tablet navigation rail; dark mode and Spanish |

Widget tests use `test/support/harness.dart`, which overrides repositories with in-memory implementations, fixes the clock at 2026-12-08 09:30 and loads bundled packages from disk.

## Not yet possible in this environment

- iOS and Android builds and device/integration tests: the container has no Xcode and no Android SDK. Integration tests (`integration_test/`) should be added once a device or emulator is available.
- Purchase, notification, speech and sync tests: features not built.
- Screen reader passes (VoiceOver/TalkBack) and manual accessibility review.

## Policy

Do not claim production readiness without the relevant test category (§36). Simulator, research and voice test lists in the spec become required suites in their milestones.
