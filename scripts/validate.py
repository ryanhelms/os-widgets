#!/usr/bin/env python3
"""Repo checks shared by hooks, git pre-commit, CI, and `make check`. Exit 1 on problems."""
import re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
import widgets as w  # noqa: E402

problems = []
def bad(msg): problems.append(msg)

for d in sorted(p for p in w.WIDGETS.iterdir() if p.is_dir()):
    n = d.name
    if not re.fullmatch(r"[a-z][a-z0-9]*(-[a-z0-9]+)*", n): bad(f"{n}: name must be kebab-case")
    for f in ("widget.yml", "README.md"):
        if not (d / f).exists(): bad(f"{n}: missing {f}")
    y = (d / "widget.yml")
    if y.exists():
        t = y.read_text()
        for key in ("name", "description", "platforms", "families", "status"):
            if not re.search(rf"^{key}:", t, re.M): bad(f"{n}: widget.yml missing '{key}'")
        if not re.search(r"^status:\s*(draft|stable)\b", t, re.M): bad(f"{n}: status must be draft|stable")
        if re.search(r"^platforms:.*macos", t, re.M) and not list((d / "macos").glob("*Widget.swift")):
            bad(f"{n}: platforms lists macos but macos/*Widget.swift is missing")
    sw = d / "macos" / f"{w.pascal(n)}Widget.swift"
    if (d / "macos").is_dir():
        if not sw.exists(): bad(f"{n}: expected macos/{sw.name}")
        elif f"struct {w.pascal(n)}Widget: Widget" not in sw.read_text(): bad(f"{n}: {sw.name} must declare struct {w.pascal(n)}Widget: Widget")

expected = "\n".join(f"        {w.pascal(n)}Widget()" for n in w.names())
if expected not in w.BUNDLE.read_text(): bad("WidgetBundle.swift out of date: run `make sync`")

if re.search(r'DEVELOPMENT_TEAM:\s*"?[A-Z0-9]{10}', (ROOT / "project.yml").read_text()):
    bad("project.yml contains a real DEVELOPMENT_TEAM; keep it empty in the public repo")

for line in problems: print("✗", line, file=sys.stderr)
if not problems: print(f"✓ {len(w.names())} widget(s) OK")
sys.exit(1 if problems else 0)
