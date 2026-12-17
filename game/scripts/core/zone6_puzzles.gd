class_name Zone6Puzzles
extends RefCounted
## Checks of the zone-6 puzzles (slice-06-spec v0.3, 6.1–6.5) on values; the same rules as the solvers of
## tools/zone6_data.py (data_build proves the answers unique and derivable). Every check returns
## {ok: bool, rule: String, params: {}} — rule is the feedback rule of the node (progression.yaml feedback_rules.when):
##   wrong_rows (IDA-01; easy: params.row — the first wrong row, normal: params.n — the right rows),
##   wrong_ring / wrong_drawer / wrong_code / wrong_sheets (WORK-05), wrong_sheet (IDA-03); CASE-03 — the board of
##   zone 4 (Zone4Puzzles.case02_*). Pure functions — tests/test_zone6.gd.

const ROTS := [0, 90, 180, 270]
const HALF_VEC := {"E": Vector2i(1, 0), "S": Vector2i(0, 1), "W": Vector2i(-1, 0), "N": Vector2i(0, -1)}


static func _ok() -> Dictionary:
	return {"ok": true, "rule": "", "params": {}}


static func _bad(rule: String, params: Dictionary = {}) -> Dictionary:
	return {"ok": false, "rule": rule, "params": params}


# ------------------------------------------------------------ IDA-01 (6.1): the summary table of the catalogue

static func ida01_rows(v: Dictionary) -> Array:
	return Array(v.get("rows", [])).map(func(x: Variant) -> String: return str(x))


static func ida01_preset(v: Dictionary) -> Array:
	return Array(v.get("preset", [])).map(func(x: Variant) -> String: return str(x))


## The table at the start: the preset rows (easy) filled from the answer, the others empty.
static func ida01_start(v: Dictionary) -> Dictionary:
	var t := {}
	var ans: Dictionary = v.get("answer", {})
	for r in ida01_rows(v):
		if ida01_preset(v).has(r):
			var a: Dictionary = ans.get(r, {})
			t[r] = {"year": int(a.get("year", 0)), "mech": str(a.get("mech", "")), "drawer": _cell(a.get("drawer", []))}
		else:
			t[r] = {"year": 0, "mech": "", "drawer": []}
	return t


static func _cell(x: Variant) -> Array:
	var a := Array(x) if x is Array else []
	return [int(a[0]), int(a[1])] if a.size() == 2 else []


static func ida01_full(v: Dictionary, table: Dictionary) -> bool:
	for r in ida01_rows(v):
		var row: Dictionary = table.get(r, {})
		if int(row.get("year", 0)) == 0 or str(row.get("mech", "")) == "" or Array(row.get("drawer", [])).size() != 2:
			return false
	return true


static func _row_ok(v: Dictionary, table: Dictionary, r: String) -> bool:
	var a: Dictionary = v.get("answer", {}).get(r, {})
	var row: Dictionary = table.get(r, {})
	return int(row.get("year", 0)) == int(a.get("year", -1)) and str(row.get("mech", "")) == str(a.get("mech", "")) \
		and _cell(row.get("drawer", [])) == _cell(a.get("drawer", []))


## «Закрепить» on a full table (values check): row — the first wrong row is lit (easy); count_rows — «Верных строк: N»
## (normal); wrong_only — «Неверно» (hard).
static func ida01_check(v: Dictionary, table: Dictionary) -> Dictionary:
	var right := 0
	var first := ""
	for r in ida01_rows(v):
		if _row_ok(v, table, r):
			right += 1
		elif first == "":
			first = r
	if first == "":
		return _ok()
	match str(v.get("check", "wrong_only")):
		"row":
			return _bad("wrong_rows", {"row": first})
		"count_rows":
			return _bad("wrong_rows", {"n": right})
	return _bad("wrong_rows")


## The strips of a column the level gives (values chips; years / mech / drawers) — the preset rows keep theirs.
static func ida01_chips(v: Dictionary, col: String) -> Array:
	var ch: Dictionary = v.get("chips", {})
	match col:
		"year":
			return Array(ch.get("years", [])).map(func(x: Variant) -> int: return int(x))
		"mech":
			return Array(ch.get("mech", [])).map(func(x: Variant) -> String: return str(x))
		"drawer":
			return Array(ch.get("drawers", [])).map(func(x: Variant) -> Array: return _cell(x))
	return []


# ------------------------------------------------------------ IDA-02 (6.2): the letters from the catalogue

## The pieces of a level: a0… (letter 1, top-down), b0… (letter 2), d0… (Ida's draft — decoys).
static func ida02_pieces(v: Dictionary) -> Array:
	var half := int(v.get("pieces", 6)) / 2
	var out: Array = []
	for p in ["a", "b"]:
		for i in half:
			out.append("%s%d" % [p, i])
	for i in int(v.get("decoys", 0)):
		out.append("d%d" % i)
	return out


## The pieces in the tray now: those of the cover always, those of the sewing box after it was looked at.
static func ida02_available(v: Dictionary, sewing_seen: bool) -> Array:
	var sew: Array = Array(v.get("sewing", [])).map(func(x: Variant) -> String: return str(x))
	return ida02_pieces(v).filter(func(p: String) -> bool: return sewing_seen or not sew.has(p))


## How each piece lies in the tray (values tray_seed; no rotation on easy): {piece: degrees}.
static func ida02_start_rot(v: Dictionary) -> Dictionary:
	var out := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = int(v.get("tray_seed", 1))
	for p in ida02_pieces(v):
		out[p] = int(ROTS[rng.randi_range(1, 3)]) if bool(v.get("rotation", false)) else 0
	return out


## The magnet: a piece sticks only in its own place (the torn edge), turned upright; a decoy never sticks. The two
## frames are alike (QA r1 М-5: no guessing which frame is «its» one): an empty frame takes either letter and from its
## first piece on belongs to that letter; a letter that already has its frame goes there only.
static func ida02_fits(piece: String, frame: String, slot: int, rot: int, placed: Dictionary = {}) -> bool:
	if piece.begins_with("d") or piece.length() < 2:
		return false
	if int(piece.substr(1)) != slot or posmod(rot, 360) != 0:
		return false
	var letter := piece.substr(0, 1)
	var own := ida02_frame_of(placed, letter)
	if own != "":
		return own == frame
	return ida02_letter_of(placed, frame) == ""


## The letter a frame belongs to now ("" — empty): the letter of a piece placed in it.
static func ida02_letter_of(placed: Dictionary, frame: String) -> String:
	for p in placed:
		if str(placed[p][0]) == frame:
			return str(p).substr(0, 1)
	return ""


## The frame a letter lies in now ("" — none yet).
static func ida02_frame_of(placed: Dictionary, letter: String) -> String:
	for p in placed:
		if str(p).substr(0, 1) == letter:
			return str(placed[p][0])
	return ""


static func ida02_done(v: Dictionary, placed: Dictionary) -> bool:
	for p in ida02_pieces(v):
		if not str(p).begins_with("d") and not placed.has(p):
			return false
	return true


# ------------------------------------------------------------ WORK-05 (6.3): the plan cabinet

## Through keys (10.1): the drawer from IDA-01, the rings from the machine's card (WORK-03).
static func _from(data: GameData, level: String, key: String) -> Variant:
	var parts := str(data.values("PZ-WORK-05", level).get(key, "")).split(".")
	if parts.size() != 2:
		return []
	return data.values(parts[0], level).get(parts[1], [])


static func work05_drawer(data: GameData, level: String) -> Array:
	return _cell(_from(data, level, "drawer_from"))


static func work05_code(data: GameData, level: String) -> Array:
	return Array(_from(data, level, "code_from")).map(func(x: Variant) -> String: return str(x))


static func work05_start(v: Dictionary) -> Array:
	return Array(v.get("rings_start", [])).map(func(x: Variant) -> String: return str(x))


## The lever «Открыть»: easy names the reason (a ring that did not click; the right code in the wrong drawer; both
## wrong), normal / hard only «Не поддаётся».
static func work05_check(data: GameData, level: String, drawer: Array, rings: Array) -> Dictionary:
	var v := data.values("PZ-WORK-05", level)
	var code := work05_code(data, level)
	var bad_ring := -1
	for i in code.size():
		if i >= rings.size() or str(rings[i]) != str(code[i]):
			bad_ring = i
			break
	var drawer_ok := _cell(drawer) == work05_drawer(data, level)
	if bad_ring < 0 and drawer_ok:
		return _ok()
	if str(v.get("check_rings", "end")) == "each":
		if bad_ring >= 0 and drawer_ok:
			return _bad("wrong_ring", {"index": bad_ring + 1})
		if bad_ring < 0:
			return _bad("wrong_drawer" if bool(v.get("wrong_drawer_named", false)) else "wrong_code")
		return _bad("wrong_code")
	return _bad("wrong_code")


## A point of a moving sheet (relative to its cell) under flip (mirror in x) then rotation clockwise (y down).
static func transform(at: Variant, rot: int, flip: bool) -> Vector2i:
	var a := Array(at)
	var x := int(a[0])
	var y := int(a[1])
	if flip:
		x = -x
	for i in posmod(rot / 90, 4):
		var t := x
		x = -y
		y = t
	return Vector2i(x, y)


static func _pos(d: Dictionary) -> Dictionary:
	return {"rot": posmod(int(d.get("rot", 0)), 360), "flip": bool(d.get("flip", false)), "cell": _cell(d.get("cell", [0, 0]))}


## The tracings of the cabinet: both marks (and the wheel) are whole — every half of A meets the opposite half of B.
static func sheets_whole_at(sh: Dictionary, rot: int, flip: bool, cell: Array) -> bool:
	var a := {}
	for p in sh.get("a", []):
		a["%d,%d,%s" % [int(p["at"][0]), int(p["at"][1]), str(p["mark"])]] = str(p["half"])
	var got := {}
	for p in sh.get("b", []):
		var at := transform(p["at"], rot, flip)
		var hv: Vector2i = HALF_VEC[str(p["half"])]
		var t := transform([hv.x, hv.y], rot, flip)
		got["%d,%d,%s" % [at.x + int(cell[0]), at.y + int(cell[1]), str(p["mark"])]] = t
	if got.size() != a.size():
		return false
	for k in a:
		if not got.has(k) or (HALF_VEC[a[k]] as Vector2i) != -(got[k] as Vector2i):
			return false
	return true


## Stage 3 «Скрепить» (normal, hard) / the latch (easy, at the target): wrong_sheets when the marks do not close.
static func work05_sheets_check(sh: Dictionary, pos: Dictionary) -> Dictionary:
	var p := _pos(pos)
	return _ok() if sheets_whole_at(sh, int(p["rot"]), bool(p["flip"]), p["cell"]) else _bad("wrong_sheets")


# ------------------------------------------------------------ IDA-03 (6.4): the fragment on Ida's tracing

## Every line of the sheet lies under the same line of the fragment, and the sheet has the mark.
static func ida03_cover(v: Dictionary, sheet: String, rot: int, flip: bool, cell: Array) -> bool:
	var want: Array = v.get("sheets_markup", {}).get(sheet, [])
	var mark := false
	for p in want:
		mark = mark or str(p["f"]) == "pendulum_square"
	if not mark:
		return false
	var have := {}
	for p in v.get("fragment", []):
		var at := transform(p["at"], rot, flip)
		have["%d,%d,%s" % [at.x + int(cell[0]), at.y + int(cell[1]), str(p["f"])]] = true
	for p in want:
		if not have.has("%d,%d,%s" % [int(p["at"][0]), int(p["at"][1]), str(p["f"])]):
			return false
	return true


static func ida03_check(v: Dictionary, sheet: String, pos: Dictionary) -> Dictionary:
	var p := _pos(pos)
	return _ok() if ida03_cover(v, sheet, int(p["rot"]), bool(p["flip"]), p["cell"]) else _bad("wrong_sheet")


# ------------------------------------------------------------ the answers (tests, smoke)

static func solution(data: GameData, pz: String, level: String, owned: Callable = Callable()) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-IDA-01":
			var t := {}
			for r in ida01_rows(v):
				var a: Dictionary = v["answer"][r]
				t[r] = {"year": int(a["year"]), "mech": str(a["mech"]), "drawer": _cell(a["drawer"])}
			return t
		"PZ-IDA-02":
			var placed := {}
			for p in ida02_pieces(v):
				if not str(p).begins_with("d"):
					placed[p] = [str(p).substr(0, 1), int(str(p).substr(1))]
			return {"placed": placed}
		"PZ-WORK-05":
			return {"drawer": work05_drawer(data, level), "rings": work05_code(data, level),
				"sheets": _pos(v.get("sheets", {}).get("target", {}))}
		"PZ-IDA-03":
			return {"sheet": str(v.get("correct", "")), "pos": _pos(v.get("target", {}))}
		"PZ-CASE-03":
			return _case03(data, level, owned)
	return null


static func _case03(data: GameData, level: String, owned: Callable) -> Dictionary:
	var v := data.values("PZ-CASE-03", level)
	var own := owned if owned.is_valid() else func(_s: String) -> bool: return true
	var pool := Zone4Puzzles.case02_pool(v, level, own)
	var out := {}
	for row in Zone4Puzzles.case02_blanks(v, own):
		out[row[1]] = Zone4Puzzles.case02_answer(row[2], level, pool)
	return out


## A wrong answer of the same form (smoke: the first try is a mistake); the letters have none (the magnet).
static func mistake(data: GameData, pz: String, level: String, owned: Callable = Callable()) -> Variant:
	var ans: Variant = solution(data, pz, level, owned)
	match pz:
		"PZ-IDA-01":
			var t: Dictionary = Dictionary(ans).duplicate(true)
			var v := data.values(pz, level)
			var free: Array = ida01_rows(v).filter(func(r: String) -> bool: return not ida01_preset(v).has(r))
			var y0: int = t[free[0]]["year"]
			t[free[0]]["year"] = t[free[1]]["year"]
			t[free[1]]["year"] = y0
			return t
		"PZ-WORK-05":
			var m: Dictionary = Dictionary(ans).duplicate(true)
			var r: Array = Array(m["rings"]).duplicate()
			r.reverse()
			m["rings"] = r
			var s: Dictionary = m["sheets"]
			s["rot"] = posmod(int(s["rot"]) + 90, 360)
			return m
		"PZ-IDA-03":
			var v3 := data.values(pz, level)
			var p: Dictionary = Dictionary(ans["pos"]).duplicate(true)
			p["rot"] = posmod(int(p["rot"]) + 180, 360)
			return {"sheet": str(v3.get("correct", "")), "pos": p}
		"PZ-CASE-03":
			var b: Dictionary = Dictionary(ans).duplicate()
			var t2: Variant = b.get("mark_a", "")
			b["mark_a"] = b.get("mark_b", "")
			b["mark_b"] = t2
			return b
	return null
