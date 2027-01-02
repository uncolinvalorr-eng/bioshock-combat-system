"""Sculpts a creature, makes its game mesh, paints its color, and renders it.

blender -b --factory-startup -P build.py -- <creature> <output folder> [draft]
draft sculpts more coarsely.
Writes <name>.json (meshes), <coloring>.png (color map), and pictures.
"""
import json
import math
import os
import sys

import bmesh
import bpy
import numpy as np
import openvdb
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import creatures

name, folder = sys.argv[sys.argv.index("--") + 1 :][:2]
STEPS = 70 if "draft" in sys.argv else 130
SIZE = 512
os.makedirs(folder, exist_ok=True)
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete()
scene = bpy.context.scene
scene.render.engine = "CYCLES"
colorings = {name: creatures.ALL[name](), **{k: f() for k, f in creatures.RECOLORS.get(name, {}).items()}}
hidden = creatures.HIDDEN.get(name, set())
main = colorings[name]


def only(*objects):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objects:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objects[-1]


def add_mesh(label, points, faces):
    mesh = bpy.data.meshes.new(label)
    mesh.from_pydata(points.tolist(), [], faces.tolist())
    o = bpy.data.objects.new(label, mesh)
    scene.collection.objects.link(o)
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bm.calc_volume() < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    mesh.shade_smooth()
    return o


lows = {}
for label, part in main.parts.items():
    field, corner, voxel = part.grid(STEPS)
    grid = openvdb.FloatGrid(1.0)
    grid.copyFromArray(field.astype(np.float32))
    points, quads = grid.convertToQuads(0.0)
    low = add_mesh(label, points * voxel + corner, quads)
    only(low)
    triangulate = low.modifiers.new("Triangulate", "TRIANGULATE")
    bpy.ops.object.modifier_apply(modifier=triangulate.name)
    shrink = low.modifiers.new("Decimate", "DECIMATE")
    shrink.ratio = min(1, part.triangles / len(low.data.polygons))
    shrink.use_symmetry, shrink.symmetry_axis = True, "X"
    bpy.ops.object.modifier_apply(modifier=shrink.name)
    bm = bmesh.new()
    bm.from_mesh(low.data)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=0.001)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    loose = sum(not e.is_manifold for e in bm.edges)
    bm.to_mesh(low.data)
    bm.free()
    low.data.shade_smooth()
    print("CHECK", name, label, "triangles", len(low.data.polygons), "open edges", loose)
    lows[label] = low

# One sheet for the whole creature, so it needs a single color map.
only(*lows.values())
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.006)
bpy.ops.object.mode_set(mode="OBJECT")



def texels(mesh):
    """Every pixel the mesh covers on the sheet, with the point of the surface it shows."""
    uv = np.array([loop.uv for loop in mesh.uv_layers.active.data]) * SIZE - 0.5
    points = np.array([v.co for v in mesh.vertices], np.float32)
    columns, rows, places = [], [], []
    for face in mesh.polygons:
        (ax, ay), (bx, by), (cx, cy) = corners = uv[list(face.loop_indices)]
        area = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
        if abs(area) < 1e-9:
            continue
        low, high = np.floor(corners.min(0)).astype(int), np.ceil(corners.max(0)).astype(int)
        x, y = (g.ravel() for g in np.meshgrid(np.arange(low[0], high[0] + 1), np.arange(low[1], high[1] + 1)))
        v = ((x - ax) * (cy - ay) - (cx - ax) * (y - ay)) / area
        w = ((bx - ax) * (y - ay) - (x - ax) * (by - ay)) / area
        # A little past the edge, so the smallest faces still get a pixel.
        edge = min(0.5, 1.0 / math.sqrt(abs(area)))
        inside = (v >= -edge) & (w >= -edge) & (v + w <= 1 + edge) & (x >= 0) & (y >= 0) & (x < SIZE) & (y < SIZE)
        v, w = np.clip(v[inside], 0, 1)[:, None], np.clip(w[inside], 0, 1)[:, None]
        a, b, c = points[list(face.vertices)]
        columns.append(x[inside])
        rows.append(y[inside])
        places.append(a + v * (b - a) + w * (c - a))
    return np.concatenate(rows), np.concatenate(columns), np.concatenate(places).astype(np.float32)


def slope(part, p, step=0.01):
    d = [part.field(p + offset) - part.field(p - offset) for offset in np.eye(3, dtype=np.float32) * step]
    g = np.stack(d, 1)
    return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)


def spread(pixels, filled, steps=8):
    """Grows the colors past the edges of each island, so they never fade to black."""
    for _ in range(steps):
        total, count = np.zeros_like(pixels), np.zeros(filled.shape)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            near = np.roll(filled, (dy, dx), (0, 1))
            total += np.roll(pixels, (dy, dx), (0, 1)) * near[..., None]
            count += near
        grow = ~filled & (count > 0)
        pixels[grow] = total[grow] / count[grow][:, None]
        filled |= grow


covered = {label: texels(lows[label].data) for label in main.parts}
images = {}
for coloring, creature in colorings.items():
    pixels, filled = np.zeros((SIZE, SIZE, 3)), np.zeros((SIZE, SIZE), bool)
    skip = hidden if coloring == name else set()
    for label, (rows, columns, points) in covered.items():
        part = creature.parts[label]
        # The game mesh cuts corners, so step back onto the sculpt first.
        for _ in range(3):
            points = points - slope(part, points) * part.field(points)[:, None]
        pixels[rows, columns] = creature.shade(label, points, slope(part, points), skip - {label})
        filled[rows, columns] = True
    spread(pixels, filled)
    image = images[coloring] = bpy.data.images.new(coloring, SIZE, SIZE)
    image.pixels.foreach_set(np.dstack((pixels, np.ones((SIZE, SIZE)))).astype(np.float32).ravel())
    image.filepath_raw = os.path.join(folder, coloring + ".png")
    image.file_format = "PNG"
    image.save()

data = {"Name": name, "Parts": {}}
for label, part in main.parts.items():
    mesh = lows[label].data
    uv = mesh.uv_layers.active.data
    points = np.array([v.co for v in mesh.vertices])
    mid = (points.min(0) + points.max(0)) / 2
    data["Parts"][label] = {
        "Pivot": part.pivot.tolist(),
        # Roblox centers a mesh on its bounding box, so this puts it back.
        "Mid": (mid - part.pivot).tolist(),
        "Size": (points.max(0) - points.min(0)).tolist(),
        "Places": part.places or [[label, 0]],
        "Hidden": label in hidden,
        "Vertices": np.round(points - mid, 4).tolist(),
        "Normals": [[round(c, 3) for c in n.vector] for n in mesh.corner_normals],
        "Triangles": [list(p.vertices) for p in mesh.polygons],
        "UVs": [[round(c, 5) for c in loop.uv] for loop in uv],
    }
with open(os.path.join(folder, name + ".json"), "w") as f:
    json.dump(data, f)

# Put the whole creature together, then look for flicker and take pictures.
placed = []
for label, part in main.parts.items():
    for place, x in part.places or [(label, 0)]:
        o = lows[label].copy()
        o.data = o.data.copy()
        o.name = place
        o.location.x = x
        scene.collection.objects.link(o)
        o["part"] = label
        placed.append(o)
for o in lows.values():
    bpy.data.objects.remove(o)
bpy.context.view_layer.update()


def z_fights(objects, gap=0.01, parallel=0.97):
    trees = []
    for o in objects:
        points = [o.matrix_world @ v.co for v in o.data.vertices]
        faces = [(o.matrix_world @ p.center, p.normal.copy()) for p in o.data.polygons]
        trees.append((o.name, faces, BVHTree.FromPolygons(points, [tuple(p.vertices) for p in o.data.polygons])))
    bad = []
    for label, faces, _ in trees:
        for other, _, tree in trees:
            if other != label:
                for center, normal in faces:
                    hit, hit_normal, _, _ = tree.find_nearest(center, gap)
                    if hit and normal.dot(hit_normal) > parallel:
                        bad.append((label, other, [round(c, 2) for c in center]))
    return bad


print("CHECK", name, "z-fighting", z_fights(placed))

scene.cycles.samples = 32
scene.cycles.use_denoising = True
scene.view_settings.view_transform = "Standard"
world = bpy.data.worlds.new("World")
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.62, 0.7, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.75
scene.world = world
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
sun.data.energy, sun.data.angle = 2.6, 0.1
sun.rotation_euler = (math.radians(38), math.radians(28), 0)
scene.collection.objects.link(sun)
bpy.ops.mesh.primitive_plane_add(size=80)
ground = bpy.context.object
grass = bpy.data.materials.new("Grass")
grass.use_nodes = True
grass.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.13, 0.2, 0.08, 1)
grass.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1
ground.data.materials.append(grass)
camera = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
scene.collection.objects.link(camera)
scene.camera = camera
camera.data.lens = 60
for coloring, image in images.items():
    look = bpy.data.materials.new(coloring + "Look")
    look.use_nodes = True
    texture = look.node_tree.nodes.new("ShaderNodeTexImage")
    texture.image = image
    shader = look.node_tree.nodes["Principled BSDF"]
    shader.inputs["Roughness"].default_value = 0.35 if coloring.startswith("Golden") else 0.8
    look.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    for o in placed:
        o.hide_render = coloring == name and o["part"] in hidden
        o.data.materials.clear()
        o.data.materials.append(look)
    shown = [o for o in placed if not o.hide_render]
    corners = np.array([o.matrix_world @ Vector(c) for o in shown for c in o.bound_box])
    middle = Vector((corners.min(0) + corners.max(0)) / 2)
    reach = float(np.linalg.norm(corners.max(0) - corners.min(0)))
    # The last one is the game's own camera angle.
    for view, direction in (("front", (0.75, 1, 0.45)), ("side", (1, 0.05, 0.12)), ("game", (0.25, 0.65, 1.0))):
        d = Vector(direction).normalized()
        camera.location = middle + d * reach * 1.45
        camera.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
        scene.render.resolution_x = scene.render.resolution_y = 520
        scene.render.image_settings.file_format = "PNG"
        scene.render.filepath = os.path.join(folder, f"{coloring}_{view}.png")
        bpy.ops.render.render(write_still=True)
