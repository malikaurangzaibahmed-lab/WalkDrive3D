import bpy, pathlib
root=pathlib.Path(__file__).resolve().parents[1]
source=root/"Assets"/"_Project"/"Art"/"SourceGLB"
target=root/"Assets"/"_Project"/"Art"/"ImportedFBX"
target.mkdir(parents=True,exist_ok=True)
for glb in sorted(source.rglob("*.glb")):
 rel=glb.relative_to(source).with_suffix(".fbx")
 out=target/rel; out.parent.mkdir(parents=True,exist_ok=True)
 bpy.ops.wm.read_factory_settings(use_empty=True)
 bpy.ops.import_scene.gltf(filepath=str(glb))
 bpy.ops.export_scene.fbx(filepath=str(out),use_selection=False,apply_unit_scale=True,
  apply_scale_options="FBX_SCALE_ALL",object_types={"MESH","ARMATURE","EMPTY"},
  path_mode="COPY",embed_textures=True,add_leaf_bones=False,use_mesh_modifiers=True)
 print("[GLB->FBX]",rel)
print("[GLB->FBX] complete")
