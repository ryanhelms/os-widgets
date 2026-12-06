---
name: new-widget
description: Start-to-finish workflow for creating a new widget in this repo. Use whenever the user asks to add, create, or build a widget ("/new-widget <name> <what it shows>").
---
Orchestrates the full lifecycle. Follow in order; do not skip steps.

1. **Plan** – apply the `widget-plan` skill. For anything non-trivial, show the plan and get a go-ahead.
2. **Scaffold** – `python3 scripts/widgets.py new <kebab-name> "<one-line description>"` (never hand-copy folders).
3. **Build** – apply the `widget-build` skill.
4. **Verify** – `python3 scripts/validate.py`; if Xcode + xcodegen exist, `make project` and build the `OSWidgets` scheme for macOS (`xcodebuild -scheme OSWidgets -destination platform=macOS CODE_SIGNING_ALLOWED=NO`). If you cannot build, say so explicitly.
5. **Review** – apply the `widget-review` skill (Claude: delegate to the `widget-reviewer` subagent), fix findings.
6. Summarize: files changed, what was verified vs. not.
