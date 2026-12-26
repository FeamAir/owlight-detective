class_name Zone13Puzzles
extends RefCounted
## Rules of the zone-13 puzzles — the finale (docs/levels/slice-13-spec.md v0.3, 6.1–6.6, 15.3; brief 87, 88) — the same
## as the solvers of tools/zone13_data.py (tests/test_zone13.gd compares them on the values):
##   OBS-01 «Окуляр»              — Clara's glasses into the empty mount (item gate, no mistake);
##   OBS-02 «Азимут и фаза»       — the side the painting's wall faces (E, Шестерня), the moon 2 discs above the horizon,
##                                  the full moon (one in test and release, decision 87 п. 3);
##   OBS-03 «Проекция на карту»   — three rings of pinholes turned to the stars round the owl's eye, the second mirror on;
##                                  hard: the glass of the side's colour;
##   OBS-04 «Семь звёзд»          — the seven pins drawing the painting's stars (mirrored on normal / hard); hard: the
##                                  heads' signs = the window's glints;
##   OBS-05 «Крылья Совиного пути» — every sign to its side; the code — the feathers' back marks sunwise from the owl
##                                  (cipher 9.2: 10 → 0, 11 → the digit before);
##   CASE-05 «Обвинение»          — Felix; one card per statement (its claim tag);
##   STUDY-07 «Подарок Тарна»     — the first feather's sign, the hall clock's melody, the day Clara came (bonus).

const SIDES := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]      # clockwise = sunwise on the rose
const SIGNS := ["owl", "key", "gear", "moon", "feather", "pendulum", "star", "wave"]   # signs.yaml 1–8
const COLOR_NAME := {"owl": "white", "key": "yellow", "gear": "grey", "moon": "blue", "feather": "green",
	"pendulum": "red", "star": "violet", "wave": "light_blue"}
const PHASES := ["new", "waxing_crescent", "first_quarter", "waxing_gibbous", "full", "waning_gibbous", "last_quarter",
	"waning_crescent"]
const FEATHERS := ["IT-FEATHER-1", "IT-FEATHER-2", "IT-FEATHER-3", "IT-FEATHER-4", "IT-FEATHER-5", "IT-FEATHER-6"]
## IT-FEATHER-1 is the slot «Совиный путь» in the bag (IT-OWLPATH, zone 1); its values keep the feather's own id.
const ITEM_OF := {"IT-FEATHER-1": "IT-OWLPATH"}
const POOL_EXCLUDE := ["CL-CASE01", "CL-CASE02", "CL-CASE03", "CL-CASE04"]
const TOL := 0.02
const ANG_TOL := 4.0


static func _strs(a: Variant) -> Array:
	var out: Array = []
	if typeof(a) == TYPE_ARRAY:
		for x in a:
			out.append(str(x))
	return out


static func side_of(data: GameData, sign: String) -> String:
	return str(data.sign_def(sign).get("side", ""))


static func sign_at(data: GameData, side: String) -> String:
	for s in SIGNS:
		if side_of(data, s) == side:
			return s
	return ""


## The azimuth ring: the signs by their sides N…NW (signs.yaml).
static func azimuth_ring(data: GameData) -> Array:
	return SIDES.map(func(sd: String) -> String: return sign_at(data, sd))


static func painting(data: GameData, level: String) -> Dictionary:
	return data.values("SNAP-HALL-PAINTING", level)


# ------------------------------------------------------------ OBS-02 (6.2)

## The answer of the rings of this level: {azimuth, altitude?, phase?}.
static func obs02_answer(data: GameData, level: String) -> Dictionary:
	var v := data.values("PZ-OBS-02", level)
	var a: Dictionary = v.get("answer", {})
	var out := {}
	for k in v.get("rings", []):
		if a.has(str(k)):
			var x: Variant = a[str(k)]
			out[str(k)] = int(x) if typeof(x) == TYPE_FLOAT else x     # JSON numbers come as floats
	return out


## {ok, right: {ring: bool}} — the rings set as `rings` ({azimuth: sign, altitude: n, phase: id}).
static func obs02_check(data: GameData, level: String, rings: Dictionary) -> Dictionary:
	var ans := obs02_answer(data, level)
	var right := {}
	var ok := not ans.is_empty()
	for k in ans:
		right[k] = rings.has(k) and str(rings[k]) == str(ans[k])
		ok = ok and right[k]
	return {"ok": ok, "right": right}


# ------------------------------------------------------------ OBS-03 (6.3, 10.3)

## QA zone 13 r2 К-r2-1: the hall painting as painted (cu_hall_painting, ValueLayers.HALL_CANVAS): the canvas is this
## wide to its height; the moon painted at the upper left (fractions of the canvas, radius of its height).
## The same numbers as tools/zone13_data.py PAINT_* (data_build checks the stars clear of the moon).
const PAINT_ASPECT := 1.411
const PAINT_MOON := Vector2(0.222, 0.144)
const PAINT_MOON_R := 0.10


## {star: [distance, angle°]} round the owl's eye, as the painting is seen (spec v0.6 п. 1: x × PAINT_ASPECT): the
## distance in heights of the canvas (ring_bounds), the angle clockwise from up.
static func star_polar(data: GameData, level: String) -> Dictionary:
	var p := painting(data, level)
	var e: Array = p.get("eye", [0.5, 0.5])
	var out := {}
	var sp: Dictionary = p.get("star_pos", {})
	for s in sp:
		var dx := float(sp[s][0]) - float(e[0])
		var dy := float(sp[s][1]) - float(e[1])
		out[str(s)] = [Vector2(dx * PAINT_ASPECT, dy).length(), fposmod(rad_to_deg(atan2(dx * PAINT_ASPECT, -dy)), 360.0)]
	return out


## The stars of each ring (inner, middle, outer) by the distance from the eye.
static func obs03_rings(data: GameData, level: String) -> Array:
	var b: Array = data.values("PZ-OBS-03", level).get("ring_bounds", [0.2, 0.3])
	var rings: Array = [[], [], []]
	var pol := star_polar(data, level)
	var keys: Array = pol.keys()
	keys.sort()
	for s in keys:
		var r: float = pol[s][0]
		rings[0 if r < float(b[0]) else (1 if r < float(b[1]) else 2)].append(s)
	return rings


static func _ang_eq(a: float, b: float) -> bool:
	return absf(fposmod(a - b + 180.0, 360.0) - 180.0) <= ANG_TOL


## Ring `ring` turned `rot` steps (45°, clockwise) from its true place: do its pinholes meet the projected stars?
static func ring_fits(data: GameData, level: String, ring: int, rot: int, mirror_on: bool) -> bool:
	var pol := star_polar(data, level)
	var stars: Array = obs03_rings(data, level)[ring]
	var holes: Array = []
	var spots: Array = []
	for s in stars:
		var a: float = pol[s][1]
		holes.append(fposmod(a + 45.0 * rot, 360.0))
		spots.append(a if mirror_on else fposmod(360.0 - a, 360.0))
	for h in holes:
		var hit := false
		for sp in spots:
			if _ang_eq(h, sp):
				hit = true
		if not hit:
			return false
	return holes.size() == spots.size()


## How far each ring stands from its place at the start (steps clockwise).
static func obs03_start(data: GameData, level: String) -> Array:
	return Array(data.values("PZ-OBS-03", level).get("start_rot", [0, 0, 0])).map(func(x: Variant) -> int: return int(x))


## The rings that turn (easy: the outer stands).
static func obs03_turning(level: String) -> int:
	return 2 if level == "easy" else 3


## {ok, right: [bool ×3], mirror, filter} — `rot` = each ring's offset from its place now, `mirror` the second mirror,
## `filter` the glass (hard).
static func obs03_check(data: GameData, level: String, rot: Array, mirror: bool, filter: String) -> Dictionary:
	var v := data.values("PZ-OBS-03", level)
	var right: Array = []
	for i in 3:
		right.append(i < rot.size() and ring_fits(data, level, i, int(rot[i]), mirror))
	var f_ok := str(v.get("filter", "")) == "" or filter == str(v.get("filter", ""))
	return {"ok": not right.has(false) and mirror and f_ok, "right": right, "mirror": mirror, "filter": f_ok}


# ------------------------------------------------------------ OBS-04 (6.4)

static func pins(data: GameData, level: String) -> Array:
	return data.values("PZ-OBS-04", level).get("layout", [])


## A point of the painting (0…1) on the globe: scale k (values globe_scale, 0.8; QA r1 С-2: hard 0.6), centred; the x
## turned over when mirrored.
## QA r2 К-r2-1: in the painted proportions — the figure's height is k / PAINT_ASPECT.
static func globe_at(p: Array, mirrored: bool, k: float = 0.8) -> Vector2:
	var x := float(p[0])
	return Vector2(snappedf(0.5 + k * (((1.0 - x) if mirrored else x) - 0.5), 0.001),
		snappedf(0.5 + k * (float(p[1]) - 0.5) / PAINT_ASPECT, 0.001))


## The ids of the pins on the seven stars (sorted).
static func obs04_answer(data: GameData, level: String) -> Array:
	var mir := bool(data.values("PZ-OBS-04", level).get("mirrored", false))
	var k := float(data.values("PZ-OBS-04", level).get("globe_scale", 0.8))
	var sp: Dictionary = painting(data, level).get("star_pos", {})
	var out: Array = []
	for p in pins(data, level):
		var at := Vector2(float(p["at"][0]), float(p["at"][1]))
		for s in sp:
			if at.distance_to(globe_at(sp[s], mir, k)) <= TOL:
				out.append(str(p["id"]))
				break
	out.sort()
	return out


## {ok, wrong: [ids up that are no star], missing: n}.
static func obs04_check(data: GameData, level: String, up: Array) -> Dictionary:
	var ans := obs04_answer(data, level)
	var wrong: Array = []
	for id in up:
		if not ans.has(str(id)):
			wrong.append(str(id))
	var miss := 0
	for id in ans:
		if not _strs(up).has(id):
			miss += 1
	return {"ok": wrong.is_empty() and miss == 0, "wrong": wrong, "missing": miss}


static func pin(data: GameData, level: String, id: String) -> Dictionary:
	for p in pins(data, level):
		if str(p["id"]) == id:
			return p
	return {}


# ------------------------------------------------------------ OBS-05 (6.5)

## {part: sign} — the six feathers, the signet, the seal.
static func obs05_parts(data: GameData, level: String) -> Dictionary:
	return data.values("PZ-OBS-05", level).get("parts", {})


## The bag item of a part (F1 is the slot IT-OWLPATH).
static func item_of(part: String) -> String:
	return str(ITEM_OF.get(part, part))


## Stage 1: {side: part}.
static func obs05_placement(data: GameData, level: String) -> Dictionary:
	var out := {}
	var parts := obs05_parts(data, level)
	for p in parts:
		out[side_of(data, str(parts[p]))] = str(p)
	return out


static func back_mark(data: GameData, level: String, feather: String) -> int:
	return int(data.values(feather, level).get("back_mark", 0))


## Stage 2: the feathers sunwise from the owl's socket.
static func obs05_order(data: GameData, level: String) -> Array:
	var pl := obs05_placement(data, level)
	var out: Array = []
	for sd in SIDES:
		if FEATHERS.has(str(pl.get(sd, ""))):
			out.append(str(pl[sd]))
	return out


## 9.2: 1–9 a digit, 10 → 0, 11 → the digit before; [] when unreadable.
static func cipher(marks: Array) -> Array:
	var out: Array = []
	for m in marks:
		var n := int(m)
		if n >= 1 and n <= 9:
			out.append(n)
		elif n == 10:
			out.append(0)
		elif n == 11 and not out.is_empty():
			out.append(out[-1])
		else:
			return []
	return out


static func obs05_code(data: GameData, level: String) -> Array:
	return cipher(obs05_order(data, level).map(func(f: String) -> int: return back_mark(data, level, f)))


## Stage 1: {ok, right: {side: bool}} — `placed` {side: part}.
static func obs05_place_check(data: GameData, level: String, placed: Dictionary) -> Dictionary:
	var ans := obs05_placement(data, level)
	var right := {}
	var ok := true
	for sd in SIDES:
		right[sd] = str(placed.get(sd, "")) == str(ans.get(sd, "-"))
		ok = ok and right[sd]
	return {"ok": ok, "right": right}


## Stage 2: {ok, right: [bool ×6]} — the drums.
static func obs05_code_check(data: GameData, level: String, drums: Array) -> Dictionary:
	var ans := obs05_code(data, level)
	var right: Array = []
	for i in ans.size():
		right.append(i < drums.size() and int(drums[i]) == int(ans[i]))
	return {"ok": not right.has(false) and ans.size() == 6, "right": right}


# ------------------------------------------------------------ CASE-05 (6.6)

## The statements of this level: [{n, claim, type, card, decoys, text, fb_easy}…].
static func case05_slots(data: GameData, level: String) -> Array:
	var v := data.values("PZ-CASE-05", level)
	var defs: Dictionary = v.get("slot_defs", {})
	var out: Array = []
	for n in v.get("slots", []):
		var d: Variant = defs.get(str(int(n)), defs.get(int(n)))
		if typeof(d) == TYPE_DICTIONARY:
			var e: Dictionary = (d as Dictionary).duplicate()
			e["n"] = int(n)
			out.append(e)
	return out


static func in_pool(card: String) -> bool:
	return card.begins_with("CL-") and not POOL_EXCLUDE.has(card)


## The chips of the report: easy — the tray of values (what is found of it); normal — every card of the notebook;
## hard — every card mixed (a fixed order per save — no reshuffle on reopening).
static func case05_pool(st: GameState) -> Array:
	var v := st.data.values("PZ-CASE-05", st.difficulty)
	var out: Array = []
	if str(v.get("chips", "")) == "tray":
		for c in v.get("tray", []):
			if st.clues.has(str(c)):
				out.append(str(c))
		return out
	for c in st.clues:
		if in_pool(str(c)):
			out.append(str(c))
	if str(v.get("chips", "")) == "notebook_shuffled":
		out.sort_custom(func(a: String, b: String) -> bool: return hash(a + "·13") < hash(b + "·13"))
	else:
		out.sort()
	return out


static func suspects(data: GameData, level: String) -> Array:
	return _strs(data.values("PZ-CASE-05", level).get("suspects", []))


static func accused(data: GameData, level: String) -> String:
	return str(data.values("PZ-CASE-05", level).get("accused", "felix"))


static func refute(data: GameData, level: String, who: String) -> Dictionary:
	return data.values("PZ-CASE-05", level).get("refute", {}).get(who, {})


## {ok, right: {n: bool}} — `fill` {n: card}.
static func case05_check(data: GameData, level: String, fill: Dictionary) -> Dictionary:
	var right := {}
	var ok := true
	for s in case05_slots(data, level):
		var n := int(s["n"])
		var got := str(fill.get(n, fill.get(str(n), "")))
		right[n] = got == str(s.get("card", ""))
		ok = ok and right[n]
	return {"ok": ok, "right": right}


static func case05_fb_easy(data: GameData, level: String, n: int) -> String:
	for s in case05_slots(data, level):
		if int(s["n"]) == n:
			return str(s.get("fb_easy", ""))
	return ""


# ------------------------------------------------------------ STUDY-07 (15.3)

static func study07_answer(data: GameData, level: String) -> Dictionary:
	return {"sign": str(obs05_parts(data, level).get("IT-FEATHER-1", "")),
		"melody": Array(data.values("PZ-HALL-01", level).get("melody", [])).duplicate(true),
		"dial": Array(data.values("PZ-STUDY-07", level).get("dial", [])).map(func(x: Variant) -> int: return int(x))}


## {ok, stage: 0…3} — the stages right in order (sign, melody notes as colours, the dial).
static func study07_check(data: GameData, level: String, sign: String, melody: Array, dial: Array) -> Dictionary:
	var a := study07_answer(data, level)
	var colors: Array = Array(a["melody"]).map(func(n: Variant) -> String: return str(n[0]) if typeof(n) == TYPE_ARRAY else str(n))
	var stage := 0
	if sign == str(a["sign"]):
		stage = 1
		if _strs(melody) == colors:
			stage = 2
			if dial.map(func(x: Variant) -> int: return int(x)) == Array(a["dial"]):
				stage = 3
	return {"ok": stage == 3, "stage": stage}


# ------------------------------------------------------------ tests / smoke

## The whole answer in the form of Zone13PuzzleScreen.set_answer.
static func solution(data: GameData, id: String, lvl: String) -> Variant:
	match id:
		"PZ-OBS-01":
			return "IT-GLASSES"
		"PZ-OBS-02":
			return obs02_answer(data, lvl)
		"PZ-OBS-03":
			var v := data.values("PZ-OBS-03", lvl)
			return {"rot": [0, 0, 0], "mirror": true, "filter": str(v.get("filter", ""))}
		"PZ-OBS-04":
			return obs04_answer(data, lvl)
		"PZ-OBS-05":
			return {"placed": obs05_placement(data, lvl), "drums": obs05_code(data, lvl)}
		"PZ-CASE-05":
			var fill := {}
			for s in case05_slots(data, lvl):
				fill[int(s["n"])] = str(s["card"])
			return {"who": accused(data, lvl), "fill": fill}
		"PZ-STUDY-07":
			var a := study07_answer(data, lvl)
			return {"sign": a["sign"], "melody": Array(a["melody"]).map(func(n: Variant) -> String: return str(n[0])),
				"dial": a["dial"]}
	return null


## A wrong whole answer of the same form (the trap of each puzzle).
static func mistake(data: GameData, id: String, lvl: String) -> Variant:
	match id:
		"PZ-OBS-02":
			var a := obs02_answer(data, lvl)
			a["azimuth"] = sign_at(data, "W")                  # where the painting hangs, not where it looks
			return a
		"PZ-OBS-03":
			var v := data.values("PZ-OBS-03", lvl)
			return {"rot": [0, 0, 0], "mirror": lvl == "easy", "filter": str(v.get("filter", ""))} if lvl != "easy" \
				else {"rot": [1, 0, 0], "mirror": true, "filter": ""}
		"PZ-OBS-04":
			var ans := obs04_answer(data, lvl)
			for p in pins(data, lvl):
				if not ans.has(str(p["id"])):
					ans[0] = str(p["id"])                     # a pale extra dot taken for a star
					break
			return ans
		"PZ-OBS-05":
			var drums: Array = cipher(FEATHERS.map(func(f: String) -> int: return back_mark(data, lvl, f)))
			return {"placed": obs05_placement(data, lvl), "drums": drums}   # in the order of the feathers' numbers
		"PZ-CASE-05":
			var fill := {}
			for s in case05_slots(data, lvl):
				fill[int(s["n"])] = str(s["card"])
			var first: Dictionary = case05_slots(data, lvl)[0]
			fill[int(first["n"])] = str(first["decoys"][0])     # a true card, but not the right one
			return {"who": accused(data, lvl), "fill": fill}
	return null
