"""The weapon designs. Each function builds its pieces and returns its pivots and points."""
import math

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


ALL = {"Revolver": revolver, "MachineGun": machine_gun, "Wrench": wrench}
