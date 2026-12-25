"""room_cu.py — zone 11 close-up sets built apart from the two nodes (blockout_zone11.gd _fork_set, _valve_set,
_tower_landing: one obj id each), for z10/pano_paint.py with room_pass.py's materials and light: classes from the
geometry alone — floor and ceiling by the normal, brick walls (with the course strips), the stone tablet (the mesh
much paler than the walls, facing the camera: its grooves and the glyphs keep the blockout), planks of a door
(OBJ=valve/tower: the large meshes of the door's brown); FLOOR, LANT, EXPO as in cu_paint11.sh."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import room_pass as R
from room_pass import keep, SMOOTH          # noqa: F401  (pano_paint reads them here)
import wtex as T
GAMMA = {k: 1.1 for k in ("wall", "floor", "ceil", "mark", "door")}

OBJ = os.environ.get("OBJ", "fork")
MEDS = {}


def finish(out, B, L, xyz, M):
    """The tower's grey stone takes the colour of the blockout's light (the lantern on the floor, warm); the rest as
    the passages."""
    o = R.finish(out, B, L, xyz, M)
    if OBJ == "tower_landing":
        lum = B.mean(2, keepdims=True) + 1
        tint = np.clip(B / lum, 0.4, 2.0)
        o = o * (0.45 + 0.55 * tint)
    return o


def paint(name, X, Y, Z, N, B, hard):
    """Through room_pass's packing (the footprint map, the class's pixels only)."""
    return R.packed(_paint, name, X, Y, Z, N, B, hard)


def _paint(name, X, Y, Z, N, B, hard):
    """The tower's lower landing is grey stone (blockout STONE): ashlar walls, worn stone floor; the rest as the
    passages."""
    if OBJ == "tower_landing" and name in ("wall", "ceil"):
        nh = np.sqrt(N[..., 0] ** 2 + N[..., 2] ** 2) + 1e-6
        u, v = (-X * N[..., 2] + Z * N[..., 0]) / nh, Y           # along the face, whatever its turn (round wall)
        if name == "ceil":
            u, v = X, Z
        a, _ = T.bricks(u, v, (84, 90, 96), (62, 66, 70), w=0.55, h=0.28, m=0.014, seed=81, var=0.22)
        st = R.M11.samp("stone", 300 + u * 900, 200 + v * 900, R._FP[0] * 900) / R.M11.tex("stone")[1]   # pass 2: the stone photograph's grain
        a = a * st.mean(-1, keepdims=True) ** 1.3
        return a * (1 + 0.12 * T.fbm(u, v, 0.15, 4, 82))[..., None] * (1 - 0.3 * np.clip((Y - R.FP - 1.8) / 1.2, 0, 1))[..., None]
    if OBJ == "tower_landing" and name == "floor":
        st = R.M11.samp("stone", X * 1200, Z * 1200, R._FP[0] * 1200) / R.M11.tex("stone")[1]
        return T.flags(X, Z, (74, 80, 86), (46, 50, 54)) * 0.95 * st.mean(-1, keepdims=True) ** 0.8
    return R._paint(name, X, Y, Z, N, B, hard)
LREF = [1.0]


def shade(name, X, Y, Z, N, r):
    """Close-ups keep the blockout's darkness outside the lantern's spot: the light is the blockout's luminance over
    one reference for the whole frame (pano_paint normalises per class, which lifts a mostly dark wall)."""
    return r * MEDS.get(name, LREF[0]) / LREF[0]


def classify(g):
    m = g["mesh"]; n = g["normal"]; y = g["xyz"][..., 1]; ny = n[..., 1]
    o = g.get("o_" + OBJ, m > 0)
    b = g["_blk"].astype(np.float32); lum = b.mean(2)
    cnt = np.bincount(m.ravel(), minlength=m.max() + 1)
    big = (cnt > 0.01 * m.size)[m]
    floor = o & (ny > 0.8) & (y < R.FP + 0.1)
    ceil = o & (np.abs(ny) > 0.8) & (y > R.FP + 1.5)
    vert = o & (np.abs(ny) < 0.5) & ~floor & ~ceil
    wl = np.median(lum[vert & big]) if (vert & big).any() else 30.0
    med = {i: np.median(lum[m == i]) for i in np.unique(m[vert]) if i}
    pale = np.isin(m, [i for i, v in med.items() if v > 2.5 * wl and cnt[i] > 0.003 * m.size])
    st = R.strips(m, vert & ~pale, R.minspan(g))
    c = {"floor": floor, "ceil": ceil, "mark": pale & vert}
    if OBJ in ("valve", "tower_landing"):
        # the door at the end of the passage: the vertical faces turned to the camera (the side walls run along the
        # view); its iron (grey in the blockout) keeps
        ray = np.nan_to_num(g["xyz"] - g["eye"]); ray /= np.maximum(np.linalg.norm(ray, axis=-1, keepdims=True), 1e-6)
        facing = np.abs((n * ray).sum(-1)) > (0.85 if OBJ == "valve" else 0.6)
        grey = np.abs(b[..., 2] - b[..., 0]) < 0.25 * np.maximum(lum, 1)
        if OBJ == "tower_landing":                         # stone round it is grey: the door is the brown (its leaf)
            hue = (b[..., 2] - b[..., 0]) / np.maximum(lum, 1)
            pale = np.zeros_like(pale)
            door = vert & (hue > 0.55) & (lum > 20) & facing
        else:
            door = vert & facing & ~pale & ~grey
        bat = np.zeros(m.shape, bool)                      # its cross battens: flat wide meshes → dark oak
        for i in np.unique(m[door]):
            ys, xs = np.nonzero(m == i)
            if ys.max() - ys.min() < 0.2 * (xs.max() - xs.min() + 1):
                bat |= (m == i)
        c["door"] = door & ~bat
        c["batten"] = door & bat
        c["paper" if OBJ == "valve" else "mark"] = c.pop("mark") & pale
        wall = vert & ~pale & ~door & (~facing if OBJ == "valve" else True)
    else:
        wall = vert & ~pale & (big | st)
    c["wall"] = wall
    L = b[..., ::-1] @ np.array([0.299, 0.587, 0.114], np.float32) + 1.0
    LREF[0] = float(np.percentile(L[m > 0], 99.5)) * 0.62
    for k, v in c.items():
        if v.any():
            MEDS[k] = float(np.median(L[v]))
    return c
