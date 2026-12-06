#!/usr/bin/env python3
"""Unit tests of the panorama auto-check tools on synthetic data (no Godot, no panoramas, a few seconds).
Run by game/tools/run_tests.sh:  python3 game/tools/test_pano_qa.py"""
from __future__ import annotations

import math
import sys
import unittest
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import figure_check  # noqa: E402
import flat_check  # noqa: E402
import obj_match as om  # noqa: E402
import pano_geom as pg  # noqa: E402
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


if __name__ == "__main__":
    unittest.main()
