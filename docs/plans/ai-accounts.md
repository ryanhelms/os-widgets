# Plan: ai-accounts (AI Provider Account Manager)

Status: approved; slices 0-1 in progress. First real provider: Anthropic. Platform: **macOS 14+ only** (v1). No iCloud/iPhone sync.

## Purpose
Add any AI provider, add unlimited accounts per provider via OAuth, see per-account usage/limits/health,
see which account is active on this Mac, and switch the active account in real time from the widget.

## Families
macOS `systemSmall`, `systemMedium`, `systemLarge`. (Lock Screen/accessory families are iOS-only: out of scope.)
Each widget instance is configurable (AppIntent): provider, accounts, and which metrics to show.

## Architecture
- **Host app** (the shared `apps/macos/Host` menu-bar app; one extension embeds in exactly one app, so all widgets ship in it; non-sandboxed, Developer ID): OAuth (PKCE via
  ASWebAuthenticationSession), Keychain token store, usage polling, credential swapping, notifications.
- **Widget** (`widgets/ai-accounts/macos`, sandboxed): reads a secret-free `Snapshot` JSON from the App Group,
  renders it; interactive AppIntents send commands to the host.
- **Core package** (`packages/AIAccountsCore`): `Provider` protocol (id, brand, auth config, `fetchUsage`,
  `activeAccount()`, `activate(account)`), `Account`, `UsageMetric` (limit %, reset time, spend/credits,
  tokens, requests, plus provider-specific extras), `Snapshot`, `History`. Providers live in
  `packages/AIAccountsProviders/<provider>`; adding a provider = one folder + registry line (scaffoldable).
- **Command channel** widget -> host: command file in App Group watched by the host (sandbox-safe);
  host must be running (menu bar app, launch at login). Needs a spike to confirm latency/reliability.
- **Refresh**: host polls (default 5 min, backoff on errors) and calls `WidgetCenter.reloadAllTimelines()`.

## Interactions
- Tap provider -> deep link opens host Settings on that provider's Add Account.
- Tap account -> `SwitchAccountIntent` activates it (host swaps the CLI/app credentials), widget refreshes.
- Per-widget settings: provider filter, account picker, toggles for each metric (limit %, reset, spend,
  tokens, requests, health, sparkline).

## Extras in scope
Threshold alerts (80%/95%/reset, local notifications), auto-switch *suggestion* (notification with a
Switch action; never silent), token health (needs-relogin / expiring states), usage history sparkline
with time-to-limit projection (rolling 30 days, local).

## Security / public-repo rules
- Tokens only in Keychain; never in Snapshot, logs, or git. No client secrets (PKCE public clients only).
- Credential swapping backs up the prior credentials and is reversible; test against fixtures, not real logins.
- Brand logos are trademarks: ship neutral monogram/glyph fallbacks + brand colors; users may supply
  official assets locally (gitignored) unless licensing is confirmed.

## Risks / unknowns
- Many subscription plans expose no public usage API; some providers may only support what their CLI/web
  endpoints reveal, which can break or violate ToS. Per-provider "supported metrics" must be explicit.
- Whether third parties can obtain OAuth client IDs per provider.
- Sandbox: widget cannot touch ~/ credentials; only the host swaps them.
- WidgetKit intent -> host command latency.

## Build slices
0. Repo: add macOS platform (project.yml targets, `templates/macos`, scripts, validate, AGENTS/skills).
1. Core models + mock provider + widget rendering all families with fake data (proves pipeline, branding).
2. Host app shell: menu bar, Settings, account list, Snapshot writer.
3. First real provider (adapter proves the interface), OAuth + Keychain.
4. Active-account detection + switching + command channel.
5. Alerts, auto-switch suggestion, token health, history sparkline.
