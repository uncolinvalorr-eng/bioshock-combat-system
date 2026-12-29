"""Builds a weapon, bakes its Roblox maps, and exports it.

blender -b --factory-startup -P build.py -- <Revolver|MachineGun|Wrench> <output folder> [draft]
draft skips the bake and only renders the shape.
"""
import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shapes
import weapons

name, folder = sys.argv[sys.argv.index("--") + 1 :][:2]
draft = "draft" in sys.argv
SIZE = 1024
os.makedirs(folder, exist_ok=True)
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete()
scene = bpy.context.scene
scene.render.engine = "CYCLES"
# Uses the graphics card when there is one.
cycles = bpy.context.preferences.addons["cycles"].preferences
for kind in ("OPTIX", "CUDA"):
    try:
        cycles.compute_device_type = kind
        cycles.get_devices()
    except TypeError:
        continue
    cards = [d for d in cycles.devices if d.type == kind]
    if cards:
        for d in cycles.devices:
            d.use = d.type == kind
        scene.cycles.device = "GPU"
        print("CHECK device", cards[0].name, kind)
        break
info = weapons.ALL[name]()


def only(o):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o


part_names = sorted({o["part"] for o in shapes.pieces})
for o in shapes.pieces:
    only(o)
    for m in list(o.modifiers):
        bpy.ops.object.modifier_apply(modifier=m.name)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0004)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=0.0002)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    loose = sum(not e.is_manifold for e in bm.edges)
    if loose or bm.calc_volume() <= 0:
        print("CHECK", o.name, "open edges", loose, "volume", round(bm.calc_volume(), 5))
    bm.to_mesh(o.data)
    bm.free()
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(o["smooth"]))
    layer = o.data.attributes.new("part", "INT", "FACE")
    layer.data.foreach_set("value", [part_names.index(o["part"])] * len(o.data.polygons))
print("CHECK z-fighting", shapes.z_fights(shapes.pieces))

bpy.ops.object.select_all(action="DESELECT")
for o in shapes.pieces:
    o.select_set(True)
bpy.context.view_layer.objects.active = shapes.pieces[0]
bpy.ops.object.join()
whole = bpy.context.view_layer.objects.active
whole.name = name
whole.data.calc_loop_triangles()
print("CHECK triangles", len(whole.data.loop_triangles), "size", [round(v, 2) for v in whole.dimensions])


def render(path, direction, zoom=1.08, samples=48, width=1100, height=600):
    low = Vector([min(v.co[i] for v in whole.data.vertices) for i in range(3)])
    high = Vector([max(v.co[i] for v in whole.data.vertices) for i in range(3)])
    middle = (low + high) / 2
    camera = bpy.data.objects.get("Camera") or bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    if not camera.users_collection:
        scene.collection.objects.link(camera)
        for spot, power, size, color in (((3, 1, 3.5), 130, 2, (1, 0.93, 0.83)), ((2.5, -3, 0.5), 45, 2, (0.6, 0.8, 1)), ((-3, 2, 2), 120, 1.5, (0.75, 0.9, 1))):
            light = bpy.data.objects.new("Light", bpy.data.lights.new("Light", "AREA"))
            light.data.energy, light.data.size, light.data.color = power, size, color
            light.location = Vector(spot) + middle
            light.rotation_euler = (-Vector(spot)).to_track_quat("-Z", "Y").to_euler()
            scene.collection.objects.link(light)
        world = bpy.data.worlds.new("World")
        world.use_nodes = True
        world.node_tree.nodes["Background"].inputs[0].default_value = (0.22, 0.24, 0.26, 1)
        scene.world = world
    camera.data.type = "ORTHO"
    d = Vector(direction).normalized()
    camera.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
    side = camera.rotation_euler.to_matrix() @ Vector((1, 0, 0))
    up = camera.rotation_euler.to_matrix() @ Vector((0, 1, 0))
    corners = [v.co - middle for v in whole.data.vertices]
    wide = 2 * max(abs(c.dot(side)) for c in corners)
    tall = 2 * max(abs(c.dot(up)) for c in corners)
    camera.data.ortho_scale = max(wide, tall * width / height) * zoom
    camera.location = middle + d * 6
    scene.camera = camera
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    scene.render.resolution_x, scene.render.resolution_y = width, height
    scene.render.filepath = path
    scene.render.image_settings.file_format = "JPEG"
    bpy.ops.render.render(write_still=True)


if draft:
    render(os.path.join(folder, f"{name}_side.jpg"), (1, 0, 0), samples=20)
    render(os.path.join(folder, f"{name}_angle.jpg"), (0.8, -0.75, 0.5), samples=20)
    sys.exit()

only(whole)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004, area_weight=0.3)
bpy.ops.object.mode_set(mode="OBJECT")

maps = {}
scene.cycles.use_denoising = False
for map_name, socket in (("color", "Base Color"), ("roughness", "Roughness"), ("metalness", "Metallic"), ("normal", None)):
    image = bpy.data.images.new(f"{name}_{map_name}", SIZE, SIZE, alpha=False)
    if map_name != "color":
        image.colorspace_settings.name = "Non-Color"
    undo = []
    for slot in whole.material_slots:
        tree = slot.material.node_tree
        target = tree.nodes.new("ShaderNodeTexImage")
        target.image = image
        tree.nodes.active = target
        out = next(n for n in tree.nodes if n.type == "OUTPUT_MATERIAL" and n.is_active_output)
        old = out.inputs["Surface"].links[0].from_socket
        extra = [target]
        if socket:
            # Sends the value out as light, so it is copied exactly.
            source = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED").inputs[socket]
            emission = tree.nodes.new("ShaderNodeEmission")
            extra.append(emission)
            if source.is_linked:
                tree.links.new(source.links[0].from_socket, emission.inputs["Color"])
            else:
                v = source.default_value
                emission.inputs["Color"].default_value = v if socket == "Base Color" else (v, v, v, 1)
            tree.links.new(emission.outputs[0], out.inputs["Surface"])
        undo.append((tree, extra, old, out))
    scene.cycles.samples = 24 if socket in (None, "Base Color") else 12
    bpy.ops.object.bake(type="EMIT" if socket else "NORMAL", margin=8)
    image.filepath_raw = os.path.join(folder, f"{name}_{map_name}.png")
    image.file_format = "PNG"
    image.save()
    maps[map_name] = image
    for tree, extra, old, out in undo:
        tree.links.new(old, out.inputs["Surface"])
        for n in extra:
            tree.nodes.remove(n)

baked = bpy.data.materials.new(name)
baked.use_nodes = True
tree = baked.node_tree
shader = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
for map_name, socket in (("color", "Base Color"), ("roughness", "Roughness"), ("metalness", "Metallic"), ("normal", "Normal")):
    texture = tree.nodes.new("ShaderNodeTexImage")
    texture.image = maps[map_name]
    result = texture.outputs["Color"]
    if map_name == "normal":
        convert = tree.nodes.new("ShaderNodeNormalMap")
        tree.links.new(result, convert.inputs["Color"])
        result = convert.outputs[0]
    tree.links.new(result, shader.inputs[socket])
whole.data.materials.clear()
whole.data.materials.append(baked)
whole.data.polygons.foreach_set("material_index", [0] * len(whole.data.polygons))
render(os.path.join(folder, f"{name}_side.jpg"), (1, 0, 0))
render(os.path.join(folder, f"{name}_angle.jpg"), (0.8, -0.75, 0.5))

# Each moving part becomes its own mesh around its pivot, and they all share the maps.
exported = []
for index, part in enumerate(part_names):
    o = whole.copy()
    o.data = whole.data.copy()
    o.name = o.data.name = part
    scene.collection.objects.link(o)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    layer = bm.faces.layers.int["part"]
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f[layer] != index], context="FACES")
    pivot = Vector(info["pivots"].get(part, (0, 0, 0)))
    bmesh.ops.translate(bm, verts=bm.verts, vec=-pivot)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.to_mesh(o.data)
    print("CHECK part", part, "triangles", len(bm.faces))
    bm.free()
    o.location = pivot
    exported.append(o)
bpy.data.objects.remove(whole)
bpy.ops.object.select_all(action="DESELECT")
for o in exported:
    o.select_set(True)
bpy.context.view_layer.objects.active = exported[0]
bpy.ops.export_scene.fbx(
    filepath=os.path.join(folder, f"{name}.fbx"), use_selection=True, object_types={"MESH"},
    apply_scale_options="FBX_SCALE_UNITS", path_mode="COPY", embed_textures=True,
    add_leaf_bones=False, bake_anim=False, mesh_smooth_type="FACE",
)
# Roblox's axes: right, up, and backward.
roblox = {k: {n: [round(p[0], 4), round(p[2], 4), round(-p[1], 4)] for n, p in info[k].items()} for k in info}
with open(os.path.join(folder, f"{name}.json"), "w") as file:
    json.dump(roblox, file, indent=1)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(folder, f"{name}.blend"), compress=True)
print("CHECK done")
