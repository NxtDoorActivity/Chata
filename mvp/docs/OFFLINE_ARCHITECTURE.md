# Offline Architecture

## Now

- All state is local: SQLite (`mvp.db`) for content and personal data. The app needs no network at all.
- Bundled content packages install on first launch through the same importer future downloads will use.
- Personal tables (`user_*`) are never modified by content installs; tested in `database_test.dart`.

## Planned

**Download manager (milestone 2/8).** Catalogue of packages (lesson, subject, curriculum, language pack, exam pack, case pack, anatomy assets, research summaries) with size and version; per-package states `available → downloading(progress) → paused → installed → updateAvailable`; Wi-Fi-only setting; free-storage check before download; delete removes `content_item` rows and asset files only.

**Sync (milestone 8).** Local-first: every personal write goes to SQLite with `updated_at`, a device id and a monotonic change counter; an outbox table queues changes. On connectivity, push the outbox and pull remote changes since the last cursor. Conflict rules per entity:

| Entity | Rule |
|---|---|
| Exercise attempts, case results, exam results | Append-only; dedupe by client-generated UUID |
| Lesson progress | Max of completion; latest `updated_at` for position |
| Profile/preferences | Last writer wins per field |
| Bookmarks, collections | Set union; deletions as tombstones |
| Annotations | Per annotation, last writer wins; tombstones for deletion |

**Entitlement offline.** After store verification the entitlement is cached locally (signed receipt / server token) and honoured offline.

**Offline speech and language.** On-device speech recognition where supported; simulator interpretation uses the local deterministic matcher, so offline cases never depend on a network model.

**Indicators.** A clear offline indicator and per-item "available offline" markers.
