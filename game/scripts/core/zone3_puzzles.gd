class_name Zone3Puzzles
extends RefCounted
## Checks of the zone-3 puzzles (slice-03-spec 6.1–6.10) on values; the same rules as the solvers of
## tools/zone3_data.py (data_build proves the answers unique). Every check returns {ok: bool, rule: String, params: {}}
## — rule is the feedback rule of progression.yaml (feedback_rules.when). solution() gives the answer in the input form
## of Zone3PuzzleScreen (tests, smoke). Pure functions — tests/test_zone3.gd.

const SIGNS := ["owl", "key", "gear", "moon", "feather", "pendulum", "star", "wave"]


static func _ok() -> Dictionary:
	return {"ok": true, "rule": "", "params": {}}


static func _bad(rule: String, params: Dictionary = {}) -> Dictionary:
	return {"ok": false, "rule": rule, "params": params}


static func _ints(a: Variant) -> Array:
	return Array(a).map(func(x: Variant) -> int: return int(x))


# ------------------------------------------------------------ LIB-04 (6.1): the dial cipher → the label of the book

## Tarn's one-hand cipher: 1–9 the digit, 10 → 0, 11 → repeat the previous digit, 12 → the end of the number.
static func lib04_decode(card_back: Array) -> String:
	var nums: Array = []
	for grp in card_back:
		var digits := ""
		for h in grp:
			var x := int(h)
			if x >= 1 and x <= 9:
				digits += str(x)
			elif x == 10:
				digits += "0"
			elif x == 11 and digits != "":
				digits += digits[digits.length() - 1]
			elif x == 12:
				break
		nums.append(int(digits))
	var parts: Array = []
	for i in nums.size():
		parts.append("%02d" % nums[i] if i == 2 else str(nums[i]))
	return ".".join(parts)


static func label_parts(label: String) -> Array:
	return Array(label.split(".")).map(func(x: String) -> int: return int(x))


static func lib04_check(v: Dictionary, case_no: int, shelf: int, book: int) -> Dictionary:
	var ans := label_parts(str(v.get("answer", "")))
	var got := [case_no, shelf, book]
	if got == ans:
		return _ok()
	var part := "lib.part.book"
	if case_no != ans[0]:
		part = "lib.part.case"
	elif shelf != ans[1]:
		part = "lib.part.shelf"
	return _bad("book", {"part_key": part})


# ------------------------------------------------------------ LIB-01 (6.2): the gap on the shelf + the loan book

static func lib01_missing(v: Dictionary) -> Array:
	var out: Array = []
	for n in v.get("absent", []):
		if not Array(v.get("placeholders", [])).has(n) and not Array(v.get("on_desk", [])).has(n):
			out.append(str(n))
	return out


static func lib01_entry(v: Dictionary, id: String) -> Dictionary:
	for e in v.get("loan_entries", []):
		if str(e.get("id", "")) == id:
			return e
	return {}


## number — two digits «09»; entry — the id of a row of the loan book.
static func lib01_check(v: Dictionary, number: String, entry: String) -> Dictionary:
	var ans: Dictionary = v.get("answer", {})
	var n := int(number)
	if n < 1 or n > int(v.get("books", 22)):
		return _bad("out_of_section")
	var num := "%02d" % n
	if not Array(v.get("absent", [])).has(num):
		return _bad("on_shelf")
	var e := lib01_entry(v, entry)
	if num == str(ans.get("number", "")) and entry == str(ans.get("entry", "")):
		return _ok()
	if not e.is_empty() and bool(e.get("returned", false)):
		return _bad("returned_row")
	return _bad("batch")


# ------------------------------------------------------------ LIB-02 (6.3): the stencil on the chronicle spines

## The five cells under the card (top — 1-based cell of the top slot); flipped: the slots go the other way.
static func lib02_window(cells: Array, top: int, face: String) -> Array:
	var win: Array = []
	for i in 5:
		var k := top - 1 + i
		if k < 0 or k >= cells.size():
			return []
		win.append(str(cells[k]))
	if face == "back":
		win.reverse()
	return win


## spine and top 1-based; face front / back. The dot slot (the first of the window) must show the Owl, the other four
## signs (no rosette); the right side is the front (Tarn's mark towards Clara).
static func lib02_check(v: Dictionary, spine: int, top: int, face: String) -> Dictionary:
	var spines: Array = v.get("spines", [])
	if spine < 1 or spine > spines.size():
		return _bad("owl_slot")
	var win := lib02_window(spines[spine - 1], top, face)
	if win.is_empty() or win[0] != "owl":
		return _bad("owl_slot")
	for c in win.slice(1):
		if not SIGNS.has(c) or c == "owl":
			return _bad("rosettes")
	if face != "front":
		return _bad("flipped")
	var ans: Dictionary = v.get("answer", {})
	if spine == int(ans.get("spine", 0)) and top == int(ans.get("cell", 0)):
		return _ok()
	return _bad("rosettes")


## The four signs under the Owl of the right position (the code of the workshop door).
static func lib02_payload(v: Dictionary) -> Array:
	var ans: Dictionary = v.get("answer", {})
	var cells: Array = v.get("spines", [])[int(ans.get("spine", 1)) - 1]
	return cells.slice(int(ans.get("cell", 1)), int(ans.get("cell", 1)) + 4)


# ------------------------------------------------------------ GAL-01 (6.4): the nameplates under the portraits

## Plaques in the box of a level: [id] (ancestors not fixed in place + decoys).
static func gal01_tray(v: Dictionary) -> Array:
	var fixed: Array = []
	var anc: Dictionary = v.get("ancestors", {})
	for f in v.get("in_place", []):
		for a in anc:
			if str(anc[a].get("portrait", "")) == str(f):
				fixed.append(a)
	var out: Array = []
	for a in anc:
		if not fixed.has(a):
			out.append(str(a))
	for d in v.get("decoy_plaques", []):
		out.append(str(d.get("id", "")))
	out.sort()
	return out


static func gal01_plaque(v: Dictionary, id: String) -> Dictionary:
	var anc: Dictionary = v.get("ancestors", {})
	if anc.has(id):
		return anc[id]
	for d in v.get("decoy_plaques", []):
		if str(d.get("id", "")) == id:
			return d
	return {}


## The right plaque of a frame.
static func gal01_answer(v: Dictionary, frame: String) -> String:
	var anc: Dictionary = v.get("ancestors", {})
	for a in anc:
		if str(anc[a].get("portrait", "")) == frame:
			return str(a)
	return ""


## Why a plaque does not belong to a frame: sex (the face), dates (the canvas date outside the life or the age band),
## pair (a couple split); "" when it fits.
static func gal01_fit(v: Dictionary, frame: String, plaque: String) -> String:
	if gal01_answer(v, frame) == plaque:
		return ""
	var p := gal01_plaque(v, plaque)
	var fr: Dictionary = v.get("frames", {}).get(frame, {})
	if p.is_empty() or str(p.get("sex", "")) != str(fr.get("sex", "")):
		return "sex"
	var date := int(fr.get("date", 0))
	if date < int(p.get("born", 0)) or date > int(p.get("died", 0)):
		return "dates"
	return "pair"


## placement — {frame: plaque} of the frames that are not fixed in place. Returns also wrong: [frames].
static func gal01_check(v: Dictionary, placement: Dictionary) -> Dictionary:
	var wrong: Array = []
	var rule := ""
	var frames: Array = v.get("frames", {}).keys()
	frames.sort()
	for f in frames:
		if Array(v.get("in_place", [])).has(f):
			continue
		var r := gal01_fit(v, f, str(placement.get(f, "")))
		if r != "":
			wrong.append(f)
			if rule == "":
				rule = r
	if wrong.is_empty():
		return _ok()
	var out := _bad(rule)
	out["wrong"] = wrong
	return out


# ------------------------------------------------------------ LIB-03 (6.5): the volumes, eldest first

## 1-based positions of the ancestors' volumes by the year of birth (decoys D* are left).
static func lib03_order(v: Dictionary, ancestors: Dictionary) -> Array:
	var real: Array = []
	var vols: Array = v.get("volumes", [])
	for i in vols.size():
		if ancestors.has(vols[i]):
			real.append([int(ancestors[vols[i]].get("born", 0)), i + 1])
	real.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return real.map(func(x: Array) -> int: return x[1])


## seq — the 1-based positions pulled so far. Easy checks each volume (prefix), normal / hard the whole series.
static func lib03_check(v: Dictionary, seq: Array, partial: bool = false) -> Dictionary:
	var ans := _ints(v.get("answer", []))
	var got := _ints(seq)
	if partial:
		return _ok() if got == ans.slice(0, got.size()) else _bad("order")
	return _ok() if got == ans else _bad("order")


# ------------------------------------------------------------ BIL-01 (6.6): the score that is not a score

static func bil01_pocketed(v: Dictionary) -> int:
	if v.has("pocketed"):
		return int(v["pocketed"])
	var s := 0
	for b in v.get("balls_on_cloth", []):
		s += int(b)
	return 120 - s


## The strings of the game (0-based, top to bottom).
static func bil01_game(v: Dictionary) -> Array:
	var rails := _ints(v.get("rails", []))
	var out: Array = []
	for g in _ints(v.get("game_rails", [])):
		out.append(rails.find(g))
	out.sort()
	return out


static func bil01_check(v: Dictionary, pocketed: int, picked: Array) -> Dictionary:
	if pocketed != bil01_pocketed(v):
		return _bad("pocketed")
	var p := _ints(picked)
	p.sort()
	return _ok() if p == bil01_game(v) else _bad("rails")


# ------------------------------------------------------------ STUDY-04 (6.7): the safe

## steps — [[dir "R"/"L", number]] in order; the code is the record of BIL-01, the arrows of the plate by level.
static func study04_check(v: Dictionary, code: Array, steps: Array) -> Dictionary:
	var arrows: Array = v.get("arrows", [])
	var nums: Array = steps.map(func(s: Array) -> int: return int(s[1]))
	var dirs: Array = steps.map(func(s: Array) -> String: return str(s[0]))
	if nums != _ints(code):
		return _bad("order")
	if dirs != arrows:
		return _bad("direction")
	return _ok()


# ------------------------------------------------------------ JUL-01 (6.8): the violin case

## Bars in the order played (repeat ‖: … :‖; hard — the voltas).
static func jul01_unroll(v: Dictionary) -> Array:
	var n := int(v.get("bars", 0))
	var rep := _ints(v.get("repeat", [1, 1]))
	var a: int = rep[0]
	var b: int = rep[1]
	var voltas: Dictionary = v.get("voltas", {})
	var out: Array = []
	if voltas.is_empty():
		for i in range(1, b + 1):
			out.append(i)
		for i in range(a, b + 1):
			out.append(i)
		for i in range(b + 1, n + 1):
			out.append(i)
		return out
	var v1 := int(voltas.get("1", voltas.get(1, 0)))
	var v2 := int(voltas.get("2", voltas.get(2, 0)))
	for i in range(1, v1 + 1):
		out.append(i)
	for i in range(a, v1):
		out.append(i)
	out.append(v2)
	for i in range(v2 + 1, n + 1):
		out.append(i)
	return out


static func jul01_code(v: Dictionary, unroll: bool = true) -> String:
	var spades := _ints(v.get("spades", []))
	var order: Array = jul01_unroll(v) if unroll else range(1, int(v.get("bars", 0)) + 1)
	var s := ""
	for x in order:
		if spades.has(int(x)):
			s += str(int(x) % 10)
	return s


static func jul01_check(v: Dictionary, code: String) -> Dictionary:
	if code == str(v.get("code", jul01_code(v))):
		return _ok()
	if code.begins_with(jul01_code(v, false)):
		return _bad("no_repeat")
	return _bad("code")


# ------------------------------------------------------------ BIL-02 (6.9): the cue rack

## The two numbers opposite the sockets of a ring turned by r.
static func bil02_at(ring: Array, slots: Array, r: int) -> Array:
	var n := ring.size()
	return slots.map(func(s: Variant) -> int: return int(ring[(int(s) + r) % n]))


static func bil02_rotation(ring: Array, slots: Array, want: Array) -> int:
	var w := _ints(want)
	w.sort()
	for r in ring.size():
		var got := bil02_at(ring, slots, r)
		got.sort()
		if got == w:
			return r
	return -1


static func bil02_check(v: Dictionary, rotations: Array) -> Dictionary:
	var rings: Array = v.get("rings", [])
	var ans: Array = v.get("answer", [])
	for i in rings.size():
		var got := bil02_at(rings[i], v.get("slots", [0, 7]), int(rotations[i]) if i < rotations.size() else 0)
		got.sort()
		var w := _ints(ans[i])
		w.sort()
		if got != w:
			return _bad("ball")
	return _ok()


# ------------------------------------------------------------ JUL-02 (6.10): the metallophone

static func jul02_check(v: Dictionary, played: Array) -> Dictionary:
	return _ok() if played == Array(v.get("phrase", [])) else _bad("phrase")


# ------------------------------------------------------------ answers in the input form (tests, smoke)

static func solution(data: GameData, pz: String, level: String) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-LIB-04":
			return label_parts(str(v.get("answer", "")))
		"PZ-LIB-01":
			return [str(v["answer"]["number"]), str(v["answer"]["entry"])]
		"PZ-LIB-02":
			return [int(v["answer"]["spine"]), int(v["answer"]["cell"]), str(v["answer"].get("face", "front"))]
		"PZ-GAL-01":
			var out := {}
			for f in v.get("frames", {}):
				if not Array(v.get("in_place", [])).has(f):
					out[f] = gal01_answer(v, f)
			return out
		"PZ-LIB-03":
			return _ints(v.get("answer", []))
		"PZ-BIL-01":
			return [bil01_pocketed(v), bil01_game(v)]
		"PZ-STUDY-04":
			var code := _ints(data.values("PZ-BIL-01", level).get("code", []))
			var arrows: Array = v.get("arrows", [])
			var steps: Array = []
			for i in arrows.size():
				steps.append([str(arrows[i]), code[i] if i < code.size() else 0])
			return steps
		"PZ-JUL-01":
			return str(v.get("code", ""))
		"PZ-BIL-02":
			var rots: Array = []
			for i in Array(v.get("rings", [])).size():
				rots.append(bil02_rotation(v["rings"][i], v.get("slots", [0, 7]), v["answer"][i]))
			return rots
		"PZ-JUL-02":
			return Array(v.get("phrase", []))
	return null
