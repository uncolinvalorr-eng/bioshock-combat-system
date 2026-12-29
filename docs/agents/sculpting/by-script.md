# Sculpting by script

Part of `sculpting.md`. Read that first for what applies to every part.

## Sculpting by script

Run Blender headless. The shape is a numpy distance field (negative inside) on a voxel grid:

- Combine ellipsoids and tapered strokes with a smooth minimum, and carve with a smooth maximum.
  Mirror by using `abs(X)`.
- **Compute each stroke only in the box around it.** Running every stroke over the whole grid took
  over 200 seconds; boxed strokes brought the whole run to about 13. Use float32.
- Draft with a coarse voxel size (about 1% of the model's width) and go finer for the last pass.
- Turn the field into a mesh with `openvdb`: `FloatGrid.copyFromArray`, then `convertToQuads`.
- Push vertices along their normals for detail (noise, cell noise for warts, sines for folds), and
  paint color and roughness into vertex colors from the same masks.
- Keep eyes, teeth, and tongue as separate objects.
- Sample curved paths with a spline. Straight pieces between points show as kinks.
- After carving a mouth, add the jaw wall and the back of the throat again as their own strokes.

The boxed stroke, where `f` is the field, `lo` the grid's corner, `n` its size, `VOX` the voxel
size, and `AX`, `Y`, `Z` the open grid axes (`AX` is `abs(X)`):

```python
def smin(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * .25

def stroke(f, P, R, blend, cut=False, k=.04):
    P = np.array(P, np.float32); pad = max(R) + max(blend, k) + .03
    a = P.min(0) - pad; b = P.max(0) + pad; a[0] = -b[0]
    i0 = np.clip(((a - lo) / VOX).astype(int), 0, n - 1)
    i1 = np.clip(((b - lo) / VOX).astype(int) + 2, 1, n)
    sl = tuple(slice(int(u), int(v)) for u, v in zip(i0, i1))
    x, y, z, g = AX[sl[0]], Y[:, sl[1]], Z[:, :, sl[2]], None
    for q in range(len(P) - 1):
        A = P[q]; d = P[q + 1] - A
        h = np.clip(((x-A[0])*d[0] + (y-A[1])*d[1] + (z-A[2])*d[2]) / (d @ d), 0, 1)
        c = np.sqrt((x-A[0]-h*d[0])**2 + (y-A[1]-h*d[1])**2 + (z-A[2]-h*d[2])**2)
        c = c - (R[q] + (R[q + 1] - R[q]) * h)
        g = c if g is None else smin(g, c, k)
    f[sl] = -smin(-f[sl], g, blend) if cut else smin(f[sl], g, blend)
    return f
```
