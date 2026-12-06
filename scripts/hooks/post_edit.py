#!/usr/bin/env python3
"""PostToolUse (Edit|Write): keep the generated bundle in sync after widget edits."""
import json, subprocess, sys
from pathlib import Path
p = (json.load(sys.stdin).get("tool_input") or {}).get("file_path", "")
if "/widgets/" in p:
    subprocess.run([sys.executable, str(Path(__file__).parent.parent / "widgets.py"), "sync"], check=False)
