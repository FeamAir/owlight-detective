class_name Zone7Puzzles
extends RefCounted
## Checks of the zone-7 puzzles (slice-07-spec v0.2, 6.1–6.9) on values; the same rules as the solvers of
## tools/zone7_data.py (data_build proves the answers unique and derivable). Every check returns
## {ok: bool, rule: String, params: {}} — rule is the feedback rule of the node (progression.yaml feedback_rules.when):
##   wrong_axle (WORK-04; easy: params.n — the axle where the drive stops), lighter / heavier (PIER-02; easy:
##   params.diff — what the needle shows), wrong_wheel (ARCH-02; easy: params.n — the first wheel that did not click),
##   wrong_place (ARCH-03), same_field (ARCH-04), wrong_item (ARCH-01), same / old (ARCH-05, hard; old: params.photo_year_late).
##   PIER-03, PIER-04 and ARCH-05 on easy / normal have no wrong answer (a search, a bonus route, a find-all). Pure functions — tests/test_zone7.gd.

const ROTS := [0, 90, 180, 270]


static func _ok() -> Dictionary:
	return {"ok": true, "rule": "", "params": {}}


static func _bad(rule: String, params: Dictionary = {}) -> Dictionary:
	return {"ok": false, "rule": rule, "params": params}


static func _ints(a: Variant) -> Array:
	var out: Array = []
	for x in Array(a if a != null else []):
		out.append(int(x))
	return out


# ------------------------------------------------------------ WORK-04 (6.1): the doorman's drive

## The sums of the pairs from the drum to the arm (normal: the drawing; hard: the wall + Ida's gear cards).
static func work04_sums(v: Dictionary) -> Array:
	var dr: Dictionary = v.get("drawing", {})
	if dr.has("sums"):
		return _ints(dr["sums"])
	if dr.has("wall"):
		return _ints(dr["wall"]) + _ints(dr.get("ida_cards", []))
	return []


## The wheel each axle needs: easy — the teeth on the drawing; else from the drum along the sums.
static func work04_chain(v: Dictionary) -> Array:
	var dr: Dictionary = v.get("drawing", {})
	if dr.has("teeth"):
		return _ints(dr["teeth"])
	var out: Array = []
	var prev := int(v.get("drum", 0))
	for s in work04_sums(v):
		prev = int(s) - prev
		out.append(prev)
	return out


## -1 when the drive turns with these gears on the axles (0 — an empty axle), else the first axle that does not mesh.
static func work04_turns(v: Dictionary, gears: Array) -> int:
	var n := int(v.get("axles", 0))
	for i in n:
		if i >= gears.size() or int(gears[i]) <= 0:
			return i
	var dr: Dictionary = v.get("drawing", {})
	if dr.has("teeth"):
		var t := _ints(dr["teeth"])
		for i in n:
			if i >= t.size() or int(gears[i]) != int(t[i]):
				return i
		return -1
	var sums := work04_sums(v)
	var prev := int(v.get("drum", 0))
	for i in n:
		if i >= sums.size() or prev + int(gears[i]) != int(sums[i]):
			return i
		prev = int(gears[i])
	return -1


## «Завести»: the gears by the tray index on each axle (-1 — empty).
static func work04_check(v: Dictionary, on_axles: Array) -> Dictionary:
	var tray := _ints(v.get("tray", []))
	var gears: Array = []
	for i in on_axles:
		gears.append(int(tray[int(i)]) if int(i) >= 0 and int(i) < tray.size() else 0)
	var bad := work04_turns(v, gears)
	if bad < 0:
		return _ok()
	return _bad("wrong_axle", {"n": bad + 1})


## The tray indices of the answer (each needed wheel is once in the tray — data_build checks).
static func work04_solution(v: Dictionary) -> Array:
	var tray := _ints(v.get("tray", []))
	var out: Array = []
	for t in work04_chain(v):
		out.append(tray.find(int(t)))
	return out


# ------------------------------------------------------------ PIER-02 (6.2): the hoist

## The weights with notches (hard: one weight without — its weight is in the inventory).
static func pier02_marked(v: Dictionary) -> Array:
	var ws := _ints(v.get("weights", []))
	if v.get("unmarked") != null and ws.has(int(v["unmarked"])):
		ws.erase(int(v["unmarked"]))
	return ws


## «Отпустить» with the weights (by index in values weights) on the hook: equal — the pole comes down smoothly.
static func pier02_check(v: Dictionary, hung: Array) -> Dictionary:
	var ws := _ints(v.get("weights", []))
	var sum := 0
	for i in hung:
		if int(i) >= 0 and int(i) < ws.size():
			sum += int(ws[int(i)])
	var pole := int(v.get("pole", 0))
	if sum == pole:
		return _ok()
	return _bad("lighter" if sum < pole else "heavier", {"diff": absi(pole - sum)})


static func pier02_solution(v: Dictionary) -> Array:
	var ws := _ints(v.get("weights", []))
	var out: Array = []
	for a in _ints(v.get("answer", [])):
		for i in ws.size():
			if int(ws[i]) == int(a) and not out.has(i):
				out.append(i)
				break
	out.sort()
	return out


# ------------------------------------------------------------ PIER-03 (6.3): where the coat spent the night

static func pier03_targets(v: Dictionary) -> Array:
	return Array(v.get("targets", []))


## The spot under a tap (fractions of the search picture): a target of the level, else "" (decoys and empty places).
## A target's zone is the ellipse rx / ry around its drawn thing (docs/art/zone7/pier03_targets.yaml), else `radius`.
static func pier03_spot_at(v: Dictionary, p: Vector2) -> String:
	var best := ""
	var best_d := INF
	for t in pier03_targets(v):
		var d := _ellipse_d(v, str(t), p)
		if d <= 1.0 and d < best_d:
			best = str(t)
			best_d = d
	return best


## How far `p` is from a target in its own ellipse (1 — on the edge).
static func _ellipse_d(v: Dictionary, t: String, p: Vector2) -> float:
	var sp: Dictionary = v.get("spots", {}).get(t, {})
	var at: Array = sp.get("at", [-1, -1])
	var r := float(v.get("radius", 0.05))
	var rx := maxf(float(sp.get("rx", r)), 0.001)
	var ry := maxf(float(sp.get("ry", r)), 0.001)
	return Vector2((p.x - float(at[0])) / rx, (p.y - float(at[1])) / ry).length()


## The target under a tap: `f` in fractions of the picture, its size on the screen in px (QA zone 7 paint r1 Б-1:
## 0.05 of the picture was ~23 px high on a phone).
## A tap hits a target inside its ellipse rx / ry or within `min_r_px` of its centre; the nearest (in its own
## measure) wins.
static func pier03_spot_near(v: Dictionary, f: Vector2, px_per_frac: Vector2, min_r_px: float) -> String:
	var spots: Dictionary = v.get("spots", {})
	var best := ""
	var best_d := INF
	for t in pier03_targets(v):
		var at: Array = spots.get(str(t), {}).get("at", [-1, -1])
		var d := minf(_ellipse_d(v, str(t), f),
			((f - Vector2(float(at[0]), float(at[1]))) * px_per_frac).length() / maxf(min_r_px, 1.0))
		if d <= 1.0 and d < best_d:
			best = str(t)
			best_d = d
	return best


## Decision 70a (spec 6.3): against tapping the picture all over — `taps` empty taps in a row (nothing there; no
## new find between them, no time window) give a pause, growing by `pauses` (3 → 6 → 10 s, the last one stays), with
## no «Неверно» and no mistake counted; a new find starts both the run and the growth again. Easy has none.
## `st` — {run, step}, kept in the screen's progress. Returns the pause (0 — none).
static func pier03_guess(v: Dictionary, st: Dictionary, found_new: bool = false) -> float:
	var g: Dictionary = v.get("guess", {})
	if found_new or g.is_empty():
		st["run"] = 0
		st["step"] = 0
		return 0.0
	st["run"] = int(st.get("run", 0)) + 1
	if int(st["run"]) < int(g.get("taps", 5)):
		return 0.0
	var ps: Array = g.get("pauses", [3])
	var k := mini(int(st.get("step", 0)), ps.size() - 1)
	st["run"] = 0
	st["step"] = int(st.get("step", 0)) + 1
	return float(ps[k])


static func pier03_done(v: Dictionary, found: Array) -> bool:
	for t in pier03_targets(v):
		if not found.has(str(t)):
			return false
	return true


# ------------------------------------------------------------ PIER-04 (6.4): the depth chart (bonus)

static func pier04_waypoints(v: Dictionary) -> Array:
	var out: Array = []
	for s in v.get("route", []):
		out.append([int(s["at"][0]), int(s["at"][1])])
	return out


## The steps of the route the chart shows (hard: the last route_tail steps are in the inventory, DOC-SHED-INVENTORY).
static func pier04_steps_on_chart(v: Dictionary) -> Array:
	var r: Array = v.get("route", [])
	var tail := int(v.get("route_tail", 0))
	return r.slice(0, r.size() - tail)


static func pier04_tail(v: Dictionary) -> Array:
	var r: Array = v.get("route", [])
	var tail := int(v.get("route_tail", 0))
	return r.slice(r.size() - tail) if tail > 0 else []


## The marks set in order are the route — the last one at the end of the jetty.
static func pier04_check(v: Dictionary, path: Array) -> Dictionary:
	var wp := pier04_waypoints(v)
	if path.size() != wp.size():
		return _bad("wrong_route")
	for i in wp.size():
		if int(path[i][0]) != int(wp[i][0]) or int(path[i][1]) != int(wp[i][1]):
			return _bad("wrong_route")
	return _ok()


# ------------------------------------------------------------ ARCH-02 (6.6): the chest of patents

static func arch02_check(v: Dictionary, wheels: Array) -> Dictionary:
	var code := _ints(v.get("patent_no", []))
	for i in code.size():
		if i >= wheels.size() or int(wheels[i]) != int(code[i]):
			return _bad("wrong_wheel", {"n": i + 1} if str(v.get("check", "whole")) == "per_wheel" else {})
	return _ok()


# ------------------------------------------------------------ ARCH-03 (6.7): the patent against the light

static func transform(at: Variant, rot: int, flip: bool) -> Vector2i:
	return Zone6Puzzles.transform(at, rot, flip)


static func arch03_pins(v: Dictionary) -> Array:
	var out: Array = []
	for p in v.get("patent", []):
		if str(p.get("f", "")) == "pin":
			out.append(Vector2i(int(p["at"][0]), int(p["at"][1])))
	for p in v.get("decoy_pins", []):
		out.append(Vector2i(int(p[0]), int(p[1])))
	return out


static func arch03_marks(v: Dictionary) -> Dictionary:
	var out := {}
	for p in v.get("patent", []):
		if str(p.get("f", "")) != "pin":
			out[str(p["f"])] = Vector2i(int(p["at"][0]), int(p["at"][1]))
	return out


## The holes on pinholes, the owl on the owl, the pendulum over the scraped patch.
static func arch03_fits(v: Dictionary, pos: Dictionary) -> bool:
	var pins := arch03_pins(v)
	var marks := arch03_marks(v)
	var c: Array = pos.get("cell", [0, 0])
	for p in v.get("fragment", []):
		var t := transform(p["at"], int(pos.get("rot", 0)), bool(pos.get("flip", false)))
		var at := Vector2i(t.x + int(c[0]), t.y + int(c[1]))
		match str(p["f"]):
			"hole":
				if not pins.has(at):
					return false
			"owl_circle":
				if marks.get("owl_circle", Vector2i(-99, -99)) != at:
					return false
			"pendulum_square":
				if marks.get("scraped", Vector2i(-99, -99)) != at:
					return false
	return true


static func arch03_check(v: Dictionary, pos: Dictionary) -> Dictionary:
	return _ok() if arch03_fits(v, pos) else _bad("wrong_place")


# ------------------------------------------------------------ ARCH-04 (6.8): the invoices in the stove

## The scraps: the invoice's own (rot from start_rot) and the foreign ones (the last `foreign` of the list).
static func arch04_scraps(v: Dictionary) -> Array:
	var n := int(v.get("pieces", 6))
	var f := int(v.get("foreign", 0))
	var rots: Array = v.get("start_rot", [])
	var out: Array = []
	for i in n + f:
		out.append({"id": i, "foreign": i >= n, "rot": int(rots[i]) if i < rots.size() and bool(v.get("rotate", false)) else 0})
	return out


## Stage 1 (the magnet, no wrong answer): every own scrap upright and in, the foreign ones put aside.
static func arch04_assembled(v: Dictionary, rot: Dictionary, aside: Array) -> bool:
	for s in arch04_scraps(v):
		var k := str(s["id"])
		if bool(s["foreign"]):
			if not aside.has(k):
				return false
		elif aside.has(k) or posmod(int(rot.get(k, s["rot"])), 360) != 0:
			return false
	return true


## Stage 2 («Сравнить»): the marked fields are the ones that differ between the burned copy and the folder.
static func arch04_check(v: Dictionary, marked: Array) -> Dictionary:
	var differ: Array = v.get("differ", [])
	for m in marked:
		if not differ.has(str(m)):
			return _bad("same_field", {"field": str(m)})
	for d in differ:
		if not marked.has(str(d)):
			return _bad("missing_field")
	return _ok()


# ------------------------------------------------------------ ARCH-05 (6.9 v0.3): the tower door (bonus)

## The mode of the level: find_all (easy, normal — every difference of the level, with a counter) or answer_one
## (hard — one mark on the difference that is on both photos, then «Ответить»).
static func arch05_answer_one(v: Dictionary) -> bool:
	return str(v.get("mode", "find_all")) == "answer_one"


## The differences to find: find_all — all of the level; answer_one — only the answer.
static func arch05_needed(v: Dictionary) -> Array:
	if arch05_answer_one(v):
		return [str(v.get("answer", ""))]
	return Array(v.get("differences", [])).duplicate()


## The difference under a point of the «now» picture (fractions of cu_alley_tower), "" — none.
static func arch05_spot_at(v: Dictionary, p: Vector2) -> String:
	var spots: Dictionary = v.get("spots", {})
	var r := float(v.get("radius", 0.05))
	for s in v.get("differences", []):
		var at: Array = spots.get(str(s), {}).get("at", [-1, -1])
		if p.distance_to(Vector2(float(at[0]), float(at[1]))) <= r:
			return str(s)
	return ""


## The screen (QA z7 r1): the difference nearest to a tap, in screen px — px_per_frac = the picture's size on screen
## (× the zoom); the hit radius is radius·width but never below min_r_px (48 dp); "" — none within reach.
static func arch05_spot_near(v: Dictionary, f: Vector2, px_per_frac: Vector2, min_r_px: float) -> String:
	var spots: Dictionary = v.get("spots", {})
	var r := maxf(float(v.get("radius", 0.05)) * px_per_frac.x, min_r_px)
	var best := ""
	var best_d := INF
	for s in v.get("differences", []):
		var at: Array = spots.get(str(s), {}).get("at", [-1, -1])
		var d := ((f - Vector2(float(at[0]), float(at[1]))) * px_per_frac).length()
		if d <= r and d < best_d:
			best = str(s)
			best_d = d
	return best


static func arch05_done(v: Dictionary, found: Array) -> bool:
	for s in arch05_needed(v):
		if not found.has(str(s)):
			return false
	return true


## Hard: the mark at p is answered. On the answer → ok; on a difference the late photo no longer has → «old»
## (params.photo_year_late); where the photos and the tower are the same → «same».
static func arch05_check(v: Dictionary, p: Vector2) -> Dictionary:
	return arch05_check_spot(v, arch05_spot_at(v, p))


## Hard: the difference the mark landed on ("" — none) answered.
static func arch05_check_spot(v: Dictionary, s: String) -> Dictionary:
	if s == "":
		return _bad("same")
	if s == str(v.get("answer", "")):
		return _ok()
	return _bad("old", {"photo_year_late": int(v.get("photo_year_late", 0))})


# ------------------------------------------------------------ answers (tests, smoke)

static func solution(data: GameData, pz: String, level: String) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-WORK-04":
			return work04_solution(v)
		"PZ-PIER-02":
			return pier02_solution(v)
		"PZ-PIER-03":
			return pier03_targets(v).duplicate()
		"PZ-PIER-04":
			return pier04_waypoints(v)
		"PZ-ARCH-01":
			return str(v.get("item", "IT-HOOK-POLE"))
		"PZ-ARCH-02":
			return _ints(v.get("patent_no", []))
		"PZ-ARCH-03":
			return Zone6Puzzles._pos(v.get("target", {}))
		"PZ-ARCH-04":
			return Array(v.get("differ", [])).duplicate()
		"PZ-ARCH-05":
			if arch05_answer_one(v):
				return spot_frac(v, str(v.get("answer", "")))
			return arch05_needed(v)
	return null


## The centre of a difference on cu_alley_tower (fractions).
static func spot_frac(v: Dictionary, key: String) -> Vector2:
	var at: Array = Dictionary(v.get("spots", {})).get(key, {}).get("at", [-1, -1])
	return Vector2(float(at[0]), float(at[1]))


## A wrong answer of the same form (smoke: the first try is a mistake); the search screens have none.
static func mistake(data: GameData, pz: String, level: String) -> Variant:
	var v := data.values(pz, level)
	var ans: Variant = solution(data, pz, level)
	match pz:
		"PZ-WORK-04":
			var m: Array = Array(ans).duplicate()
			var t: Variant = m[0]
			m[0] = m[1]
			m[1] = t
			return m
		"PZ-PIER-02":
			var m2: Array = Array(ans).duplicate()
			m2.pop_back()
			return m2
		"PZ-ARCH-02":
			var m3: Array = Array(ans).duplicate()
			m3[0] = (int(m3[0]) + 1) % 10
			return m3
		"PZ-ARCH-03":
			var p: Dictionary = Dictionary(ans).duplicate(true)
			p["rot"] = posmod(int(p["rot"]) + 180, 360)
			return p
		"PZ-ARCH-04":
			var fields: Array = v.get("fields", [])
			for f in fields:
				if not Array(ans).has(f):
					return [str(f)]
		"PZ-ARCH-01":
			return "IT-PUNCH-CARD"
		"PZ-ARCH-05":
			if arch05_answer_one(v):      # hard: a difference the late photo no longer has
				for d in v.get("differences", []):
					if str(d) != str(v.get("answer", "")):
						return spot_frac(v, str(d))
	return null
