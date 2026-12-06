# os-widgets

Public repo of OS widgets: macOS (WidgetKit/SwiftUI) now; iOS/Linux possibly later.

## Layout
- `widgets/<kebab-name>/` one folder per widget: `widget.yml`, `README.md`, `macos/*.swift` (and later `linux/`).
- `packages/` Swift packages: `WidgetShared` (cross-widget theme/helpers), plus per-widget core packages (e.g. `AIAccountsCore`). Put models/views/logic there so `swift build` can type-check them without Xcode; keep the widget file a thin shell.
- `apps/macos/` menu-bar host app + widget extension. `Extension/WidgetBundle.swift` is GENERATED; never edit it.
- `templates/macos/` scaffold copied by the new-widget script.
- `linux/` reserved for the Linux widget runtime/conventions.
- `project.yml` XcodeGen spec; the `.xcodeproj` is generated and gitignored.

## Workflow (agents: use these automatically)
Skills live in `.agents/skills/` (Claude reads them via the `.claude/skills` symlink; Codex reads `.agents/skills`).
For any new widget or major change: `new-widget` (orchestrator) -> `widget-plan` -> `widget-build` -> `widget-review`.
Claude Code additionally has hooks (`.claude/settings.json`) that block edits to generated files, auto-sync the bundle,
and run `scripts/validate.py` before finishing, plus a `widget-reviewer` subagent. Other tools (Codex, humans) get the
same checks via `make check`, the git pre-commit hook (`make setup`), and CI. Run `make check` before finishing.

## Add a widget (do this, don't hand-copy folders)
1. `python3 scripts/widgets.py new <kebab-name> "<one-line description>"`
2. Edit only `widgets/<name>/macos/<Pascal>Widget.swift` (+ `widget.yml` families, README).
3. `make project` then build the `OSWidgets` scheme (needs Xcode + `brew install xcodegen`).

## Rules
- Types are prefixed with the widget's PascalCase name to avoid collisions (all widgets compile into one extension).
- Shared code goes in `packages/WidgetShared`, not copied between widgets.
- No secrets, team IDs, provisioning files, or personal data in this public repo.
- Keep `widget.yml` accurate (platforms, families, status).
