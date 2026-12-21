#!/usr/bin/env python3
"""Cloud-only CC0 asset fetcher for Desert Horizon. Run from the Unity project root."""
import argparse, json, os, shutil, subprocess, tempfile, urllib.request, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "Tools" / "cloud_asset_manifest.json"
UA = "DesertHorizonCloudFactory/1.1 (+https://github.com/malikaurangzaibahmed-lab/WalkDrive3D)"

def download(url, dst):
    dst.parent.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=120) as r, dst.open("wb") as f:
        shutil.copyfileobj(r, f)
    if not dst.exists() or dst.stat().st_size == 0:
        raise RuntimeError("empty download: " + url)

def json_url(url):
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=45) as r:
        return json.load(r)

def clone_pack(pack, stats):
    with tempfile.TemporaryDirectory() as td:
        result = subprocess.run(["git", "clone", "--depth", "1", pack["repo"], td], text=True, capture_output=True)
        if result.returncode:
            raise RuntimeError(pack["name"] + " clone failed: " + result.stderr[-1200:])
        dest = ROOT / pack["destination"]
        dest.mkdir(parents=True, exist_ok=True)
        copied = 0
        for src in Path(td).rglob("*"):
            if not src.is_file() or ".git" in src.parts:
                continue
            if src.suffix.lower() not in {".fbx", ".obj", ".mtl", ".gltf", ".glb", ".png", ".jpg", ".jpeg", ".tga", ".wav", ".ogg", ".mp3"}:
                continue
            rel = src.relative_to(td)
            out = dest / rel
            out.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, out)
            copied += 1
        if copied == 0:
            raise RuntimeError(pack["name"] + " contained no supported asset files")
        stats[pack["name"]] = copied
        print("[factory] " + pack["name"] + ": copied " + str(copied) + " files")

def fetch_polyhaven(cfg, stats):
    base = cfg["api"].rstrip("/")
    root = ROOT / cfg["destination"]
    count = 0
    for asset_id in cfg["textures"]:
        data = json_url(base + "/files/" + asset_id)
        for kind in ("Diffuse", "nor_gl", "Rough"):
            variants = data.get(kind, {}).get("1k", {})
            entry = variants.get("jpg") or variants.get("png")
            if entry and entry.get("url"):
                ext = "jpg" if variants.get("jpg") else "png"
                download(entry["url"], root / "Textures" / asset_id / (asset_id + "_" + kind + "_1k." + ext))
                count += 1
    for asset_id in cfg["hdris"]:
        data = json_url(base + "/files/" + asset_id)
        entry = data.get("hdri", {}).get("1k", {}).get("hdr", {})
        if entry and entry.get("url"):
            download(entry["url"], root / "Skyboxes" / (asset_id + "_1k.hdr"))
            count += 1
    stats["PolyHaven files"] = count
    if count == 0:
        raise RuntimeError("Poly Haven returned no assets")
    print("[factory] Poly Haven: downloaded " + str(count) + " files")

def fetch_zip(url, dest, label):
    if not url:
        return 0
    dest = ROOT / dest
    dest.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(suffix=".zip") as tmp:
        download(url, Path(tmp.name))
        count = 0
        with zipfile.ZipFile(tmp.name) as z:
            for info in z.infolist():
                p = Path(info.filename)
                if p.is_absolute() or ".." in p.parts or info.is_dir():
                    continue
                out = (dest / p).resolve()
                if dest.resolve() not in out.parents and out != dest.resolve():
                    continue
                out.parent.mkdir(parents=True, exist_ok=True)
                with z.open(info) as src, out.open("wb") as dst_file:
                    shutil.copyfileobj(src, dst_file)
                count += 1
    print("[factory] " + label + ": extracted " + str(count) + " files")
    return count

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--skip-fetch", action="store_true")
    ap.add_argument("--mixamo-url", default="")
    ap.add_argument("--extra-zip-url", default="")
    args = ap.parse_args()
    cfg = json.loads(MANIFEST.read_text())
    stats = {}
    if not args.skip_fetch:
        for pack in cfg["git_packs"]:
            clone_pack(pack, stats)
        fetch_polyhaven(cfg["polyhaven"], stats)
        if args.mixamo_url:
            stats["Mixamo ZIP"] = fetch_zip(args.mixamo_url, "Assets/_Project/Art/Characters/CloudFetched/ViaZip", "Mixamo ZIP")
        if args.extra_zip_url:
            stats["Extra ZIP"] = fetch_zip(args.extra_zip_url, "Assets/_Project/Art/CloudFetched/Extra", "Extra ZIP")
    report = ["## Desert Horizon Cloud Asset Factory", "", "- Project root: " + ROOT.name]
    report += ["- " + name + ": **" + str(count) + " files**" for name, count in stats.items()]
    report += ["", "Downloaded assets are staged under Assets/_Project. Scene placement and gameplay integration remain separate Unity work."]
    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as f:
            f.write("\n".join(report) + "\n")
    print("\n".join(report))

if __name__ == "__main__":
    main()
