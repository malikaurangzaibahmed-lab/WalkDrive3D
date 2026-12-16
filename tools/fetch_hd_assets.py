#!/usr/bin/env python3
"""Downloads free CC0 2K PBR textures from Poly Haven into assets/textures/."""
import os, urllib.request, json

ASSETS = {
    "asphalt_02": "https://api.polyhaven.com/files/asphalt_02",
    "concrete_floor_worn_001": "https://api.polyhaven.com/files/concrete_floor_worn_001",
}
OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "assets", "textures")
os.makedirs(OUT_DIR, exist_ok=True)
HEADERS = {"User-Agent": "Mozilla/5.0 (compatible; WalkDrive3D-AssetFetcher/1.0)"}

for name, url in ASSETS.items():
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=20) as resp:
        data = json.loads(resp.read().decode())
    for map_name in ("Diffuse", "nor_gl", "Rough"):
        info = data.get(map_name, {}).get("2k", {}).get("png")
        if not info:
            continue
        dest = os.path.join(OUT_DIR, f"{name}_{map_name}.png")
        print(f"Downloading {dest}...")
        urllib.request.urlretrieve(info["url"], dest)
print("Done! Drop your rigged character/car .glb files into assets/models/.")
