class_name Zone5Puzzles
extends RefCounted
## Checks of the zone-5 puzzles (slice-05-spec v0.3, 6.x) on values; the same rules as the solvers of
## tools/zone5_data.py (data_build proves the answers unique and derivable). Every check returns
## {ok: bool, rule: String, params: {}} — rule is the feedback rule of the node (progression.yaml feedback_rules.when):
##   wrong_disc / wrong_wheel / wrong_plug / wrong_ring / wrong_slab (easy: params.index — the first wrong one),
##   wrong_item, wrong_figure_tarn / wrong_figure_weld / wrong_mark. Pure functions — tests/test_zone5.gd.

const SIGNS := ["owl", "key", "gear", "moon", "feather", "pendulum", "star", "wave"]
const STRIP_AGAIN := 11
const STRIP_END := 12
const SIDES := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
const STATUES := ["N", "E", "S", "W"]


static func _ok() -> Dictionary:
	return {"ok": true, "rule": "", "params": {}}


static func _bad(rule: String, params: Dictionary = {}) -> Dictionary:
	return {"ok": false, "rule": rule, "params": params}


## A row of discs / wheels against the answer: easy («each») names the first wrong one, the others only say «no».
static func _row(answer: Array, got: Array, check: String, rule: String) -> Dictionary:
	for i in answer.size():
		if i >= got.size() or str(got[i]) != str(answer[i]):
			return _bad(rule, {"index": i} if check == "each" else {})
	return _ok() if got.size() == answer.size() else _bad(rule)


# ------------------------------------------------------------ WORK-01 (6.1): the four discs of the workshop door

## The door's code: PZ-LIB-02 payload (values code_from — the through key, never a copy).
static func work01_code(data: GameData, level: String) -> Array:
	var src := str(data.values("PZ-WORK-01", level).get("code_from", ""))
	var parts := src.split(".")
	if parts.size() != 2:
		return []
	return Array(data.values(parts[0], level).get(parts[1], []))


static func work01_check(data: GameData, level: String, discs: Array) -> Dictionary:
	var v := data.values("PZ-WORK-01", level)
	return _row(work01_code(data, level), discs, str(v.get("check", "end")), "wrong_disc")


# ------------------------------------------------------------ WORK-02 (6.2): the clock key on the shaft

static func work02_check(v: Dictionary, item: String) -> Dictionary:
	return _ok() if item == str(v.get("item", "IT-CLOCK-KEY")) else _bad("wrong_item")


# ------------------------------------------------------------ WORK-06 (6.4): the poker in the vice

static func work06_check(v: Dictionary, item: String) -> Dictionary:
	return _ok() if item == str(v.get("item", "IT-POKER")) else _bad("wrong_item")


# ------------------------------------------------------------ WORK-03 (6.3): the cipher machine

## Tarn's cipher on the printed strip: 1–7 a sign's number, 11 «again», 12 «end» → the numbers.
static func work03_numbers(strip: Array) -> Array:
	var out: Array = []
	for x in strip:
		var n := int(x)
		if n == STRIP_END:
			break
		if n == STRIP_AGAIN:
			if not out.is_empty():
				out.append(out[-1])
		elif n >= 1 and n <= 7:
			out.append(n)
	return out


## The numbers → signs by the table of signs (signs.yaml numbers).
static func work03_signs(data: GameData, strip: Array) -> Array:
	var by_n := {}
	for s in data.raw.get("signs", {}).values():
		by_n[int(s.get("number", 0))] = str(s.get("id", ""))
	return work03_numbers(strip).map(func(n: Variant) -> String: return str(by_n.get(int(n), "")))


static func work03_check(v: Dictionary, wheels: Array) -> Dictionary:
	return _row(Array(v.get("answer", [])), wheels, str(v.get("check", "end")), "wrong_wheel")


# ------------------------------------------------------------ signs → sides

## Side index (0 N … 7 NW) of a sign by signs.yaml; -1 for a master's mark (no side).
static func side_of(data: GameData, sign: String) -> int:
	var s: Dictionary = data.raw.get("signs", {}).get(sign, {})
	return SIDES.find(str(s.get("side", "")))


# ------------------------------------------------------------ MAZE-02 (6.5): the guardian statues

## Where every statue must look: the side of its pedestal's sign. {"N": 3, "E": 4, …}
static func maze02_targets(data: GameData, v: Dictionary) -> Dictionary:
	var out := {}
	var ped: Array = v.get("pedestals", [])
	for i in mini(ped.size(), STATUES.size()):
		out[STATUES[i]] = side_of(data, str(ped[i]))
	return out


static func maze02_start(v: Dictionary) -> Dictionary:
	var out := {}
	var st: Dictionary = v.get("start", {})
	for k in STATUES:
		out[k] = int(st.get(k, 0))
	return out


## One turn of a statue by step (+1 clockwise, −1 back, 45° each); its neighbour along the links turns with it
## (the neighbour only — spec 6.5).
static func maze02_turn(v: Dictionary, pos: Dictionary, statue: String, step: int) -> Dictionary:
	var out := pos.duplicate()
	out[statue] = posmod(int(out.get(statue, 0)) + step, 8)
	for l in v.get("links", []):
		if str(l[0]) == statue:
			out[str(l[1])] = posmod(int(out.get(str(l[1]), 0)) + step, 8)
	return out


static func maze02_done(data: GameData, v: Dictionary, pos: Dictionary) -> bool:
	var t := maze02_targets(data, v)
	for k in STATUES:
		if int(pos.get(k, -1)) != int(t.get(k, -2)):
			return false
	return true


## Easy: the medallions that are warm (the statue looks right).
static func maze02_warm(data: GameData, v: Dictionary, pos: Dictionary) -> Array:
	if not bool(v.get("warm_medallion", false)):
		return []
	var t := maze02_targets(data, v)
	return STATUES.filter(func(k: String) -> bool: return int(pos.get(k, -1)) == int(t.get(k, -2)))


# ------------------------------------------------------------ MAZE-03 (6.6): the sundial

## The plugs sitting from the start, fixed (values plugs_seated, v0.4 — easy) — {hole index: sign}.
static func maze03_seated(data: GameData, v: Dictionary) -> Dictionary:
	var out := {}
	for s in v.get("plugs_seated", []):
		out[side_of(data, str(s))] = str(s)
	return out


## The drawer of the level: the plugs to place + the decoys (hard).
static func maze03_drawer(v: Dictionary) -> Array:
	return Array(v.get("plugs_to_place", [])) + Array(v.get("decoys", []))


## One plug in one hole — easy («each»): the right one seats with a click.
static func maze03_plug_ok(data: GameData, sign: String, hole: int) -> bool:
	return side_of(data, sign) == hole


## board: {hole index: sign} (the seated ones included). «Закрепить»: every hole holds the sign of its side.
static func maze03_check(data: GameData, v: Dictionary, board: Dictionary) -> Dictionary:
	for h in 8:
		var s := str(board.get(h, ""))
		if s == "" or side_of(data, s) != h:
			return _bad("wrong_plug", {"index": h} if str(v.get("check_plugs", "end")) == "each" else {})
	return _ok()


## The signs under the shadow once the lid is open: [inner, middle, outer] — the code of the chapel lock.
static func maze03_code(data: GameData, v: Dictionary) -> Array:
	var s := SIDES.find(str(v.get("shadow", "NW")))
	var r: Dictionary = v.get("rings", {})
	var outer := ""
	for x in SIGNS:
		if side_of(data, x) == s:
			outer = x
	return [str(Array(r.get("inner", []))[s]), str(Array(r.get("middle", []))[s]), outer]


# ------------------------------------------------------------ CHAP-01 (6.7): the chapel lock

static func chap01_code(data: GameData, level: String) -> Array:
	var src := str(data.values("PZ-CHAP-01", level).get("code_from", ""))
	var parts := src.split(".")
	if parts.size() != 2:
		return []
	return Array(data.values(parts[0], level).get(parts[1], []))


## The signs under the line when the lock is first shown, [inner, middle, outer] (values start, v0.4 — never the code).
static func chap01_start(data: GameData, level: String) -> Array:
	return Array(data.values("PZ-CHAP-01", level).get("start", []))


## rings: the signs under the engraved line, [inner, middle, outer].
static func chap01_check(data: GameData, level: String, rings: Array) -> Dictionary:
	var v := data.values("PZ-CHAP-01", level)
	return _row(chap01_code(data, level), rings, str(v.get("check", "end")), "wrong_ring")


# ------------------------------------------------------------ CHAP-03 (6.9): the floor slabs

static func chap03_check(v: Dictionary, pressed: Array) -> Dictionary:
	return _row(Array(v.get("answer", [])), pressed, str(v.get("check", "end")), "wrong_slab")


# ------------------------------------------------------------ CHAP-02 (6.8): the mirror and the window

## Every target of the light spot by its mirror cell: {"eye": Vector2i, "s1": Vector2i, …} — the star positions are
## LL-2's own keys (values stars_from: SNAP-HALL-PAINTING star_pos / eye), laid on the level's mirror grid.
static func chap02_cells(data: GameData, level: String) -> Dictionary:
	var v := data.values("PZ-CHAP-02", level)
	var src := data.values(str(v.get("stars_from", "")), level)
	var grid: Array = v.get("mirror_grid", [1, 1])
	var out := {}
	var eye: Array = src.get("eye", [])
	if eye.size() == 2:
		out["eye"] = _cell(eye, grid)
	var stars: Dictionary = src.get("star_pos", {})
	for sid in stars:
		out[str(sid)] = _cell(stars[sid], grid)
	return out


## The sky of the composition (slice-05-spec v0.4 6.8a п. 4): x0, y0, x1, y1 in fractions of the canvas, y down.
## The mirror's grid lies over it — the stars and the owl's eye are all there (tools/zone5_data.py chap02_cell).
const SKY := [0.05, 0.04, 0.95, 0.48]


static func _cell(pos: Array, grid: Array) -> Vector2i:
	var cols := int(grid[0])
	var rows := int(grid[1])
	var x := (float(pos[0]) - SKY[0]) / (SKY[2] - SKY[0])
	var y := (float(pos[1]) - SKY[1]) / (SKY[3] - SKY[1])
	return Vector2i(clampi(int(x * cols), 0, cols - 1), clampi(int(y * rows), 0, rows - 1))


## What the spot lights at mirror cell c: "eye", a star id or "".
static func chap02_target(cells: Dictionary, c: Vector2i) -> String:
	for k in cells:
		if cells[k] == c:
			return str(k)
	return ""


## Done when every star of the line is marked (easy: marked in the line's order).
static func chap02_done(v: Dictionary, marked: Array) -> bool:
	var line: Array = v.get("line", [])
	for s in line:
		if not marked.has(s):
			return false
	if bool(v.get("numbered_marks", false)):
		var along := marked.filter(func(s: Variant) -> bool: return line.has(s))
		return along.slice(0, line.size()) == line
	return true


## The slabs lit along the line, in order (the answer of CHAP-03).
static func chap02_slab_order(v: Dictionary) -> Array:
	var g: Dictionary = v.get("glint", {})
	return Array(v.get("line", [])).map(func(s: Variant) -> String: return str(g.get(s, "")))


# ------------------------------------------------------------ CHAP-04 (6.10): the memorial board

## The lapel-sign options of the level: easy — its four; normal / hard — the 8 signs in a circle and in a square
## (release: shuffled by options_seed).
static func chap04_options(v: Dictionary) -> Array:
	var mo: Variant = v.get("mark_options", "all16")
	if mo is Array:
		return Array(mo)
	var out: Array = []
	for s in SIGNS:
		out.append(s + "_circle")
		out.append(s + "_square")
	if v.has("options_seed"):
		var rng := RandomNumberGenerator.new()
		rng.seed = int(v["options_seed"])
		for i in range(out.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var t: Variant = out[i]
			out[i] = out[j]
			out[j] = t
	return out


## answer: [tarn figure, weld figure, lapel mark] — compared at once («Сравнить»); on easy the first wrong part is named.
static func chap04_check(v: Dictionary, answer: Array) -> Dictionary:
	var want := [str(v.get("tarn", "")), str(v.get("weld", "")), str(v.get("answer_mark", ""))]
	var rules := ["wrong_figure_tarn", "wrong_figure_weld", "wrong_mark"]
	for i in 3:
		if i >= answer.size() or str(answer[i]) != want[i]:
			return _bad(rules[i])
	return _ok()


# ------------------------------------------------------------ answers for tests / smoke

static func solution(data: GameData, pz: String, level: String) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-WORK-01":
			return work01_code(data, level)
		"PZ-WORK-02":
			return str(v.get("item", "IT-CLOCK-KEY"))
		"PZ-WORK-03", "PZ-CHAP-03":
			return Array(v.get("answer", []))
		"PZ-WORK-06":
			return str(v.get("item", "IT-POKER"))
		"PZ-MAZE-02":
			return maze02_targets(data, v)
		"PZ-MAZE-03":
			var board := {}
			for x in SIGNS:
				board[side_of(data, x)] = x
			return board
		"PZ-CHAP-01":
			return chap01_code(data, level)
		"PZ-CHAP-02":
			return Array(v.get("line", []))
		"PZ-CHAP-04":
			return [str(v["tarn"]), str(v["weld"]), str(v["answer_mark"])]
	return null


static func mistake(data: GameData, pz: String, level: String) -> Variant:
	var ans: Variant = solution(data, pz, level)
	match pz:
		"PZ-WORK-01", "PZ-WORK-03", "PZ-CHAP-01", "PZ-CHAP-03":
			var a: Array = Array(ans).duplicate()
			a.reverse()
			return a
		"PZ-WORK-02":
			return "IT-POKER"
		"PZ-WORK-06":
			return "IT-CLOCK-KEY"
		"PZ-MAZE-03":
			var b: Dictionary = Dictionary(ans).duplicate()
			var t: Variant = b[0]
			b[0] = b[4]
			b[4] = t
			return b
		"PZ-CHAP-04":
			return [str(ans[1]), str(ans[0]), str(ans[2])]
	return null
