---
name: widget-review
description: Review a widget against repo conventions and WidgetKit best practices before finishing. Use after building or changing a widget.
---
Check and report pass/fail with fixes:
1. `python3 scripts/validate.py` passes; bundle in sync.
2. Declared `families` in widget.yml == `supportedFamilies` in code; each has a preview.
3. Placeholder/snapshot work offline and instantly; timeline policy matches the plan; no excessive reloads.
4. No force-unwraps on external data; failure states render something sensible.
5. Accessibility (Dynamic Type, labels, contrast) and dark mode.
6. No secrets, team IDs, personal data, or hardcoded private URLs (repo is public).
7. README explains purpose, data source, and any setup (App Group, entitlements).
8. Build result honestly reported (built / not built and why).
