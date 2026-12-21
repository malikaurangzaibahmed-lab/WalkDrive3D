#!/usr/bin/env python3
"""Fetch selected Kenney CC0 models and Poly Haven CC0 desert materials for Unity."""
import json, os, re, shutil, subprocess, urllib.request
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
CATALOG = "https://raw.githubusercontent.com/Hidencod/tge-assets/main/catalog.json"
BASE = "https://raw.githubusercontent.com/Hidencod/tge-assets/main/"
UA = "DesertHorizonCloudFactory/2.0 (https://github.com/malikaurangzaibahmed-lab/WalkDrive3D; Unity Android game assets)"
PACK_RULES = {
 "car-kit": re.compile(r"^(car|truck|van|ambulance|firetruck|garbage truck)", re.I),
 "nature-kit": re.compile(r"^(cactus|rock large|rock tall|rock small[a-f]|plant bush|grass large|tree palm|tree palmtall|tree palmshort)", re.I),
 "city-kit-roads": re.compile(r"^(road straight$|road bend$|road curve$|road end$|road sign (stop|street|warning)$)", re.I),
 "city-kit-suburban": re.compile(r"^(building type [a-f]$|tree large$|tree small$)", re.I)
}
DEST = ROOT / "Assets/_Project/Art/SourceGLB"
def request(url):
 req=urllib.request.Request(url,headers={"User-Agent":UA})
 with urllib.request.urlopen(req,timeout=90) as r: return r.read()
def fetch_kenney(stats):
 catalog=json.loads(request(CATALOG)); count=0
 for pack_id,pattern in PACK_RULES.items():
  pack=next((p for p in catalog["packs"] if p["id"]==pack_id),None)
  if not pack or pack.get("license")!="CC0-1.0": raise RuntimeError("Kenney CC0 pack missing/license changed: "+pack_id)
  for model in pack["models"]:
   if not pattern.search(model["name"]): continue
   rel=model["file"]; target=DEST/pack_id/Path(rel).name; target.parent.mkdir(parents=True,exist_ok=True)
   data=request(BASE+rel)
   if len(data)<500: raise RuntimeError("Invalid model download: "+rel)
   target.write_bytes(data); count+=1
  print("[Kenney CC0] "+pack["name"]+" selected")
 if count<10: raise RuntimeError("Kenney fetch returned too few models: "+str(count))
 stats["Kenney CC0 GLB models"]=count
def fetch_polyhaven(stats):
 count=0
 for asset_id in ["sand_01","dry_ground_01","asphalt_02"]:
  files=json.loads(request("https://api.polyhaven.com/files/"+asset_id))
  for kind in ["Diffuse","nor_gl","Rough"]:
   formats=files.get(kind,{}).get("1k",{})
   entry=formats.get("jpg") or formats.get("png")
   if not entry or not entry.get("url"): continue
   ext="jpg" if formats.get("jpg") else "png"
   out=ROOT/"Assets/_Project/Art/PolyHaven"/asset_id/(kind+"_1k."+ext)
   out.parent.mkdir(parents=True,exist_ok=True); out.write_bytes(request(entry["url"])); count+=1
 stats["Poly Haven CC0 texture maps"]=count
 if count==0: raise RuntimeError("Poly Haven returned no texture maps")
def convert_glb(stats):
 source=ROOT/"Assets/_Project/Art/SourceGLB"
 model_count=sum(1 for _ in source.rglob("*.glb")) if source.exists() else 0
 if model_count==0:
  if stats.get("Kenney CC0 GLB models",0)>0: raise RuntimeError("Fetched assets are missing from SourceGLB")
  print("[factory] No cached GLB models; conversion skipped because asset fetching was disabled")
  return
 script=ROOT/"Tools/convert_glb_to_fbx.py"
 if not shutil.which("blender"): raise RuntimeError("Blender is required for GLB conversion")
 subprocess.run(["blender","--background","--python",str(script)],check=True)
 out=ROOT/"Assets/_Project/Art/ImportedFBX"
 count=sum(1 for _ in out.rglob("*.fbx")) if out.exists() else 0
 if count<10: raise RuntimeError("Too few FBX models converted: "+str(count))
 stats["Unity-ready FBX models"]=count
def main():
 import argparse
 ap=argparse.ArgumentParser(); ap.add_argument("--skip-fetch",action="store_true")
 ap.add_argument("--mixamo-url",default=""); ap.add_argument("--extra-zip-url",default="")
 args=ap.parse_args(); stats={}
 if not args.skip_fetch:
  fetch_kenney(stats)
  try: fetch_polyhaven(stats)
  except Exception as exc: print("[Poly Haven] Optional texture fetch warning: "+str(exc))
 convert_glb(stats)
 lines=["## Desert Horizon Cloud Asset Factory",""]+["- **"+k+":** "+str(v) for k,v in stats.items()]
 lines+=["","Kenney model assets are CC0-1.0. Poly Haven textures are CC0; the live API requires a Powered by Poly Haven credit in the shipped game."]
 summary=os.environ.get("GITHUB_STEP_SUMMARY")
 if summary:
  with open(summary,"a",encoding="utf-8") as f: f.write("\n".join(lines)+"\n")
 print("\n".join(lines))
if __name__=="__main__": main()
