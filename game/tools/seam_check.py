#!/usr/bin/env python3
"""Seam detector for the panoramas (QA zone1-sweep-r1; verdict added for the auto-checks, round table 2026-12-06
zone 2, decision 7). Not part of run_tests.sh (the panoramas are art, not code); tools/pano_qa.py runs it.

Verdict («годно / не годно», exit code 1) — the 0/360 join only, thresholds in game/data/qa/pano_qa.yaml (seam):
in the band |pitch| ≤ band_pitch_deg, a panorama fails if more than wrap_max_rows rows are over the row threshold
or the mean ΔL of the join is over wrap_max_dL. Calibrated on zone 1 r2…r7 (see the YAML). The internal line
candidates stay a list for a person: accepted panoramas have dozens of them (house corners, posts, the horizon).
Zone `accepted` entries with what: seam, where: <VP> turn a fail into «explained».

What it looks for: a sharp brightness step along a long straight line in the equirectangular panorama — the trace of
two pasted pieces meeting (vertical seam = a straight column, horizontal seam = a straight row). Natural edges (a
house corner, a tree trunk, the horizon) are also straight steps, so the list is a list of CANDIDATES: a person opens
the angle in the sweep shots (game/tests/shots_sweep.gd) and decides.

Method (per image, luminance 0..255, image downscaled to 2048 px wide):
  step(x, y)   = |mean L(x+1..x+3, y) − mean L(x−3..x−1, y)|      (vertical lines; rows the same way for horizontal)
  texture(x,y) = median |dL/dx| in the 15 px on each side (excluding the step itself)
  a pixel is "on a seam" when step ≥ --min-step and step ≥ --ratio × texture and the step is a local maximum over x±4;
  a candidate is a run of such pixels in one column (gaps ≤ 3 px) of length ≥ --min-len degrees; adjacent columns
  are merged. The step sign must hold along the run (a seam is "left lighter" or "left darker" all the way).
  Plus the wrap: column 0 against the last column (yaw ±180°), which the player sees as one place.
Angles: yaw = (x / W − 0.5) × 360 (0 = the viewpoint's forward), pitch = 90 − y / H × 180 (game/data/README.md).
Rows near the poles (|pitch| > 80°) are skipped for horizontal lines: there a row is a tiny circle on screen.

Usage:
  python3 game/tools/seam_check.py                         # the six zone-1 panoramas from game/assets/pano
  python3 game/tools/seam_check.py path/a.jpg path/b.jpg    # any equirect images
  options: --min-step 4 --ratio 3 --min-len 10 --top 15 --json out.json --report-only (exit 0 always)
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
import yaml
from PIL import Image

GAME = Path(__file__).resolve().parent.parent
ZONE1 = ["pan_gate_n1_day", "pan_gate_n2_day", "pan_alley_n1_day", "pan_alley_fork_day", "pan_path_n1_day",
         "pan_pier_n1_day"]
VP_OF = {"pan_gate_n1_day": "VP-GATE-1", "pan_gate_n2_day": "VP-GATE-2", "pan_alley_n1_day": "VP-ALLEY-1",
         "pan_alley_fork_day": "VP-ALLEY-2", "pan_path_n1_day": "VP-PATH-1", "pan_pier_n1_day": "VP-PIER-1"}
WIDTH = 2048
CONFIG = GAME / "data" / "qa" / "pano_qa.yaml"


def load_lum(path: Path) -> np.ndarray:
    im = Image.open(path).convert("L")
    if im.width != WIDTH:
        im = im.resize((WIDTH, WIDTH // 2), Image.BILINEAR)
    return np.asarray(im, dtype=np.float32)


def _box_mean(a: np.ndarray, k: int, axis: int) -> np.ndarray:
    """Mean of k samples ending at each index along axis (cumsum, wrap-aware for axis=1)."""
    c = np.cumsum(a, axis=axis, dtype=np.float64)
    out = np.empty_like(c)
    if axis == 1:
        out[:, k:] = c[:, k:] - c[:, :-k]
        out[:, :k] = c[:, :k]
        out[:, :k] /= np.arange(1, k + 1)[None, :]
        out[:, k:] /= k
    else:
        out[k:, :] = c[k:, :] - c[:-k, :]
        out[:k, :] = c[:k, :]
        out[:k, :] /= np.arange(1, k + 1)[:, None]
        out[k:, :] /= k
    return out.astype(np.float32)


def step_map(L: np.ndarray, axis: int, wrap: bool) -> tuple[np.ndarray, np.ndarray]:
    """Signed step across a line between index i-1 and i (axis 1: vertical lines; axis 0: horizontal lines),
    and the local texture (median abs 1-px gradient on each side)."""
    k = 3
    pad = 20
    if axis == 1:
        A = np.concatenate([L[:, -pad:], L, L[:, :pad]], axis=1) if wrap else np.pad(L, ((0, 0), (pad, pad)), mode="edge")
    else:
        A = np.pad(L, ((pad, pad), (0, 0)), mode="edge")
    m = _box_mean(A, k, axis)                       # m[i] = mean(A[i-k+1..i])
    n = A.shape[axis]
    idx = np.arange(pad, n - pad)
    if axis == 1:
        left = m[:, idx - 1]                         # A[i-3..i-1]
        right = m[:, idx + k - 1]                    # A[i..i+2]
        step = right - left
        g = np.abs(np.diff(A, axis=1))
        # texture: median of 1-px gradients in 15 px left (i-18..i-4) and right (i+3..i+17)
        tex = np.empty_like(step)
        for j, i in enumerate(idx):
            win = np.concatenate([g[:, i - 18:i - 3], g[:, i + 3:i + 18]], axis=1)
            tex[:, j] = np.median(win, axis=1)
    else:
        left = m[idx - 1, :]
        right = m[idx + k - 1, :]
        step = right - left
        g = np.abs(np.diff(A, axis=0))
        tex = np.empty_like(step)
        for j, i in enumerate(idx):
            win = np.concatenate([g[i - 18:i - 3, :], g[i + 3:i + 18, :]], axis=0)
            tex[j, :] = np.median(win, axis=0)
    return step, tex


def _unused_runs(mask_line: np.ndarray, sign_line: np.ndarray, max_gap: int, min_len: int) -> list[tuple[int, int, float]]:
    """Runs of True along a 1-D mask (gaps ≤ max_gap), one sign; returns (start, end, sign)."""
    out = []
    n = len(mask_line)
    i = 0
    while i < n:
        if not mask_line[i]:
            i += 1
            continue
        s = sign_line[i]
        start = i
        last = i
        j = i + 1
        while j < n and j - last <= max_gap + 1:
            if mask_line[j] and sign_line[j] == s:
                last = j
            elif mask_line[j] and sign_line[j] != s:
                break
            j += 1
        if last - start + 1 >= min_len:
            out.append((start, last, float(s)))
        i = last + 1
    return out


def track(on: np.ndarray, sign: np.ndarray, max_gap: int, max_slope: int, min_len: int) -> list[dict]:
    """Follow lines through a boolean map where a line runs along axis 0 (index t) and sits at a position p on
    axis 1, drifting at most max_slope px per step (so slanted straight lines — panel edges seen in the equirect —
    are followed, not only exact columns). One sign along a line. Returns tracks of ≥ min_len steps."""
    T = on.shape[0]
    active: dict[int, list] = {}            # p_last → [t_last, sign, pts]
    done = []

    def close(tr):
        pts = tr[2]
        if pts[-1][0] - pts[0][0] + 1 >= min_len:
            done.append(tr)

    for t in range(T):
        ps = np.nonzero(on[t])[0]
        new_active: dict[int, list] = {}
        used = set()
        for p in ps:
            s = sign[t, p]
            best = None
            for d in sorted(range(-max_slope, max_slope + 1), key=abs):
                q = p + d
                tr = active.get(q)
                if tr is not None and q not in used and tr[1] == s:
                    best = q
                    break
            if best is not None:
                tr = active[best]
                used.add(best)
                tr[0] = t
                tr[2].append((t, int(p)))
                new_active[int(p)] = tr
            else:
                new_active[int(p)] = [t, s, [(t, int(p))]]
        # keep unmatched tracks alive across short gaps
        for q, tr in active.items():
            if q in used:
                continue
            if t - tr[0] <= max_gap and q not in new_active:
                new_active[q] = tr
            elif t - tr[0] > max_gap:
                close(tr)
        active = new_active
    for tr in active.values():
        close(tr)
    # the same track may sit in active under two keys after a gap; dedupe by identity
    seen = set()
    out = []
    for tr in done:
        if id(tr) in seen:
            continue
        seen.add(id(tr))
        out.append(tr)
    return out


def find_lines(L: np.ndarray, axis: int, a) -> list[dict]:
    """axis 1: vertical(-ish) lines (a step across x, the line runs down the rows);
    axis 0: horizontal(-ish) lines (a step across y, the line runs along the columns)."""
    H, W = L.shape
    wrap = axis == 1
    step, tex = step_map(L, axis, wrap)
    if axis == 0:                                  # work in "line runs along axis 0" layout
        step, tex = step.T, tex.T
    mag = np.abs(step)
    n = mag.shape[1]
    P = np.pad(mag, ((0, 0), (4, 4)), mode="wrap" if axis == 1 else "edge")
    locmax = np.ones_like(mag, dtype=bool)
    for d in range(-4, 5):
        if d:
            locmax &= mag >= P[:, 4 + d:4 + d + n]
    on = (mag >= a.min_step) & (mag >= a.ratio * np.maximum(tex, 1.0)) & locmax
    if axis == 0:                                  # skip |pitch| > 80°: there a row is a tiny circle on screen
        polar = int(H * 10 / 180)
        on[:, :polar] = False
        on[:, H - polar:] = False
    sign = np.sign(step).astype(np.int8)
    deg_per_px = 180.0 / H
    min_px = max(8, int(a.min_len / deg_per_px))
    cands = []
    for tr in track(on, sign, 3, 2, min_px):
        pts = tr[2]
        ts = np.array([q[0] for q in pts])
        ps = np.array([q[1] for q in pts])
        t0, t1 = int(ts[0]), int(ts[-1])
        # straightness: residual of a line fit, px
        if len(ts) > 2:
            k, b = np.polyfit(ts, ps, 1)
            resid = float(np.sqrt(np.mean((ps - (k * ts + b)) ** 2)))
        else:
            resid = 0.0
        c = {"kind": "vertical" if axis == 1 else "horizontal", "t0": t0, "t1": t1, "p0": int(ps[0]),
             "p1": int(ps[-1]), "sign": float(tr[1]), "len_px": t1 - t0 + 1,
             "step": float(np.median(mag[ts, ps])), "tex": float(np.median(tex[ts, ps])),
             "cover": float(len(ts) / (t1 - t0 + 1)), "resid": resid}
        if resid <= a.max_resid:
            cands.append(c)
    return cands


def wrap_check(L: np.ndarray, band_pitch: float = 60.0) -> dict:
    """The 0/360 join: mean abs difference of the first and the last column vs the typical neighbour difference.
    Also the same within the band |pitch| ≤ band_pitch (what the player sees) — the verdict uses the band."""
    d = np.abs(L[:, 0] - L[:, -1])
    typ = np.median(np.abs(np.diff(L, axis=1)), axis=1)
    H = L.shape[0]
    bad = d > np.maximum(18.0, 4 * typ)
    rows = np.where(bad)[0]
    pitch = 90.0 - (np.arange(H) + 0.5) / H * 180.0
    band = np.abs(pitch) <= band_pitch
    return {"mean_diff": float(d.mean()), "rows_bad": int(len(rows)), "rows_total": H,
            "band_rows_bad": int(bad[band].sum()), "band_mean_diff": float(d[band].mean()),
            "band_rows_total": int(band.sum()),
            "pitch_bad": [round(90 - r / H * 180, 1) for r in rows[:: max(1, len(rows) // 8)]] if len(rows) else []}


def load_thresholds(path: Path = CONFIG) -> dict:
    t = {"band_pitch_deg": 60.0, "wrap_max_rows": 44, "wrap_max_dL": 8.0}
    if path.exists():
        t.update((yaml.safe_load(path.read_text(encoding="utf-8")) or {}).get("seam") or {})
    return t


def verdict(wrap: dict, t: dict) -> list[str]:
    """Reasons the join fails (empty = годно)."""
    why = []
    if wrap["band_rows_bad"] > t["wrap_max_rows"]:
        why.append(f"join 0/360: {wrap['band_rows_bad']} bad rows within ±{t['band_pitch_deg']:.0f}° "
                   f"(max {t['wrap_max_rows']})")
    if wrap["band_mean_diff"] > t["wrap_max_dL"]:
        why.append(f"join 0/360: mean ΔL {wrap['band_mean_diff']:.1f} within ±{t['band_pitch_deg']:.0f}° "
                   f"(max {t['wrap_max_dL']})")
    return why


def accepted_vps(path: Path = CONFIG) -> set:
    if not path.exists():
        return set()
    cfg = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
    out = set()
    for z in (cfg.get("zones") or {}).values():
        for a in z.get("accepted") or []:
            if a.get("what") == "seam":
                out.add(a.get("where"))
    return out


def to_angles(c: dict, W: int, H: int) -> dict:
    yaw = lambda x: round(((x / W - 0.5) * 360.0) % 360.0, 1)
    pitch = lambda y: round(90.0 - y / H * 180.0, 1)
    if c["kind"] == "vertical":                    # t = row, p = column
        r = {"yaw_a": yaw(c["p0"]), "pitch_a": pitch(c["t0"]), "yaw_b": yaw(c["p1"]), "pitch_b": pitch(c["t1"])}
        r["len_deg"] = round(c["len_px"] * 180.0 / H, 1)
    else:                                          # t = column, p = row
        r = {"yaw_a": yaw(c["t0"]), "pitch_a": pitch(c["p0"]), "yaw_b": yaw(c["t1"]), "pitch_b": pitch(c["p1"])}
        r["len_deg"] = round(c["len_px"] * 360.0 / W, 1)
    r.update({"kind": c["kind"], "step": round(c["step"], 1), "cover": round(c["cover"], 2), "tex": round(c["tex"], 2),
              "straight_px": round(c["resid"], 2),
              "side": "right/below lighter" if c["sign"] > 0 else "right/below darker"})
    # where the player can see it: |pitch| ≤ 40° tilt + 37.5° half the vertical field of view
    r["reachable"] = min(abs(r["pitch_a"]), abs(r["pitch_b"])) <= 77.5
    return r


SOFT_MAX_STEP = 30.0     # a pasted-piece seam in sky / grass / water: a small step between two flat areas
SOFT_MAX_TEX = 2.5


def is_soft(r: dict) -> bool:
    """«Soft» = a modest step between flat sides: what a tone seam / sky panel edge looks like. «Hard» = a strong
    edge, usually a real object (wall corner, post) — listed too, but mostly natural."""
    return r["step"] <= SOFT_MAX_STEP and r["tex"] <= SOFT_MAX_TEX


def score(r: dict) -> float:
    if is_soft(r):
        return r["len_deg"] * (0.5 + r["cover"]) * min(r["step"] / max(r["tex"], 0.5), 20.0)
    return r["step"] * r["len_deg"] * (0.5 + r["cover"])


def check(path: Path, a, t: dict | None = None) -> dict:
    t = t or load_thresholds()
    L = load_lum(path)
    H, W = L.shape
    found = [to_angles(c, W, H) for c in find_lines(L, 1, a) + find_lines(L, 0, a)]
    found = [f for f in found if f["len_deg"] >= a.min_len]
    for f in found:
        f["class"] = "soft" if is_soft(f) else "hard"
    found.sort(key=score, reverse=True)
    w = wrap_check(L, t["band_pitch_deg"])
    return {"file": str(path), "name": path.stem, "vp": VP_OF.get(path.stem, ""), "wrap": w,
            "candidates": found, "fail": verdict(w, t)}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("images", nargs="*")
    ap.add_argument("--min-step", type=float, default=4.0, help="min brightness step, 0..255 (default 4)")
    ap.add_argument("--ratio", type=float, default=3.0, help="step / local texture (default 3)")
    ap.add_argument("--min-len", type=float, default=10.0, help="min line length, degrees (default 10)")
    ap.add_argument("--max-resid", type=float, default=1.5, help="max deviation from a straight line, px (default 1.5)")
    ap.add_argument("--top", type=int, default=15, help="candidates listed per panorama (default 15)")
    ap.add_argument("--json", default="", help="write all candidates to this file")
    ap.add_argument("--config", default=str(CONFIG), help="thresholds (section seam) and accepted places")
    ap.add_argument("--report-only", action="store_true", help="list only, exit code 0 (the old behaviour)")
    a = ap.parse_args()
    t = load_thresholds(Path(a.config))
    acc = accepted_vps(Path(a.config))
    paths = [Path(p) for p in a.images] or [GAME / "assets" / "pano" / f"{n}.jpg" for n in ZONE1]
    results = []
    for p in paths:
        if not p.exists():
            print(f"MISSING {p}")
            continue
        r = check(p, a, t)
        r["explained"] = bool(r["fail"]) and (r["vp"] in acc or r["name"] in acc)
        results.append(r)
        c = r["candidates"]
        nv = sum(1 for f in c if f["kind"] == "vertical")
        nh = len(c) - nv
        w = r["wrap"]
        print(f"\n== {r['vp'] or r['name']}  ({p.name}): {len(c)} candidates ({nv} vertical, {nh} horizontal); "
              f"wrap 0/360: mean ΔL {w['mean_diff']:.1f}, rows over threshold {w['rows_bad']}/{w['rows_total']}; "
              f"within ±{t['band_pitch_deg']:.0f}°: ΔL {w['band_mean_diff']:.1f}, {w['band_rows_bad']} rows → "
              f"{'НЕ ГОДНО' if r['fail'] and not r['explained'] else ('объяснено' if r['fail'] else 'годно')}")
        for cls, title in (("soft", "soft (tone seams / panel edges in flat areas — most likely art faults)"),
                           ("hard", "hard (strong straight edges — mostly real objects; check the long ones)")):
            sub = [f for f in c if f["class"] == cls]
            print(f"  -- {title}: {len(sub)}")
            for f in sub[: a.top]:
                where = (f"from yaw {f['yaw_a']:5.1f}° pitch {f['pitch_a']:+5.1f}°  to yaw {f['yaw_b']:5.1f}° "
                         f"pitch {f['pitch_b']:+5.1f}°")
                print(f"  {f['kind']:10s} {where}  len {f['len_deg']:5.1f}°  ΔL {f['step']:5.1f}  tex {f['tex']:4.1f}"
                      f"  cover {f['cover']:.2f}  {'' if f['reachable'] else '(past the tilt limit)'}")
    if a.json:
        Path(a.json).write_text(json.dumps(results, ensure_ascii=False, indent=1))
        print(f"\nwrote {a.json}")
    bad = [r for r in results if r["fail"] and not r["explained"]]
    print("\nseam_check: the internal lines are candidates — confirm each in the sweep shots.")
    print(f"seam_check: {'НЕ ГОДНО' if bad else 'годно'} — join 0/360 over the thresholds: {len(bad)}")
    for r in bad:
        for why in r["fail"]:
            print(f"  - {r['vp'] or r['name']}: {why}")
    if a.report_only:
        return 0
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
