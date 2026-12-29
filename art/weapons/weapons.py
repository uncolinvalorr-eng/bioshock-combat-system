"""The weapon designs. Each function builds its pieces and returns its pivots and points."""
import math

import bmesh
import mathutils

from shapes import arc, box, curve, cut, lathe, loft, metal, paint, plate, rod, wood

BRASS = ((0.42, 0.25, 0.085), (0.3, 0.17, 0.06), (0.78, 0.56, 0.26))
WALNUT = ((0.045, 0.018, 0.008), (0.16, 0.068, 0.028))


def revolver():
    steel = metal("Steel", (0.17, 0.175, 0.17), (0.11, 0.115, 0.115), (0.55, 0.55, 0.53), 0.36)
    blued = metal("Blued", (0.075, 0.09, 0.12), (0.045, 0.055, 0.075), (0.45, 0.48, 0.52), 0.28)
    brass = metal("Brass", *BRASS, rough=0.3)
    dark = metal("Dark", (0.02, 0.02, 0.022), (0.015, 0.015, 0.016), (0.1, 0.1, 0.1), 0.6, wear=0.2)
    grip = wood("Walnut", *WALNUT, (3, 3, 0.5), checker=(-0.12, -0.21, 0.1))
    axis = 0.225  # Height of the bore above the grip's top.

    frame = plate("Frame", curve([
        (-0.105, 0.08), (-0.04, 0.2), (0.07, 0.325), (0.17, 0.405, 1), (0.74, 0.405, 1), (0.74, 0.19, 1),
        (0.7, 0.13, 1), (0.64, 0.11, 1), (0.62, 0.055, 1), (0.56, 0.035, 1), (0.52, -0.005, 1),
        (0.2, -0.01), (0.11, -0.025), (0.055, -0.055, 1), (-0.125, 0.018, 1),
    ]), 0.15, steel, bevel=0.014, segments=2)
    cut(frame, box("Window", (0, 0.38, axis), (0.4, 0.286, 0.3), dark, bevel=0))
    plate("FrameStep", [(0.56, 0.12), (0.66, 0.17), (0.72, 0.215), (0.72, 0.37), (0.56, 0.37)], 0.176, steel, bevel=0.01)
    lathe("Hinge", [(-0.1, 0.03), (-0.094, 0.036), (0.094, 0.036), (0.1, 0.03)], (0, 0.6, 0.15), brass, axis="X", sides=16)

    def fluted(angle, y, r):
        wave = (math.cos(angle * 6) + 1) / 2
        depth = max(0.0, min(1.0, (y - 0.07) / 0.05))
        return r - 0.04 * depth * wave**2
    rings = [(0.0, 0.05), (0.0, 0.135), (0.008, 0.143), (0.05, 0.143), (0.056, 0.137), (0.066, 0.137), (0.07, 0.143),
             (0.09, 0.143), (0.12, 0.143), (0.245, 0.143), (0.255, 0.135), (0.255, 0.05)]
    lathe("Drum", rings, (0, 0.255, axis), blued, "Drum", 48, radius=fluted)
    lathe("DrumPin", [(0, 0.03), (0.285, 0.03)], (0, 0.24, axis), steel, "Drum", 12)
    for i in range(6):
        a = math.radians(30 + 60 * i)
        x, z = math.cos(a) * 0.092, axis + math.sin(a) * 0.092
        lathe("Round", [(0, 0.024), (0.004, 0.031), (0.02, 0.031)], (x, 0.243, z), brass, "Drum", 12)
        lathe("Chamber", [(0, 0.026), (0.012, 0.026)], (x, 0.502, z), dark, "Drum", 12)

    bore = axis + 0.085
    lathe("Barrel", [(0, 0.06), (0.67, 0.056), (0.675, 0.068), (0.725, 0.068), (0.735, 0.06), (0.735, 0.032), (0.62, 0.03)],
          (0, 0.735, bore), steel, sides=16)
    plate("Rib", [(0.7, bore + 0.02), (1.44, bore + 0.02), (1.44, bore + 0.078), (0.7, bore + 0.09)], 0.05, steel, bevel=0.006)
    plate("Lug", curve([
        (0.7, 0.13, 1), (0.8, 0.185), (0.93, 0.222), (1.12, 0.238), (1.3, 0.245, 1), (1.33, 0.27, 1), (1.33, 0.31, 1), (0.7, 0.31, 1),
    ]), 0.082, steel, bevel=0.01)
    # Three stepped fins, the Art Deco mark all the weapons share.
    for i in range(3):
        plate("Fin", [(0.79 + i * 0.045, bore - 0.05 + i * 0.012), (0.812 + i * 0.045, bore - 0.05 + i * 0.012),
                      (0.812 + i * 0.045, bore + 0.03), (0.79 + i * 0.045, bore + 0.03)], 0.142, brass, bevel=0.004)
    plate("FrontSight", curve([(1.27, bore + 0.06, 1), (1.27, bore + 0.09, 1), (1.33, bore + 0.135), (1.39, bore + 0.138, 1), (1.4, bore + 0.06, 1)]),
          0.024, blued, bevel=0.004)
    for side in (-1, 1):
        plate("RearSight", [(0.2, 0.39), (0.27, 0.39), (0.255, 0.432), (0.2, 0.436)], 0.026, blued, x=side * 0.03, bevel=0.004)

    plate("Hammer", curve([
        (0.12, 0.13, 1), (0.16, 0.26, 1), (0.14, 0.31), (0.06, 0.345), (-0.03, 0.375), (-0.045, 0.35), (0.02, 0.305), (0.06, 0.25), (0.05, 0.14, 1),
    ]), 0.05, blued, "Hammer", bevel=0.006)
    slot = box("HammerSlot", (0, 0.05, 0.34), (0.062, 0.2, 0.3), dark, bevel=0)
    cut(frame, slot)

    rod("Guard", curve_open([(0.135, 0.01), (0.125, -0.07), (0.165, -0.15), (0.25, -0.18), (0.335, -0.15), (0.375, -0.07), (0.37, 0.02)]),
        0.013, blued, flat=1.7)
    rod("Trigger", [(0.23, 0.03), (0.232, -0.03), (0.243, -0.075), (0.27, -0.115), (0.292, -0.13)],
        [0.02, 0.019, 0.016, 0.013, 0.009], blued, "Trigger", flat=1.2)

    loft("Grip", [
        (-0.02, 0.03, -112, 0.07, 0.055), (-0.034, -0.015, -112, 0.084, 0.066), (-0.043, -0.035, -112, 0.094, 0.078), (-0.063, -0.08, -113, 0.099, 0.084),
        (-0.1, -0.165, -112, 0.099, 0.087), (-0.15, -0.27, -109, 0.112, 0.09), (-0.185, -0.37, -104, 0.13, 0.094),
        (-0.2, -0.425, -100, 0.132, 0.092),
    ], grip, sides=20)
    loft("GripCap", [
        (-0.198, -0.415, -100, 0.137, 0.097), (-0.203, -0.44, -100, 0.14, 0.1), (-0.209, -0.462, -100, 0.136, 0.096), (-0.212, -0.475, -100, 0.118, 0.08),
    ], brass, sides=20)
    lathe("LanyardStud", [(0, 0.022), (0.05, 0.016)], (0, -0.216, -0.51), blued, axis="Z", sides=10)
    rod("LanyardRing", arc((-0.22, -0.548), 0.04, 0, 342, 20), 0.0085, blued, closed=True, sides=6)
    for side in (-1, 1):
        lathe("GripScrew", [(-0.012, 0.022), (0.004, 0.022), (0.01, 0.016)] if side > 0 else [(-0.01, 0.016), (-0.004, 0.022), (0.012, 0.022)],
              (side * 0.083, -0.055, -0.065), brass, axis="X", sides=12)
    return {
        "pivots": {"Drum": (0, 0.385, axis), "Hammer": (0, 0.1, 0.17), "Trigger": (0, 0.23, 0.0)},
        "points": {"Muzzle": (0, 1.48, bore), "RightHand": (0, -0.1, -0.16)},
    }


def machine_gun():
    steel = metal("Steel", (0.12, 0.125, 0.125), (0.07, 0.075, 0.078), (0.48, 0.47, 0.43), 0.4)
    bright = metal("Bright", (0.2, 0.2, 0.19), (0.13, 0.13, 0.12), (0.55, 0.54, 0.5), 0.33)
    brass = metal("Brass", *BRASS, rough=0.32)
    dark = metal("Dark", (0.02, 0.02, 0.022), (0.015, 0.015, 0.016), (0.1, 0.1, 0.1), 0.6, wear=0.2)
    stock_wood = wood("WalnutStock", *WALNUT, (3, 0.45, 3))
    grip_wood = wood("WalnutGrip", *WALNUT, (3, 3, 0.45))
    bore = 0.19

    receiver = plate("Receiver", [
        (-0.36, 0.07), (-0.36, 0.25), (-0.32, 0.28), (0.4, 0.28), (0.44, 0.255), (0.44, 0.0), (0.3, 0.0), (0.27, 0.03), (-0.2, 0.03),
    ], 0.2, steel, bevel=0.012, segments=2)
    cut(receiver, box("PortCut", (0.1, 0.09, 0.19), (0.06, 0.24, 0.085), dark, bevel=0))
    cut(receiver, box("SlotCut", (0, 0.05, 0.28), (0.042, 0.5, 0.05), dark, bevel=0))
    box("Bolt", (0.052, 0.1, 0.19), (0.06, 0.28, 0.07), bright, "Bolt", 0.006)
    lathe("Knob", [(0, 0.017), (0.045, 0.017), (0.05, 0.034), (0.08, 0.036), (0.088, 0.028)], (0, 0.17, 0.25), bright, "Bolt", 14, "Z")
    lower = plate("Lower", [(-0.34, 0.05), (-0.34, -0.005), (-0.25, -0.03), (0.3, -0.03), (0.3, 0.05)], 0.158, steel, bevel=0.01)
    for i in range(3):
        box("Stripe", (0, -0.25 + i * 0.05, 0.1 + i * 0.01), (0.214, 0.02, 0.1 + i * 0.02), brass, bevel=0.004)

    plate("RearSight", curve([(-0.33, 0.26, 1), (-0.33, 0.31, 1), (-0.27, 0.365), (-0.2, 0.37, 1), (-0.12, 0.31, 1), (-0.12, 0.26, 1)]), 0.03, steel, x=-0.055, bevel=0.005)
    plate("RearSight", curve([(-0.33, 0.26, 1), (-0.33, 0.31, 1), (-0.27, 0.365), (-0.2, 0.37, 1), (-0.12, 0.31, 1), (-0.12, 0.26, 1)]), 0.03, steel, x=0.055, bevel=0.005)
    box("SightBar", (0, -0.245, 0.3), (0.12, 0.03, 0.05), bright, bevel=0.004)

    fins = [(0, 0.075)]
    for i in range(7):
        y = 0.03 + i * 0.042
        fins += [(y, 0.058), (y + 0.012, 0.058), (y + 0.016, 0.08 - i * 0.002), (y + 0.034, 0.08 - i * 0.002)]
    fins += [(0.34, 0.05), (1.02, 0.045), (1.03, 0.058), (1.05, 0.068), (1.23, 0.068), (1.25, 0.058), (1.25, 0.034), (1.13, 0.032)]
    lathe("Barrel", fins, (0, 0.43, bore), steel, sides=20)
    for i in range(3):
        lathe("Collar", [(0, 0.066), (0.005, 0.0745), (0.02, 0.0745), (0.025, 0.066)], (0, 1.505 + i * 0.045, bore), brass, sides=20)
    plate("FrontSight", curve([(1.55, bore + 0.05, 1), (1.6, bore + 0.13, 1), (1.65, bore + 0.165), (1.655, bore + 0.05, 1)]), 0.026, steel, bevel=0.004)
    lathe("Band", [(0, 0.052), (0.006, 0.062), (0.05, 0.062), (0.056, 0.052)], (0, 0.93, bore), bright, sides=16)

    plate("ForeRail", [(0.42, 0.055), (0.42, 0.13), (0.97, 0.13), (0.985, 0.115), (0.985, 0.07), (0.97, 0.055)], 0.115, steel, bevel=0.01)
    box("RailStrap", (0, 0.957, 0.15), (0.05, 0.035, 0.09), bright, bevel=0.005)
    # Fingers rest between the ridges on the front.
    fore = []
    for i in range(13):
        t = i / 12
        ridge = 0.012 * math.cos(t * math.pi * 6)
        fore.append((0.78 - t * 0.15 + ridge / 2, 0.075 - t * 0.44, -108, 0.096 - t * 0.008 + ridge / 2, 0.066 + 0.01 * math.sin(t * math.pi)))
    fore.append((0.622, -0.395, -108, 0.07, 0.05))
    loft("Foregrip", fore, grip_wood, sides=16)

    loft("Grip", [
        (-0.03, 0.0, -108, 0.082, 0.058), (-0.045, -0.05, -108, 0.082, 0.064), (-0.08, -0.15, -107, 0.082, 0.07), (-0.12, -0.27, -106, 0.09, 0.072),
        (-0.155, -0.38, -104, 0.1, 0.072), (-0.165, -0.42, -102, 0.092, 0.064), (-0.168, -0.432, -102, 0.07, 0.045),
    ], grip_wood, sides=16)
    loft("Stock", [
        (-0.31, 0.105, 180, 0.075, 0.062), (-0.38, 0.1, 182, 0.085, 0.066), (-0.46, 0.075, 188, 0.075, 0.066), (-0.56, 0.06, 188, 0.085, 0.066),
        (-0.72, 0.025, 188, 0.115, 0.068), (-0.95, -0.025, 188, 0.155, 0.07), (-1.18, -0.075, 188, 0.19, 0.07), (-1.27, -0.092, 188, 0.198, 0.07),
    ], stock_wood, sides=20, power=3)
    loft("Butt", [
        (-1.26, -0.09, 188, 0.206, 0.077), (-1.285, -0.095, 188, 0.206, 0.077), (-1.3, -0.098, 188, 0.198, 0.068),
    ], brass, sides=20, power=3)

    rod("Guard", curve_open([(0.0, -0.01), (0.005, -0.1), (0.05, -0.145), (0.17, -0.15), (0.225, -0.12), (0.235, -0.01)]), 0.012, steel, flat=2)
    rod("Trigger", [(0.1, 0.0), (0.098, -0.045), (0.107, -0.085), (0.13, -0.115)], [0.018, 0.016, 0.013, 0.009], bright, "Trigger", flat=1.2)

    # The magazine is a drum, turned to face forward.
    drum_y, drum_z = 0.37, -0.17
    lathe("Drum", [(-0.075, 0.05), (-0.075, 0.175), (-0.066, 0.186), (-0.066, 0.205), (-0.055, 0.218), (0.055, 0.218), (0.066, 0.205), (0.066, 0.186), (0.075, 0.175), (0.075, 0.05)],
          (0, drum_y, drum_z), steel, "Magazine", 32)
    for face in (-1, 1):
        lathe("Hub", sorted([(0, 0.058), (face * 0.092, 0.058), (face * 0.1, 0.048)]), (0, drum_y, drum_z), brass, "Magazine", 16)
        for i in range(8):
            a = math.radians(22.5 + i * 45)
            ray = plate("Ray", [(-0.006, 0.066), (0.006, 0.066), (0.006, 0.162), (-0.006, 0.162)], 0.02, brass, "Magazine", bevel=0.003)
            for v in ray.data.vertices:
                x, y, z = v.co
                v.co = (x * math.cos(a) + z * math.sin(a), drum_y + face * 0.0765 + y, drum_z - x * math.sin(a) + z * math.cos(a))
    box("Feed", (0, drum_y, 0.03), (0.13, 0.11, 0.14), steel, "Magazine", 0.008)
    return {
        "pivots": {"Magazine": (0, drum_y, drum_z), "Bolt": (0, 0.1, 0.19), "Trigger": (0, 0.1, -0.01)},
        "points": {"Muzzle": (0, 1.69, bore), "RightHand": (0, -0.09, -0.17), "LeftHand": (0, 0.7, -0.15), "Eject": (0.12, 0.09, 0.19)},
    }


def curve_open(points, steps=4):
    """A smooth line through the points that keeps both ends."""
    line = curve([points[0] + (1,)] + points[1:-1] + [points[-1] + (1,)], steps)
    return line[: (len(points) - 1) * steps] + [points[-1]]


def wrench():
    green = paint("GreenPaint", (0.035, 0.075, 0.055), (0.022, 0.05, 0.04), chips=0.6)
    red = paint("RedPaint", (0.2, 0.022, 0.012), (0.12, 0.014, 0.01), chips=0.6)
    steel = metal("Steel", (0.2, 0.195, 0.18), (0.12, 0.11, 0.1), (0.6, 0.58, 0.54), 0.36, stain=0.7)
    brass = metal("Brass", *BRASS, rough=0.32)

    handle = plate("Handle", curve([
        (-1.0, 0.0), (-0.975, 0.075), (-0.9, 0.105), (-0.8, 0.098), (-0.4, 0.075), (0.1, 0.075), (0.36, 0.08, 1),
        (0.36, -0.052, 1), (0.1, -0.056), (-0.4, -0.062), (-0.8, -0.088), (-0.9, -0.1), (-0.975, -0.075),
    ]), 0.13, red, bevel=0.03, segments=3)
    cut(handle, lathe("Hole", [(-0.2, 0.046), (0.2, 0.046)], (0, -0.88, 0.003), steel, axis="X", sides=20))
    # Hollows down both sides leave a rail along each edge.
    for side in (-1, 1):
        cut(handle, plate("Hollow", curve([
            (-0.74, 0.0), (-0.7, 0.042), (-0.4, 0.036), (0.1, 0.036), (0.22, 0.03), (0.24, 0.005), (0.22, -0.02), (0.1, -0.024), (-0.4, -0.026), (-0.7, -0.034),
        ]), 0.05, red, x=side * 0.065, bevel=0))
        for i in range(3):
            box("Fin", (side * 0.043, 0.05 + i * 0.05, 0.006), (0.024, 0.02, 0.03 + i * 0.008), brass, bevel=0.003)

    def teeth(y, low, high, count, depth):
        points = []
        step = (high - low) / count
        for i in range(count):
            points += [(y, low + i * step), (y + depth, low + (i + 0.3) * step)]
        return points + [(y, high)]

    plate("Heel", curve([(0.3, -0.062, 1), (0.585, -0.062, 1), (0.585, 0.24, 1), (0.55, 0.262, 1), (0.5, 0.255), (0.43, 0.175), (0.37, 0.12), (0.3, 0.105, 1)]),
          0.2, green, bevel=0.006)
    plate("HeelJaw", [(0.5, -0.05)] + teeth(0.632, -0.055, 0.235, 8, 0.022) + [(0.5, 0.232)], 0.17, steel, bevel=0.0)
    housing = plate("Housing", [(0.28, -0.04), (0.28, -0.3), (0.31, -0.325), (0.5, -0.325), (0.53, -0.3), (0.53, -0.04)], 0.23, green, bevel=0.014, segments=2)
    cut(housing, box("NutWindow", (0, 0.39, -0.185), (0.4, 0.13, 0.2), green, bevel=0))

    shank = [(1.0, -0.262)]
    y = 0.62
    while y > -0.02:
        shank += [(y, -0.262), (y - 0.012, -0.244), (y - 0.026, -0.244), (y - 0.038, -0.262)]
        y -= 0.052
    end = y + 0.014
    shank += [(end, -0.255), (end, -0.115), (end + 0.02, -0.108)]
    hook = shank + [(0.85, -0.108)] + [(0.915, -0.075), (0.915, 0.25)]
    hook += curve_open([(0.935, 0.272), (1.0, 0.285), (1.09, 0.235), (1.165, 0.1), (1.175, -0.06), (1.12, -0.195), (1.05, -0.245)], 5)
    # Closes the jaws to a pipe's width.
    hook = [(y - 0.1, z) for y, z in hook]
    plate("Hook", hook, 0.15, green, "Jaw", bevel=0.006)
    plate("HookJaw", [(0.88, -0.066)] + teeth(0.773, -0.066, 0.236, 8, -0.022) + [(0.88, 0.236)], 0.176, steel, "Jaw", bevel=0.0)

    def knurl(angle, y, r):
        return r - (0.016 if round(angle / (2 * math.pi) * 40) % 2 and 0.01 < y < 0.09 else 0)
    lathe("Nut", [(0.0, 0.08), (0.0, 0.115), (0.012, 0.125), (0.088, 0.125), (0.1, 0.115), (0.1, 0.08)], (0, 0.34, -0.185), steel, "Nut", 40, radius=knurl)["smooth"] = 12
    lathe("Rivet", [(-0.122, 0.024), (-0.114, 0.034), (0.114, 0.034), (0.122, 0.024)], (0, 0.42, 0.02), brass, axis="X", sides=14)
    return {
        "pivots": {"Jaw": (0, 0.6, -0.185), "Nut": (0, 0.39, -0.185)},
        "points": {"RightHand": (0, -0.62, 0.0), "HitStart": (0, 0.3, 0.0), "HitEnd": (0, 1.05, 0.0)},
    }


def shotgun():
    steel = metal("Steel", (0.13, 0.135, 0.14), (0.08, 0.085, 0.09), (0.5, 0.5, 0.48), 0.34)
    plated = metal("Plated", (0.34, 0.27, 0.15), (0.2, 0.155, 0.085), (0.74, 0.64, 0.43), 0.3, stain=0.8)
    brass = metal("Brass", *BRASS, rough=0.3)
    dark = metal("Dark", (0.02, 0.02, 0.022), (0.015, 0.015, 0.016), (0.1, 0.1, 0.1), 0.6, wear=0.2)
    stock_wood = wood("WalnutStock", *WALNUT, (3, 0.45, 3))
    bore = 0.2

    receiver = plate("Receiver", curve([
        (-0.36, 0.05, 1), (-0.36, 0.17, 1), (-0.27, 0.262), (-0.12, 0.285, 1), (0.46, 0.285, 1), (0.48, 0.265, 1), (0.48, 0.0, 1),
        (0.44, -0.03, 1), (-0.2, -0.03, 1),
    ]), 0.175, plated, bevel=0.034, segments=3)
    cut(receiver, box("PortCut", (0.09, 0.14, 0.185), (0.07, 0.26, 0.09), dark, bevel=0))
    box("Bolt", (0.042, 0.14, 0.185), (0.06, 0.29, 0.076), steel, "Bolt", 0.006)
    for side in (-1, 1):
        for i in range(3):
            box("Fin", (side * 0.0875, 0.33 + i * 0.045, 0.115), (0.024, 0.018, 0.07 + i * 0.026), brass, bevel=0.004)
    # A sunburst cut into brass on both sides, in place of a maker's mark.
    for side in (-1, 1):
        for i in range(5):
            a = math.radians(30 + i * 30)
            ray = plate("Ray", [(-0.007, 0.03), (0.007, 0.03), (0.011, 0.1 + 0.02 * (i % 2 == 0)), (-0.011, 0.1 + 0.02 * (i % 2 == 0))], 0.014, brass, x=side * 0.0885, bevel=0.003)
            for v in ray.data.vertices:
                x, y, z = v.co
                v.co = (x, -0.13 + y * math.sin(a) - z * math.cos(a), 0.045 + y * math.cos(a) + z * math.sin(a))
        lathe("RayHub", sorted([(side * 0.08, 0.03), (side * 0.099, 0.03), (side * 0.104, 0.024)]), (0, -0.13, 0.045), brass, axis="X", sides=16)

    lathe("Barrel", [(0, 0.066), (1.46, 0.06), (1.47, 0.069), (1.53, 0.069), (1.54, 0.06), (1.54, 0.044), (1.4, 0.042)], (0, 0.46, bore), steel, sides=20)
    lathe("Tube", [(0, 0.05), (1.02, 0.05), (1.03, 0.058), (1.09, 0.058), (1.11, 0.045)], (0, 0.46, 0.055), steel, sides=18)
    plate("TubeStrap", [(1.42, 0.0), (1.42, 0.25), (1.48, 0.25), (1.48, 0.0)], 0.06, plated, bevel=0.008)
    plate("Rib", [(0.47, bore + 0.05), (1.93, bore + 0.045), (1.93, bore + 0.078), (0.47, bore + 0.082)], 0.034, steel, bevel=0.005)
    lathe("Bead", [(0, 0.012), (0.012, 0.016), (0.024, 0.01)], (0, 1.9, bore + 0.076), brass, axis="Z", sides=10)

    pump = [(0, 0.06)]
    for i in range(9):
        y = 0.02 + i * 0.044
        pump += [(y, 0.088), (y + 0.026, 0.088), (y + 0.031, 0.078), (y + 0.039, 0.078)]
    pump += [(0.42, 0.088), (0.45, 0.08), (0.45, 0.056)]
    lathe("Pump", pump, (0, 0.72, 0.05), stock_wood, "Pump", 18)
    for y in (0.7, 1.165):
        lathe("PumpRing", [(0, 0.06), (0.004, 0.084), (0.022, 0.084), (0.026, 0.06)], (0, y, 0.05), brass, "Pump", 18)

    loft("Stock", [
        (-0.3, 0.09, 184, 0.085, 0.066), (-0.38, 0.075, 190, 0.095, 0.072), (-0.48, 0.035, 206, 0.08, 0.068), (-0.6, -0.03, 208, 0.082, 0.066),
        (-0.74, -0.085, 200, 0.105, 0.068), (-0.95, -0.13, 192, 0.142, 0.07), (-1.18, -0.165, 188, 0.17, 0.071), (-1.3, -0.18, 187, 0.178, 0.071),
    ], stock_wood, sides=20, power=3)
    loft("Butt", [(-1.29, -0.179, 187, 0.186, 0.078), (-1.32, -0.183, 187, 0.186, 0.078), (-1.335, -0.185, 187, 0.176, 0.068)], brass, sides=20, power=3)
    rod("Guard", curve_open([(-0.3, 0.0), (-0.29, -0.08), (-0.23, -0.14), (-0.12, -0.155), (-0.04, -0.12), (-0.02, -0.01)]), 0.012, steel, flat=2)
    rod("Trigger", [(-0.15, 0.0), (-0.152, -0.045), (-0.143, -0.085), (-0.12, -0.112)], [0.018, 0.016, 0.013, 0.009], steel, "Trigger", flat=1.2)
    return {
        "pivots": {"Pump": (0, 0.93, 0.05), "Bolt": (0, 0.14, 0.185), "Trigger": (0, -0.15, -0.01)},
        "points": {"Muzzle": (0, 2.01, bore), "RightHand": (0, -0.52, -0.01), "LeftHand": (0, 0.93, 0.0), "Eject": (0.11, 0.14, 0.185)},
    }


def crossbow():
    steel = metal("Steel", (0.17, 0.175, 0.17), (0.1, 0.105, 0.105), (0.55, 0.55, 0.52), 0.36)
    black = metal("Black", (0.05, 0.053, 0.057), (0.03, 0.032, 0.035), (0.4, 0.4, 0.38), 0.42)
    brass = metal("Brass", *BRASS, rough=0.32)
    cord = metal("Cord", (0.2, 0.18, 0.14), (0.14, 0.12, 0.09), (0.3, 0.28, 0.22), 0.6, wear=0.3)
    grip_wood = wood("WalnutGrip", *WALNUT, (3, 3, 0.45))
    stock_wood = wood("WalnutStock", *WALNUT, (3, 0.45, 3))
    top = 0.2

    plate("Rail", [(-0.4, 0.05), (-0.4, 0.17), (-0.36, top), (1.12, top), (1.15, 0.17), (1.15, 0.1), (1.05, 0.05)], 0.12, black, bevel=0.012, segments=2)
    for side in (-1, 1):
        box("Track", (side * 0.036, 0.43, top + 0.004), (0.022, 1.3, 0.04), steel, bevel=0.005)
        plate("SidePlate", curve([(-0.34, 0.03, 1), (-0.34, 0.18, 1), (0.1, 0.18, 1), (0.24, 0.13), (0.3, 0.075, 1), (0.3, 0.03, 1)]), 0.02, steel, x=side * 0.066, bevel=0.005)
        for i in range(3):
            box("Fin", (side * 0.066, 0.42 + i * 0.05, 0.12), (0.026, 0.02, 0.05 + i * 0.016), brass, bevel=0.004)
        for y in (-0.27, 0.06):
            lathe("Bolt", sorted([(side * 0.066, 0.02), (side * 0.084, 0.02), (side * 0.09, 0.014)]), (0, y, 0.105), brass, axis="X", sides=12)
    # The rack that the crank winds along.
    rack = [(-0.12, 0.06), (0.92, 0.06)]
    y = 0.92
    while y > -0.1:
        rack += [(y, 0.02), (y - 0.022, 0.004), (y - 0.034, 0.004), (y - 0.052, 0.02)]
        y -= 0.06
    plate("Rack", rack, 0.05, steel, bevel=0.0)

    # The steel bow. Its limbs sweep back, and the string runs over a wheel at each end.
    def limb(side):
        points = curve_open([(0.0, 1.06), (0.18, 1.075), (0.38, 1.04), (0.56, 0.95), (0.7, 0.795)], 3)
        bm_name = "LimbLeft" if side < 0 else "LimbRight"
        o = plate(bm_name, [(0, 0), (1, 0), (1, 1), (0, 1)], 0.1, steel, bevel=0)
        bm = bmesh.new()
        rings = []
        for i, (x, y) in enumerate(points):
            j, k = max(0, i - 1), min(len(points) - 1, i + 1)
            dx, dy = points[k][0] - points[j][0], points[k][1] - points[j][1]
            size = math.hypot(dx, dy)
            nx, ny = -dy / size, dx / size
            along = i / (len(points) - 1)
            thick, tall = 0.026 - along * 0.008, 0.05 - along * 0.022
            rings.append([bm.verts.new((side * (x + nx * thick * a), y + ny * thick * a, 0.125 + tall * b))
                          for a, b in ((-1, -0.6), (-0.6, -1), (0.6, -1), (1, -0.6), (1, 0.6), (0.6, 1), (-0.6, 1), (-1, 0.6))])
        for a, b in zip(rings, rings[1:]):
            for i in range(8):
                bm.faces.new((a[i], a[(i + 1) % 8], b[(i + 1) % 8], b[i]))
        bm.faces.new(rings[0])
        bm.faces.new(rings[-1][::-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(o.data)
        bm.free()
        lathe("Wheel", [(-0.03, 0.02), (-0.03, 0.05), (-0.014, 0.05), (-0.008, 0.04), (0.008, 0.04), (0.014, 0.05), (0.03, 0.05), (0.03, 0.02)],
              (side * 0.69, 0.81, 0.225), brass, axis="Z", sides=16)
        lathe("WheelPin", [(-0.14, 0.012), (-0.135, 0.02), (-0.12, 0.024), (-0.07, 0.024), (-0.06, 0.014), (0.045, 0.014)], (side * 0.69, 0.81, 0.225), steel, axis="Z", sides=8)
    limb(-1)
    limb(1)
    plate("BowClamp", [(1.0, 0.03), (1.0, 0.185), (1.13, 0.185), (1.17, 0.15), (1.17, 0.06), (1.13, 0.03)], 0.2, black, bevel=0.012)
    # Two straight runs from the wheels to the nock, as its own part so it can move.
    for side in (-1, 1):
        start, stop = mathutils.Vector((side * 0.69, 0.768, 0.225)), mathutils.Vector((side * 0.012, 0.0, 0.248))
        d = stop - start
        string = lathe("String", [(0, 0.0075), (d.length, 0.0075)], (0, 0, 0), cord, "String", 6)
        turn = d.to_track_quat("Y", "Z").to_matrix()
        for v in string.data.vertices:
            v.co = turn @ v.co + start
    box("Nock", (0, 0.0, 0.248), (0.05, 0.03, 0.03), brass, "String", 0.005)

    lathe("Shaft", [(0, 0.017), (1.0, 0.017)], (0, 0.02, 0.252), stock_wood, "Dart", 10)
    lathe("Head", [(0, 0.018), (0.01, 0.028), (0.06, 0.028), (0.075, 0.019), (0.2, 0.002)], (0, 1.01, 0.252), steel, "Dart", 10)
    for i in range(3):
        a = math.radians(90 + i * 120)
        vane = plate("Vane", [(0.05, 0.01), (0.08, 0.055), (0.17, 0.055), (0.24, 0.01)], 0.007, brass, "Dart", bevel=0.0)
        for v in vane.data.vertices:
            x, y, z = v.co
            v.co = (z * math.cos(a) + x * math.sin(a), y, 0.252 + z * math.sin(a) - x * math.cos(a))

    lathe("CrankHub", [(0.02, 0.05), (0.1, 0.06), (0.125, 0.06), (0.135, 0.05)], (0, 0.3, 0.03), black, "Crank", 16, "X")
    plate("CrankArm", curve([(0.27, 0.02), (0.3, 0.058), (0.34, 0.03), (0.44, -0.16), (0.45, -0.2), (0.415, -0.215), (0.38, -0.18)]), 0.022, steel, "Crank", x=0.147, bevel=0.004)
    lathe("CrankGrip", [(0.148, 0.02), (0.165, 0.03), (0.2, 0.036), (0.26, 0.034), (0.285, 0.022)], (0, 0.42, -0.18), grip_wood, "Crank", 12, "X")

    plate("SightPost", curve([(-0.3, 0.18, 1), (-0.3, 0.28, 1), (-0.27, 0.31), (-0.23, 0.31), (-0.2, 0.28, 1), (-0.18, 0.18, 1)]), 0.03, black, x=0.045, bevel=0.005)
    lathe("Scope", [(0, 0.03), (0.005, 0.044), (0.09, 0.044), (0.11, 0.034), (0.31, 0.034), (0.33, 0.05), (0.42, 0.05), (0.425, 0.042), (0.4, 0.038)], (0.045, -0.44, 0.35), black, sides=18)
    for y in (-0.29, -0.215):
        lathe("ScopeRing", [(0, 0.03), (0.004, 0.043), (0.024, 0.043), (0.028, 0.03)], (0.045, y, 0.35), brass, sides=18)

    loft("Grip", [
        (-0.16, 0.05, -108, 0.075, 0.05), (-0.18, -0.01, -108, 0.085, 0.062), (-0.21, -0.1, -107, 0.082, 0.068), (-0.25, -0.22, -106, 0.09, 0.071),
        (-0.285, -0.33, -104, 0.1, 0.072), (-0.295, -0.37, -102, 0.09, 0.062), (-0.298, -0.382, -102, 0.066, 0.042),
    ], grip_wood, sides=16)
    loft("Stock", [
        (-0.34, 0.11, 180, 0.07, 0.058), (-0.46, 0.1, 186, 0.066, 0.056), (-0.62, 0.075, 188, 0.08, 0.058), (-0.85, 0.035, 188, 0.12, 0.062), (-1.0, 0.012, 188, 0.14, 0.063),
    ], stock_wood, sides=18, power=3)
    for i in range(4):
        y = -0.56 - i * 0.055
        loft("Wrap", [(y, 0.085 + (y + 0.56) * 0.16, 188, 0.083 + i * 0.01, 0.0635 + i * 0.001), (y - 0.04, 0.0785 + (y + 0.56) * 0.16, 188, 0.09 + i * 0.01, 0.0645 + i * 0.001)], cord, sides=18, power=3)
    loft("Butt", [(-0.99, 0.013, 188, 0.148, 0.07), (-1.02, 0.009, 188, 0.148, 0.07), (-1.035, 0.007, 188, 0.138, 0.06)], brass, sides=18, power=3)
    rod("Guard", curve_open([(-0.1, 0.04), (-0.09, -0.05), (-0.04, -0.095), (0.05, -0.1), (0.11, -0.07), (0.13, 0.04)]), 0.011, steel, flat=2)
    rod("Trigger", [(0.0, 0.04), (-0.002, -0.005), (0.007, -0.04), (0.028, -0.065)], [0.017, 0.015, 0.012, 0.008], steel, "Trigger", flat=1.2)
    return {
        "pivots": {"Dart": (0, 0.02, 0.252), "String": (0, 0.0, 0.248), "Crank": (0.1, 0.3, 0.03), "Trigger": (0, 0.0, 0.03)},
        "points": {"Muzzle": (0, 1.2, 0.252), "RightHand": (0, -0.22, -0.12), "LeftHand": (0, 0.68, 0.0)},
    }


def launcher():
    brass = metal("Brass", (0.3, 0.2, 0.08), (0.2, 0.13, 0.05), (0.75, 0.55, 0.26), 0.36, stain=0.8)
    bright = metal("BrightBrass", *BRASS, rough=0.28)
    steel = metal("Steel", (0.13, 0.13, 0.125), (0.08, 0.08, 0.078), (0.5, 0.49, 0.45), 0.4, stain=0.7)
    red = paint("RedPaint", (0.17, 0.022, 0.014), (0.1, 0.014, 0.01), chips=0.58)
    cream = paint("CreamPaint", (0.55, 0.36, 0.1), (0.42, 0.26, 0.07), chips=0.6)
    dark = metal("Dark", (0.02, 0.02, 0.022), (0.015, 0.015, 0.016), (0.1, 0.1, 0.1), 0.6, wear=0.2)
    grip_wood = wood("WalnutGrip", *WALNUT, (3, 0.7, 0.7))
    bore = 0.16

    lathe("Tube", [(0, 0.13), (0.01, 0.15), (0.7, 0.15), (0.71, 0.13)], (0, 0.36, bore), brass, sides=28)
    lathe("Flare", [(0, 0.14), (0.01, 0.172), (0.04, 0.172), (0.06, 0.158), (0.1, 0.165), (0.22, 0.205), (0.235, 0.226), (0.275, 0.226), (0.285, 0.214), (0.285, 0.15), (0.02, 0.128)],
          (0, 1.03, bore), bright, sides=28)
    # Ribs around the muzzle, like a stepped lamp.
    for i in range(14):
        a = 2 * math.pi * i / 14
        rib = plate("Rib", [(1.1, 0.15), (1.1, 0.186), (1.255, 0.224), (1.255, 0.15)], 0.02, bright, bevel=0.003)
        for v in rib.data.vertices:
            x, y, z = v.co
            v.co = (z * math.cos(a) + x * math.sin(a), y, bore + z * math.sin(a) - x * math.cos(a))
    for y in (0.5, 0.84):
        lathe("Hoop", [(0, 0.14), (0.005, 0.163), (0.045, 0.163), (0.05, 0.14)], (0, y, bore), steel, sides=28)
    for i in range(3):
        for side in (-1, 1):
            box("Fin", (side * 0.15, 0.62 + i * 0.055, bore), (0.03, 0.022, 0.08 + i * 0.026), bright, bevel=0.004)

    # The magazine is a tin that holds the grenades. It drops out to reload.
    tin = plate("Tin", curve([(-0.13, -0.25), (-0.08, -0.29, 1), (0.31, -0.29, 1), (0.36, -0.25), (0.36, 0.09), (0.31, 0.13, 1), (-0.08, 0.13, 1), (-0.13, 0.09)], 3), 0.38, red, "Magazine", bevel=0.02, segments=2)
    for side in (-1, 1):
        plate("Label", [(-0.05, -0.215), (0.28, -0.215), (0.28, 0.04), (-0.05, 0.04)], 0.014, cream, "Magazine", x=side * 0.1915, bevel=0.003)
        lathe("Sun", sorted([(side * 0.192, 0.035), (side * 0.205, 0.035), (side * 0.21, 0.028)]), (0, 0.115, -0.14), bright, "Magazine", 16, "X")
        for i in range(7):
            a = math.radians(i * 30)
            ray = plate("SunRay", [(-0.006, 0.05), (0.006, 0.05), (0.009, 0.115), (-0.009, 0.115)], 0.012, bright, "Magazine", x=side * 0.1995, bevel=0.002)
            for v in ray.data.vertices:
                x, y, z = v.co
                v.co = (x, 0.115 + y * math.sin(a) + z * math.cos(a), -0.14 - y * math.cos(a) + z * math.sin(a))
    for z in (-0.262, 0.1):
        plate("Band", [(-0.137, z - 0.013), (0.367, z - 0.013), (0.367, z + 0.013), (-0.137, z + 0.013)], 0.4, bright, "Magazine", bevel=0.006, segments=2)

    lathe("Chamber", [(0, 0.09), (0.03, 0.14), (0.06, 0.168), (0.52, 0.168), (0.54, 0.15)], (0, -0.155, bore + 0.03), steel, sides=28)
    for y in (-0.03, 0.12, 0.27):
        lathe("ChamberRing", [(0, 0.16), (0.004, 0.18), (0.026, 0.18), (0.03, 0.16)], (0, y, bore + 0.03), bright, sides=28)
    plate("Cradle", curve([(-0.24, 0.02, 1), (-0.2, 0.17), (-0.1, 0.22, 1), (0.44, 0.22, 1), (0.44, 0.08, 1), (0.4, 0.08, 1), (0.4, 0.145, 1), (-0.15, 0.145, 1), (-0.15, -0.03, 1)]), 0.13, steel, bevel=0.01)
    plate("RearSight", curve([(-0.02, 0.33, 1), (-0.02, 0.41, 1), (0.02, 0.45), (0.05, 0.45), (0.07, 0.33, 1)]), 0.026, steel, x=-0.04, bevel=0.005)
    plate("RearSight", curve([(-0.02, 0.33, 1), (-0.02, 0.41, 1), (0.02, 0.45), (0.05, 0.45), (0.07, 0.33, 1)]), 0.026, steel, x=0.04, bevel=0.005)
    plate("FrontSight", [(1.25, 0.36), (1.27, 0.44), (1.3, 0.44), (1.305, 0.36)], 0.024, steel, bevel=0.004)

    loft("Grip", [
        (-0.17, 0.09, 200, 0.08, 0.055), (-0.24, 0.06, 208, 0.092, 0.068), (-0.34, -0.005, 218, 0.088, 0.074), (-0.44, -0.095, 226, 0.088, 0.077),
        (-0.53, -0.2, 231, 0.096, 0.08), (-0.59, -0.285, 232, 0.106, 0.08), (-0.61, -0.31, 232, 0.092, 0.068), (-0.616, -0.318, 232, 0.066, 0.046),
    ], grip_wood, sides=18)
    rod("Guard", curve_open([(-0.4, -0.13), (-0.37, -0.25), (-0.27, -0.27), (-0.185, -0.2), (-0.165, -0.08), (-0.17, 0.05)]), 0.012, steel, flat=1.8)
    rod("Trigger", [(-0.24, 0.04), (-0.27, -0.06), (-0.27, -0.12), (-0.25, -0.165)], [0.018, 0.017, 0.013, 0.009], steel, "Trigger", flat=1.2)
    return {
        "pivots": {"Magazine": (0, 0.115, -0.08), "Trigger": (0, -0.25, 0.02)},
        "points": {"Muzzle": (0, 1.33, bore), "RightHand": (0, -0.42, -0.08), "LeftHand": (0, 0.68, 0.02)},
    }


def sprayer():
    copper = metal("Copper", (0.33, 0.19, 0.075), (0.2, 0.115, 0.05), (0.72, 0.46, 0.24), 0.38, stain=0.8)
    steel = metal("Steel", (0.17, 0.175, 0.17), (0.1, 0.105, 0.105), (0.55, 0.55, 0.52), 0.36, stain=0.6)
    brass = metal("Brass", *BRASS, rough=0.3)
    dark = metal("Dark", (0.035, 0.037, 0.04), (0.02, 0.021, 0.023), (0.3, 0.3, 0.3), 0.5, wear=0.6)
    red = paint("RedPaint", (0.24, 0.018, 0.012), (0.15, 0.012, 0.009), chips=0.62)
    fluid = paint("Fluid", (0.07, 0.2, 0.15), (0.045, 0.14, 0.11), chips=0.95)
    grip_wood = wood("WalnutGrip", *WALNUT, (3, 3, 0.45))
    axis = 0.1

    lathe("Tank", [(0, 0.08), (0.015, 0.14), (0.05, 0.19), (0.11, 0.215), (0.62, 0.215), (0.66, 0.2)], (0, -0.42, axis), copper, sides=32)
    for y in (-0.3, -0.06):
        lathe("TankBand", [(0, 0.205), (0.005, 0.228), (0.045, 0.228), (0.05, 0.205)], (0, y, axis), brass, sides=32)
    lathe("Collar", [(0, 0.19), (0.008, 0.245), (0.03, 0.255), (0.12, 0.255), (0.14, 0.245), (0.15, 0.19)], (0, 0.2, axis), steel, sides=32)
    for i in range(10):
        a = 2 * math.pi * (i + 0.5) / 10
        lathe("Rivet", [(0, 0.013), (0.018, 0.012), (0.024, 0.007)], (math.cos(a) * 0.233, 0.333, axis + math.sin(a) * 0.233), brass, sides=8)

    # The bottle of fluid screws onto the front and comes off to reload.
    lathe("Bottle", [(0, 0.17), (0.01, 0.195), (0.09, 0.195), (0.2, 0.175), (0.36, 0.125), (0.5, 0.085), (0.58, 0.075), (0.6, 0.06)], (0, 0.335, axis), fluid, "Bottle", 28)
    for i in range(6):
        a = 2 * math.pi * (i + 0.5) / 6
        strut = plate("Strut", [(0.4, 0.18), (0.4, 0.215), (0.545, 0.197), (0.7, 0.148), (0.9, 0.094), (0.9, 0.07), (0.7, 0.12), (0.545, 0.168)], 0.03, steel, "Bottle", bevel=0.005)
        for v in strut.data.vertices:
            x, y, z = v.co
            v.co = (z * math.cos(a) + x * math.sin(a), y, axis + z * math.sin(a) - x * math.cos(a))
    lathe("BottleRing", [(0, 0.17), (0.005, 0.213), (0.05, 0.213), (0.055, 0.17)], (0, 0.342, axis), brass, "Bottle", 28)
    lathe("Neck", [(0, 0.06), (0.005, 0.104), (0.05, 0.104), (0.055, 0.082), (0.09, 0.082), (0.095, 0.06)], (0, 0.88, axis), steel, "Bottle", 24)

    lathe("Nozzle", [(0, 0.05), (0.02, 0.066), (0.3, 0.06), (0.32, 0.05)], (0, 0.95, axis), red, "Bottle", 20)
    for i in range(3):
        lathe("NozzleRing", [(0, 0.055), (0.004, 0.073), (0.02, 0.073), (0.024, 0.055)], (0, 1.02 + i * 0.05, axis), brass, "Bottle", 20)
    lathe("Tip", [(0, 0.05), (0.005, 0.078), (0.05, 0.078), (0.06, 0.07), (0.13, 0.08), (0.14, 0.074), (0.14, 0.05), (0.03, 0.045)], (0, 1.25, axis), dark, "Bottle", 20)

    # A valve wheel, a gauge, and a filler cap on top of the tank.
    lathe("ValveStem", [(0, 0.03), (0.09, 0.024), (0.12, 0.024)], (0, -0.2, axis + 0.2), steel, axis="Z", sides=12)
    lathe("ValveHub", [(0.1, 0.022), (0.105, 0.034), (0.14, 0.034), (0.145, 0.022)], (0, -0.2, axis + 0.2), brass, "Valve", 12, "Z")
    ring = rod("ValveRing", [(-0.2 + math.cos(2 * math.pi * i / 20) * 0.085, math.sin(2 * math.pi * i / 20) * 0.085) for i in range(20)], 0.013, red, "Valve", closed=True)
    for v in ring.data.vertices:
        v.co = mathutils.Vector((v.co.z, v.co.y, axis + 0.322 - v.co.x))
    for i in range(6):
        a = math.radians(i * 60)
        spoke = box("Spoke", (0.051, 0, 0), (0.062, 0.014, 0.014), red, "Valve", 0.0)
        for v in spoke.data.vertices:
            x, y, z = v.co
            v.co = (x * math.cos(a) - y * math.sin(a), -0.2 + x * math.sin(a) + y * math.cos(a), axis + 0.322 + z)
    lathe("GaugePipe", [(0, 0.022), (0.08, 0.022)], (0, 0.05, axis + 0.2), brass, axis="Z", sides=10)
    lathe("Gauge", [(-0.03, 0.062), (-0.02, 0.068), (0.03, 0.068), (0.035, 0.05)], (0, 0.05, axis + 0.33), brass, sides=20)
    lathe("GaugeFace", [(-0.036, 0.052), (-0.02, 0.052)], (0, 0.05, axis + 0.33), dark, sides=20)
    box("Needle", (0.012, 0.012, axis + 0.342), (0.008, 0.012, 0.05), red, bevel=0.0)

    # A pipe carries pressure from the back of the tank to the collar.
    rod("Pipe", curve_open([(-0.36, axis), (-0.45, axis - 0.0), (-0.5, axis + 0.06), (-0.5, axis + 0.18), (-0.45, axis + 0.255), (-0.36, axis + 0.27)], 5), 0.022, brass, x=0.0)
    lathe("PipeCap", [(0, 0.02), (0.004, 0.036), (0.05, 0.036), (0.056, 0.02)], (0, -0.4, axis + 0.27), steel, sides=12)
    plate("PipeSeat", [(-0.395, axis + 0.14), (-0.395, axis + 0.255), (-0.355, axis + 0.255), (-0.32, axis + 0.2), (-0.32, axis + 0.14)], 0.05, steel, bevel=0.006)

    plate("Frame", curve([(-0.34, -0.09, 1), (-0.34, -0.155, 1), (-0.3, -0.185, 1), (0.28, -0.185, 1), (0.33, -0.15), (0.34, -0.09, 1)]), 0.15, dark, bevel=0.012)
    loft("Grip", [
        (-0.17, -0.14, -108, 0.076, 0.052), (-0.185, -0.19, -108, 0.082, 0.064), (-0.215, -0.28, -107, 0.082, 0.07), (-0.255, -0.4, -106, 0.09, 0.072),
        (-0.29, -0.51, -104, 0.1, 0.072), (-0.3, -0.55, -102, 0.09, 0.062), (-0.303, -0.562, -102, 0.066, 0.042),
    ], grip_wood, sides=16)
    # The front handle stands on the collar's left, as on a big hose.
    rod("HandleBar", curve_open([(0.275, axis + 0.22), (0.275, axis + 0.33), (0.31, axis + 0.4), (0.4, axis + 0.42), (0.55, axis + 0.42)], 5), 0.026, steel, x=0.0)
    lathe("HandleGrip", [(0, 0.03), (0.01, 0.042), (0.05, 0.046), (0.2, 0.046), (0.25, 0.042), (0.265, 0.03)], (0, 0.44, axis + 0.42), grip_wood, sides=16)
    rod("Guard", curve_open([(-0.09, -0.17), (-0.085, -0.26), (-0.04, -0.305), (0.05, -0.31), (0.11, -0.28), (0.13, -0.17)]), 0.012, steel, flat=2)
    rod("Trigger", [(0.01, -0.17), (0.008, -0.215), (0.017, -0.25), (0.038, -0.275)], [0.018, 0.016, 0.013, 0.009], steel, "Trigger", flat=1.2)
    return {
        "pivots": {"Bottle": (0, 0.36, axis), "Valve": (0, -0.2, axis + 0.322), "Trigger": (0, 0.01, -0.18)},
        "points": {"Muzzle": (0, 1.41, axis), "RightHand": (0, -0.23, -0.33), "LeftHand": (0, 0.57, axis + 0.42)},
    }


ALL = {
    "Revolver": revolver, "MachineGun": machine_gun, "Wrench": wrench, "Shotgun": shotgun, "Crossbow": crossbow,
    "GrenadeLauncher": launcher, "ChemicalSprayer": sprayer,
}
