#!/usr/bin/env python3
"""Blockout geometry for the panorama auto-checks (round table 2026-12-06 zone 2, decision 7).

art_src/render_qa_pass.gd renders, for every viewpoint, cube faces of linear depth and of a per-mesh index. This
module turns them into equirect maps in the panorama contract (scripts/core/pano_math.gd: u = 0.5 + yaw/360,
v = 0.5 - pitch/180, centre = yaw 0 = the viewpoint's heading) and gives:
  Geo.rng      ray length from the eye, metres (inf = sky / nothing)
  Geo.mesh     mesh index (0 = sky / nothing), Geo.meshes[n] = {path, obj_id, crown, glass}
  Geo.xyz      world position of every pixel (NaN for the sky)
  Geo.normal   world normal estimated from the positions (NaN where undefined)
plus projection helpers (world point → yaw/pitch/pixel of a viewpoint) shared by obj_match.py and flat_check.py.

The pass is cached per scene under builds/qa_pass/<scene>/ (builds/ is local, never committed) and re-rendered when
the blockout sources are newer than the cache:
  python3 game/tools/pano_geom.py --render [--scene=slice01|house|all] [--force]
Godot runs inside `flock /tmp/owlight-godot.lock` (one Godot run at a time, CLAUDE.md).
Libraries: numpy, Pillow, scipy (BSD / HPND) — commercial use allowed.
"""
from __future__ import annotations

import argparse
import json
import math
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

GAME = Path(__file__).resolve().parent.parent
REPO = GAME.parent
CACHE = REPO / "builds" / "qa_pass"
WIDTH = 2048                      # analysis width of every equirect map (painted panoramas are downscaled to it)
SCENES = {
    "slice01": {"tscn": "res://art_src/slice01_blockout.tscn", "far": 400.0,
                "src": ["art_src/blockout.gd", "art_src/slice01_blockout.tscn", "art_src/render_qa_pass.gd"]},
    "house": {"tscn": "res://art_src/house_blockout.tscn", "far": 60.0,
              "src": ["art_src/blockout.gd", "art_src/blockout_house.gd", "art_src/house_blockout.tscn",
                      "art_src/render_qa_pass.gd"]},
}
# must match art_src/render_panos.gd FACES
FACES = {
    "front": ((0, 0, -1), (0, 1, 0)),
    "right": ((1, 0, 0), (0, 1, 0)),
    "back": ((0, 0, 1), (0, 1, 0)),
    "left": ((-1, 0, 0), (0, 1, 0)),
    "up": ((0, 1, 0), (0, 0, 1)),
    "down": ((0, -1, 0), (0, 0, -1)),
}


# ------------------------------------------------------------------ angles and directions

def deg_per_px(width: int = WIDTH) -> float:
    return 360.0 / width


def pix_to_angles(x, y, width: int = WIDTH):
    """Pixel centre → (yaw 0…360, pitch). Arrays or scalars."""
    h = width // 2
    yaw = ((np.asarray(x, dtype=np.float64) + 0.5) / width - 0.5) * 360.0
    pitch = 90.0 - (np.asarray(y, dtype=np.float64) + 0.5) / h * 180.0
    return np.mod(yaw, 360.0), pitch


def angles_to_pix(yaw, pitch, width: int = WIDTH):
    """(yaw, pitch) → fractional pixel (x, y) of the equirect (x wraps)."""
    h = width // 2
    x = (np.mod(np.asarray(yaw, dtype=np.float64) / 360.0 + 0.5, 1.0)) * width - 0.5
    y = (0.5 - np.asarray(pitch, dtype=np.float64) / 180.0) * h - 0.5
    return x, y


def local_dirs(width: int = WIDTH) -> np.ndarray:
    """Unit view directions of every equirect pixel in the viewpoint's local frame (-Z = yaw 0, +X = yaw 90)."""
    h = width // 2
    u = (np.arange(width, dtype=np.float64) + 0.5) / width
    v = (np.arange(h, dtype=np.float64) + 0.5) / h
    yaw, pitch = np.meshgrid((u - 0.5) * 2.0 * math.pi, (0.5 - v) * math.pi)
    return np.stack([np.sin(yaw) * np.cos(pitch), np.sin(pitch), -np.cos(yaw) * np.cos(pitch)], axis=-1)


def world_from_local(d: np.ndarray, heading: float) -> np.ndarray:
    """Local direction → world direction: local yaw + heading = world yaw (clockwise from -Z, render_panos.gd)."""
    t = math.radians(heading)
    c, s = math.cos(t), math.sin(t)
    x, y, z = d[..., 0], d[..., 1], d[..., 2]
    # yaw_w = yaw_l + heading: (sin yaw_w, -cos yaw_w) = rotation of (sin yaw_l, -cos yaw_l)
    return np.stack([x * c - z * s, y, x * s + z * c], axis=-1)


def project(points: np.ndarray, eye, heading: float, width: int = WIDTH):
    """World points (…, 3) → (x, y, dist) in a viewpoint's equirect (render_panos.gd local_yaw_pitch)."""
    p = np.asarray(points, dtype=np.float64) - np.asarray(eye, dtype=np.float64)
    world_yaw = np.degrees(np.arctan2(p[..., 0], -p[..., 2]))
    yaw = np.mod(world_yaw - heading, 360.0)
    horiz = np.hypot(p[..., 0], p[..., 2])
    pitch = np.degrees(np.arctan2(p[..., 1], horiz))
    x, y = angles_to_pix(yaw, pitch, width)
    return x, y, np.sqrt(horiz ** 2 + p[..., 1] ** 2)


# ------------------------------------------------------------------ cube → equirect (nearest: indices must not blend)

def _cube_lookup(width: int):
    """For every equirect pixel: face name index, face pixel (i, j), and the cosine to the face axis."""
    d = local_dirs(width)
    h = width // 2
    best = np.full((h, width), -np.inf)
    face_of = np.zeros((h, width), np.int8)
    names = list(FACES)
    for k, name in enumerate(names):
        z = d @ np.array(FACES[name][0], dtype=np.float64)
        m = z > best
        best = np.where(m, z, best)
        face_of[m] = k
    return d, best, face_of, names


def cube_to_equirect_nearest(faces: dict, width: int = WIDTH) -> tuple[dict, np.ndarray]:
    """faces: name → (s, s, C) array; returns name-independent equirect (h, w, C) and the face-axis cosine."""
    d, cosz, face_of, names = _cube_lookup(width)
    s = next(iter(faces.values())).shape[0]
    ch = next(iter(faces.values())).shape[2]
    out = np.zeros(d.shape[:2] + (ch,), dtype=next(iter(faces.values())).dtype)
    for k, name in enumerate(names):
        sel = face_of == k
        f = np.array(FACES[name][0], dtype=np.float64)
        up = np.array(FACES[name][1], dtype=np.float64)
        r = np.cross(f, up)
        ds = d[sel]
        zs = ds @ f
        x = (ds @ r) / zs
        y = (ds @ up) / zs
        px = np.clip(np.floor((x + 1.0) * 0.5 * s), 0, s - 1).astype(np.int32)
        py = np.clip(np.floor((1.0 - y) * 0.5 * s), 0, s - 1).astype(np.int32)
        out[sel] = faces[name][py, px]
    return out, cosz


def decode_mesh(rgb: np.ndarray) -> np.ndarray:
    """render_qa_pass.gd _code48: byte = 64 + 4k + 2 per channel, base 48; black = nothing."""
    a = rgb.astype(np.int32)
    k = np.clip(np.round((a - 66) / 4.0), 0, 47).astype(np.int32)
    n = k[..., 0] * 2304 + k[..., 1] * 48 + k[..., 2]
    n[a.max(-1) < 40] = 0
    return n


def decode_depth(rgb: np.ndarray, far: float) -> np.ndarray:
    """render_qa_pass.gd: R = 64 + high, G = 64 + low (192 steps each), B = 200; the sky has B = 0."""
    a = rgb.astype(np.float64)
    t = np.clip(a[..., 0] - 64, 0, 191) * 192 + np.clip(a[..., 1] - 64, 0, 191)
    d = t / 36863.0 * far
    d[rgb[..., 2] < 100] = np.inf
    return d


# ------------------------------------------------------------------ the pass of one viewpoint

class Geo:
    """Blockout geometry of one viewpoint at the analysis width."""

    def __init__(self, vp: str, eye, heading: float, rng: np.ndarray, mesh: np.ndarray, meshes: list,
                 anchors: dict | None = None, interior: bool = False):
        self.vp = vp
        self.eye = np.asarray(eye, dtype=np.float64)
        self.heading = float(heading)
        self.rng = rng
        self.mesh = mesh
        self.meshes = meshes
        self.anchors = anchors or {}
        self.interior = interior
        self.width = rng.shape[1]
        self._xyz = None
        self._normal = None

    @property
    def sky(self) -> np.ndarray:
        return ~np.isfinite(self.rng)

    @property
    def xyz(self) -> np.ndarray:
        if self._xyz is None:
            d = world_from_local(local_dirs(self.width), self.heading)
            r = np.where(np.isfinite(self.rng), self.rng, np.nan)
            self._xyz = self.eye + d * r[..., None]
        return self._xyz

    @property
    def normal(self) -> np.ndarray:
        """World normal from neighbouring positions (central differences; NaN at depth breaks)."""
        if self._normal is None:
            p = self.xyz
            dx = np.roll(p, -1, axis=1) - np.roll(p, 1, axis=1)
            dy = np.zeros_like(p)
            dy[1:-1] = p[2:] - p[:-2]
            n = np.cross(dx, dy)
            ln = np.linalg.norm(n, axis=-1, keepdims=True)
            with np.errstate(invalid="ignore", divide="ignore"):
                n = n / ln
            # a break in depth (silhouette) makes the cross product meaningless there
            r = self.rng
            rr = np.where(np.isfinite(r), r, 1e6)
            jump = np.zeros(r.shape, bool)
            for ax in (0, 1):
                a = np.roll(rr, -1, axis=ax)
                b = np.roll(rr, 1, axis=ax)
                jump |= (np.abs(a - b) > 0.06 * rr + 0.05)
            n[jump] = np.nan
            self._normal = n
        return self._normal

    def is_crown(self) -> np.ndarray:
        crown = np.array([bool(m.get("crown")) for m in self.meshes] or [False])
        return crown[self.mesh]

    def obj_ids(self) -> np.ndarray:
        """Per-pixel obj_id string index into self.obj_names (0 = none)."""
        names = [""] + sorted({m.get("obj_id", "") for m in self.meshes if m.get("obj_id")})
        idx = {n: i for i, n in enumerate(names)}
        lut = np.array([idx.get(m.get("obj_id", ""), 0) for m in self.meshes] or [0])
        self.obj_names = names
        return lut[self.mesh]

    def box_mask(self, lo, hi) -> np.ndarray:
        """Pixels whose blockout surface lies inside the world box [lo, hi] (what of that box this viewpoint sees)."""
        p = self.xyz
        lo = np.asarray(lo, dtype=np.float64)
        hi = np.asarray(hi, dtype=np.float64)
        with np.errstate(invalid="ignore"):
            return np.all((p >= lo) & (p <= hi), axis=-1)

    def project(self, points: np.ndarray):
        return project(points, self.eye, self.heading, self.width)


def scene_of_vp(vp: str) -> str:
    return "slice01" if vp.split("-")[1] in ("GATE", "ALLEY", "PATH", "PIER", "SHED") else "house"


def _stale(scene: str) -> bool:
    d = CACHE / scene
    meta = d / "qa_pass.json"
    if not meta.exists():
        return True
    t = meta.stat().st_mtime
    return any((GAME / s).stat().st_mtime > t for s in SCENES[scene]["src"] if (GAME / s).exists())


def render(scene: str, face: int = 768, force: bool = False) -> Path:
    """Render the pass of a scene into the cache (if stale). Godot under the shared lock."""
    d = CACHE / scene
    if not force and not _stale(scene):
        return d
    tmp = Path(tempfile.mkdtemp(prefix=f"qa_pass_{scene}_"))
    godot = os.environ.get("GODOT", "godot")
    cmd = [godot, "--path", str(GAME), "--rendering-driver", "opengl3", "-s", "res://art_src/render_qa_pass.gd", "--",
           f"--out={tmp}", f"--scene={SCENES[scene]['tscn']}", f"--face={face}", f"--far={SCENES[scene]['far']}"]
    # the import first, under the same lock: a fresh checkout (a worktree) has no class cache yet, and without it every
    # script with a class_name fails to parse — game.gd, then the audio autoload print SCRIPT ERRORs and the pass fails
    cmd = ["bash", "-c", '"$0" --headless --path "$1" --import >/dev/null 2>&1; shift; exec "$@"', godot, str(GAME)] + cmd
    if not os.environ.get("DISPLAY"):
        cmd = ["xvfb-run", "-a"] + cmd
    if not os.environ.get("OWLIGHT_LOCK_HELD"):
        cmd = ["flock", os.environ.get("OWLIGHT_LOCK_FILE", "/tmp/owlight-godot.lock")] + cmd
    print(f"pano_geom: rendering the {scene} blockout pass (Godot, faces {face}px)…", flush=True)
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=3600)
    if r.returncode != 0 or "SCRIPT ERROR" in r.stdout + r.stderr or not (tmp / "qa_pass.json").exists():
        print((r.stdout + r.stderr)[-3000:])
        raise RuntimeError(f"render_qa_pass.gd failed for {scene}")
    if d.exists():
        shutil.rmtree(d)
    d.parent.mkdir(parents=True, exist_ok=True)
    shutil.move(str(tmp), str(d))
    for f in d.glob("*.npz"):
        f.unlink()
    return d


_META: dict = {}


def scene_meta(scene: str) -> dict:
    if scene not in _META:
        _META[scene] = json.loads((CACHE / scene / "qa_pass.json").read_text())
    return _META[scene]


def load(vp: str, width: int = WIDTH, scene: str | None = None, pass_dir: Path | None = None) -> Geo:
    """Geometry of a viewpoint (renders the pass first if it is missing or stale and pass_dir is not given)."""
    scene = scene or scene_of_vp(vp)
    if pass_dir is None:
        pass_dir = render(scene)
        meta = scene_meta(scene)
    else:
        meta = json.loads((pass_dir / "qa_pass.json").read_text())
    v = meta["viewpoints"][vp]
    cache = pass_dir / f"{vp}_{width}.npz"
    if cache.exists():
        z = np.load(cache)
        rng, mesh = z["rng"], z["mesh"]
    else:
        dz = {f: np.asarray(Image.open(pass_dir / f"{vp}_{f}_dz.png").convert("RGB")) for f in FACES}
        mi = {f: np.asarray(Image.open(pass_dir / f"{vp}_{f}_mi.png").convert("RGB")) for f in FACES}
        dzq, cosz = cube_to_equirect_nearest(dz, width)
        miq, _ = cube_to_equirect_nearest(mi, width)
        rng = (decode_depth(dzq, float(meta["far_m"])) / cosz).astype(np.float32)   # view depth → ray length
        mesh = decode_mesh(miq).astype(np.int32)
        mesh[~np.isfinite(rng)] = 0
        np.savez_compressed(cache, rng=rng, mesh=mesh)
    anchors = {k: a for k, a in meta["anchors"].items() if vp in a.get("vps", [])}
    return Geo(vp, v["eye"], v["heading"], rng, mesh, meta["meshes"], anchors, bool(v.get("interior")))


def load_pano(path: Path, width: int = WIDTH) -> np.ndarray:
    im = Image.open(path).convert("RGB")
    if im.width != width:
        im = im.resize((width, width // 2), Image.LANCZOS)
    return np.asarray(im, dtype=np.float32)


def viewpoints() -> dict:
    """VP id → panorama name from data/world/viewpoints.yaml. A viewpoint with «panorama_day» also gives its day twin
    «<id>-DAY» (the blockout markers VP-GARD-1-DAY / VP-MAZE-C-DAY, art_src/blockout_zone5.gd)."""
    import yaml
    vps = yaml.safe_load((GAME / "data" / "world" / "viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]
    out = {v["id"]: v["panorama"] for v in vps if v.get("panorama")}
    out.update({f"{v['id']}-DAY": v["panorama_day"] for v in vps if v.get("panorama_day")})
    return out


# ------------------------------------------------------------------ colour

def srgb_to_lab(rgb: np.ndarray) -> np.ndarray:
    """sRGB 0…255 → CIE L*a*b* (D65)."""
    c = np.asarray(rgb, dtype=np.float64) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ m.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16.0 / 116.0)
    return np.stack([116.0 * f[..., 1] - 16.0, 500.0 * (f[..., 0] - f[..., 1]), 200.0 * (f[..., 1] - f[..., 2])], -1)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--render", action="store_true", help="render the pass if stale")
    ap.add_argument("--scene", default="all", choices=["all", *SCENES])
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--face", type=int, default=768)
    a = ap.parse_args()
    for s in SCENES if a.scene == "all" else [a.scene]:
        d = render(s, a.face, a.force) if a.render else CACHE / s
        print(s, d, "stale" if _stale(s) else "up to date")
    return 0


if __name__ == "__main__":
    sys.exit(main())
