# Security and Privacy

## Current state

- No accounts, no network calls, no analytics, no third-party SDKs that collect data.
- Data collected: onboarding answers (language, region, profession, career stage, objectives, optional exam date, goal, interests, notification choices), trial date, learning progress. All stored only on the device.
- No real patient data: clinical cases are fictional; there is no free-text patient input yet.
- No secrets in the repository; none are needed.
- SQLite is **not encrypted at rest**. It holds no credentials. Before accounts are added, store tokens in Keychain/Keystore (`flutter_secure_storage`) and decide whether database encryption (SQLCipher) is warranted.

## Required before release (§33)

| Area | Plan |
|---|---|
| Authentication | Backend-provided auth with secure token storage; biometric unlock optional |
| Transport | HTTPS only; certificate pinning to be evaluated |
| Purchases | Server-side receipt / purchase-token verification; no client-only unlock |
| Microphone | Implemented (D-015): permission requested only on first voice answer, after an in-app notice that discloses possible online processing on Android; usage strings in `Info.plist`; `RECORD_AUDIO` in the Android manifest; no audio stored by the app. Needs privacy review before release |
| Account deletion and export | In-app deletion; export of personal data |
| Backend access | Row-level access controls per user |
| AI | No user data sent to a model without disclosure; structured, validated outputs |
| Testing | Dependency audit, static analysis, penetration test before launch |
| Store privacy labels | Apple privacy nutrition label and Google Data safety form kept in sync with real behaviour |

## Reporting

Security issues: contact the project owner privately; do not open public issues.
