#!/usr/bin/env python3
"""Stop: run repo validation; if it fails, send the agent back to fix it (exit 2)."""
import json, subprocess, sys
from pathlib import Path
if json.load(sys.stdin).get("stop_hook_active"): sys.exit(0)  # avoid loops
r = subprocess.run([sys.executable, str(Path(__file__).parent.parent / "validate.py")], capture_output=True, text=True)
if r.returncode:
    print(r.stderr, file=sys.stderr)
    sys.exit(2)
