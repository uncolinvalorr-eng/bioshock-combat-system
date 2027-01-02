"""Packs built creatures into text files that Rojo turns into StringValues.

blender -b --factory-startup -P pack.py -- <build folder> <pack folder>, then
rojo build <pack folder>/default.project.json -o <pack folder>/creatures.rbxm
"""

import base64
import json
import os
import sys

import bpy
import numpy as np
import zstandard

source, out = sys.argv[sys.argv.index("--") + 1 :]
data = os.path.join(out, "data")
os.makedirs(data, exist_ok=True)


def save(name, raw):
    with open(os.path.join(data, name + ".txt"), "w") as f:
        f.write(base64.b64encode(zstandard.compress(raw)).decode())


def turned(points):
    """Blender's axes to Roblox's: up is Y, and forward is -Z."""
    p = np.array(points, "<f4")
    return np.stack((p[:, 0], p[:, 2], -p[:, 1]), 1)


info = {}
for file in sorted(f for f in os.listdir(source) if f.endswith(".json")):
    with open(os.path.join(source, file)) as f:
        creature = json.load(f)
    for label, part in creature["Parts"].items():
        name = f"{creature['Name']}_{label}"
        vertices, normals = turned(part["Vertices"]), turned(part["Normals"])
        uvs = np.array(part["UVs"], "<f4")
        uvs[:, 1] = 1 - uvs[:, 1]
        triangles = np.array(part["Triangles"], "<u4")
        counts = np.array((len(vertices), len(triangles)), "<u4")
        assert len(normals) == len(uvs) == len(triangles) * 3
        arrays = (counts, vertices, triangles, normals, uvs)
        save("Mesh_" + name, b"".join(a.astype(a.dtype, order="C").tobytes() for a in arrays))
        size, pivot, mid = part["Size"], part["Pivot"], part["Mid"]
        info[name] = {
            "Size": [size[0], size[2], size[1]],
            "Pivot": turned([pivot])[0].tolist(),
            "Mid": turned([mid])[0].tolist(),
            "Places": part["Places"],
            "Hidden": part["Hidden"],
        }
for name in ("Bear", "GoldenBear", "Imp", "Spitter", "Brute", "Bomber"):
    image = bpy.data.images.load(os.path.join(source, name + ".png"))
    assert tuple(image.size) == (512, 512) and image.channels == 4
    pixels = np.empty(512 * 512 * 4, np.float32)
    image.pixels.foreach_get(pixels)
    # Blender's first row is the bottom one, and Roblox's is the top.
    rows = np.round(pixels * 255).astype(np.uint8).reshape(512, 512, 4)[::-1]
    save("Image_" + name, rows.tobytes())
with open(os.path.join(out, "info.json"), "w") as f:
    json.dump(info, f, indent=1)
with open(os.path.join(out, "default.project.json"), "w") as f:
    json.dump({"name": "CreatureUpload", "tree": {"$path": "data"}}, f)
