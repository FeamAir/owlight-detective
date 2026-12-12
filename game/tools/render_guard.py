#!/usr/bin/env python3
"""Guard of the render scripts (tools/render_*.sh): painted art is never overwritten, and «stale» means the script's
own sources changed — not that some file in art_src got a newer mtime.

Two things (QA: build_apk.sh, whose render_*.sh --if-stale re-rendered the blockout over painted close-ups, layers,
sprites, effect masks and the grounds map, and deleted the hand-made gate_wallclock_* layers):

1. Protected files — art_src/painted/protected.txt: globs relative to game/ (`**` crosses folders, a line `!glob`
   takes files back out). A render script saves them before it writes anything (`save`) and puts them back byte for
   byte when it ends, also on failure (`restore`): whatever the render produced for them, and files it deleted.
   To let a render replace one of them, take it off the list on purpose (the painted version is then lost).

2. Stamps — art_src/render_stamps.json: per render job (script + scene) the SHA-256 of its source files. `--if-stale`
   renders a job only when the hash of its sources differs from the stamp (mtimes play no part: a fresh checkout
   has arbitrary ones); a complete successful render writes the stamp. A job without a stamp is stale.

  render_guard.py stale <job> <src>…        exit 0 — stale (render it), 1 — up to date
  render_guard.py stamp <job> <src>…        record the sources' hash for the job
  render_guard.py save <dir>                copy the protected files into dir (with a list of the missing ones)
  render_guard.py restore <dir>             put them back; prints what was restored («painted kept»)
  render_guard.py list                      the protected files that exist now
"""
from __future__ import annotations

import fnmatch
import hashlib
import json
import shutil
import sys
from pathlib import Path

GAME = Path(__file__).resolve().parent.parent
MANIFEST = GAME / "art_src" / "painted" / "protected.txt"
STAMPS = GAME / "art_src" / "render_stamps.json"


def rules(manifest: Path = MANIFEST) -> list[tuple[bool, str]]:
    out = []
    if not manifest.exists():
        return out
    for line in manifest.read_text(encoding="utf-8").splitlines():
        line = line.split("#", 1)[0].strip()
        if line:
            out.append((not line.startswith("!"), line.lstrip("!").strip()))
    return out


def _match(rel: str, pat: str) -> bool:
    if "**" in pat:
        head = pat.split("**", 1)[0]
        return rel.startswith(head) and fnmatch.fnmatch(rel, pat.replace("**", "*"))
    return fnmatch.fnmatch(rel, pat) and rel.count("/") == pat.count("/")


def is_protected(rel: str, rl: list[tuple[bool, str]] | None = None) -> bool:
    keep = False
    for inc, pat in (rules() if rl is None else rl):
        if _match(rel, pat):
            keep = inc
    return keep


def protected_files(root: Path = GAME, rl: list[tuple[bool, str]] | None = None) -> list[str]:
    rl = rules() if rl is None else rl
    tops = {pat.split("/", 1)[0] for inc, pat in rl if inc}
    out = []
    for top in sorted(tops):
        base = root / top
        if not base.exists():
            continue
        for p in base.rglob("*"):
            if p.is_file() and "__pycache__" not in p.parts:
                rel = p.relative_to(root).as_posix()
                if is_protected(rel, rl):
                    out.append(rel)
    return sorted(out)


def save(dst: Path, root: Path = GAME, rl=None) -> int:
    files = protected_files(root, rl)
    for rel in files:
        t = dst / "files" / rel
        t.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(root / rel, t)
    (dst / "list.json").write_text(json.dumps(files), encoding="utf-8")
    return len(files)


def restore(src: Path, root: Path = GAME) -> list[str]:
    """Put every saved file back as it was; returns those that the render had changed or deleted."""
    lf = src / "list.json"
    if not lf.exists():
        return []
    back = []
    for rel in json.loads(lf.read_text(encoding="utf-8")):
        s, d = src / "files" / rel, root / rel
        if not d.exists() or d.read_bytes() != s.read_bytes():
            d.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(s, d)
            back.append(rel)
    return back


def digest(srcs: list[str]) -> str:
    h = hashlib.sha256()
    for s in sorted(srcs):
        p = Path(s).resolve()
        rel = p.relative_to(GAME).as_posix() if p.is_relative_to(GAME) else p.as_posix()
        h.update(rel.encode() + b"\0")
        h.update(p.read_bytes() if p.exists() else b"<missing>")
        h.update(b"\0")
    return h.hexdigest()


def load_stamps(path: Path = STAMPS) -> dict:
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def is_stale(job: str, srcs: list[str], path: Path = STAMPS) -> bool:
    return load_stamps(path).get(job) != digest(srcs)


def stamp(job: str, srcs: list[str], path: Path = STAMPS) -> None:
    st = load_stamps(path)
    st[job] = digest(srcs)
    path.write_text(json.dumps(dict(sorted(st.items())), indent=1) + "\n", encoding="utf-8")


def main(argv: list[str]) -> int:
    if not argv:
        print(__doc__)
        return 2
    cmd, rest = argv[0], argv[1:]
    if cmd == "stale":
        return 0 if is_stale(rest[0], rest[1:]) else 1
    if cmd == "stamp":
        stamp(rest[0], rest[1:])
        return 0
    if cmd == "save":
        n = save(Path(rest[0]))
        print(f"render guard: {n} painted / protected files saved")
        return 0
    if cmd == "restore":
        back = restore(Path(rest[0]))
        for rel in back:
            print(f"painted kept: {rel} (the render's version thrown away)")
        print(f"render guard: {len(back)} protected file(s) put back")
        return 0
    if cmd == "list":
        print("\n".join(protected_files()))
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
