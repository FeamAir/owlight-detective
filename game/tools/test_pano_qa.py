#!/usr/bin/env python3
"""Unit tests of the panorama auto-check tools on synthetic data (no Godot, no panoramas, a few seconds).
Run by game/tools/run_tests.sh:  python3 game/tools/test_pano_qa.py"""
from __future__ import annotations

import math
import sys
import unittest
from pathlib import Path

import numpy as np
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import curve_check  # noqa: E402
import cut_cards  # noqa: E402
import cut_check  # noqa: E402
import figure_check  # noqa: E402
import flat_check  # noqa: E402
import obj_match as om  # noqa: E402
import pano_geom as pg  # noqa: E402
import pano_qa  # noqa: E402
import pano_view as pv  # noqa: E402
import seam_check  # noqa: E402

W = 512


def room(eye=(0.0, 1.5, 0.0), heading=0.0, half=3.0, width=W, box=None) -> pg.Geo:
    """A cube room (walls ±half around the world origin, floor y=0, ceiling y=3) seen from eye; meshes 1…6 = faces;
    optional box: [(lo, hi), mesh] — a solid box drawn by ray casting."""
    d = pg.world_from_local(pg.local_dirs(width), heading)
    e = np.asarray(eye, float)
    lo = np.array([-half, 0.0, -half])
    hi = np.array([half, 3.0, half])
    with np.errstate(divide="ignore", invalid="ignore"):
        t1 = (lo - e) / d
        t2 = (hi - e) / d
    tf = np.where(d > 0, t2, t1)
    tf[~np.isfinite(tf)] = np.inf
    t = tf.min(-1)
    face = tf.argmin(-1)
    sgn = np.take_along_axis(d, face[..., None], -1)[..., 0] > 0
    mesh = (face * 2 + sgn + 1).astype(np.int32)
    if box is not None:
        (blo, bhi), bm = box
        blo, bhi = np.asarray(blo, float), np.asarray(bhi, float)
        with np.errstate(divide="ignore", invalid="ignore"):
            a1 = (blo - e) / d
            a2 = (bhi - e) / d
        tn = np.nanmax(np.minimum(a1, a2), -1)
        tx = np.nanmin(np.maximum(a1, a2), -1)
        hit = (tn <= tx) & (tn > 0) & (tn < t)
        t = np.where(hit, tn, t)
        mesh = np.where(hit, bm, mesh)
    meshes = [{}] + [{"path": f"Geometry/wall{i}", "obj_id": ""} for i in range(1, 7)] + [
        {"path": "Geometry/thing", "obj_id": "thing"}]
    return pg.Geo("VP-T", eye, heading, t.astype(np.float32), mesh, meshes)


def paint(G: pg.Geo, wall=(180, 170, 150), thing=(60, 40, 30)) -> np.ndarray:
    P = np.zeros(G.rng.shape + (3,), np.float32)
    P[:] = wall
    shade = (G.mesh % 3) * 6.0                      # the faces a little different, like light
    P += shade[..., None]
    P[G.mesh == 7] = thing
    return P


class ItemCardTest(unittest.TestCase):
    """Owner 10.12 (tools/cut_cards.py, world/item_cards.yaml): who gets a card, and the cut lands on the zone."""

    HS = {
        "A": {"vp": "V", "pos": {"yaw": 90.0, "pitch": -10.0, "size_deg": 12.0}, "action": {"kind": "line", "line": "L1"}},
        "B": {"vp": "V", "pos": {"yaw": 0.0, "pitch": 0.0, "size_deg": 8.0}, "action": {"kind": "take", "item": "IT"}},
        "C": {"vp": "V", "pos": {"yaw": 0.0, "pitch": 0.0, "size_deg": 8.0}, "action": {"kind": "line", "asset": "cu_own"}},
        "D": {"vp": "V", "pos": {"yaw": 0.0, "pitch": 0.0, "size_deg": 8.0}, "action": {"kind": "line"}},
        "E": {"vp": "V", "pos": {"yaw": 0.0, "pitch": 0.0, "size_deg": 8.0}, "action": {"kind": "line"}},
        "F": {"vp": "V", "pos": {"yaw": 0.0, "pitch": 0.0, "size_deg": 8.0}, "action": {"kind": "closeup", "asset": "x"}},
    }
    CFG = {"kinds": ["line"], "skip": {"D": "a view"}, "cards": {"E": {"live": True}}}

    def test_targets(self):
        t = cut_cards.card_targets(self.HS, self.CFG)
        self.assertEqual(set(t), {"A", "C", "E"})                 # take, close-up and skipped — none
        self.assertEqual(t["A"], {"asset": "auto/card_A", "cut": True})
        self.assertEqual(t["C"], {"asset": "cu_own", "cut": False})
        self.assertTrue(t["E"].get("live"))

    def test_cut_lands_on_the_zone(self):
        # a synthetic panorama: a red dot at the zone centre (yaw 90, pitch −10 — and a hit box moving it), grey elsewhere
        w, h = 2048, 1024
        eq = np.full((h, w, 3), 90, np.uint8)
        hs = dict(self.HS["A"], hit={"left": 4.0, "right": 10.0, "up": 6.0, "down": 6.0})
        cy, cp, hw, hh = cut_cards.zone_box(hs)
        self.assertAlmostEqual(cy, 93.0)
        self.assertAlmostEqual(hw, 7.0)
        x = int((0.5 + cy / 360.0) * w)
        y = int((0.5 - cp / 180.0) * h)
        eq[y - 3:y + 4, x - 3:x + 4] = (255, 0, 0)
        spec = cut_cards.cut_spec(hs, 0.18)
        im = np.asarray(cut_cards.cut(eq, spec))
        red = np.argwhere((im[..., 0] > 200) & (im[..., 1] < 80))
        self.assertGreater(len(red), 0)
        cyx = red.mean(axis=0)
        self.assertLess(abs(cyx[0] - spec["h"] / 2), spec["h"] * 0.03)
        self.assertLess(abs(cyx[1] - spec["w"] / 2), spec["w"] * 0.03)
        # the zone plus 18 % on each side: half-angle 7° · 1.36
        self.assertAlmostEqual(math.degrees(math.atan(spec["tan_w"])), 7.0 * 1.36, places=2)
        self.assertEqual(max(spec["w"], spec["h"]), cut_cards.CARD_PX)


class RefDirTest(unittest.TestCase):
    """QA zone3-paint-r1: without the blockout panoramas pano_qa must not run silently with a noisy «extra» list."""

    def test_missing_ref_is_reported_or_built(self):
        import tempfile
        vps = pg.viewpoints()
        v = next(iter(vps))
        with tempfile.TemporaryDirectory() as t:
            ref = Path(t) / "ref"
            self.assertEqual(pano_qa.ensure_ref({"viewpoints": [v]}, ref), [vps[v]])
            (ref).mkdir()
            (ref / f"{vps[v]}.jpg").write_bytes(b"x")
            self.assertEqual(pano_qa.ensure_ref({"viewpoints": [v]}, ref), [])


class GeomTest(unittest.TestCase):
    def test_angles_roundtrip(self):
        for yaw, pitch in [(0, 0), (90, 10), (359, -45), (180, 60)]:
            x, y = pg.angles_to_pix(yaw, pitch, W)
            y2, p2 = pg.pix_to_angles(x, y, W)
            self.assertAlmostEqual((float(y2) - yaw + 180) % 360 - 180, 0.0, places=6)
            self.assertAlmostEqual(float(p2), pitch, places=6)

    def test_world_positions_project_back(self):
        G = room(heading=37.0)
        ys, xs = np.array([100, 128, 200]), np.array([10, 300, 500])
        X = G.xyz[ys, xs]
        x, y, d = G.project(X)
        np.testing.assert_allclose(x, xs + 0.0, atol=0.6)
        np.testing.assert_allclose(y, ys + 0.0, atol=0.6)
        np.testing.assert_allclose(d, G.rng[ys, xs], rtol=1e-4)

    def test_codes_decode(self):
        # render_qa_pass.gd encodings: mesh base 48 in 64…255, depth 192² steps
        n = np.array([1, 47, 48, 2303, 2304, 100000])
        k = np.stack([(n // 2304) % 48, (n // 48) % 48, n % 48], -1)
        rgb = (64 + 4 * k + 2 + np.array([1, -1, 0])).astype(np.uint8)          # ±1 read-back error
        np.testing.assert_array_equal(pg.decode_mesh(rgb[None])[0], n)
        far, dist = 60.0, np.array([0.0, 1.234, 30.0, 59.9])
        t = np.floor(dist / far * 36863)
        dz = np.stack([64 + t // 192, 64 + t % 192, np.full_like(t, 200)], -1).astype(np.uint8)
        np.testing.assert_allclose(pg.decode_depth(dz[None], far)[0], dist, atol=far / 36863 + 1e-9)
        self.assertTrue(np.isinf(pg.decode_depth(np.array([[[255, 255, 0]]], np.uint8), far)[0, 0]))


class SeamTest(unittest.TestCase):
    T = {"band_pitch_deg": 60.0, "wrap_max_rows": 44, "wrap_max_dL": 8.0}

    def test_clean_join_passes(self):
        L = np.tile(np.linspace(0, 1, 2048, dtype=np.float32) * 0 + 120, (1024, 1))
        L += np.random.default_rng(1).normal(0, 2, L.shape).astype(np.float32)
        self.assertEqual(seam_check.verdict(seam_check.wrap_check(L), self.T), [])

    def test_step_at_join_fails(self):
        L = np.full((1024, 2048), 120.0, np.float32)
        L[300:500, :1024] = 100.0                       # a pasted panel touching the left edge only
        why = seam_check.verdict(seam_check.wrap_check(L), self.T)
        self.assertTrue(any("bad rows" in w for w in why), why)

    def test_thresholds_in_config(self):
        t = seam_check.load_thresholds()
        for k in ("band_pitch_deg", "wrap_max_rows", "wrap_max_dL"):
            self.assertIn(k, t)


class ObjMatchTest(unittest.TestCase):
    BOX = ([(-0.4, 0.8, -2.99), (0.4, 1.8, -2.6)], 7)    # a cabinet against the front wall
    CFG = {"margin_deg": 3.0, "tol_deg": 1.0, "search_deg": 6.0, "shift_max_deg": 2.0, "edge_sigma_px": 1.0,
           "min_contrast": 0.5, "depth_tol_rel": 0.03, "depth_tol_m": 0.1, "min_common_px": 50,
           "colour_blur_deg": 1.0}

    def test_outline_in_place_and_shifted(self):
        G = room(box=self.BOX)
        m = G.mesh == 7
        P = paint(G)
        r = om.silhouette(P, G, m, self.CFG)
        self.assertGreater(r["match"], 0.7)
        self.assertLessEqual(r["shift_deg"], 2.0)
        # the painter moved the cabinet 5° to the right: no support in place, the best fit is ~5° away
        sh = int(round(5 * W / 360))
        Pm = paint(G)
        Pm = np.roll(Pm, sh, axis=1)
        r2 = om.silhouette(Pm, G, m, self.CFG)
        self.assertLess(r2["match"], 0.5)
        self.assertGreater(r2["shift_deg"], 3.5)

    def test_pair_same_and_different_colour(self):
        A = room(eye=(-1.0, 1.5, 0.5), box=self.BOX)
        B = room(eye=(1.2, 1.5, 1.0), heading=20.0, box=self.BOX)
        same = om.pair(paint(A), A, A.mesh == 7, paint(B), B, B.mesh == 7, self.CFG)
        self.assertGreater(same["n"], 50)
        self.assertLess(same["dE"], 3.0)
        other = om.pair(paint(A), A, A.mesh == 7, paint(B, thing=(200, 190, 120)), B, B.mesh == 7, self.CFG)
        self.assertGreater(other["dE"], 30.0)

    def test_object_mask_by_box_and_obj_id(self):
        G = room(box=self.BOX)
        by_box = om.object_mask(G, {"boxes": [[[-0.5, 0.7, -3.1], [0.5, 1.9, -2.5]]], "exclude_paths": ["wall"]})
        by_id = om.object_mask(G, {"obj_id": "thing"})
        self.assertGreater(by_id.sum(), 20)
        self.assertEqual(int((by_box ^ by_id).sum()), 0)

    def test_anchor_mask_takes_the_thing(self):
        G = room(box=self.BOX)
        m = om.anchor_mask(G, {"pos": [0.0, 1.3, -2.6], "radius": 0.6})
        thing = G.mesh == 7
        self.assertGreater((m & thing).sum() / thing.sum(), 0.9)
        self.assertEqual(int((m & ~thing).sum()), 0)

    def test_anchor_on_a_thing_of_many_parts(self):
        """06.12, HS-STUDY-BOOKCASE: the sphere picks single books; the outline must be the bookcase's outer edge."""
        G = room(box=self.BOX)
        front = (G.mesh == 7) & (np.abs(G.xyz[..., 2] + 2.6) < 0.01)
        front = ndimage.binary_erosion(front, iterations=3)   # the frame (mesh 7) stays round the shelves
        ys, xs = np.nonzero(front)
        n = 0
        for (r_, c_) in sorted({(y // 6, x) for y, x in zip(ys, xs)}):   # «spines» on shelves 6 px high, gaps
            if c_ % 5 == 4:
                continue
            sel = front & (np.arange(G.mesh.shape[0]) // 6 == r_)[:, None] & (np.arange(G.mesh.shape[1]) == c_)[None, :]
            G.mesh[sel] = 8 + n
            G.meshes.append({"path": f"Geometry/book{n}", "obj_id": ""})
            n += 1
        self.assertGreater(n, 10)
        thing = G.mesh >= 7
        P = paint(G)
        P[G.mesh >= 8] = np.where((G.mesh[G.mesh >= 8] % 2)[:, None] == 1, (230.0, 200, 60), (20.0, 60, 120))
        an = {"pos": [0.0, 1.3, -2.6], "radius": 0.12}
        plain = om.anchor_mask(G, an)                    # the old way: only the spines in the sphere
        self.assertLess((plain & thing).sum() / thing.sum(), 0.6)
        info: dict = {}
        m = om.anchor_mask(G, an, composite_min_parts=4, composite_part_max_m=2.0, info=info)
        self.assertTrue(info.get("composite"))
        self.assertGreater((m & thing).sum() / thing.sum(), 0.9)
        self.assertLess((m & ~thing).sum() / thing.sum(), 0.1, "not the wall behind")
        cfg = dict(self.CFG, inner_ignore_deg=1.0)
        self.assertGreater(om.silhouette(P, G, m, cfg)["match"], 0.7)
        sh = int(round(5 * W / 360))
        self.assertLess(om.silhouette(np.roll(P, sh, axis=1), G, m, cfg)["match"], 0.5, "a moved bookcase is caught")

    def test_touch_judged_where_the_game_has_it(self):
        """The blockout marks HS-STUDY-ADJDOOR from both study points; the game has it on VP-STUDY-1 only (v2.1-B)."""
        placed = om.hotspot_vps()
        self.assertEqual(placed.get("HS-STUDY-ADJDOOR"), {"VP-STUDY-1"})
        self.assertIn("VP-ALLEY-1", placed.get("HS-ALLEY-TERRACE", set()))

    def test_config_loads(self):
        cfg = om.load_config()
        for k in ("silhouette_min", "dE_max", "shift_max_deg"):
            self.assertIn(k, cfg["obj_match"])
        self.assertIn("zone1", cfg["zones"])
        self.assertIn("zone2", cfg["zones"])


class FlatTest(unittest.TestCase):
    CFG = {"flat": {"min_blob_deg": 1.5, "min_thick_deg": 0.6, "min_fill": 0.3, "edge_k": 4.0,
                    "min_surface_deg2": 20.0, "erode_deg": 1.0}}

    def test_plain_wall_clean_and_with_extra_thing(self):
        G = room()
        P = paint(G)
        P += np.random.default_rng(2).normal(0, 1.5, P.shape).astype(np.float32)   # wall texture
        self.assertEqual(flat_check.find_blobs(P, G, self.CFG), [])
        x, y = pg.angles_to_pix(20.0, 5.0, W)             # an AI «clock» on the front wall
        x, y = int(x), int(y)
        P2 = P.copy()
        P2[y - 5:y + 5, x - 5:x + 5] = (30, 30, 30)
        P2[y - 2:y + 2, x - 2:x + 2] = (240, 240, 240)
        blobs = flat_check.find_blobs(P2, G, self.CFG)
        self.assertEqual(len(blobs), 1)
        self.assertAlmostEqual(blobs[0]["yaw"], 20.0, delta=2.0)
        # the same thing in the blockout render the painting was made over: expected, not listed
        self.assertEqual(flat_check.find_blobs(P2, G, self.CFG, ref=P2), [])

    def test_declared_wall_frame_is_decor_a_clock_beside_it_is_not(self):
        G = room()
        P = paint(G)
        P += np.random.default_rng(2).normal(0, 1.5, P.shape).astype(np.float32)
        spots = {}
        for name, yaw in (("frame", 20.0), ("clock", -25.0)):
            x, y = (int(v) for v in pg.angles_to_pix(yaw, 5.0, W))
            P[y - 5:y + 5, x - 5:x + 5] = (30, 30, 30)
            P[y - 2:y + 2, x - 2:x + 2] = (240, 240, 240)
            spots[name] = G.xyz[y, x]
        c = spots["frame"]
        zone = {"decor_frames": [{"id": "landscape", "kind": "painting", "why": "test",
                                  "box": [[c[0] - 0.5, c[1] - 0.5, c[2] - 0.05], [c[0] + 0.5, c[1] + 0.5, c[2] + 0.05]]}]}
        frames = flat_check.decor_frames(zone, self.CFG)
        blobs = flat_check.find_blobs(P, G, self.CFG)
        self.assertEqual(len(blobs), 2)
        got = {("frame" if abs((b["yaw"] - 20 + 180) % 360 - 180) < 3 else "clock"): flat_check.in_frame(G, b, frames)
               for b in blobs}
        self.assertEqual(got, {"frame": "landscape", "clock": ""}, "the frame is decor, the clock next to it is listed")
        for bad in ({"id": "c", "kind": "clock", "why": "x", "box": [[0, 1, -3], [0.4, 1.4, -2.95]]},
                    {"id": "w", "kind": "painting", "why": "x", "box": [[-3, 0, -3], [3, 3, -2.95]]},
                    {"id": "n", "kind": "painting", "box": [[0, 1, -3], [0.4, 1.4, -2.95]]}):
            with self.assertRaises(RuntimeError):
                flat_check.decor_frames({"decor_frames": [bad]}, self.CFG)


class FigureTest(unittest.TestCase):
    def test_light_and_shadow(self):
        Wp = 1024
        pano = np.full((Wp // 2, Wp, 3), 150.0, np.float32)
        pano += np.random.default_rng(3).normal(0, 4, pano.shape).astype(np.float32)
        s = {"yaw": 0.0, "pitch": 0.0, "width_deg": 6.0, "height_deg": 15.0}
        x0, y0, w, h = figure_check.place(s, Wp)
        spr = np.zeros((h * 4, w * 4, 4), np.uint8)
        spr[: int(h * 4 * 0.9), w:3 * w] = (140, 135, 130, 255)     # body
        spr[int(h * 4 * 0.9):int(h * 4 * 0.97), w // 2:7 * w // 2] = (0, 0, 0, 140)  # contact shadow
        spr[..., :3] = np.clip(spr[..., :3].astype(int) + np.random.default_rng(4).integers(-4, 5, spr.shape[:2] + (3,)),
                               0, 255).astype(np.uint8) * (spr[..., 3:] > 0)
        r = figure_check.measure(pano, spr, s, {})
        self.assertLess(abs(math.log(r["light"])), math.log(1.5))
        self.assertGreater(r["shadow"], 0.15)
        dark = spr.copy()
        dark[..., :3] //= 6                                          # lit for another, dark room
        dark[int(h * 4 * 0.9):, :, 3] = 0                            # and no shadow
        r2 = figure_check.measure(pano, dark, s, {})
        self.assertLess(r2["light"], 1 / 3.0)
        self.assertLess(r2["shadow"], 0.15)


class PanoViewTest(unittest.TestCase):
    def test_screen_roundtrip_and_verticals(self):
        d = pv.view_dirs(30.0, 10.0, scale=0.1)
        x, y = pv.dir_to_screen(d, 30.0, 10.0, scale=0.1)
        hh, ww = d.shape[:2]
        gx, gy = np.meshgrid(np.arange(ww), np.arange(hh))
        np.testing.assert_allclose(x, gx, atol=1e-6)
        np.testing.assert_allclose(y, gy, atol=1e-6)
        # Pannini keeps world verticals vertical at pitch 0 (the cut check relies on it)
        v = pv.dir_from(np.full(5, 47.0), np.linspace(-30, 30, 5))
        xs, _ = pv.dir_to_screen(v, 30.0, 0.0)
        self.assertLess(float(np.ptp(xs)), 1e-6)

    def test_street_mode_level_camera(self):
        """Decision 52: the street viewpoints have their own projection; level camera keeps verticals at any pitch,
        and the tools and data_build's touch rule draw the same mapping as the game."""
        street = pv.mode_of("VP-ALLEY-1")
        self.assertEqual(street, {"d": 0.6, "s": 0.2, "shift": True})
        self.assertEqual(pv.mode_of("VP-GATE-2"), {"d": pv.PANNINI_D, "s": 0.0, "shift": False})
        for cp in (0.0, 20.0, -15.0):
            d = pv.view_dirs(60.0, cp, scale=0.1, mode=street)
            x, y = pv.dir_to_screen(d, 60.0, cp, scale=0.1, mode=street)
            hh, ww = d.shape[:2]
            gx, gy = np.meshgrid(np.arange(ww), np.arange(hh))
            np.testing.assert_allclose(x, gx, atol=1e-6)
            np.testing.assert_allclose(y, gy, atol=1e-6)
        v = pv.dir_from(np.full(5, 85.0), np.linspace(-20, 35, 5))
        xs, _ = pv.dir_to_screen(v, 60.0, 20.0, mode=street)
        self.assertLess(float(np.ptp(xs)), 1e-6, "verticals stay vertical at pitch +20")
        xt, _ = pv.dir_to_screen(v, 60.0, 20.0)
        self.assertGreater(float(np.ptp(xt)), 5.0, "…while the turned camera leans them")
        import data_build as db
        for proj in (None, {"pannini": 0.6, "squeeze": 0.2, "pitch": "shift"}):
            db._set_mode(proj)
            pts = np.array([[100.0, 80.0], [800.0, 360.0], [1500.0, 650.0]])
            for cp in (0.0, 20.0):
                back, vis = db._to_screen(db._screen_dirs(pts, 40.0, cp), 40.0, cp)
                self.assertTrue(vis.all())
                np.testing.assert_allclose(back, pts, atol=1e-6)
            m = pv.mode_of("VP-ALLEY-1" if proj else "VP-GATE-2")
            dd = db._screen_dirs(pts, 40.0, 20.0)
            sx, sy = pv.dir_to_screen(dd, 40.0, 20.0, size=db.TOUCH_SIZE, mode=m)
            np.testing.assert_allclose(np.stack([sx + 0.5, sy + 0.5], -1), pts, atol=1e-4)


def _sky(h=300, w=400, seed=5):
    """Plain sky: a soft gradient, JPEG-like noise."""
    rng = np.random.default_rng(seed)
    y = np.linspace(0, 1, h)[:, None, None]
    img = np.zeros((h, w, 3), np.float32) + np.array([150, 175, 215], np.float32) * (1 - 0.15 * y)
    return img + rng.normal(0, 0.3, img.shape).astype(np.float32)


def _crown(h, w, soft, seed=6):
    """Crown texture: yellow foliage with dark twigs; soft = stretched (blurred), else sharp grain."""
    from scipy import ndimage
    rng = np.random.default_rng(seed)
    n = rng.normal(0, 1, (h, w))
    n = ndimage.gaussian_filter(n, 2.5 if soft else 0.6)
    n = n / n.std()
    base = np.array([200, 160, 60], np.float32)
    return np.clip(base + n[..., None] * np.array([40, 35, 20], np.float32), 0, 255).astype(np.float32)


class CutCheckTest(unittest.TestCase):
    C = dict(cut_check.DEFAULTS, min_len_deg=6.0)
    PPD = 10.0                                         # rows per degree of the synthetic frame

    def _place(self, img):
        ok = np.ones(img.shape[:2], bool)
        pm = cut_check.plain_map(img, self.C)
        lines = cut_check.check_lines(pm, ok, self.PPD, self.C, wrap=False)
        out = []
        for ln in lines:
            p = dict(ln, members=[ln])
            p["cut"] = cut_check.judge(p, self.C)
            out.append(p)
        return out

    def test_soft_straight_crown_edge_is_a_cut(self):
        img = _sky()
        img[40:260, 220:] = _crown(220, 180, soft=True)          # a pasted strip: crown ends on column 220
        cuts = [p for p in self._place(img) if p["cut"]]
        self.assertEqual(len(cuts), 1, cuts)
        self.assertAlmostEqual((cuts[0]["x0"] + cuts[0]["x1"]) / 2, 220, delta=3)
        self.assertEqual(cuts[0]["kind"], "sky left")

    def test_ragged_or_sharp_crown_is_not(self):
        rng = np.random.default_rng(8)
        img = _sky()
        edge = 220 + rng.integers(-6, 7, 220)                     # a natural edge: twig tips at any column
        cr = _crown(220, 400, soft=True)
        for i, e in enumerate(edge):
            img[40 + i, int(np.clip(e, 0, 399)):] = cr[i, int(np.clip(e, 0, 399)):]
        self.assertEqual([p for p in self._place(img) if p["cut"]], [])
        img2 = _sky()
        img2[40:260, 220:] = _crown(220, 180, soft=False)         # straight but with the painted grain
        self.assertEqual([p for p in self._place(img2) if p["cut"]], [])

    def test_sky_step(self):
        img = _sky()
        ok = np.ones(img.shape[:2], bool)
        pl = cut_check.plain_map(img, self.C)[0]
        self.assertEqual(cut_check.sky_steps(img, pl, ok, self.PPD, self.C), [])
        img[:, 200:] += np.array([4.0, 2.0, -3.0], np.float32)  # the next strip's sky is a little other
        pl = cut_check.plain_map(img, self.C)[0]
        st = cut_check.sky_steps(img, pl, ok, self.PPD, self.C)
        self.assertEqual(len(st), 1)
        self.assertAlmostEqual((st[0]["x0"] + st[0]["x1"]) / 2, 200, delta=4)


class CurveCheckTest(unittest.TestCase):
    C = dict(curve_check.DEFAULTS)

    def test_straight_world_edge_is_one_piece(self):
        Wq = 2048
        # an eave 6 m up, 10 m away, from x −15 … 15 m: an arch in the panorama, one great circle
        xs = np.linspace(-15, 15, 400)
        P = np.stack([xs, np.full_like(xs, 6.0), np.full_like(xs, -10.0)], -1)
        x, y, _ = pg.project(P, (0, 0, 0), 0.0, Wq)
        top = np.full(Wq, -1)
        top[np.round(x).astype(int)] = np.round(y).astype(int)
        cols = np.nonzero(top >= 0)[0]
        top[cols.min():cols.max() + 1] = np.round(np.interp(np.arange(cols.min(), cols.max() + 1), cols, top[cols]))
        self.assertGreater(float(np.ptp(top[top >= 0])), 20)              # really an arch on the image
        pieces = curve_check.straight_pieces(None, top, dict(self.C, straight_tol_deg=0.3))
        self.assertEqual(len(pieces), 1)
        self.assertGreater(len(pieces[0]) / (Wq / 360.0), 60)

    def test_bow_of_the_painted_edge(self):
        ppd = 2048 / 360.0
        x = np.arange(200)
        flat = 0.3 * x / 200 + 2.0                                        # shifted and tilted: fine
        self.assertLess(curve_check.bow(x, flat)[2] / ppd, 0.1)
        arch = 2.0 + 8.0 * (1 - ((x - 100) / 100.0) ** 2)                 # bent by 8 px in the middle
        self.assertGreater(curve_check.bow(x, arch)[2] / ppd, 0.8)        # ~2/3 of it off the best line

    def test_painted_border_found(self):
        h, w = 200, 50
        Lb = np.zeros((h, w, 3), np.float32)
        Lb[:] = (75, -2, -10)                                             # sky
        rows = (100 + np.arange(w) // 10).astype(int)
        for i, r in enumerate(rows):
            Lb[r:, i] = (55, 8, 30)                                       # stone below the eave
        cols = np.arange(w)
        pr = curve_check.painted_rows(Lb, cols, rows - 3, self.C, 10.0)
        np.testing.assert_allclose(pr, rows, atol=1)


if __name__ == "__main__":
    unittest.main()
