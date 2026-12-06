---
name: widget-plan
description: Plan a widget before building it - purpose, families, data source, refresh budget, interactivity, privacy. Use at the start of any new widget or major widget change.
---
Produce a short plan (bullets) covering:
- **Purpose & glanceability**: the one thing it shows; what a user learns in 2 seconds.
- **Families**: systemSmall/Medium/Large, accessory* (lock screen), StandBy. Pick the minimum useful set.
- **Data**: source, auth needs, offline/placeholder behavior. Widgets can't run continuous code; network fetches happen in `getTimeline`. Prefer on-device data. Never hardcode secrets (public repo).
- **Refresh**: timeline policy and entry cadence. iOS budgets roughly 40-70 reloads/day; justify anything under 15 min.
- **Interactivity**: configuration via AppIntents (`AppIntentConfiguration`) vs static; buttons/toggles via `AppIntent`; deep links via `widgetURL`/`Link`.
- **Shared code**: anything reusable goes to `packages/WidgetShared`.
- **Platforms**: iOS now; note a Linux implementation only if requested (`widgets/<name>/linux/`).
- **Risks/unknowns** and how to verify (previews, simulator).
Keep it under ~25 lines. Update `widget.yml` families/status to match.
