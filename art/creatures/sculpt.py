"""Sculpts creatures from signed distance shapes (negative inside). Units are studs.

+Y is forward and +Z is up, which becomes Roblox's -Z and +Y.
"""
import math

import numpy as np


def _hex(color):
    return np.array([int(color[i : i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)


def _turn(degrees):
    x, y, z = (math.radians(a) for a in degrees)
    rx = np.array([[1, 0, 0], [0, math.cos(x), -math.sin(x)], [0, math.sin(x), math.cos(x)]])
    ry = np.array([[math.cos(y), 0, math.sin(y)], [0, 1, 0], [-math.sin(y), 0, math.cos(y)]])
    rz = np.array([[math.cos(z), -math.sin(z), 0], [math.sin(z), math.cos(z), 0], [0, 0, 1]])
    return (rz @ ry @ rx).astype(np.float32)


class Shape:
    """mirror draws it on both sides of x = 0. blend is how softly it melts into the rest."""

    def __init__(self, color, blend, mirror, cut):
        self.color, self.blend, self.mirror, self.cut = _hex(color), blend, mirror, cut

    def distance(self, p):
        if self.mirror:
            p = np.stack((np.abs(p[:, 0]), p[:, 1], p[:, 2]), 1)
        return self._distance(p)

    def bounds(self):
        low, high = self._bounds()
        if self.mirror:
            reach = max(abs(low[0]), abs(high[0]))
            low, high = np.array([-reach, *low[1:]]), np.array([reach, *high[1:]])
        return low, high


class Ball(Shape):
    def __init__(self, center, radii, color, blend=0.3, mirror=False, turn=(0, 0, 0), cut=False):
        super().__init__(color, blend, mirror, cut)
        self.c, self.r, self.t = np.array(center, np.float32), np.array(radii, np.float32), _turn(turn)

    def tip(self, to, around, degrees):
        """Leans the ball back around a point, then moves that point to another."""
        lean = _turn((degrees, 0, 0))
        self.c = (lean @ (self.c - np.array(around, np.float32)) + np.array(to, np.float32)).astype(np.float32)
        self.t = lean @ self.t

    def _distance(self, p):
        q = (p - self.c) @ self.t
        a = np.linalg.norm(q / self.r, axis=1)
        b = np.linalg.norm(q / (self.r * self.r), axis=1)
        return np.where(a < 1e-3, -self.r.min(), a * (a - 1) / np.maximum(b, 1e-6))

    def _bounds(self):
        reach = float(self.r.max())
        return self.c - reach, self.c + reach


class Block(Shape):
    """half is half the size, with the rounding included."""

    def __init__(self, center, half, color, round=0.2, blend=0.2, mirror=False, turn=(0, 0, 0), cut=False):
        super().__init__(color, blend, mirror, cut)
        self.c, self.h, self.round, self.t = np.array(center, np.float32), np.array(half, np.float32), round, _turn(turn)

    def _distance(self, p):
        q = np.abs((p - self.c) @ self.t) - self.h + self.round
        return np.linalg.norm(np.maximum(q, 0), axis=1) + np.minimum(q.max(1), 0) - self.round

    def _bounds(self):
        reach = float(np.linalg.norm(self.h))
        return self.c - reach, self.c + reach


class Limb(Shape):
    """A tapered tube through points, with one radius for each."""

    def __init__(self, points, radii, color, blend=0.2, mirror=False, cut=False):
        super().__init__(color, blend, mirror, cut)
        self.p, self.r = np.array(points, np.float32), radii

    def _distance(self, p):
        best = None
        for i in range(len(self.p) - 1):
            a, d = self.p[i], self.p[i + 1] - self.p[i]
            h = np.clip(((p - a) @ d) / (d @ d), 0, 1)
            g = np.linalg.norm(p - a - h[:, None] * d, axis=1) - (self.r[i] + (self.r[i + 1] - self.r[i]) * h)
            best = g if best is None else np.minimum(best, g)
        return best

    def _bounds(self):
        reach = max(self.r)
        return self.p.min(0) - reach, self.p.max(0) + reach


def scaled(shapes, origin, size):
    """Grows round shapes and limbs away from a point."""
    origin = np.array(origin, np.float32)
    for s in shapes:
        if isinstance(s, Limb):
            s.p, s.r = origin + (s.p - origin) * size, [r * size for r in s.r]
        else:
            s.c, s.r = origin + (s.c - origin) * size, s.r * size
    return shapes


class Paint:
    """Colors the surface inside an ellipsoid without changing the shape."""

    def __init__(self, center, radii, color, soft=0.3, mirror=False, turn=(0, 0, 0)):
        self.ball = Ball(center, radii, color, mirror=mirror, turn=turn)
        self.soft = soft


def _union(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25


class Part:
    """Shapes are in the creature's space, except that a part with several places is drawn at x = 0.

    pivot is the point it turns around. places lists (name, x) for each copy.
    """

    def __init__(self, shapes, pivot, triangles, places=None, paints=()):
        self.shapes, self.pivot, self.triangles, self.paints = shapes, np.array(pivot, np.float32), triangles, paints
        self.places = places

    def field(self, p):
        f = None
        for s in self.shapes:
            d = s.distance(p)
            if f is None:
                f = d
            elif s.cut:
                f = -_union(-f, d, s.blend)
            else:
                f = _union(f, d, s.blend)
        return f

    def color(self, p):
        solid = [s for s in self.shapes if not s.cut]
        d = np.stack([s.distance(p) for s in solid], 1)
        # Small details keep a crisp edge, and big shapes melt into each other.
        soft = np.array([max(s.blend * 0.35, 0.02) for s in solid], np.float32)
        weight = np.exp(-np.clip((d - d.min(1, keepdims=True)) / soft, 0, 40))
        weight /= weight.sum(1, keepdims=True)
        color = weight @ np.stack([s.color for s in solid])
        for paint in self.paints:
            inside = -paint.ball.distance(p)
            mask = np.clip(inside / max(paint.soft, 1e-3) + 0.5, 0, 1)[:, None]
            # Paint stays off eyes, teeth, and claws, which have almost no blend.
            big = np.array([s.blend > 0.06 for s in solid], np.float32)
            mask = mask * (weight @ big)[:, None]
            color = color * (1 - mask) + paint.ball.color * mask
        return color

    def grid(self, steps):
        lows, highs = zip(*(s.bounds() for s in self.shapes if not s.cut))
        low, high = np.min(lows, 0), np.max(highs, 0)
        voxel = float((high - low).max() / steps)
        low = low - voxel * 4
        size = np.ceil((high - low) / voxel).astype(int) + 5
        axes = [low[i] + np.arange(size[i]) * voxel for i in range(3)]
        points = np.stack(np.meshgrid(*axes, indexing="ij"), -1).reshape(-1, 3).astype(np.float32)
        return self.field(points).reshape(size), low, voxel


class Creature:
    """top is an optional (color, how far up a face must point) for moss or dust.

    mottle is how much the color varies in streaks, for fur and stone.
    """

    def __init__(self, parts, top=None, mottle=0.0):
        self.mottle = mottle
        self.parts, self.top = parts, (_hex(top[0]), top[1]) if top else None

    def _everything(self, p, skip):
        best = np.full(len(p), 1e3, np.float32)
        for name, part in self.parts.items():
            if name in skip:
                continue
            for _, x in part.places or [(name, 0)]:
                best = np.minimum(best, part.field(p - np.array([x, 0, 0], np.float32)))
        return best

    def shade(self, name, p, normal, skip=frozenset()):
        """Color with soft shadow in the creases and light from above painted in."""
        part = self.parts[name]
        color = part.color(p)
        if self.top:
            amount = np.clip((normal[:, 2] - self.top[1]) / 0.2, 0, 1)[:, None]
            big = np.array([0.0 if s.blend <= 0.06 else 1.0 for s in part.shapes if not s.cut])
            d = np.stack([s.distance(p) for s in part.shapes if not s.cut], 1)
            amount = amount * big[d.argmin(1)][:, None]
            color = color * (1 - amount) + self.top[0] * amount
        shift = np.array([part.places[0][1] if part.places else 0, 0, 0], np.float32)
        x, y, z = (p * np.array([3.1, 1.3, 2.3], np.float32)).T
        streaks = np.sin(x + 2 * np.sin(y * 1.7 + z)) * np.sin(z * 1.9 + 1.5 * np.sin(x * 1.3 + y))
        light = np.ones(len(p), np.float32)
        nearby = np.ones(len(p), np.float32)
        for reach, strength in ((0.15, 0.35), (0.45, 0.35), (1.0, 0.3)):
            own = part.field(p + normal * reach) / reach
            light -= strength * (1 - np.clip(own, 0, 1))
            others = self._everything(p + shift + normal * reach, skip | {name}) / reach
            nearby -= strength * (1 - np.clip(others, 0, 1))
        # Other parts move, so their shadow stays faint.
        light = (0.5 + 0.5 * light) * (0.82 + 0.18 * nearby) * (1 + self.mottle * streaks)
        light = light * (0.88 + 0.2 * normal[:, 2])
        return np.clip(color * light[:, None], 0, 1)
