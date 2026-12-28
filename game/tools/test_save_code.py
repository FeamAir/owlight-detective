#!/usr/bin/env python3
"""save_code.py: encode → decode gives the payload back; a damaged code is refused; a bare save is wrapped."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import save_code as sc  # noqa: E402

p = {"f": 2, "save": {"version": 1, "difficulty": "hard", "vp": "VP-MECH-1", "flags": ["solved.PZ-GATE-01"]},
     "lang": "en", "vp_at": {}, "known": {"nodes": ["PZ-GATE-01"]}, "fp": {}}
fails = 0
code = sc.encode(p)
if sc.decode(code) != p:
    print("FAIL: round trip"); fails += 1
if sc.decode(" \n".join(code[i:i + 50] for i in range(0, len(code), 50)))["save"] != p["save"]:
    print("FAIL: a wrapped code"); fails += 1
bad = code[:len(code) // 2] + ("A" if code[len(code) // 2] != "A" else "B") + code[len(code) // 2 + 1:]
for c, what in ((bad, "one letter changed"), ("hello", "not a code"), (sc.encode(p, 9), "newer format")):
    try:
        sc.decode(c)
        print("FAIL: accepted", what); fails += 1
    except ValueError:
        pass
old = sc.decode(sc.encode({"f": 1, "save": p["save"], "lang": "ru"}, 1))
if old["f"] != 2 or old["known"] != {} or old["save"] != p["save"]:
    print("FAIL: format 1 migrates"); fails += 1
if sc.decode(sc.encode(p["save"]))["save"] != p["save"]:
    print("FAIL: a bare save"); fails += 1
print("save_code.py: %s" % ("OK" if fails == 0 else "%d FAILED" % fails))
sys.exit(1 if fails else 0)
