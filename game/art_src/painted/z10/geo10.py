#!/usr/bin/env python3
"""Zone 10 (second artist): the blockout geometry of a viewpoint as the npz the zone 8 tools read (objfix/lowfix):
xyz, normal, rng, mesh, glass and one boolean mask o_<obj_id> per object, at the analysis width (pano_geom; Godot
under the shared lock if the pass is stale).   geo10.py VP OUT.npz"""
import sys
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools"))
import pano_geom as pg
vp, out = sys.argv[1:3]
g = pg.load(vp)
ids = g.obj_ids()
glass = np.array([bool(m.get("glass")) for m in g.meshes] or [False])[g.mesh]
d = dict(xyz=g.xyz.astype(np.float32), normal=g.normal.astype(np.float32), rng=g.rng, mesh=g.mesh, glass=glass)
for i, n in enumerate(g.obj_names):
    if i and (ids == i).any():
        d["o_" + n] = ids == i
np.savez_compressed(out, **d)
print(vp, "heading", g.heading, "objects:", " ".join(n for n in g.obj_names[1:] if "o_" + n in d))
