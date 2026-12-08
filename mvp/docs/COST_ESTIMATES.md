# Cost Estimates and Sustainability

Nothing paid has been set up. Prices below are from general knowledge and **must be verified against current vendor pricing** before any commitment.

## Fixed platform costs

| Item | Cost | Notes |
|---|---|---|
| Apple Developer Program | about USD 99 / year | Required for App Store |
| Google Play developer account | about USD 25 one-time | Required for Play |
| Store commission | 15% (small-business / first USD 1M programs) or 30% | On the $40 purchase: about $34 net at 15%, $28 at 30%, before tax |

## Recurring services (when needed)

| Service | Needed for | Options and cost profile |
|---|---|---|
| Backend (auth, database, sync, storage) | Accounts, sync, content delivery (milestone 8) | Supabase or Firebase: free tiers exist; paid tiers start around tens of USD per month and scale with usage. Self-hosted Postgres is possible to reduce lock-in. |
| Content delivery (CDN/storage) | Downloadable packs, anatomy assets | Storage + egress billed per GB; keep packs compressed and versioned so devices download only changes. |
| Publication retrieval | Research hub | PubMed, Europe PMC and Crossref APIs are free; cost is a small scheduled server job plus storage. Licensed journal content would carry licence fees. |
| Push notifications | Daily case and research | Firebase Cloud Messaging and APNs have no per-message fee; daily-case reminders can be local notifications with no server at all. |
| Purchase verification | Lifetime entitlement | Own backend calling Apple/Google APIs: no fee. RevenueCat: free up to a revenue threshold, then a percentage. |
| Speech recognition | Voice recall | On-device recognizers: no cost. Cloud speech APIs are billed per minute; avoid by default. |
| LLM inference | Optional simulator interpretation, drafting | Per-token billing. Every runtime call is a recurring cost against a one-time $40 payment; the default design uses no runtime AI. Drafting for reviewers is an internal cost, not per user. |
| Crash reporting | Stability | Firebase Crashlytics is free; Sentry has a free tier. |
| Professional review | Clinical, anatomical, translation | Largest ongoing cost: clinicians, illustrators and medical translators for nine locales, continuing for updates and research summaries. |

## Sustainability notes (§5)

A one-time purchase funds a user once while costs per user continue (sync storage, content updates, research editorial work, support). To keep the confirmed $40 model sustainable:

1. Keep per-user marginal cost near zero: local-first data, on-device speech, deterministic simulator interpretation, local notifications, and sync of small records only.
2. Concentrate spend on shared costs (content and review), which scale with the catalogue, not the user count.
3. Track cost per active user from the first beta so the model can be reviewed with real numbers. Any change to the business model is the owner's decision.
