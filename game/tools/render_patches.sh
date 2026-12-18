#!/usr/bin/env bash
# Patch layers of painted viewpoints (slice-03 5.5, QA zone 3 r1 Р6): a later state of a room that is already painted
# (the hall clock at six / seven, the library door ajar, the safe open) is not repainted into the panorama — it is a
# sprite over it, like the figures. art_src/render_patches.gd renders every blockout patch (blockout.gd patch_begin)
# from its viewpoints and close-ups as painted (A) and in its state (B); here the pixels that differ become
#   game/assets/patches/<patch>_at_<target>.png   (B with alpha = the changed part, feathered)
#   game/data/world/patch_layers.yaml             (GENERATED: sprite yaw/pitch/size on a panorama, rect on a close-up)
# A painted layer (game/art_src/painted/patches/<patch>_at_<target>.png, same size) is copied instead of the render,
# byte for byte, and keeps its entry in patch_layers.yaml (the frame it was painted in) even when the blockout render
# of it moved or is gone. Files of art_src/painted/protected.txt are put back by the render guard (tools/render_guard.py).
# The .import files of the layers are kept (Godot's uid and import path stay); a new layer gets a minimal one.
# The conditions of the patches are hand-written in game/data/world/patches.yaml.
#
#   game/tools/render_patches.sh                      render, write the layers
#   game/tools/render_patches.sh --kit=/abs/dir       also the artist's kit: per layer base / patch / mask / alpha and
#                                                     the painted panorama seen through the same camera (painted.png)
set -euo pipefail

if [ -z "${OWLIGHT_LOCK_HELD:-}" ]; then
  exec 9>"${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock}"
  if ! flock -n 9; then echo "== waiting for another Godot run (lock ${OWLIGHT_LOCK_FILE:-/tmp/owlight-godot.lock})"; flock 9; fi
  export OWLIGHT_LOCK_HELD=1
fi
GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
OUT_ASSETS="$GAME_DIR/assets/patches"
YAML="$GAME_DIR/data/world/patch_layers.yaml"
KIT=""
for a in "$@"; do
  case "$a" in --kit=*) KIT="${a#--kit=}" ;; esac
done
. "$GAME_DIR/tools/render_guard.sh"
OUT="$(mktemp -d)"
trap 'guard_end; rm -rf "$OUT"' EXIT
guard_begin                                       # protected.txt: saved before Godot or this script writes anything
run=("$GODOT" --path "$GAME_DIR" --rendering-driver opengl3 -s res://art_src/render_patches.gd -- "--out=$OUT" "--scene=res://art_src/house_blockout.tscn")
if [ -z "${DISPLAY:-}" ]; then
  command -v xvfb-run >/dev/null || { echo "no DISPLAY and no xvfb-run: cannot render"; exit 1; }
  run=(xvfb-run -a "${run[@]}")
fi
timeout 1800 "${run[@]}" >"$OUT/render.log" 2>&1 || { tail -30 "$OUT/render.log"; echo "RENDER FAILED"; exit 1; }
grep -E "^rendered|render_patches:|SCRIPT ERROR" "$OUT/render.log" || true
if grep -q "SCRIPT ERROR" "$OUT/render.log"; then tail -30 "$OUT/render.log"; exit 1; fi
mkdir -p "$OUT_ASSETS"
python3 - "$OUT" "$OUT_ASSETS" "$YAML" "$GAME_DIR" "$KIT" <<'PY'
import json, math, shutil, sys
from pathlib import Path
import numpy as np
import yaml
from PIL import Image, ImageFilter
root, dst, ypath, game, kit = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3]), Path(sys.argv[4]), sys.argv[5]
vps = {v["id"]: v for v in yaml.safe_load((game / "data/world/viewpoints.yaml").read_text(encoding="utf-8"))["viewpoints"]}
THR = 10          # a pixel is changed when a channel differs by more than this (render noise stays below)
GROW = 3          # px of the old state kept around the change, so the painted edge is covered
FEATHER = 1.5
PAD = 0.15        # the layer's frame is this much larger than the change on each side (transparent there)


def painted_view(pano: Path, cam: dict, w: int, h: int) -> Image.Image:
    """The painted equirect panorama seen through the patch camera (centre yaw/pitch, fov) — the artist paints over it."""
    eq = np.asarray(Image.open(pano).convert("RGB"))
    H, W = eq.shape[:2]
    yaw, pitch = math.radians(cam["yaw"]), math.radians(cam["pitch"])
    f = np.array([math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch)])
    r = np.cross(f, [0.0, 1.0, 0.0]); r /= np.linalg.norm(r)
    u = np.cross(r, f)
    tx, ty = math.tan(math.radians(cam["hfov"]) / 2), math.tan(math.radians(cam["vfov"]) / 2)
    xs = (2 * (np.arange(w) + 0.5) / w - 1) * tx
    ys = (1 - 2 * (np.arange(h) + 0.5) / h) * ty
    X, Y = np.meshgrid(xs, ys)
    d = f[None, None, :] + X[..., None] * r[None, None, :] + Y[..., None] * u[None, None, :]
    yy = np.degrees(np.arctan2(d[..., 0], -d[..., 2]))
    pp = np.degrees(np.arctan2(d[..., 1], np.hypot(d[..., 0], d[..., 2])))
    px = (((0.5 + yy / 360.0) % 1.0) * W).astype(int) % W
    py = np.clip(((0.5 - pp / 180.0) * H).astype(int), 0, H - 1)
    return Image.fromarray(eq[py, px])


def cam_of(c: dict, w: int, h: int, rect) -> dict:
    """The patch camera (Godot KEEP_HEIGHT: fov is vertical, the width follows the picture) and the crop in it."""
    ty = math.tan(math.radians(c["vfov"]) / 2)
    return {"yaw": round(float(c["yaw"]), 4), "pitch": round(float(c["pitch"]), 4), "tx": round(ty * w / h, 6),
            "ty": round(ty, 6), "rect": [round(float(r), 6) for r in rect]}


def cam_dir(cam: dict, u: float, v: float) -> np.ndarray:
    """Direction (pano space: yaw 0 = −z, x right, y up) of the crop point uv ((0,0) top-left) — PanoMath.cam_frame."""
    yaw, pitch = math.radians(cam["yaw"]), math.radians(cam["pitch"])
    f = np.array([math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch)])
    r = np.cross(f, [0.0, 1.0, 0.0]); r /= np.linalg.norm(r)
    up = np.cross(r, f)
    u0, v0, u1, v1 = cam["rect"]
    X = (2 * (u0 + u * (u1 - u0)) - 1) * cam["tx"]
    Y = (1 - 2 * (v0 + v * (v1 - v0))) * cam["ty"]
    d = f + X * r + Y * up
    return d / np.linalg.norm(d)


def yp(d) -> tuple[float, float]:
    return math.degrees(math.atan2(d[0], -d[2])) % 360.0, math.degrees(math.atan2(d[1], math.hypot(d[0], d[2])))


def ang(a, b) -> float:
    return math.degrees(math.acos(max(-1.0, min(1.0, float(np.dot(a, b))))))


def cam_box(cam: dict) -> dict:
    y, p = yp(cam_dir(cam, 0.5, 0.5))
    return {"yaw": round(y, 2), "pitch": round(p, 2),
            "width_deg": round(ang(cam_dir(cam, 0.0, 0.5), cam_dir(cam, 1.0, 0.5)), 2),
            "height_deg": round(ang(cam_dir(cam, 0.5, 0.0), cam_dir(cam, 0.5, 1.0)), 2)}


def dir_yp(yaw: float, pitch: float) -> np.ndarray:
    y, p = math.radians(yaw), math.radians(pitch)
    return np.array([math.sin(y) * math.cos(p), math.sin(p), -math.cos(y) * math.cos(p)])


old_entries = {}  # image → its entry in the patch_layers.yaml before this run (a painted layer keeps it)
if ypath.exists():
    for pid, pl in ((yaml.safe_load(ypath.read_text(encoding="utf-8")) or {}).get("patches") or {}).items():
        for e in pl.get("shown_in") or []:
            old_entries[str(e.get("image"))] = (pid, e)
painted_dir = game / "art_src" / "painted" / "patches"
IMPORT = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\n'
written = set()


def put_painted(name: str) -> None:
    """The artist's layer into assets/patches byte for byte; a layer that already shows it (same pixels, another
    encoding) is left as it is — the file in git does not change."""
    src, out = painted_dir / f"{name}.png", dst / f"{name}.png"
    if out.exists():
        if out.read_bytes() == src.read_bytes():
            return
        try:
            with Image.open(out) as o, Image.open(src) as p_:
                if o.size == p_.size and np.array_equal(np.asarray(o.convert("RGBA")), np.asarray(p_.convert("RGBA"))):
                    return
        except OSError:
            pass                                  # not a picture (a broken file): replaced
    shutil.copyfile(src, out)


CAM_TOL = 0.2     # degrees: the game's mapping (cam) against the rays of the camera that rendered the layer
cam_bad, cam_err = [], 0.0
layers = {}
n = 0
for L in json.loads((root / "patches.json").read_text())["patches"]:
    A = np.asarray(Image.open(root / f"{L['image']}.A.png").convert("RGB")).astype(np.int16)
    B = np.asarray(Image.open(root / f"{L['image']}.B.png").convert("RGB")).astype(np.int16)
    ch = (np.abs(A - B).max(axis=2) > THR).astype(np.uint8) * 255
    # plus where the patch's own meshes / extra rooms show (M): the whole ajar leaf, not only its changed edges
    M = np.asarray(Image.open(root / f"{L['image']}.M.png").convert("L"))
    ch = np.maximum(ch, (M > 128).astype(np.uint8) * 255)
    m = Image.fromarray(ch, "L").filter(ImageFilter.MaxFilter(2 * GROW + 1)).filter(ImageFilter.GaussianBlur(FEATHER))
    a = np.asarray(m)
    ys, xs = np.nonzero(a > 8)
    if len(xs) == 0:
        print(f"  {L['image']}: nothing changes from this view — skipped")
        continue
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    h, w = a.shape
    # room around the change for the artist: the painted thing may be larger than the blockout one (the safe on legs)
    px_, py_ = int((x1 - x0) * PAD), int((y1 - y0) * PAD)
    x0, x1, y0, y1 = max(0, x0 - px_), min(w, x1 + px_), max(0, y0 - py_), min(h, y1 + py_)
    if L["kind"] == "vp":
        # the layer is a crop of the patch camera's picture: the game maps it back through that camera (`cam`:
        # centre yaw/pitch, tangents of the half fov, crop rect in fractions — PanoMath.cam_frame), so wide layers
        # land where they were rendered (QA zone 4: up to 3.1° off on a corner quad); the angular box (yaw, pitch,
        # width_deg, height_deg) is the crop measured through the same camera — for culling and the old readers
        cam = cam_of(L["cam"], w, h, (x0 / w, y0 / h, x1 / w, y1 / h))
        full = {**cam, "rect": [0.0, 0.0, 1.0, 1.0]}
        err = max((ang(cam_dir(full, u, v), dir_yp(yw, pt)) for u, v, yw, pt in L.get("rays", [])), default=None)
        if err is None or err > CAM_TOL:
            cam_bad.append(f"{L['image']}: the game's camera model is {err if err is None else round(err, 3)}° off the render")
        cam_err = max(cam_err, err or 0.0)
        sh = {"vp": L["target"], **cam_box(cam), "cam": cam}
    else:
        sh = {"closeup": L["target"], "rect": [round(float(x0) / w, 4), round(float(y0) / h, 4), round(float(x1 - x0) / w, 4), round(float(y1 - y0) / h, 4)]}
    rgba = np.dstack([B.astype(np.uint8), a])[y0:y1, x0:x1]
    name = L["image"].replace("@", "_at_")
    painted = painted_dir / f"{name}.png"
    sh["image"] = name
    sh["px"] = [int(x1 - x0), int(y1 - y0)]
    if painted.exists():
        # the artist's layer wins (art_src/painted/patches): copied as is, with the frame it was painted in (its old
        # entry); the blockout render only for the kit
        put_painted(name)
        psize = list(Image.open(painted).size)
        if name in old_entries and old_entries[name][0] == L["patch"]:
            if old_entries[name][1] != sh:
                print(f"  {name}: painted — kept its frame in {ypath.name} (the blockout render of it moved: re-check the layer)")
            sh = old_entries[name][1]
        if psize != sh["px"]:
            print(f"  WARNING {name}: painted layer {tuple(psize)} ≠ frame {tuple(sh['px'])} — re-check its frame")
    else:
        Image.fromarray(rgba, "RGBA").save(dst / f"{name}.png", optimize=True)
    written.add(name)
    layers.setdefault(L["patch"], {"shown_in": []})["shown_in"].append(sh)
    n += 1
    if kit:
        kd = Path(kit) / name
        kd.mkdir(parents=True, exist_ok=True)
        box = (int(x0), int(y0), int(x1), int(y1))
        Image.open(root / f"{L['image']}.A.png").convert("RGB").crop(box).save(kd / "base.png")
        Image.open(root / f"{L['image']}.B.png").convert("RGB").crop(box).save(kd / "patch.png")
        Image.open(root / f"{L['image']}.M.png").convert("L").crop(box).save(kd / "mask_meshes.png")
        Image.fromarray(a[y0:y1, x0:x1], "L").save(kd / "alpha.png")
        Image.fromarray(rgba, "RGBA").save(kd / "layer_now.png")
        if L["kind"] == "vp":
            pano = game / "assets" / "pano" / f"{vps[L['target']]['panorama']}.jpg"
            if pano.exists():
                painted_view(pano, L["cam"], w, h).crop(box).save(kd / "painted.png")
        else:
            cu = game / "assets" / "cu" / f"{L['target']}.jpg"
            if cu.exists():
                im = Image.open(cu).convert("RGB").resize((w, h))
                im.crop(box).save(kd / "painted.png")
# a painted layer the blockout no longer renders (nothing changes from that view now) keeps its picture and entry
for name, (pid, e) in sorted(old_entries.items()):
    if name not in written and (painted_dir / f"{name}.png").exists():
        print(f"  {name}: painted — not in the blockout render any more, kept as it was (re-check the patch)")
        put_painted(name)
        layers.setdefault(pid, {"shown_in": []})["shown_in"].append(e)
        written.add(name)
        n += 1
# what is not a layer any more goes (with its .import); every layer keeps its .import (Godot's uid), a new one gets one
for f in sorted(dst.glob("*.png")):
    if f.stem not in written:
        f.unlink()
for f in sorted(dst.glob("*.png.import")):
    if f.name[:-len(".png.import")] not in written:
        f.unlink()
for name in written:
    imp = dst / f"{name}.png.import"
    if not imp.exists():
        imp.write_text(IMPORT)
head = ("# GENERATED by game/tools/render_patches.sh (blockout patch_begin, art_src/render_patches.gd) — do not edit.\n"
        "# Patch layers of painted viewpoints (slice-03 5.5): a later state of a painted room drawn over it — on a panorama\n"
        "# a sprite (centre yaw/pitch, width_deg × height_deg; cam — the camera it was rendered with, the game maps it back\n"
        "# through it: PanoMath.cam_frame), on a close-up a cut-out (rect: x, y, w, h in\n"
        "# fractions of the frame); image: assets/patches/<image>.png (px — its size: the painted version keeps it).\n"
        "# When each patch is shown — world/patches.yaml.\n")
ypath.write_text(head + yaml.safe_dump({"patches": layers}, allow_unicode=True, sort_keys=True, width=160, default_flow_style=None))
print(f"{n} patch layers → {dst}, {ypath.name}")
print(f"camera check: the game's mapping is at most {cam_err:.4f}° off the render (tolerance {CAM_TOL}°)")
if cam_bad:
    print("CAMERA CHECK FAILED:\n  " + "\n  ".join(cam_bad))
    sys.exit(1)
PY
