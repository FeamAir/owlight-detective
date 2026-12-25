"""room_pabs.py — room_pass.py's classes and materials for the node close-ups lit by a spot (cu_bil_p34,
cu_pass_periscope, cu_pass_marks, cu_pass_plan, cu_pass_wire): the light kept absolute, as room_cu.py, so the
blockout's darkness round the lantern's spot stays dark."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import room_pass as R
from room_pass import paint, keep, finish, SMOOTH          # noqa: F401
GAMMA = {k: 1.1 for k in ("wall", "vault", "floor", "ceil", "mark", "door", "oak", "panel", "steps", "sill", "reveal", "batten")}
MEDS = {}
LREF = [1.0]


CAP = {"peristone": 0.8}                                  # the blockout's stone sill is lit far over the wall


def shade(name, X, Y, Z, N, r):
    m = MEDS.get(name, LREF[0])
    if name in CAP:
        m = min(m, CAP[name] * LREF[0])
    return r * m / LREF[0]


def classify(g):
    c = R.classify(g)
    b = g["_blk"].astype(np.float32); m = g["mesh"]
    L = b[..., ::-1] @ np.array([0.299, 0.587, 0.114], np.float32) + 1.0
    LREF[0] = float(np.percentile(L[m > 0], 99.5)) * float(os.environ.get("LREFK", "0.62"))
    for k, v in c.items():
        if v.any():
            MEDS[k] = float(np.median(L[v]))
    return c
