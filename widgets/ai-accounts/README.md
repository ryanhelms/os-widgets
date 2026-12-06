# ai-accounts

AI Provider Account Manager: many accounts per provider, usage/limit/reset/spend, active-account marker,
tap to switch, per-widget metric toggles. macOS only. Plan: [docs/plans/ai-accounts.md](../../docs/plans/ai-accounts.md).

**Status (slice 1):** renders mock data in small/medium/large with branded badges, configurable provider,
accounts and metrics. Switching is a stub (`NoopCommandChannel`). No host app, OAuth, or real providers yet.

Code layout: logic and views in `packages/AIAccountsCore`; widget shell in `macos/AiAccountsWidget.swift`.
