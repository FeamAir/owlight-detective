#!/usr/bin/env python3
"""Round 11 (artist): a panorama repainted from the blockout with FLUX Kontext — stitched like a photo panorama.

Same painting order idea as r8/seqpaint2.py (each view sees the part already painted + the dressed blockout where
nothing is painted yet, so neighbours agree), but the way a new view goes back into the canvas is new — the cause
of the seams, steps and patches of rounds 8–9 was the narrow 24 px hard-ish ramp and one global colour match:

  1. alignment: Kontext's picture is aligned to its input (scale + shift on edges), refused if it reframed;
  2. local gain field: in the overlap the low-frequency colour of the new picture is matched to the canvas
     (log-ratio, normalized Gaussian σ 40 px), the correction is spread smoothly over the whole view and fades to
     the overlap's median far from it — no step at the border, no global shift;
  3. seam: the new picture takes over SEAM px inside the painted part (half-way through a wide overlap, not at its
     edge);
  4. multi-band blending (Laplacian pyramid, 6 levels): coarse colour blends over ~200 px, fine detail switches over
     a few px → no step, no half-transparent double;
  5. back into the panorama only where the blend changed something (mask of the blend's reach).

  seqpaint3.py ROOT CFG.json OUT.png        CFG as seqpaint2 (views: dir, k, desc; tail; pretex2; seed; name)
                                           + "seam" (px, default 70), "align": false to skip alignment;
                                           repair: "init" (pano) + "hole" [[yaw0,yaw1,pitch0,pitch1],..].
Fal through r5/fal_r11.py (logged). Results per view in ROOT/seq3_<name>/<dir>_k<k>/00.png (reused)."""
import json, math, os, subprocess, sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "r8"))
from seqpaint2 import HEAD, H, W, bilinear, dirs_all, project, uri, view_from_eq  # noqa: E402
from editpass import align  # noqa: E402

FAL = os.environ.get("OWL_FAL") or str(HERE.parent / "r5" / "fal_r11.py")


def nconv(v, m, s):
    w = ndimage.gaussian_filter(m, s)
    if v.ndim == 3:
        o = np.stack([ndimage.gaussian_filter(v[..., c] * m, s) for c in range(v.shape[2])], -1)
        return o / np.maximum(w, 1e-5)[..., None], w
    return ndimage.gaussian_filter(v * m, s) / np.maximum(w, 1e-5), w


def gpyr(a, n):
    p = [a]
    for _ in range(n - 1):
        a = ndimage.gaussian_filter(a, (1.2, 1.2) + (0,) * (a.ndim - 2))[::2, ::2]
        p.append(a)
    return p


def up(a, shape):
    z = np.zeros(shape[:2] + a.shape[2:], np.float32)
    z[::2, ::2] = a[:(shape[0] + 1) // 2, :(shape[1] + 1) // 2]
    return ndimage.gaussian_filter(z, (1.2, 1.2) + (0,) * (a.ndim - 2)) * 4


def lpyr(a, n):
    g = gpyr(a, n)
    return [g[i] - up(g[i + 1], g[i].shape) for i in range(n - 1)] + [g[-1]]


def multiband(a, b, m, n=6):
    """Blend a (where m=0) and b (where m=1) with a Laplacian pyramid; m binary-ish float."""
    la, lb, gm = lpyr(a, n), lpyr(b, n), gpyr(m.astype(np.float32), n)
    out = la[-1] * (1 - gm[-1][..., None]) + lb[-1] * gm[-1][..., None]
    for i in range(n - 2, -1, -1):
        out = up(out, la[i].shape) + la[i] * (1 - gm[i][..., None]) + lb[i] * gm[i][..., None]
    reach = gm[-1]
    for i in range(n - 2, -1, -1):
        reach = np.maximum(ndimage.zoom(reach, 2, order=1)[:gm[i].shape[0], :gm[i].shape[1]], gm[i])
    return out, reach


def gain_field(out, ref, ov, s=40.0):
    """log colour correction (per channel) so that out matches ref in the overlap ov; smooth over the view."""
    lo, w = nconv(np.log(out + 8), ov, s)
    lr, _ = nconv(np.log(ref + 8), ov, s)
    d = lr - lo
    if ov.sum() < 500:
        return np.zeros_like(out)
    med = np.median(d[ov > 0.5], 0)
    big, wb = nconv(d, (w > 0.05).astype(np.float32), 120)
    t = np.clip(w / 0.25, 0, 1)[..., None]
    tb = np.clip(wb / 0.15, 0, 1)[..., None]
    far = big * tb + med * (1 - tb)
    return np.clip(d * t + far * (1 - t), -0.45, 0.45)


_SRC = {}


def main():
    root, cfg, outp = Path(sys.argv[1]), json.loads(Path(sys.argv[2]).read_text()), Path(sys.argv[3])
    only = int(sys.argv[4]) if len(sys.argv) > 4 else None          # stop after this many views (trial)
    seam = cfg.get("seam", 70)
    vlist = cfg["views"]
    meta = {}
    for e in vlist:
        if e["dir"] not in meta:
            meta[e["dir"]] = json.loads((root / e["dir"] / "views.json").read_text())
        vj = meta[e["dir"]]
        ve = [x for x in vj["views"] if x["k"] == e["k"]][0]
        e.update(yaw=ve["yaw"], pitch=ve["pitch"], fov=ve["fov"], px=vj["px"], pw=vj.get("pw", vj["px"]),
                 base=str(root / e["dir"] / f"{vj['vp']}_v{e['k']}"), vp=vj["vp"])
    dirs = dirs_all()
    canvas = np.zeros((H, W, 3), np.float32)
    done = np.zeros((H, W), bool)
    if cfg.get("init"):
        # repair mode: start from a finished panorama, repaint only the "hole" boxes [yaw0, yaw1, pitch0, pitch1]
        canvas = np.asarray(Image.open(cfg["init"]).convert("RGB").resize((W, H)), np.float32)
        done[:] = True
        for y0, y1, p0, p1 in cfg["hole"]:
            done[int((0.5 - p1 / 180) * H):int((0.5 - p0 / 180) * H),
                 int((0.5 + y0 / 360) * W):int((0.5 + y1 / 360) * W)] = False
    seq = root / ("seq3_" + cfg.get("name", "x"))
    for i, e in enumerate(vlist[:only]):
        px, pw = e["px"], e["pw"]
        x, y, inside, _ = project(dirs, e["yaw"], e["pitch"], e["fov"], px, pw)
        blk = np.asarray(Image.open(e["base"] + "_beauty.png").convert("RGB"), np.float32)
        if cfg.get("pretex2"):
            import pretex2
            blk = pretex2.apply(blk, e["base"], meta[e["dir"]].get("far_m", 90.0), e)
        if e.get("src") or cfg.get("src"):
            # input for the not-yet-painted part: an older painting (right content, bad seams) instead of the blockout;
            # with strength < 1 the generator keeps its colours/layout and redraws the detail
            global _SRC
            sp = e.get("src") or cfg.get("src")
            if _SRC.get(sp) is None:
                _SRC[sp] = np.asarray(Image.open(sp).convert("RGB").resize((W, H)), np.float32)
            blk = view_from_eq(_SRC[sp], e["yaw"], e["pitch"], e["fov"], px, pw=pw).astype(np.float32)
        if done.any():
            cv = view_from_eq(canvas, e["yaw"], e["pitch"], e["fov"], px, pw=pw)
            dv = view_from_eq(done.astype(np.float32)[..., None], e["yaw"], e["pitch"], e["fov"], px, pw=pw)[..., 0]
            dvb = ndimage.binary_erosion(dv > 0.98, iterations=2, border_value=1)
            inp = np.where(dvb[..., None], cv, blk)
        else:
            cv = blk; dvb = np.zeros(blk.shape[:2], bool); inp = blk
        od = seq / f"{e['dir']}_k{e['k']}{e.get('tag', '')}"
        od.mkdir(parents=True, exist_ok=True)
        Image.fromarray(np.clip(inp, 0, 255).astype(np.uint8)).save(od / "input.png")
        if os.environ.get("DRY") and not (od / "00.png").exists():
            print("dry", od); return
        mode = e.get("mode", cfg.get("mode", "kontext")) if (i > 0 or e.get("mode")) else e.get("mode", "kontext")
        if mode == "inpaint":
            od = seq / f"{e['dir']}_k{e['k']}_inp{e.get('tag', '')}"
            od.mkdir(parents=True, exist_ok=True)
            Image.fromarray(np.clip(inp, 0, 255).astype(np.uint8)).save(od / "input.png")
        if mode == "inpaint" and not (od / "00.png").exists():
            # structure-locked outpainting: the painted part is kept, the rest is generated under the blockout's
            # depth + edges (ControlNet union), so nothing can move or be reframed
            dep = np.asarray(Image.open(e["base"] + "_depth.png").convert("L"), np.float32)
            raw = np.asarray(Image.open(e["base"] + "_beauty.png").convert("L"), np.float32)
            gm = np.hypot(ndimage.sobel(ndimage.gaussian_filter(raw, 1), 0), ndimage.sobel(ndimage.gaussian_filter(raw, 1), 1))
            gd = np.hypot(ndimage.sobel(dep, 0), ndimage.sobel(dep, 1))
            idm = np.asarray(Image.open(e["base"] + "_id.png").convert("RGB"), np.int32)
            idk = idm[..., 0] * 65536 + idm[..., 1] * 256 + idm[..., 2]
            ide = (idk != np.roll(idk, 1, 0)) | (idk != np.roll(idk, 1, 1))
            edges = (gm > np.percentile(gm, 91)) | (gd > 40) | ide
            nrm = np.asarray(Image.open(e["base"] + "_normal.png").convert("RGB"), np.float32) / 127.5 - 1
            ground = ndimage.binary_erosion(nrm[..., 1] > 0.8, iterations=2)
            edges &= ~ground                       # no edges on the ground: rut lines and texture became kerbs/paving
            st0 = cfg.get("inpaint", {})
            if st0.get("crown_free"):              # no edges inside tree crowns, softened depth there (no «balls»)
                cr = np.asarray(Image.open(e["base"] + "_crowns.png").convert("L"), np.float32) > 127
                cz = ndimage.binary_dilation(cr, iterations=4)
                edges &= ~cz
                dep = np.where(cz, ndimage.gaussian_filter(dep, st0.get("crown_blur", 8)), dep)
            mk = ~ndimage.binary_erosion(dvb, iterations=seam, border_value=1) if dvb.any() else np.ones_like(dvb)
            g8 = lambda a: Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGB")
            st = cfg.get("inpaint", {})
            controls = [{"control_image_url": uri(g8(dep)), "control_mode": "depth",
                         "conditioning_scale": st.get("depth_scale", 0.65), "end_percentage": st.get("depth_end", 0.8)},
                        {"control_image_url": uri(g8(edges * 255.0)), "control_mode": "canny",
                         "conditioning_scale": st.get("canny_scale", 0.5), "end_percentage": st.get("canny_end", 0.6)}]
            payload = {"prompt": "A realistic photograph. " + e["desc"] + " " + cfg.get("tail", ""),
                       "image_url": uri(Image.open(od / "input.png")), "mask_url": uri(g8(mk * 255.0)),
                       "strength": e.get("strength", st.get("strength", 0.92)), "image_size": {"width": pw, "height": px},
                       "num_inference_steps": st.get("steps", 30), "guidance_scale": st.get("guidance", 3.5),
                       "seed": cfg.get("seed", 5) + i + e.get("seed_add", 0), "num_images": 1,
                       "enable_safety_checker": True, "output_format": "png",
                       "controlnet_unions": [{"path": "InstantX/FLUX.1-dev-Controlnet-Union", "controls": controls}]}
            Image.fromarray((mk * 255).astype(np.uint8)).save(od / "mask.png")
            est = 0.075 * pw * px / 1e6
            r = subprocess.run([sys.executable, FAL, "fal-ai/flux-general/inpainting",
                                f"{e['vp']} вид {e['dir']}/{e['k']} (yaw {e['yaw']}, pitch {e['pitch']}): "
                                f"дорисовка маской по блокауту, сшивка по-новому ({cfg.get('round', 'r11')})", f"{est:.3f}",
                                str(od)], input=json.dumps(payload), text=True, capture_output=True)
            print(r.stdout.strip()[-160:], r.stderr.strip()[-300:], flush=True)
            if not (od / "00.png").exists():
                print("no result for view", i); return
        if not (od / "00.png").exists():
            payload = {"image_url": uri(Image.open(od / "input.png")),
                       "prompt": HEAD + e.get("extra", "") + e["desc"] + " " + cfg.get("tail", ""),
                       "guidance_scale": 3.5, "num_images": 1, "output_format": "png",
                       "seed": cfg.get("seed", 5) + i + e.get("seed_add", 0)}
            r = subprocess.run([sys.executable, FAL, "fal-ai/flux-pro/kontext",
                                f"{e['vp']} вид {e['dir']}/{e['k']} (yaw {e['yaw']}, pitch {e['pitch']}): "
                                f"перерисовка начисто, сшивка по-новому ({cfg.get('round', 'r11')})", "0.04", str(od)],
                               input=json.dumps(payload), text=True, capture_output=True)
            print(r.stdout.strip()[-160:], r.stderr.strip()[-300:], flush=True)
            if not (od / "00.png").exists():
                print("no result for view", i); return
        out = np.asarray(Image.open(od / "00.png").convert("RGB").resize((pw, px), Image.LANCZOS), np.float32)
        valid = np.ones((px, pw), bool)
        if mode != "inpaint" and cfg.get("align", True) and dvb.sum() > 5000:
            o2, v2 = align(out, inp)
            sel = dvb & v2
            e_raw = np.abs(ndimage.gaussian_filter(out, (2, 2, 0)) - ndimage.gaussian_filter(cv, (2, 2, 0)))[sel].mean()
            e_al = np.abs(ndimage.gaussian_filter(o2, (2, 2, 0)) - ndimage.gaussian_filter(cv, (2, 2, 0)))[sel].mean()
            print("overlap error raw %.1f aligned %.1f" % (e_raw, e_al), flush=True)
            if e_al < e_raw:
                out, valid = o2, v2
        dist_in = ndimage.distance_transform_edt(dvb)
        if mode == "inpaint":       # outside its mask the output IS the input: compare only the regenerated band
            ov = (dvb & (dist_in < seam - 4) & valid).astype(np.float32)
        else:
            ov = (dvb & valid).astype(np.float32)
        out = np.clip((out + 8) * np.exp(gain_field(out, cv, ov)) - 8, 0, 255)
        # where the new view takes over: everything not painted + part of the overlap band
        take = seam * 0.5 if mode == "inpaint" else seam
        mnew = ((dist_in < take) & valid).astype(np.float32)
        if not dvb.any():
            mnew = valid.astype(np.float32)
        blend, reach = multiband(cv if dvb.any() else out, out, mnew)
        edge = np.clip(np.minimum.reduce([x, y, pw - 1 - x, px - 1 - y]) / 20.0, 0, 1)
        rv = np.where(dvb, np.clip(reach * 1.5, 0, 1), 1.0)
        wv = bilinear(rv[..., None].astype(np.float32), x, y)[..., 0] * edge
        wv = np.where(inside, wv, 0.0)
        sample = bilinear(blend, x, y)
        # in the not-yet-painted part the view border keeps its ramp; inside painted parts only the blend reach
        mixed = canvas * (1 - wv[..., None]) + sample * wv[..., None]
        canvas = np.where(done[..., None], mixed, np.where((inside & (wv > 0.001))[..., None], sample, canvas))
        # (never mix with the empty black canvas: that left dark rims that the next view copied as lines)
        done = done | (inside & (wv > 0.99))
        Image.fromarray(np.clip(canvas, 0, 255).astype(np.uint8)).save(outp)
        np.save(str(outp) + ".done.npy", done)
        print("view", e["dir"], e["k"], "done", i + 1, "/", len(vlist), flush=True)


if __name__ == "__main__":
    main()
