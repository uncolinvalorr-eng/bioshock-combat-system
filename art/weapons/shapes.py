"""Mesh and material helpers for the weapons. Forward is +Y, up is +Z, 1 unit is 1 stud."""
import math

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

pieces = []


def _add(name, bm, material, part, bevel=0.0, segments=1, smooth=35):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    o = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(o)
    mesh.materials.append(material)
    o["part"] = part
    if bevel:
        b = o.modifiers.new("Bevel", "BEVEL")
        b.limit_method = "ANGLE"
        b.angle_limit = math.radians(40)
        b.width = bevel
        b.segments = segments
    o["smooth"] = smooth
    pieces.append(o)
    return o


def curve(points, steps=4):
    """A closed smooth outline through the points. A point with a third value stays a corner."""
    out = []
    n = len(points)
    for i in range(n):
        p0, p1, p2, p3 = (points[(i + k) % n] for k in (-1, 0, 1, 2))
        a, b = Vector(p1[:2]), Vector(p2[:2])
        if len(p1) > 2 and len(p2) > 2:
            out.append(a)
            continue
        ta = (b - Vector(p0[:2])) / 2 if len(p1) == 2 else (b - a)
        tb = (Vector(p3[:2]) - a) / 2 if len(p2) == 2 else (b - a)
        for s in range(steps):
            t = s / steps
            out.append(
                a * (2 * t**3 - 3 * t**2 + 1)
                + ta * (t**3 - 2 * t**2 + t)
                + b * (-2 * t**3 + 3 * t**2)
                + tb * (t**3 - t**2)
            )
    return [tuple(p) for p in out]


def plate(name, outline, width, material, part="Body", x=0.0, bevel=0.01, segments=1):
    """A side outline of (y, z) points, given thickness across X."""
    bm = bmesh.new()
    left = [bm.verts.new((x - width / 2, y, z)) for y, z in outline]
    right = [bm.verts.new((x + width / 2, y, z)) for y, z in outline]
    n = len(outline)
    bm.faces.new(left)
    bm.faces.new(right[::-1])
    for i in range(n):
        bm.faces.new((left[i], left[(i + 1) % n], right[(i + 1) % n], right[i]))
    return _add(name, bm, material, part, bevel, segments)


def box(name, center, size, material, part="Body", bevel=0.008):
    x, y, z = center
    w, l, h = size
    outline = [(y - l / 2, z - h / 2), (y + l / 2, z - h / 2), (y + l / 2, z + h / 2), (y - l / 2, z + h / 2)]
    return plate(name, outline, w, material, part, x, bevel)


def lathe(name, profile, center, material, part="Body", sides=24, axis="Y", radius=None, bevel=0.0):
    """Rings of (distance along the axis, radius). radius(angle, distance, r) can shape each ring."""
    bm = bmesh.new()
    turn = {
        "Y": Matrix.Identity(3),
        "X": Matrix.Rotation(math.radians(-90), 3, "Z"),
        "Z": Matrix.Rotation(math.radians(90), 3, "X"),
    }[axis]
    rings = []
    for t, r in profile:
        ring = []
        for i in range(sides):
            a = 2 * math.pi * i / sides
            rr = radius(a, t, r) if radius else r
            p = turn @ Vector((math.cos(a) * rr, t, math.sin(a) * rr))
            ring.append(bm.verts.new(p + Vector(center)))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for i in range(sides):
            bm.faces.new((a[i], a[(i + 1) % sides], b[(i + 1) % sides], b[i]))
    bm.faces.new(rings[0])
    bm.faces.new(rings[-1][::-1])
    return _add(name, bm, material, part, bevel)


def loft(name, sections, material, part="Body", sides=16, power=2.6, bevel=0.0):
    """Rounded cross-sections of (y, z, angle, half depth, half width). The angle, in degrees, is
    the direction the shape travels in: 0 is forward and -90 is down."""
    bm = bmesh.new()
    rings = []
    for y, z, angle, depth, width in sections:
        a = math.radians(angle)
        across = Vector((0, -math.sin(a), math.cos(a)))
        ring = []
        for i in range(sides):
            u = 2 * math.pi * (i + 0.5) / sides
            c, s = math.cos(u), math.sin(u)
            cx = math.copysign(abs(c) ** (2 / power), c) * width
            cz = math.copysign(abs(s) ** (2 / power), s) * depth
            ring.append(bm.verts.new(Vector((cx, y, z)) + across * cz))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for i in range(sides):
            bm.faces.new((a[i], a[(i + 1) % sides], b[(i + 1) % sides], b[i]))
    bm.faces.new(rings[0])
    bm.faces.new(rings[-1][::-1])
    return _add(name, bm, material, part, bevel, smooth=45)


def rod(name, path, radius, material, part="Body", sides=8, closed=False, x=0.0, flat=1.0):
    """A round bar along (y, z) points. flat widens it across X."""
    bm = bmesh.new()
    points = [Vector((x, y, z)) for y, z in path]
    n = len(points)
    rings = []
    for i, p in enumerate(points):
        before = points[(i - 1) % n] if closed or i else p
        after = points[(i + 1) % n] if closed or i < n - 1 else p
        d = (after - before).normalized()
        side = Vector((1, 0, 0))
        up = side.cross(d)
        r = radius[i] if isinstance(radius, (list, tuple)) else radius
        rings.append([
            bm.verts.new(p + side * math.cos(2 * math.pi * k / sides) * r * flat + up * math.sin(2 * math.pi * k / sides) * r)
            for k in range(sides)
        ])
    pairs = list(zip(rings, rings[1:])) + ([(rings[-1], rings[0])] if closed else [])
    for a, b in pairs:
        for k in range(sides):
            bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    if not closed:
        bm.faces.new(rings[0])
        bm.faces.new(rings[-1][::-1])
    return _add(name, bm, material, part, smooth=50)


def arc(center, radius, start, stop, count):
    return [
        (center[0] + math.cos(math.radians(start + (stop - start) * i / (count - 1))) * radius,
         center[1] + math.sin(math.radians(start + (stop - start) * i / (count - 1))) * radius)
        for i in range(count)
    ]


def cut(target, cutter):
    """Removes the cutter's shape from the target, before its bevel."""
    pieces.remove(cutter)
    cutter.modifiers.clear()
    m = target.modifiers.new("Cut", "BOOLEAN")
    m.object = cutter
    m.operation = "DIFFERENCE"
    m.solver = "EXACT"
    bpy.context.view_layer.objects.active = target
    bpy.ops.object.modifier_move_to_index(modifier="Cut", index=0)
    bpy.ops.object.modifier_apply(modifier="Cut")
    bpy.data.objects.remove(cutter)


def z_fights(objects, gap=0.004, parallel=0.97):
    """Visible faces of different pieces that point the same way and almost touch."""
    parts = []
    for o in objects:
        mesh = o.data
        points = [v.co.copy() for v in mesh.vertices]
        faces = [(p.center.copy(), p.normal.copy()) for p in mesh.polygons]
        parts.append((o.name, faces, BVHTree.FromPolygons(points, [tuple(p.vertices) for p in mesh.polygons])))
    bad = {}
    for name, faces, _ in parts:
        for other, _, tree in parts:
            if other == name:
                continue
            for center, normal in faces:
                hit, hit_normal, _, distance = tree.find_nearest(center, gap)
                if hit and normal.dot(hit_normal) > parallel:
                    key = tuple(sorted((name, other)))
                    bad[key] = min(bad.get(key, 1), round(distance, 4))
    return bad


class Graph:
    """Short names for the shader nodes the materials use."""

    def __init__(self, name):
        self.material = bpy.data.materials.new(name)
        self.material.use_nodes = True
        self.tree = self.material.node_tree
        self.shader = next(n for n in self.tree.nodes if n.type == "BSDF_PRINCIPLED")
        self.position = self.tree.nodes.new("ShaderNodeTexCoord").outputs["Object"]
        bevel = self.node("ShaderNodeBevel", Radius=0.012)
        bevel.samples = 8
        self.rounded = bevel.outputs[0]
        geometry = self.tree.nodes.new("ShaderNodeNewGeometry")
        dot = self.node("ShaderNodeVectorMath")
        dot.operation = "DOT_PRODUCT"
        self.tree.links.new(self.rounded, dot.inputs[0])
        self.tree.links.new(geometry.outputs["Normal"], dot.inputs[1])
        occlusion = self.node("ShaderNodeAmbientOcclusion", Distance=0.08)
        occlusion.samples = 8
        self.open = self.ramp(occlusion.outputs["AO"], 0.35, 0.95)
        self.edge = self.math("MULTIPLY", self.ramp(dot.outputs["Value"], 0.995, 0.9), self.open)

    def node(self, kind, **inputs):
        n = self.tree.nodes.new(kind)
        for key, value in inputs.items():
            self.put(n.inputs[key], value)
        return n

    def put(self, socket, value):
        if isinstance(value, bpy.types.NodeSocket):
            self.tree.links.new(value, socket)
        else:
            socket.default_value = value

    def math(self, operation, a, b=0.0):
        n = self.tree.nodes.new("ShaderNodeMath")
        n.operation = operation
        n.use_clamp = operation != "SINE"
        self.put(n.inputs[0], a)
        self.put(n.inputs[1], b)
        return n.outputs[0]

    def ramp(self, value, low, high, to_low=0.0, to_high=1.0):
        n = self.tree.nodes.new("ShaderNodeMapRange")
        n.interpolation_type = "SMOOTHSTEP"
        for i, v in enumerate((value, low, high, to_low, to_high)):
            self.put(n.inputs[i], v)
        return n.outputs[0]

    def noise(self, scale, detail=4.0, stretch=(1, 1, 1), rough=0.6):
        m = self.tree.nodes.new("ShaderNodeMapping")
        self.put(m.inputs["Vector"], self.position)
        m.inputs["Scale"].default_value = stretch
        n = self.node("ShaderNodeTexNoise", Vector=m.outputs[0], Scale=scale, Detail=detail, Roughness=rough)
        return n.outputs[0]

    def mix(self, factor, a, b):
        n = self.tree.nodes.new("ShaderNodeMix")
        n.data_type = "RGBA"
        self.put(n.inputs[0], factor)
        sockets = [s for s in n.inputs if s.type == "RGBA"]
        for socket, value in zip(sockets, (a, b)):
            self.put(socket, (*value, 1) if isinstance(value, tuple) else value)
        return next(s for s in n.outputs if s.type == "RGBA")

    def finish(self, color, roughness, metallic, height=None, strength=0.15):
        self.put(self.shader.inputs["Base Color"], color)
        self.put(self.shader.inputs["Roughness"], roughness)
        self.put(self.shader.inputs["Metallic"], metallic)
        normal = self.rounded
        if height is not None:
            normal = self.node("ShaderNodeBump", Strength=strength, Distance=0.01, Height=height, Normal=self.rounded).outputs[0]
        self.put(self.shader.inputs["Normal"], normal)
        return self.material


def metal(name, base, second, worn, rough=0.38, grime=(0.03, 0.025, 0.02), wear=1.0, stain=0.5):
    g = Graph(name)
    blotch = g.noise(5, 6)
    fine = g.noise(40, 5)
    scratch = g.noise(30, 3, (4, 0.35, 4))
    dirt = g.math("MULTIPLY", g.ramp(g.open, 0.9, 0.2), 0.8)
    dirt = g.math("MAXIMUM", dirt, g.math("MULTIPLY", g.ramp(blotch, 0.55, 0.75), stain))
    edge = g.math("MULTIPLY", g.edge, g.ramp(fine, 0.35, 0.6, 0.25, wear))
    edge = g.math("MAXIMUM", edge, g.math("MULTIPLY", g.ramp(scratch, 0.68, 0.74), 0.35 * wear))
    color = g.mix(g.ramp(blotch, 0.35, 0.65), base, second)
    color = g.mix(edge, g.mix(dirt, color, grime), worn)
    r = g.ramp(fine, 0.3, 0.7, rough - 0.07, rough + 0.09)
    r = g.math("ADD", r, g.math("MULTIPLY", dirt, 0.3))
    r = g.math("SUBTRACT", r, g.math("MULTIPLY", edge, 0.14))
    return g.finish(color, r, g.math("SUBTRACT", 1.0, g.math("MULTIPLY", dirt, 0.55)), fine, 0.08)


def paint(name, base, second, under=(0.36, 0.33, 0.3), chips=0.62):
    g = Graph(name)
    blotch = g.noise(6, 6)
    fine = g.noise(22, 7, rough=0.7)
    dirt = g.math("MULTIPLY", g.ramp(g.open, 0.9, 0.2), 0.75)
    chip = g.math("MAXIMUM", g.ramp(fine, chips, chips + 0.03), g.math("MULTIPLY", g.edge, g.ramp(fine, 0.38, 0.5)))
    rust = g.mix(g.ramp(blotch, 0.45, 0.6), under, (0.16, 0.06, 0.025))
    color = g.mix(chip, g.mix(dirt, g.mix(g.ramp(blotch, 0.35, 0.65), base, second), (0.02, 0.015, 0.012)), rust)
    r = g.math("ADD", g.ramp(blotch, 0.3, 0.7, 0.36, 0.56), g.math("MULTIPLY", dirt, 0.3))
    height = g.math("SUBTRACT", 1.0, chip)
    return g.finish(color, r, g.math("MULTIPLY", chip, g.ramp(blotch, 0.6, 0.45, 0.2, 1.0)), height, 0.25)


def wood(name, dark, light, stretch, checker=None):
    """stretch squeezes the grain along one axis. checker is (y, z, radius) of a cut-in diamond
    pattern on a grip."""
    g = Graph(name)
    grain = g.noise(9, 8, stretch, 0.65)
    pores = g.noise(60, 3, stretch)
    dirt = g.math("MULTIPLY", g.ramp(g.open, 0.9, 0.2), 0.8)
    color = g.mix(g.ramp(grain, 0.32, 0.68), dark, light)
    color = g.mix(g.math("MULTIPLY", g.ramp(pores, 0.55, 0.7), 0.5), color, tuple(c * 0.4 for c in dark))
    height = g.math("MULTIPLY", g.ramp(pores, 0.7, 0.5), 0.35)
    if checker:
        split = g.tree.nodes.new("ShaderNodeSeparateXYZ")
        g.put(split.inputs[0], g.position)
        y, z = split.outputs["Y"], split.outputs["Z"]
        lines = []
        for k in (0.55, -0.55):
            n = g.tree.nodes.new("ShaderNodeMath")
            n.operation = "MULTIPLY_ADD"
            g.put(n.inputs[0], z); n.inputs[1].default_value = k; g.put(n.inputs[2], y)
            s = g.tree.nodes.new("ShaderNodeMath")
            s.operation = "PINGPONG"
            g.put(s.inputs[0], n.outputs[0]); s.inputs[1].default_value = 0.0095
            lines.append(g.ramp(s.outputs[0], 0.0, 0.0045))
        far = g.node("ShaderNodeVectorMath", Vector=g.position)
        far.operation = "DISTANCE"
        flat = g.tree.nodes.new("ShaderNodeCombineXYZ")
        g.put(flat.inputs["Y"], y); g.put(flat.inputs["Z"], z)
        g.put(far.inputs[0], flat.outputs[0]); far.inputs[1].default_value = (0, checker[0], checker[1])
        mask = g.ramp(far.outputs["Value"], checker[2], checker[2] - 0.012)
        groove = g.math("SUBTRACT", 1.0, g.math("MULTIPLY", lines[0], lines[1]))
        groove = g.math("MULTIPLY", groove, mask)
        color = g.mix(g.math("MULTIPLY", groove, 0.65), color, tuple(c * 0.25 for c in dark))
        height = g.math("SUBTRACT", height, groove)
        height = g.math("ADD", g.math("MULTIPLY", g.math("SUBTRACT", 1.0, groove), 0.65), g.math("MULTIPLY", pores, 0.1))
    worn = g.math("MULTIPLY", g.edge, 0.55)
    color = g.mix(worn, g.mix(dirt, color, (0.012, 0.008, 0.006)), tuple(min(1, c * 1.7) for c in light))
    r = g.math("ADD", g.ramp(grain, 0.3, 0.7, 0.4, 0.55), g.math("MULTIPLY", dirt, 0.25))
    return g.finish(color, r, 0.0, height, 0.35)
