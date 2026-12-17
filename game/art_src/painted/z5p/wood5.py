"""wood5.py VP PAINT BLK GEO.npz NAME TEX OUT [m=1.2] [level=1.0] [tint=r,g,b] [pass=qapass]

World-mapped plank texture on one piece of furniture (mask o_NAME in GEO), with a crude mip so planks
do not alias at grazing angles; shading from the blockout's smoothed light, mesh borders darkened so
the blockout's shapes stay crisp. Planks run along the piece's long horizontal axis.
Objects with ids (o_work_* etc.) stay untouched.
"""
import sys
sys.path.insert(0, '/home/user/owlight-detective/game/tools')
sys.path.insert(0, '/home/user/owlight-detective/game/art_src/painted/z5p')
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import pano_geom as pg
from rich5 import tileable


def load(p, W, H):
    return np.asarray(Image.open(p).convert('RGB').resize((W, H), Image.LANCZOS), np.float32)


def main():
    vp, paint, blk, geo, name, tex, out = sys.argv[1:8]
    kw = dict(a.split('=', 1) for a in sys.argv[8:])
    m = float(kw.get('m', 1.2)); level = float(kw.get('level', 1.0))
    tint = np.array([float(x) for x in kw.get('tint', '1,1,1').split(',')], np.float32)
    A = load(paint, 4096, 2048); H, W = A.shape[:2]
    B = load(blk, W, H)
    g = pg.load(vp, W, scene='house', pass_dir=Path(kw.get('pass', 'qapass')))
    z = np.load(geo)
    if ':' in name:
        f_, k_ = name.split(':'); M = np.load(f_)[k_]
    else:
        M = z['o_' + name]
    if 'sub' in kw:
        for k_ in kw['sub'].split('+'):
            S_ = z['o_' + k_]
            M = M & ~(S_ if S_.shape == M.shape else False)
    if M.shape != (H, W):
        M = np.asarray(Image.fromarray(M.astype(np.uint8) * 255).resize((W, H), Image.NEAREST)) > 127
    # Per mesh: fit a plane to the pass points, then rebuild exact ray-plane hits (the pass depth is
    # quantised and its normals are noisy or missing).  Horizontal-ish planes get (across, along) in
    # plan, vertical ones (height, run along the face).  'axis' = auto (long axis of the piece),
    # x, z, or mesh (each mesh its own long axis, for beams).
    xyz = g.xyz
    D = pg.world_from_local(pg.local_dirs(W), g.heading).astype(np.float64)
    eye = np.asarray(g.eye, np.float64)
    mesh = g.mesh
    ids, cnt = np.unique(mesh[M], return_counts=True)
    big = ids[cnt > int(kw.get('minpx', 1500))]
    small = M & ~np.isin(mesh, big)
    mesh = mesh.copy()
    if small.any():  # misdecoded ring pixels -> nearest big-mesh id
        idx = nd.distance_transform_edt(small, return_distances=False, return_indices=True)
        mesh[small] = mesh[idx[0][small], idx[1][small]]
    u = np.zeros((H, W)); v = np.zeros((H, W))
    axis = kw.get('axis', 'auto')
    def longdir(P2):
        P2 = P2 - P2.mean(0); _, V_ = np.linalg.eigh(P2.T @ P2); return V_[:, -1]
    planes = {}
    allh = []
    for mid in big:
        mm = M & (mesh == mid)
        P = xyz[mm].astype(np.float64); P = P[np.isfinite(P).all(1)]
        if len(P) < 50:
            continue
        c = P.mean(0); _, _, Vt = np.linalg.svd(P[::max(1, len(P) // 20000)] - c, full_matrices=False)
        nrm = Vt[-1]
        planes[mid] = (mm, c, nrm)
        if abs(nrm[1]) > 0.6:
            allh.append(P[:, [0, 2]][::7])
    if axis == 'x':
        d0 = np.array([1.0, 0.0])
    elif axis == 'z':
        d0 = np.array([0.0, 1.0])
    else:
        d0 = longdir(np.concatenate(allh)) if allh else np.array([1.0, 0.0])
    for mid, (mm, c, nrm) in planes.items():
        Dm = D[mm]; den = Dm @ nrm
        den = np.where(np.abs(den) < 1e-5, 1e-5, den)
        t = ((c - eye) @ nrm) / den
        Q = eye + t[:, None] * Dm
        d = longdir(xyz[mm][:, [0, 2]][np.isfinite(xyz[mm]).all(1)].astype(np.float64)) if axis == 'mesh' else d0
        e = np.array([-d[1], d[0]])
        along = Q[:, 0] * d[0] + Q[:, 2] * d[1]; across = Q[:, 0] * e[0] + Q[:, 2] * e[1]
        if abs(nrm[1]) > 0.6:
            u[mm] = across / m; v[mm] = along / m
        else:
            fd = abs(nrm[0] * d[0] + nrm[2] * d[1])
            run = along if fd < 0.5 else across
            if kw.get('swap'):   # boards standing up (doors)
                u[mm] = run / m; v[mm] = Q[:, 1] / m
            else:
                u[mm] = Q[:, 1] / m; v[mm] = run / m
    M = M & np.isin(mesh, list(planes))
    T = np.asarray(Image.open(tex).convert('RGB'), np.float32)
    if kw.get('flatten'):   # remove vignetting / uneven light baked into the texture photo
        fs = float(kw['flatten'])
        T = T / np.maximum(nd.gaussian_filter(T, (fs, fs, 0), mode='wrap'), 1) * T.mean((0, 1))
    npl = int(kw.get('planks', 0))
    if npl:
        # boards: the texture already wraps across the grain; wrap it along the grain only, then give
        # every board its own lengthwise offset so the joints are staggered like a real floor
        h_ = T.shape[0]; R_ = np.roll(T, h_ // 2, 0)
        yy = np.minimum(np.arange(h_), h_ - 1 - np.arange(h_))[:, None, None] / (h_ / 2)
        mw = np.clip(yy / 0.25, 0, 1); T = T * mw + R_ * (1 - mw)
        bi = np.floor(u * npl)
        v = v + np.mod(np.sin(bi * 12.9898 + 3.1) * 43758.5453, 1.0) * 3.0
    else:
        T = tileable(T)
    th, tw = T.shape[:2]
    # footprint in texels
    gu = np.hypot(*np.gradient(u)); gv = np.hypot(*np.gradient(v))
    fp = np.clip(np.maximum(gu, gv) * tw * float(kw.get('mipbias', 1.0)), 0, 64)
    fp = np.where(M, fp, 0)
    sig = [0, 1, 2, 4, 8, 16]
    cols = []
    for s in sig:
        Ts = nd.gaussian_filter(T, (s, s, 0), mode='wrap') if s else T
        x = np.mod(u, 1) * tw; y = np.mod(v, 1) * th
        cols.append(np.stack([nd.map_coordinates(Ts[..., c], [y[M], x[M]], order=1, mode='grid-wrap') for c in range(3)], -1))
    f = np.clip(np.log2(np.maximum(fp[M] / 1.5, 1)), 0, len(sig) - 1)
    i0 = np.floor(f).astype(int); i1 = np.minimum(i0 + 1, len(sig) - 1); t = (f - i0)[:, None]
    C = np.stack(cols, 0)
    idx = np.arange(C.shape[1])
    col = C[i0, idx] * (1 - t) + C[i1, idx] * t
    if npl:  # butt joints where a board's texture wraps
        fv = np.mod(v[M] * float(kw.get('joint', 1.0)), 1.0)
        jw = np.maximum(np.minimum(fv, 1 - fv) / max(0.004, 1e-9), 0)
        col *= (0.55 + 0.45 * np.clip(jw / np.maximum(fp[M] / 1.5, 1), 0, 1))[:, None]
    # shading from blockout light
    Lb = B.mean(-1)
    num = nd.gaussian_filter(np.where(M, Lb, 0), 3); den = nd.gaussian_filter(M.astype(np.float32), 3) + 1e-4
    Ls = num / den
    sh = Ls[M] / np.median(Ls[M])
    cm = col.mean(0, keepdims=True); col = cm + (col - cm) * float(kw.get('contrast', 1.0))
    gy_ = col.mean(1, keepdims=True); col = gy_ + (col - gy_) * float(kw.get('sat', 1.0))
    col = col / max(col.mean(), 1) * 128 * level * tint * sh[:, None]
    O = A.copy()
    O[M] = np.clip(col, 0, 255)
    # crisp mesh borders inside the piece
    bd = np.zeros_like(M)
    bd[:, 1:] |= mesh[:, 1:] != mesh[:, :-1]; bd[1:, :] |= mesh[1:, :] != mesh[:-1, :]
    bd = nd.binary_dilation(bd, iterations=1) & M
    O[bd] *= float(kw.get('bd', 0.62))
    keep = np.zeros_like(M)
    for k in z.files:
        if k.startswith(tuple(kw.get('keep', 'o_work_,o_chap_').split(','))) and not kw.get('nokeep'):
            km = z[k]
            keep |= km if km.shape == (H, W) else False
    mf = nd.gaussian_filter((M & ~nd.binary_dilation(keep, iterations=2)).astype(np.float32), 0.8)[..., None]
    R = A * (1 - mf) + O * mf
    Image.fromarray(np.clip(R, 0, 255).astype(np.uint8)).save(out)
    print('wood ->', out, int(M.sum()))


if __name__ == '__main__':
    main()
