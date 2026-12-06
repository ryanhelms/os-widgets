#!/usr/bin/env python3
"""PreToolUse (Edit|Write): block edits to generated files and secrets. Exit 2 = block."""
import json, re, sys
p = (json.load(sys.stdin).get("tool_input") or {}).get("file_path", "")
if p.endswith("apps/macos/Extension/WidgetBundle.swift"):
    print("Generated file. Run `python3 scripts/widgets.py sync` (or add widgets via `scripts/widgets.py new`).", file=sys.stderr)
    sys.exit(2)
if re.search(r"(\.env|\.p12|\.mobileprovision|\.xcodeproj/)", p):
    print("Blocked: secrets/provisioning/generated project files must not be edited or committed (public repo).", file=sys.stderr)
    sys.exit(2)
