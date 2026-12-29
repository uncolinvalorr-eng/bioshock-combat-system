# Fire, smoke, and fog

Part of `vfx.md`. Read that first for what applies to every part.

### Large fire

Stack thin plates, from the ground up. One emitter alone never looked right.

1. **Small flames** at the bottom, sparse.
2. **Fireball** texture above them, large and dense.
3. **A second, different explosion texture** a little higher, to blend fire into smoke.
4. **Smoke** on top, the most see-through layer, rising and slowly fading out.
5. **A light** at the base. The tutorial used `SurfaceLight`s on an invisible part. It lit the underside
   of the smoke, and the fire looked real because of it.

| Setting | Fireball layer | Smoke layer |
|---|---|---|
| `Rate` | 80 | 60 |
| `Lifetime` | 1 | 1 to 3. Longer trails further but leaves gaps |
| `LightEmission` / `LightInfluence` | 0.2 / 0.9 | about 0 / 0.9 |
| `Brightness` | 1.8 | |
| `Rotation` | -10 to 10 | -10 to 10, `RotSpeed` -5 to 5 |
| `Speed` | | 1 to 10 |
| `SpreadAngle` | 30, 30 | |
| `Acceleration` | 0.2, 2, -5 | Stronger upward |
| `TimeScale` | 0.35 | |
| `ZOffset` | 2 | 0 |

The fireball's `LightEmission` is low because its texture has dark smoke in it, which would glow.

### Burning building or object

- **Along the base:** two flame plates with different textures over each other, then a thin smoke plate.
  Without the smoke the scene looked empty.
- **In a window:** one flat plate the size of the opening with a looping fire texture: `Rate` 20,
  `Lifetime` 1 to 3, `Rotation` -15 to 15, `Speed` 0. Add a light in front of it that shines on the wall.
- **On the roof:** the same, with more smoke.

### Fog and smoke filling an area

A wide, flat, invisible plate with very large, faint particles: `Lifetime` 5, `Rate` 200, `Rotation`
-100 to 100, `RotSpeed` -10 to 10, `Speed` 0.5 to 1.5, `ZOffset` 3, `LightInfluence` 1. Weak `PointLight`s
inside give it depth, best at night.

- **200 a second for 5 seconds is 1,000 huge see-through layers.** That's the costliest effect here.
  Start at a tenth of the rate with larger particles. For fog across a whole map, use `Atmosphere`.
- It takes several seconds to build up after it starts. Call `:Emit()` once at the start to fill it.
- For clouds around a scene, place them around the edge, not over the play area.
