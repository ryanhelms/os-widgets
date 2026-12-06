#!/usr/bin/env python3
"""SessionStart: show current widgets and the workflow as context."""
import subprocess, sys
from pathlib import Path
out = subprocess.run([sys.executable, str(Path(__file__).parent.parent / "widgets.py"), "list"], capture_output=True, text=True).stdout.split()
print("os-widgets: existing widgets: " + (", ".join(out) or "none") +
      ". New widget workflow: use skills new-widget -> widget-plan -> widget-build -> widget-review. See AGENTS.md.")
