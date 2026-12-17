#!/usr/bin/env python3
"""Guard of the render scripts (tools/render_*.sh): painted art is never overwritten, and «stale» means the script's
own sources changed — not that some file in art_src got a newer mtime.

Two things (QA: build_apk.sh, whose render_*.sh --if-stale re-rendered the blockout over painted close-ups, layers,
sprites, effect masks and the grounds map, and deleted the hand-made gate_wallclock_* layers):

1. Protected files — art_src/painted/protected.txt: globs relative to game/ (`**` crosses folders, a line `!glob`
   takes files back out). A render script saves them before it writes anything (`save`) and puts them back byte for
   byte when it ends, also on failure (`restore`): whatever the render produced for them, and files it deleted.
   To let a render replace one of them, take it off the list on purpose (the painted version is then lost).
   `frozen <glob>` — protected, and the set is fixed: files the render adds there are removed again (their data
   file is protected too, so they would be orphans); a file of the set taken out by `!glob` may be added (zone 6:
   blockout figures in the frozen people set). `keyed <yaml> <asset with {}>` — a generated YAML keyed by asset
   (cu_zones.yaml: close-up → touch zones): the entries of protected assets are put back, the others stay new.
   `keyed <yaml> <asset with {}> <list>.<field>` — the same for a YAML whose entries are a list under <list>, keyed
   by <field> of each entry (people_sprites.yaml: sprites.image).

2. Stamps — art_src/render_stamps.json: per render job (script + scene) the SHA-256 of its source files. `--if-stale`
   renders a job only when the hash of its sources differs from the stamp (mtimes play no part: a fresh checkout
   has arbitrary ones); a complete successful render writes the stamp. A job without a stamp is stale.

  render_guard.py stale <job> <src>…        exit 0 — stale (render it), 1 — up to date
  render_guard.py stamp <job> <src>…        record the sources' hash for the job
  render_guard.py save <dir>                copy the protected files into dir (with a list of the missing ones)
  render_guard.py restore <dir>             put them back; prints what was restored («painted kept»)
  render_guard.py list                      the protected files that exist now
  render_guard.py protected <rel>…          exit 0 if all of them are protected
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


def _lines(manifest: Path):
    if manifest.exists():
        for line in manifest.read_text(encoding="utf-8").splitlines():
            line = line.split("#", 1)[0].strip()
            if line:
                yield line


def rules(manifest: Path = MANIFEST) -> list[tuple[bool, str]]:
    out = []
    for line in _lines(manifest):
        if line.startswith("keyed "):
            continue
        if line.startswith("frozen "):
            line = line[7:].strip()
        out.append((not line.startswith("!"), line.lstrip("!").strip()))
    return out


def frozen(manifest: Path = MANIFEST) -> list[str]:
    return [line[7:].strip() for line in _lines(manifest) if line.startswith("frozen ")]


def keyed(manifest: Path = MANIFEST) -> list[tuple[str, str, str]]:
    """(yaml, asset with {}, "<list>.<field>" or "" for a YAML keyed by asset at the top)."""
    out = []
    for line in _lines(manifest):
        if line.startswith("keyed "):
            w = line.split()
            out.append((w[1], w[2], w[3] if len(w) > 3 else ""))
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


def save(dst: Path, root: Path = GAME, rl=None, manifest: Path = MANIFEST) -> int:
    files = protected_files(root, rl)
    for y, _, _ in keyed(manifest):
        if (root / y).exists():
            t = dst / "keyed" / y
            t.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(root / y, t)
    for rel in files:
        t = dst / "files" / rel
        t.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(root / rel, t)
    (dst / "list.json").write_text(json.dumps(files), encoding="utf-8")
    return len(files)


def restore(src: Path, root: Path = GAME, manifest: Path = MANIFEST) -> list[str]:
    """Put every saved file back as it was, drop what the render added in frozen sets, merge keyed YAMLs; returns
    what changed back."""
    lf = src / "list.json"
    if not lf.exists():
        return []
    saved = json.loads(lf.read_text(encoding="utf-8"))
    back = []
    for rel in saved:
        s, d = src / "files" / rel, root / rel
        if not d.exists() or d.read_bytes() != s.read_bytes():
            d.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(s, d)
            back.append(rel)
    known = set(saved)
    rl = rules(manifest)
    for pat in frozen(manifest):
        base = root / pat.split("*", 1)[0].rsplit("/", 1)[0]
        if base.exists():
            for p in base.rglob("*"):
                rel = p.relative_to(root).as_posix()
                if p.is_file() and _match(rel, pat) and rel not in known and is_protected(rel, rl):
                    p.unlink()
                    back.append(rel + " (added by the render, removed)")
    for y, asset, lst in keyed(manifest):
        if _merge_keyed(src / "keyed" / y, root / y, asset, root, rl, lst):
            back.append(y + " (entries of protected assets)")
    return back


def _merge_keyed(old_p: Path, new_p: Path, asset: str, root: Path, rl=None, lst: str = "") -> bool:
    import yaml
    if not old_p.exists() or not new_p.exists():
        return False
    old_t, new_t = old_p.read_text(encoding="utf-8"), new_p.read_text(encoding="utf-8")
    if old_t == new_t:
        return False
    old, new = yaml.safe_load(old_t) or {}, yaml.safe_load(new_t) or {}
    rl = rules() if rl is None else rl
    if lst:
        return _merge_keyed_list(old, new, old_t, new_t, new_p, asset, root, rl, lst)
    merged = dict(new)
    for k, v in old.items():
        a = asset.replace("{}", str(k))
        if (root / a).exists() and is_protected(a, rl):
            merged[k] = v
    if merged == old:                       # only protected entries differed: the file as it was, byte for byte
        new_p.write_text(old_t, encoding="utf-8")
        return True
    if merged == new:
        return False
    if list(new) == sorted(new):
        merged = dict(sorted(merged.items()))
    head = "".join(l for l in new_t.splitlines(keepends=True) if l.startswith("#"))
    new_p.write_text(head + yaml.safe_dump(merged, allow_unicode=True, sort_keys=False, width=140,
                                           default_flow_style=None), encoding="utf-8")
    return True


def _merge_keyed_list(old: dict, new: dict, old_t: str, new_t: str, new_p: Path, asset: str, root: Path, rl,
                      lst: str) -> bool:
    """keyed «<list>.<field>»: an entry whose asset is protected keeps its old value (and stays even if the render
    dropped it); a new entry whose asset is protected (a frozen set: the render's file is removed again) is dropped;
    the others take the render's. The render's order, old protected ones it lost at the end."""
    import yaml
    key, field = lst.split(".", 1)

    def prot(e) -> bool:
        return is_protected(asset.replace("{}", str(e.get(field))), rl)
    olds = {str(e.get(field)): e for e in (old.get(key) or [])}
    merged, seen = [], set()
    for e in new.get(key) or []:
        k = str(e.get(field))
        seen.add(k)
        if not prot(e):
            merged.append(e)
        elif k in olds:
            merged.append(olds[k])
    merged += [e for k, e in olds.items() if k not in seen and prot(e)]
    out = dict(new)
    out[key] = merged
    if out == old:                          # only protected entries differed: the file as it was, byte for byte
        new_p.write_text(old_t, encoding="utf-8")
        return True
    if out == new:
        return False
    head = "".join(l for l in new_t.splitlines(keepends=True) if l.startswith("#"))
    new_p.write_text(head + yaml.safe_dump(out, allow_unicode=True, sort_keys=False, width=160), encoding="utf-8")
    return True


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
    if cmd == "protected":                  # exit 0 if every given file (relative to game/) is protected
        return 0 if rest and all(is_protected(r) for r in rest) else 1
    if cmd == "list":
        print("\n".join(protected_files()))
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
