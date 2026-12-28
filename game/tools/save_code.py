#!/usr/bin/env python3
"""The owner's save code (scripts/core/save_code.gd) to JSON and back.

  python3 game/tools/save_code.py decode CODE_OR_FILE [-o out.json]   # the payload {f, save, lang, vp_at, known, fp}
  python3 game/tools/save_code.py decode CODE_OR_FILE --save          # only the save (as user://save_slot1.json)
  python3 game/tools/save_code.py encode payload.json [--format 2]    # a payload (or a bare save) back to a code
  python3 game/tools/save_code.py info CODE_OR_FILE                   # level, place, solved, clues — at a glance

A code is "OWL<format>-<base64 of gzip(JSON)>-<md5(base64)[:8]>"; spaces and line breaks from a chat are ignored.
To play from the owner's place: decode --save -o into the game's user:// folder as save_slot1.json, or paste the
code into «Загрузить код» of a test build.
"""
import argparse
import base64
import gzip
import hashlib
import json
import os
import re
import sys

FORMAT = 2
CODE_RE = re.compile(r"^OWL(\d+)-([A-Za-z0-9+/=]+)-([0-9a-f]{8})$")


def read_arg(s: str) -> str:
    if os.path.isfile(s):
        with open(s, encoding="utf-8") as f:
            return f.read()
    return s


def decode(code: str) -> dict:
    c = re.sub(r"\s+", "", code)
    m = CODE_RE.match(c)
    if not m:
        raise ValueError("not a save code (must start with OWL<n>- and end with -<8 hex>)")
    fmt, b64, check = int(m.group(1)), m.group(2), m.group(3)
    if hashlib.md5(b64.encode()).hexdigest()[:8] != check:
        raise ValueError("checksum mismatch — the code is damaged or cut")
    if not 1 <= fmt <= FORMAT:
        raise ValueError(f"format {fmt} is newer than this tool ({FORMAT})")
    p = json.loads(gzip.decompress(base64.b64decode(b64)).decode("utf-8"))
    if not isinstance(p, dict) or not isinstance(p.get("save"), dict):
        raise ValueError("no save inside")
    if fmt < 2:        # as SaveCode.migrate
        p.update({"vp_at": {}, "known": {}, "fp": {}})
    p["f"] = FORMAT
    return p


def encode(p: dict, fmt: int = FORMAT) -> str:
    if "save" not in p:          # a bare save (save_slot1.json)
        p = {"f": fmt, "save": p, "lang": "ru"}
    raw = json.dumps(p, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    b64 = base64.b64encode(gzip.compress(raw)).decode()
    return f"OWL{fmt}-{b64}-{hashlib.md5(b64.encode()).hexdigest()[:8]}"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=["decode", "encode", "info"])
    ap.add_argument("src", help="a code, a file with a code, or (encode) a JSON file")
    ap.add_argument("-o", "--out")
    ap.add_argument("--save", action="store_true", help="decode: write only the save")
    ap.add_argument("--format", type=int, default=FORMAT)
    a = ap.parse_args()
    try:
        if a.cmd == "encode":
            out = encode(json.loads(read_arg(a.src)), a.format)
        else:
            p = decode(read_arg(a.src))
            if a.cmd == "info":
                s = p["save"]
                solved = [f[7:] for f in s.get("flags", []) if f.startswith("solved.")]
                out = (f"level {s.get('difficulty')}, lang {p.get('lang')}, place {s.get('vp')} "
                       f"(yaw {s.get('yaw')}, pitch {s.get('pitch')}), play time {int(float(s.get('play_time', 0)))} s\n"
                       f"solved {len(solved)}: {' '.join(solved)}\nclues {len(s.get('clues', []))}, "
                       f"items {len(s.get('inventory', []))}, documents {len(s.get('documents', []))}")
            else:
                out = json.dumps(p["save"] if a.save else p, ensure_ascii=False, indent=1)
    except (ValueError, OSError, json.JSONDecodeError) as e:
        print(f"save_code: {e}", file=sys.stderr)
        return 1
    if a.out:
        with open(a.out, "w", encoding="utf-8") as f:
            f.write(out)
    else:
        print(out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
