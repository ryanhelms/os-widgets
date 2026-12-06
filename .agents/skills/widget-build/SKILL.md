---
name: widget-build
description: Implement or modify an macOS WidgetKit/SwiftUI widget in this repo following project conventions. Use when writing widget code under widgets/<name>/macos/.
---
Conventions:
- Edit only `widgets/<name>/macos/`. Never edit `apps/macos/Extension/WidgetBundle.swift` (generated; hooks block it).
- Prefix every type with the widget's PascalCase name (all widgets share one extension module). Required: `struct <Pascal>Widget: Widget`.
- Use `.containerBackground(..., for: .widget)`; support the declared `families` with a `@Environment(\.widgetFamily)` switch.
- Entries are cheap value types; do work in the provider; always provide a sensible `placeholder` and `getSnapshot` that needs no network.
- Time-based UI: use `Text(date, style:)` / `ProgressView(timerInterval:)` instead of many entries.
- Accessibility: Dynamic Type safe layouts, `accessibilityLabel` on glyph-only views, sufficient contrast, no color-only meaning.
- Include a `#Preview(as:)` for each supported family.
- Shared helpers → `packages/WidgetShared`. Keep widget.yml `families` accurate.
- Data shared with the host app needs an App Group; document it in the widget README. No secrets or team IDs committed.
After editing, run `python3 scripts/validate.py`.
