#!/usr/bin/env python3
"""Lightweight source/resource validation; Godot performs the authoritative parse/export."""
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
errors = []
scene_path = ROOT / "scenes/MainWorld.tscn"
scene = scene_path.read_text(encoding="utf-8")
match = re.search(r"load_steps=(\d+)", scene)
expected = scene.count("[ext_resource") + scene.count("[sub_resource") + 1
if not match or int(match.group(1)) != expected:
    errors.append(f"MainWorld.tscn: load_steps must be {expected}")
for resource in re.findall(r'path="res://([^"]+)"', scene):
    if not (ROOT / resource).is_file():
        errors.append(f"Missing scene resource: {resource}")
for script in ROOT.rglob("*.gd"):
    source = script.read_text(encoding="utf-8")
    if "\r" in source:
        errors.append(f"Unexpected CR line endings: {script.relative_to(ROOT)}")
icon = ROOT / "assets/icons/walkdrive.svg"
try:
    ET.parse(icon)
except Exception as exc:
    errors.append(f"Invalid SVG icon: {exc}")
project = (ROOT / "project.godot").read_text(encoding="utf-8")
if 'run/main_scene="res://scenes/MainWorld.tscn"' not in project:
    errors.append("Main scene setting is missing or incorrect")
if errors:
    print("VALIDATION FAILED")
    print("\n".join(f"- {e}" for e in errors))
    sys.exit(1)
print("Source/resource checks passed. Run Godot import/export for engine-level validation.")
