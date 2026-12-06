# os-widgets

Public repo of OS widgets: iOS (WidgetKit/SwiftUI) now, Linux later.

## Layout
- `widgets/<kebab-name>/` one folder per widget: `widget.yml`, `README.md`, `ios/*.swift` (and later `linux/`).
- `packages/WidgetShared/` Swift package for code shared across widgets (theme, helpers).
- `apps/ios/` host app + widget extension. `Extension/WidgetBundle.swift` is GENERATED; never edit it.
- `templates/ios/` scaffold copied by the new-widget script.
- `linux/` reserved for the Linux widget runtime/conventions.
- `project.yml` XcodeGen spec; the `.xcodeproj` is generated and gitignored.

## Add a widget (do this, don't hand-copy folders)
1. `python3 scripts/widgets.py new <kebab-name> "<one-line description>"`
2. Edit only `widgets/<name>/ios/<Pascal>Widget.swift` (+ `widget.yml` families, README).
3. `make project` then build the `OSWidgets` scheme (needs Xcode + `brew install xcodegen`).

## Rules
- Types are prefixed with the widget's PascalCase name to avoid collisions (all widgets compile into one extension).
- Shared code goes in `packages/WidgetShared`, not copied between widgets.
- No secrets, team IDs, provisioning files, or personal data in this public repo.
- Keep `widget.yml` accurate (platforms, families, status).
