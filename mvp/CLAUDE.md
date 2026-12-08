# CLAUDE.md — MVP: Sports Medicine (`mvp/`)

Guidance for AI coding agents working in this directory. The repository root's AGENTS.md covers an unrelated emulator project; it does not apply here.

## Rules

- The spec is `docs/PRODUCT_REQUIREMENTS.md`. Never remove, replace or simplify an approved feature without a documented, approved decision in `docs/DECISIONS.md`.
- Update `docs/REQUIREMENTS_TRACKER.md` with every change in status. Never mark something Implemented/Tested unless code and tests exist; never mark anything Production ready without professional review and device testing.
- Never write medical content as if reviewed. New content uses `reviewStatus: "demo_unreviewed"` or `"draft"`. Do not invent publications, citations, study results or official exam details.
- Clinical simulator: hidden findings must never reach the UI before assessment; unsupported questions must never produce invented findings.
- Never use colour alone to convey a finding or result.
- Keep personal data (`user_` tables) separate from content (`content_` tables). Schema changes are new migrations in `lib/core/database/migrations.dart`, never edits to shipped ones.
- No secrets in the repository. No paid services without a cost note in `docs/COST_ESTIMATES.md`.

## Workflow

```sh
flutter pub get && dart format lib test && flutter analyze && flutter test
```

All four must pass before committing. Add user-facing strings to `lib/l10n/app_en.arb` (other locales fall back to English and are tracked in `lib/l10n/untranslated.json`). Import Material from `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.

Repositories are injected with Riverpod providers; widget tests override them with the `InMemory*` implementations via `test/support/harness.dart`.
