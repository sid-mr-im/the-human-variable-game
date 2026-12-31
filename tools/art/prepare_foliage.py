"""Reduce the original Poly Haven 1K glTFs to runtime geometry. Maps are bound in Godot."""
import json
from pathlib import Path
import sys
import bpy
import numpy as np
from mathutils import Quaternion

source = Path(sys.argv[1])
target = Path("assets/environments/meridian").resolve()


def build(name, game_name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    doc = json.loads((source / (name+"_1k.gltf")).read_text())
    data = (source/(name+".bin")).read_bytes()

    def read(index):
        accessor = doc["accessors"][index]
        view = doc["bufferViews"][accessor["bufferView"]]
        dtype = {5126:"<f", 5125:"<I", 5123:"<H"}[accessor["componentType"]]
        width = {"VEC3":3, "VEC2":2, "SCALAR":1}[accessor["type"]]
        return np.frombuffer(data,dtype=dtype,offset=view.get("byteOffset",0)+accessor.get("byteOffset",0),
                             count=accessor["count"]*width).reshape(-1,width)

    for i, prim in enumerate(doc["meshes"][0]["primitives"]):
        label = (["Trunk","Leaves","Twigs"] if game_name=="tree" else ["Shrub"])[i]
        p = read(prim["attributes"]["POSITION"]).copy()
        uv = read(prim["attributes"]["TEXCOORD_0"]).copy()
        faces = read(prim["indices"]).reshape(-1,3)
        if label == "Leaves":
            # The source has 44,168 disconnected 21-vertex leaves. Retain a stable
            # subset with the original position, tilt, curvature and atlas region.
            assert len(p)==44168*21
            keep = np.random.default_rng(1842).choice(44168,14300,replace=False)
            ix = [4,5,0,1,8,9,12,13]
            p = p.reshape(-1,21,3)[keep][:,ix,:]
            p += (p-p.mean(1,keepdims=True))*0.82
            p = p.reshape(-1,3)
            uv = uv.reshape(-1,21,2)[keep][:,ix,:].reshape(-1,2)
            faces = (np.array([[0,1,2],[2,1,3],[2,3,4],[4,3,5],[4,5,6],[6,5,7]])+
                     (np.arange(len(keep))*8)[:,None,None]).reshape(-1,3)
        if label=="Shrub":
            x,y,z,w = doc["nodes"][0]["rotation"]
            p = p@np.array(Quaternion((w,x,y,z)).to_matrix()).T
            p[:,1] -= p[:,1].min()
        # glTF to Blender axes.
        p = p[:,[0,2,1]]
        p[:,1] *= -1
        uv[:,1] = 1-uv[:,1]
        mesh = bpy.data.meshes.new(label)
        mesh.from_pydata(p.tolist(),[],faces.tolist())
        layer = mesh.uv_layers.new(name="UVMap")
        layer.data.foreach_set("uv",uv[faces.flatten()].astype('f').flatten())
        mesh.update()
        mesh.polygons.foreach_set("use_smooth",np.ones(len(faces),dtype=bool))
        obj = bpy.data.objects.new(label,mesh)
        bpy.context.collection.objects.link(obj)
        bpy.context.view_layer.objects.active = obj
        if label in ("Trunk","Twigs"):
            d = obj.modifiers.new("Simplify","DECIMATE")
            d.ratio = 0.42 if label=="Trunk" else 0.085
            bpy.ops.object.modifier_apply(modifier=d.name)
        print(label,len(mesh.polygons),obj.dimensions)
    bpy.ops.export_scene.gltf(filepath=str(target/(game_name+".glb")),export_format="GLB",
                              export_materials="NONE", export_animations=False)


build("island_tree_01","tree")
build("shrub_02","shrub")
