---
description: Scaffold and implement a new widget
argument-hint: <kebab-name> <what it should show>
---
Create a new widget from: $ARGUMENTS

Follow AGENTS.md: run `python3 scripts/widgets.py new <name> "<description>"`, then implement
`widgets/<name>/ios/<Pascal>Widget.swift`, update `widget.yml` and README, and run `make project`
if xcodegen is available. Report what you could not build or verify.
