#!/usr/bin/env python3
"""Panorama auto-checks before the tester (round table 2026-12-06 zone 2, decision 7; designer.md 4.2):
«не отдавать на приёмку, пока все автопроверки не пусты или каждое оставшееся место не объяснено».

One run over a zone:
  seam      tools/seam_check.py   — the 0/360 join (thresholds), internal line candidates listed
  objects   tools/obj_match.py    — the same object from every viewpoint and through doorways (outline + colour)
  touch     tools/obj_match.py    — the blockout thing under every touch point vs the painted outline
  extra     tools/flat_check.py   — strong painted shapes on plain blockout walls / floors (zones with flat: true)
  figures   tools/figure_check.py — figures vs the painting: light, sharpness, contact shadow
  cuts      tools/cut_check.py    — straight vertical cuts through crowns / sky (pasted strips), equirect + player views
  curves    tools/curve_check.py  — eaves / roof edges bent where the blockout is straight; one roof height everywhere
Output (default builds/pano_qa/<zone>/, local, not committed): report.txt (the list with angles), report.json,
sheet_objects.jpg, sheet_touch.jpg, sheet_extra.jpg, sheet_decor.jpg (declared wall frames), sheet_figures.jpg, sheet_cuts.jpg, sheet_curves.jpg (crops,
bad cells framed in red). Config, thresholds and explained places: game/data/qa/pano_qa.yaml.

  python3 game/tools/pano_qa.py [--zone zone2 | 2] [--pano-dir DIR] [--ref-dir BLOCKOUT_DIR] [--out DIR]
                                [--skip seam,objects,touch,extra,figures,cuts,curves]
Exit code: 0 — годно (every check empty or explained), 1 — не годно, 2 — setup error.
The blockout pass is rendered on first use (Godot under flock /tmp/owlight-godot.lock, ~1–5 min per scene).
"""
from __future__ import annotations

import argparse
import subprocess
import json
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import curve_check  # noqa: E402
import cut_check  # noqa: E402
import figure_check  # noqa: E402
import flat_check  # noqa: E402
import obj_match as om  # noqa: E402
import pano_geom as pg  # noqa: E402
import seam_check  # noqa: E402


class _SeamArgs:
    min_step, ratio, min_len, max_resid = 4.0, 3.0, 10.0, 1.5


def run_seam(zone: dict, pano_dir: Path, cfg_path: Path) -> dict:
    t = seam_check.load_thresholds(cfg_path)
    pano_of = pg.viewpoints()
    out = {"panos": [], "fail": []}
    acc = {a.get("where") for a in zone.get("accepted") or [] if a.get("what") == "seam"}
    for v in zone["viewpoints"]:
        f = pano_dir / f"{pano_of[v]}.jpg"
        if not f.exists():
            continue
        r = seam_check.check(f, _SeamArgs, t)
        r["vp"] = v
        soft = [c for c in r["candidates"] if c["class"] == "soft" and c["reachable"]]
        out["panos"].append({"vp": v, "wrap": r["wrap"], "fail": r["fail"], "explained": bool(r["fail"]) and v in acc,
                             "soft_candidates": soft[:10], "n_candidates": len(r["candidates"])})
        if r["fail"] and v not in acc:
            out["fail"] += [f"{v}: {w}" for w in r["fail"]]
    return out


def ensure_ref(zone: dict, ref_dir: Path, explicit: bool = False) -> list[str]:
    """The blockout panoramas the painting was made over (flat_check compares with them). A missing folder is filled
    from git (zone «ref_commit»: game/assets/pano/<pano>.jpg at that commit) unless --ref-dir was given by hand.
    Returns the panoramas still missing — main stops with a clear message instead of a silently noisy «extra» list."""
    pano_of = pg.viewpoints()
    need = sorted({pano_of[v] for v in zone["viewpoints"] if v in pano_of})
    miss = [n for n in need if not (ref_dir / f"{n}.jpg").exists()]
    commit = str(zone.get("ref_commit") or "")
    if miss and commit and not explicit:
        ref_dir.mkdir(parents=True, exist_ok=True)
        for n in list(miss):
            r = subprocess.run(["git", "-C", str(pg.REPO), "show", f"{commit}:game/assets/pano/{n}.jpg"],
                               capture_output=True)
            if r.returncode == 0 and r.stdout:
                (ref_dir / f"{n}.jpg").write_bytes(r.stdout)
                miss.remove(n)
                print(f"pano_qa: ref {n}.jpg <- {commit}")
    return miss


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--zone", default="zone2")
    ap.add_argument("--pano-dir", default="")
    ap.add_argument("--ref-dir", default="", help="blockout renders the painting was made over (flat_check)")
    ap.add_argument("--config", default=str(om.CONFIG))
    ap.add_argument("--out", default="")
    ap.add_argument("--skip", default="")
    a = ap.parse_args()
    cfg_path = Path(a.config)
    cfg = om.load_config(cfg_path)
    if a.zone not in cfg["zones"] and f"zone{a.zone}" in cfg["zones"]:
        a.zone = f"zone{a.zone}"                 # «--zone 1» = «--zone zone1»
    if a.zone not in cfg["zones"]:
        print(f"pano_qa: no zone {a.zone} in {cfg_path}")
        return 2
    zone = cfg["zones"][a.zone]
    pano_dir = Path(a.pano_dir) if a.pano_dir else pg.GAME / "assets" / "pano"
    ref = a.ref_dir or zone.get("ref_dir") or ""
    ref_dir = (pg.REPO / ref if ref and not Path(ref).is_absolute() else Path(ref)) if ref else None
    if ref_dir is not None and "extra" not in (set(a.skip.split(",")) if a.skip else set()) and zone.get("flat", True):
        miss = ensure_ref(zone, ref_dir, explicit=bool(a.ref_dir))
        if miss:
            print(f"pano_qa: {a.zone}: нет панорам каркаса в {ref_dir}: {', '.join(miss)}.\n"
                  f"  Без них свет и тени каркаса считаются «лишним предметом». Положите туда панорамы каркаса до росписи,\n"
                  f"  или задайте в {cfg_path} у зоны ref_commit (коммит чистого каркаса) — тогда папка соберётся сама,\n"
                  f"  или запустите с --skip extra.", file=sys.stderr)
            return 2
    out = Path(a.out) if a.out else pg.REPO / "builds" / "pano_qa" / a.zone
    out.mkdir(parents=True, exist_ok=True)
    skip = set(a.skip.split(",")) if a.skip else set()
    t0 = time.time()
    rep: dict = {"zone": a.zone, "pano_dir": str(pano_dir), "checks": {}}
    lines = [f"# Автопроверки панорам — {a.zone}", f"панорамы: {pano_dir}", ""]
    try:
        if "seam" not in skip:
            s = run_seam(zone, pano_dir, cfg_path)
            rep["checks"]["seam"] = s
            lines.append(f"## Швы (стык 0/360): {'НЕ ГОДНО' if s['fail'] else 'годно'}")
            for p in s["panos"]:
                w = p["wrap"]
                lines.append(f"  {p['vp']:11s} стык: ΔL {w['band_mean_diff']:.1f}, плохих строк {w['band_rows_bad']}"
                             f"{' — ' + '; '.join(p['fail']) if p['fail'] else ''}{' (объяснено)' if p['explained'] else ''}")
                for c in p["soft_candidates"][:3]:
                    lines.append(f"      кандидат (смотреть глазами): {c['kind']} yaw {c['yaw_a']:.0f}…{c['yaw_b']:.0f}°, "
                                 f"pitch {c['pitch_a']:+.0f}…{c['pitch_b']:+.0f}°, длина {c['len_deg']:.0f}°, ΔL {c['step']:.0f}")
            lines.append("")
        if not {"objects", "touch"} <= skip:
            zc = dict(cfg)
            zc["zones"] = dict(cfg["zones"])
            zc["zones"][a.zone] = dict(zone, touch=zone.get("touch", True) and "touch" not in skip,
                                       objects=[] if "objects" in skip else zone.get("objects") or [])
            r = om.run(a.zone, zc, pano_dir)
            fail_obj = [f for f in r["fail"] if not f.startswith("touch ")]
            fail_touch = [f for f in r["fail"] if f.startswith("touch ")]
            rep["checks"]["objects"] = {"views": r["objects"], "pairs": r["pairs"], "fail": fail_obj}
            rep["checks"]["touch"] = {"points": r["touch"], "fail": fail_touch}
            lines.append(f"## Один предмет с разных точек: {'НЕ ГОДНО' if fail_obj else 'годно'}")
            lines += [ln for ln in om.report_lines(dict(r, touch=[]))]
            lines.append("")
            lines.append(f"## Силуэт точек касания: {'НЕ ГОДНО' if fail_touch else 'годно'}")
            lines += [ln for ln in om.report_lines(dict(r, objects=[], pairs=[]))]
            lines.append("")
            om.sheet(dict(r, touch=[]), zc, a.zone, out / "sheet_objects.jpg")
            om.sheet(dict(r, objects=[]), zc, a.zone, out / "sheet_touch.jpg")
        if "extra" not in skip and zone.get("flat", True):
            r = flat_check.run(a.zone, cfg, pano_dir, None, ref_dir)
            rep["checks"]["extra"] = {"blobs": r["blobs"], "fail": r["fail"], "ref_dir": str(ref_dir or "")}
            lines.append(f"## Лишние предметы на ровной стене: {'НЕ ГОДНО' if r['fail'] else 'годно'}"
                         f"{'' if ref_dir else ' (без --ref-dir: свет и тени каркаса тоже попадают в список)'}")
            for b in r["blobs"]:
                lines.append(f"  {'BAD ' if b['bad'] else 'expl'} {b['vp']:11s} yaw {b['yaw']:5.1f}° pitch {b['pitch']:+5.1f}° "
                             f"{b['w_deg']:.1f}×{b['h_deg']:.1f}° на {b['surface'].split('/')[-1]}"
                             f"{' — рамка ' + b['decor'] + ' (содержимое — глазами по v2.1-D, sheet_decor.jpg)' if b.get('decor') else ''}")
            lines.append("")
            flat_check.sheet(r, out / "sheet_extra.jpg")
            flat_check.sheet(r, out / "sheet_decor.jpg", decor=True)
        elif "extra" not in skip:
            lines += ["## Лишние предметы: не проверяется в этой зоне (flat: false)", ""]
        if "figures" not in skip:
            r = figure_check.run(a.zone, cfg, pano_dir)
            rep["checks"]["figures"] = {"figures": [{k: v for k, v in f.items() if k != "s"} for f in r["figures"]],
                                        "fail": r["fail"]}
            lines.append(f"## Фигуры против фона: {'НЕ ГОДНО' if r['fail'] else 'годно'}")
            for f in r["figures"]:
                if "skip" in f:
                    continue
                lines.append(f"  {'BAD ' if f['bad'] else ('expl' if f['why'] else 'ok  ')} {f['id']:18s} @ {f['vp']:11s} "
                             f"свет ×{f['light']:.2f}, яркость {f['lum'] * 100:.0f}% (справочно), резкость ×{f['sharp']:.2f}, "
                             f"тень {f['shadow']:.2f}{' — ' + '; '.join(f['why']) if f['why'] else ''}")
            lines.append("")
            figure_check.sheet(r, out / "sheet_figures.jpg")
        if "cuts" not in skip and zone.get("cut", True):
            r = cut_check.run(a.zone, cfg, pano_dir)
            rep["checks"]["cuts"] = {"cuts": [{k: v for k, v in c.items() if k != "members"} for c in r["cuts"]],
                                     "fail": r["fail"]}
            lines.append(f"## Вертикальные срезы в кронах и небе: {'НЕ ГОДНО' if r['fail'] else 'годно'}")
            lines += cut_check.report_lines(r)
            lines.append("")
            cut_check.sheet(r, out / "sheet_cuts.jpg")
        if "curves" not in skip:
            r = curve_check.run(a.zone, cfg, pano_dir)
            rep["checks"]["curves"] = {"edges": [{k: v for k, v in e.items() if not k.startswith("_")}
                                                 for e in r["edges"]], "fail": r["fail"]}
            lines.append(f"## Кривая архитектура и высота крыш: {'НЕ ГОДНО' if r['fail'] else 'годно'}")
            lines += curve_check.report_lines(r)
            lines.append("")
            curve_check.sheet(r, out / "sheet_curves.jpg")
    except (FileNotFoundError, KeyError, RuntimeError) as e:
        print(f"pano_qa: setup error: {e}")
        return 2
    fails = {k: v["fail"] for k, v in rep["checks"].items() if v.get("fail")}
    verdict = "НЕ ГОДНО" if fails else "ГОДНО"
    head = [f"ИТОГ: {verdict} ({time.time() - t0:.0f} с)"]
    for k, v in fails.items():
        head.append(f"  {k}: {len(v)}")
        head += [f"    - {x}" for x in v]
    text = "\n".join(lines[:3] + head + [""] + lines[3:])
    (out / "report.txt").write_text(text + "\n", encoding="utf-8")
    (out / "report.json").write_text(json.dumps(rep, ensure_ascii=False, indent=1, default=float), encoding="utf-8")
    print("\n".join(head))
    print(f"отчёт: {out / 'report.txt'}; листы: {out}/sheet_*.jpg")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
