"""Build the project GLB from Mint's CC0 man-in-business-suit.glb with Blender bpy.
Run at the project root. Pass the downloaded GLB path as the first argument.
"""
import sys
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(Path(sys.argv[1]).resolve()))
body = next(o for o in bpy.context.scene.objects if o.type == "MESH")
body.name = "EliasTailoring"
mesh = body.data
low = min(v.co.z for v in mesh.vertices)
scale = 1.82 / body.dimensions.z
bm = bmesh.new()
bm.from_mesh(mesh)
for v in bm.verts:
    v.co.z -= low
    v.co *= scale


def cut(plane, normal, **kwargs):
    return bmesh.ops.bisect_plane(bm, geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                                  plane_co=plane, plane_no=normal, dist=0.00001, **kwargs)


# Preserve the side with the free hand. Slice through the armpit, never through
# the shoulder joint. Cap the inside seam with charcoal cloth on both sides.
cut((0,0,0), (1,0,0), clear_inner=True)
bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=0.00008)
cut((0,0,1.395), (0,0,1))
seam = cut((0.199,0,0), (1,0,0))
edges = [e for e in seam["geom_cut"] if isinstance(e,bmesh.types.BMEdge)
         and max(v.co.z for v in e.verts) <= 1.39501 and min(v.co.z for v in e.verts)>0.675]
bmesh.ops.split_edges(bm, edges=edges)
cloth = bpy.data.materials.new("Underarm")
cloth.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=(0.017,0.019,0.024,1)
cloth.roughness = 0.8
mesh.materials.append(cloth)
for v in bm.verts:
    if abs(v.co.x-0.199)<0.0001 and 0.675 < v.co.z < 1.395:
        outer = sum(e.other_vert(v).co.x-0.199 for e in v.link_edges) > 0
        v.co.x += (0.007 if outer else -0.007)*min(1,(1.395-v.co.z)*12)
# Close each side of the cut separately. A single fill would weld the moving
# sleeve back to the ribcage with long triangles at the armpit.
caps = []
for side in [-1,1]:
    edges = {e for e in bm.edges if e.is_boundary and all(
        abs(v.co.x-0.199)<0.0071 and side*(v.co.x-0.199)>=0 and 0.675<v.co.z<=1.396 for v in e.verts)}
    while edges:
        ends = [v for e in edges for v in e.verts if sum(k in edges for k in v.link_edges)==1]
        path = [ends[0] if ends else next(iter(edges)).verts[0]]
        while True:
            edge = next((e for e in path[-1].link_edges if e in edges), None)
            if edge is None:
                break
            edges.remove(edge)
            nxt = edge.other_vert(path[-1])
            if nxt in path:
                break
            path.append(nxt)
        if len(path)>2:
            f = bm.faces.new(path)
            f.material_index=1
            caps.append(f)
bmesh.ops.triangulate(bm, faces=caps)
for v in bm.verts:
    x,y,z = v.co
    if x>0.199 and 0.675<z<1.42:
        v.co.x += min(0.026, (1.42-z)*0.12)
        v.co.y += max(0,1.18-z)*0.13
    if z<0.76:
        v.co.y -= min(1,(0.76-z)*2)*0.036
    if z>1.535:
        v.co.x *= 1.025
bmesh.ops.mirror(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),axis='X',merge_dist=0.0001)
bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
for f in bm.faces:
    f.smooth = True
bm.to_mesh(mesh)
bm.free()
if mesh.has_custom_normals:
    bpy.context.view_layer.objects.active = body
    bpy.ops.mesh.customdata_custom_splitnormals_clear()
mesh.update()
# Tag hair, skin and cloth in rest space so shading does not swim during a stride.
colors = mesh.color_attributes.new(name="COLOR_0", type="FLOAT_COLOR",domain="POINT")
for v in mesh.vertices:
    x,y,z = v.co
    hair = min(1,max(0,(z-1.735+0.45*y)*47)) if y<0.01 else min(1,max(0,(z-1.735+y*1.34)*36))
    colors.data[v.index].color = (hair,float(z>1.55),float(1.24<z<1.395 and x< -0.065 and y< -0.025),1)
# Store facial coordinates in rest space, independent of breathing or gait.
features = mesh.uv_layers.new(name="Features")
for loop in mesh.loops:
    x,y,z = mesh.vertices[loop.vertex_index].co
    features.data[loop.index].uv = (x+0.5, 1-(z-1.5) if y < -0.024 else 1+(z+0.5))
mesh.uv_layers.active_index=0
print("model",body.dimensions,len(mesh.vertices),len(mesh.polygons))
# Parallel rest axes keep local rotational deltas independent of the importer.
# In Blender, +Z is up and -Y is forward. The glTF conversion maps these to +Y,+Z.
rig = bpy.data.armatures.new("Venn")
arm = bpy.data.objects.new("Venn",rig)
bpy.context.collection.objects.link(arm)
bpy.context.view_layer.objects.active = arm
arm.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")


def bone(name, xyz, parent=None):
    b = rig.edit_bones.new(name)
    b.head = xyz
    b.tail = Vector(xyz)+Vector((0,0,0.09))
    if parent:
        b.parent = rig.edit_bones[parent]


bone("Hips",(0,0.027,0.939))
bone("Spine",(0,0.02,1.104),"Hips")
bone("Chest",(0,0.016,1.312),"Spine")
bone("Neck",(0,0.012,1.51),"Chest")
bone("Head",(0,0,1.619),"Neck")
for side, sign in [("L",1),("R",-1)]:
    bone("Thigh"+side,(0.099*sign,0.027,0.926),"Hips")
    bone("Shin"+side,(0.102*sign,0.025,0.512),"Thigh"+side)
    bone("Foot"+side,(0.105*sign,0.03,0.098),"Shin"+side)
    bone("Arm"+side,(0.219*sign,0.042,1.437),"Chest")
    bone("Forearm"+side,(0.261*sign,0.032,1.134),"Arm"+side)
    bone("Hand"+side,(0.267*sign,-0.036,0.884),"Forearm"+side)
bpy.ops.object.mode_set(mode="OBJECT")
groups = {b.name:body.vertex_groups.new(name=b.name) for b in rig.bones}


def ramp(z, center, width):
    t = max(0,min(1,(z-center)/width+0.5))
    return t*t*(3-2*t)


def weights(v, chain, alpha=1):
    rem = alpha
    for name, amount in chain:
        if amount*rem > 0.00001:
            groups[name].add([v.index],amount*rem,"REPLACE")
        rem *= (1-amount)


for v in mesh.vertices:
    x,y,z = v.co
    side = "L" if x>0 else "R"
    arm_weight = ramp(abs(x),0.195,0.115)*(1-ramp(z,1.46,0.135)) if z>1.394 else float(abs(x)>0.203 and z>0.675)
    if arm_weight:
        weights(v,[("Hand"+side,1-ramp(z,0.886,0.085)),("Forearm"+side,1-ramp(z,1.133,0.15)),
                   ("Arm"+side,1)],arm_weight)
    leg = (1-ramp(z,0.82,0.17))*(1-arm_weight)
    if leg:
        weights(v,[("Foot"+side,1-ramp(z,0.126,0.072)),("Shin"+side,1-ramp(z,0.516,0.152)),
                   ("Thigh"+side,1)],leg)
    weights(v,[("Head",ramp(z,1.59,0.116)),("Neck",ramp(z,1.544,0.1)),("Chest",ramp(z,1.272,0.21)),
               ("Spine",ramp(z,1.09,0.27)),("Hips",1)],1-arm_weight-leg)
mod = body.modifiers.new("Skin","ARMATURE")
mod.object = arm
body.parent = arm
# A short swept cut follows the imported scalp, with irregular tapered locks.
# Sample the original mesh along rays so the roots stay below the surface.
def hair():
    from mathutils.bvhtree import BVHTree
    import random
    import math
    rng = random.Random(1842)
    tree = BVHTree.FromPolygons([v.co for v in mesh.vertices],[p.vertices[:] for p in mesh.polygons])
    center = Vector((0,0,1.705))
    points, faces, shades = [], [], []
    for k in range(820):
        angle = rng.uniform(-math.pi,math.pi)
        back = math.cos(angle)
        minimum = 0.135 - 0.37*back
        theta = rng.uniform(minimum,1.45)
        lock = rng.uniform(0.25,0.62)
        width = rng.uniform(0.0019,0.0059)
        volume = rng.uniform(0.005,0.019) * (0.8+0.34*math.sin(theta))
        lean = rng.uniform(-0.19,0.19)
        shade = rng.randrange(3)
        prev = None
        for j in range(7):
            s = j/6
            a = angle + s*lean
            t = theta+s*lock*(1 if back < 0 else -1)
            direction = Vector((math.sin(a)*math.cos(t),math.cos(a)*math.cos(t),math.sin(t)))
            hit,_,_,_ = tree.ray_cast(center+direction*0.23,-direction,0.208)
            if hit is None:
                break
            delta = Vector((math.cos(a),-math.sin(a),0))
            arch = math.sin(math.pi*s*0.91)
            pos = hit + direction*(volume*arch-0.0019+s*0.006)
            if pos.z < 1.615:
                break
            off = len(points)
            half = width*(1.0-s*0.97)
            points.extend([pos-delta*half,pos+direction*half*0.6,pos+delta*half])
            if prev is not None:
                faces.extend([(prev,prev+1,off+1,off),(prev+1,prev+2,off+2,off+1)])
                shades.extend([shade,shade])
            prev = off
    hair_mesh = bpy.data.meshes.new("Hair")
    hair_mesh.from_pydata(points,[],faces)
    hair_mesh.update()
    for i in range(3):
        dye = bpy.data.materials.new("Charcoal_%d"%i)
        shader = dye.node_tree.nodes.get("Principled BSDF")
        factor = [0.81,1.22,1.72][i]
        shader.inputs["Base Color"].default_value=(0.021*factor,0.011*factor,0.008*factor,1)
        shader.inputs["Roughness"].default_value=0.66
        hair_mesh.materials.append(dye)
    for f,shade in zip(hair_mesh.polygons, shades):
        f.use_smooth=True
        f.material_index=shade
    obj = bpy.data.objects.new("Hair",hair_mesh)
    bpy.context.collection.objects.link(obj)
    group = obj.vertex_groups.new(name="Head")
    group.add(list(range(len(points))),1.0,"REPLACE")
    obj.modifiers.new("Skin","ARMATURE").object=arm
    obj.parent=arm


hair()

bpy.ops.export_scene.gltf(filepath=str(Path("assets/characters/elias.glb").resolve()),
                          export_format="GLB",export_vertex_color="ACTIVE",export_animations=False,export_image_format="AUTO")
