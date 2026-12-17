class_name Zone4Puzzles
extends RefCounted
## Checks of the zone-4 puzzles (slice-04-spec v0.4, 6.1–6.8) on values; the same rules as the solvers of
## tools/zone4_data.py (data_build proves the answers unique). Every check returns {ok: bool, rule: String, params: {}}
## — rule is the feedback rule of progression.yaml (feedback_rules.when). solution() gives the answer in the input form
## of Zone4PuzzleScreen (tests, smoke). Pure functions — tests/test_zone4.gd.

const SIGNS := ["owl", "key", "gear", "moon", "feather", "pendulum", "star", "wave"]


static func _ok() -> Dictionary:
	return {"ok": true, "rule": "", "params": {}}


static func _bad(rule: String, params: Dictionary = {}) -> Dictionary:
	return {"ok": false, "rule": rule, "params": params}


static func _sum(a: Array) -> float:
	var s := 0.0
	for x in a:
		s += float(x)
	return s


# ------------------------------------------------------------ CONS-01 (6.1): oil on the hinges, then the poker

## steps: [[part, item], …] in the order applied (parts: hinges / gap).
static func cons01_check(v: Dictionary, steps: Array) -> Dictionary:
	var order: Array = v.get("order", ["hinges", "gap"])
	var items: Dictionary = v.get("items", {"hinges": "IT-OIL-CAN", "gap": "IT-POKER"})
	for i in steps.size():
		var part := str(steps[i][0])
		if str(steps[i][1]) != str(items.get(part, "")) or i >= order.size() or part != str(order[i]):
			return _bad("lever_first")
	return _ok() if steps.size() == order.size() else _bad("lever_first")


# ------------------------------------------------------------ CONS-02 (6.2): the torn notes

static func cons02_grid(n: int) -> Vector2i:
	return {4: Vector2i(2, 2), 6: Vector2i(2, 3), 8: Vector2i(2, 4)}.get(n, Vector2i(2, int(n / 2)))   # x — cols, y — rows


## Pieces of the field: a0…, b0…, decoys d0… (hard).
static func cons02_pieces(v: Dictionary) -> Array:
	var out: Array = []
	for i in int(v.get("pieces_a", 4)):
		out.append("a%d" % i)
	for i in int(v.get("pieces_b", 4)):
		out.append("b%d" % i)
	for i in int(v.get("decoys", 0)):
		out.append("d%d" % i)
	return out


## The order of the pieces in the field (QA zone 4 r1 К2): shuffled by a fixed seed (a reload shows the same field), so
## that no piece lies next to its neighbour of the answer and the papers are mixed — the order tells nothing.
static func cons02_field(v: Dictionary, seed: int) -> Array:
	var pieces := cons02_pieces(v)
	var rng := RandomNumberGenerator.new()
	for t in 200:
		rng.seed = seed + t * 7919
		var out := pieces.duplicate()
		for i in range(out.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var x: Variant = out[i]
			out[i] = out[j]
			out[j] = x
		if cons02_field_ok(out):
			return out
	return pieces


## No two neighbours of the field are neighbours of the answer (the same paper, numbers one apart) and no run of three
## pieces of one paper.
static func cons02_field_ok(field: Array) -> bool:
	for i in field.size() - 1:
		var p := str(field[i])
		var q := str(field[i + 1])
		if p.substr(0, 1) == q.substr(0, 1) and absi(int(p.substr(1)) - int(q.substr(1))) == 1:
			return false
		if i + 2 < field.size() and p.substr(0, 1) == q.substr(0, 1) and q.substr(0, 1) == str(field[i + 2]).substr(0, 1):
			return false
	return true


## placed: {piece: {sheet: "a"|"b", slot: int, rot: 0..3, flip: bool}}. The two backing sheets are alike (QA zone 4 r1
## К2: nothing on the screen says which paper goes on which): a sheet takes the paper most of its pieces are of (a tie
## or both sheets of one paper — sheet «a» takes paper a). A piece of the other paper (or a decoy) on a sheet →
## «paper»; the right paper in the wrong place or turned → «edge».
static func cons02_sheet_papers(placed: Dictionary) -> Dictionary:
	var out := {"a": "a", "b": "b"}
	var cnt := {"a": {"a": 0, "b": 0}, "b": {"a": 0, "b": 0}}
	for p in placed:
		var paper := str(p).substr(0, 1)
		var sh := str(placed[p].get("sheet", ""))
		if cnt.has(sh) and paper in ["a", "b"]:
			cnt[sh][paper] += 1
	var ma := "b" if cnt["a"]["b"] > cnt["a"]["a"] else "a"
	var mb := "a" if cnt["b"]["a"] > cnt["b"]["b"] else "b"
	if ma != mb:
		out = {"a": ma, "b": mb}
	return out


static func cons02_check(v: Dictionary, placed: Dictionary) -> Dictionary:
	var wrong: Array = []
	var rule := ""
	var papers := cons02_sheet_papers(placed)
	for p in placed:
		var pl: Dictionary = placed[p]
		var paper := str(p).substr(0, 1)
		if paper == "d" or str(papers.get(str(pl.get("sheet", "")), "")) != paper:
			rule = "paper"
			wrong.append(p)
		elif int(pl.get("slot", -1)) != int(str(p).substr(1)) or int(pl.get("rot", 0)) % 4 != 0 or bool(pl.get("flip", false)):
			if rule == "":
				rule = "edge"
			wrong.append(p)
	if rule != "":
		return _bad(rule, {"wrong": wrong})
	for p in cons02_pieces(v):
		if not str(p).begins_with("d") and not placed.has(p):
			return _bad("edge", {"wrong": [], "missing": true})
	return _ok()


# ------------------------------------------------------------ DOC-01 (6.3): the dosage journal

static func doc01_given(v: Dictionary) -> float:
	var per_ml := float(v.get("drops_per_ml", 20))
	var total := 0.0
	for e in v.get("entries", []):
		if bool(e.get("struck", false)):
			continue
		if e.get("ml") != null:
			total += float(e["ml"]) * per_ml
		else:
			total += float(e.get("drops", 0))
	return total


static func doc01_count(v: Dictionary) -> Dictionary:
	var expected := float(v.get("received", 0)) - doc01_given(v)
	var shortfall := expected - float(v.get("vial_reading", 0))
	var rows: Array = []
	var table: Dictionary = v.get("dose_table", {})
	for k in table:
		if float(table[k]) == shortfall:
			rows.append(str(k))
	return {"expected": expected, "shortfall": shortfall, "rows": rows}


static func doc01_check(v: Dictionary, shortfall: int, dose: String) -> Dictionary:
	var ans: Dictionary = v.get("answer", {})
	if shortfall != int(ans.get("shortfall", -1)):
		return _bad("shortfall")
	if dose != str(ans.get("dose", "")):
		return _bad("dose")
	return _ok()


# ------------------------------------------------------------ DOC-02 (6.4): the balance lock

static func doc02_check(v: Dictionary, left: Array, right: Array) -> Dictionary:
	var arms: Array = v.get("arms", [3, 1])
	var sl := _sum(left)
	var sr := _sum(right)
	if sl == 0.0 or sr == 0.0 or sl * float(arms[0]) != sr * float(arms[1]):
		return _bad("tilted")
	if sl + sr != float(v.get("recipe_sleep", {}).get("dose_g", 0)):
		return _bad("dose")
	return _ok()


# ------------------------------------------------------------ GAL-02 (6.5): the cuckoo

static func gal02_check(v: Dictionary, weight: int) -> Dictionary:
	return _ok() if weight == int(v.get("cuckoo_weight", -1)) else _bad("weight")


# ------------------------------------------------------------ CONS-03 (6.6): watering by the plates

static func _rule_due(rule: Dictionary, day: int, last_tick: Variant) -> bool:
	match str(rule.get("kind", "")):
		"even":
			return day % 2 == 0
		"odd":
			return day % 2 == 1
		"days":
			return Array(rule.get("days", [])).map(func(x: Variant) -> int: return int(x)).has(day)
		"multiple":
			return day % int(rule.get("k", 1)) == 0
		"every_other":
			return last_tick != null and day > int(last_tick) and (day - int(last_tick)) % 2 == 0
		"every_k":
			return last_tick != null and day > int(last_tick) and (day - int(last_tick)) % int(rule.get("k", 1)) == 0
	return false


## The pencil ticks of the watering chart (6.6: «полито» up to the 14th, the column of today empty): {plant: [days]} —
## the days before today the plant's rule waters it; a rule counted from the last tick (hard) — that tick and every
## step back from it.
static func cons03_ticks(v: Dictionary) -> Dictionary:
	var today := int(v.get("today", 15))
	var last: Dictionary = v.get("last_ticks", {})
	var out := {}
	var rules: Dictionary = v.get("rules", {})
	for p in rules:
		var r: Dictionary = rules[p]
		var days: Array = []
		var lt: Variant = last.get(str(p), last.get(int(str(p)), null))
		var kind := str(r.get("kind", ""))
		for d in range(1, today):
			if kind in ["every_other", "every_k"]:
				var step := 2 if kind == "every_other" else int(r.get("k", 1))
				if lt != null and d <= int(lt) and (int(lt) - d) % step == 0:
					days.append(d)
			elif _rule_due(r, d, lt):
				days.append(d)
		out[int(str(p))] = days
	return out


static func cons03_due(v: Dictionary) -> Array:
	var today := int(v.get("today", 15))
	var last: Dictionary = v.get("last_ticks", {})
	var out: Array = []
	var rules: Dictionary = v.get("rules", {})
	for p in rules:
		var lt: Variant = last.get(str(p), last.get(int(str(p)), null))
		if _rule_due(rules[p], today, lt):
			out.append(int(str(p)))
	out.sort()
	return out


static func cons03_branches(v: Dictionary) -> Dictionary:
	return v.get("branches", {"A": [1, 2, 3], "B": [4, 5, 6], "C": [7, 8, 9]})


## The 12 valves of the scheme: branches A, B, C, then the plants 1–9.
static func cons03_valves(v: Dictionary) -> Array:
	var br := cons03_branches(v)
	var out: Array = br.keys()
	out.sort()
	for b in out.duplicate():
		for p in br[b]:
			out.append(str(int(p)))
	return out


static func cons03_answer(v: Dictionary) -> Array:
	var due := cons03_due(v)
	var br := cons03_branches(v)
	var out: Array = []
	var keys: Array = br.keys()
	keys.sort()
	for b in keys:
		for p in br[b]:
			if due.has(int(p)):
				out.append(str(b))
				break
	for p in due:
		out.append(str(p))
	return out


## open: the valves turned open. An open valve on no way to a plant due today → «leak»; a due plant without water →
## «dry».
static func cons03_check(v: Dictionary, open: Array) -> Dictionary:
	var want := cons03_answer(v)
	for x in open:
		if not want.has(str(x)):
			return _bad("leak")
	for x in want:
		if not Array(open).map(func(y: Variant) -> String: return str(y)).has(x):
			return _bad("dry")
	return _ok()


# ------------------------------------------------------------ MAZE-01 (6.7): the signs of the hedge

static func maze_adj(g: Dictionary) -> Dictionary:
	var adj := {}
	for e in g.get("edges", []):
		var a := str(e["a"])
		var b := str(e["b"])
		if not adj.has(a):
			adj[a] = []
		if not adj.has(b):
			adj[b] = []
		adj[a].append({"to": b, "sign": str(e.get("sa", "")), "inv": bool(e.get("ia", false))})
		adj[b].append({"to": a, "sign": str(e.get("sb", "")), "inv": bool(e.get("ib", false))})
	return adj


static func maze_edge(g: Dictionary, a: String, b: String) -> Dictionary:
	for x in maze_adj(g).get(a, []):
		if str(x["to"]) == b:
			return x
	return {}


## route: G, F…, C. Every step must be a hedge path of the plan; the walk ends at the first wrong turn («dead_end»,
## params.at — the index of the step).
static func maze01_check(v: Dictionary, route: Array) -> Dictionary:
	var ans: Array = v.get("answer", [])
	for i in route.size():
		if i >= ans.size() or str(route[i]) != str(ans[i]):
			return _bad("dead_end", {"at": i})
	return _ok() if route.size() == ans.size() else _bad("dead_end", {"at": route.size()})


# ------------------------------------------------------------ CASE-02 (6.8): «Юлиан и доктор»

static func chip_src(c: Variant) -> String:
	return str(c.get("from", "always")) if typeof(c) == TYPE_DICTIONARY else str(c)


## {chip: type} the board gives on a level; `owned` — Callable(src) → bool (a clue found, a line heard…). A chip of
## a line not heard is not given (v0.4: played_alone / uncle_early ← DLG-JULT-021).
static func case02_pool(v: Dictionary, level: String, owned: Callable) -> Dictionary:
	var out := {}
	var chips: Dictionary = v.get("chips", {})
	for typ in chips:
		for cid in chips[typ]:
			var c: Variant = chips[typ][cid]
			if typeof(c) == TYPE_DICTIONARY and c.has("levels") and not Array(c["levels"]).has(level):
				continue
			var src := chip_src(c)
			if src != "always" and not bool(owned.call(src)):
				continue
			out[str(cid)] = str(typ)
	return out


## [[paragraph, blank id, blank]] shown on a level; a blank with `when` not met is hidden (jul_said).
static func case02_blanks(v: Dictionary, owned: Callable) -> Array:
	var blanks: Dictionary = v.get("blanks", {})
	var rep: Dictionary = v.get("report", {})
	var out: Array = []
	var paras: Array = Array(rep.get("paragraphs", [])).duplicate()
	if blanks.has("verdict"):             # zone 6 (CASE-03): the conclusion is a paragraph of its own, no verdict blank
		paras.append("verdict")
	for para in paras:
		var items: Array = []
		if para == "verdict":
			items.append(["verdict", blanks.get("verdict", {})])
		else:
			var pb: Dictionary = blanks.get(para, {})
			for s in rep.get(str(para) + "_sentences", pb.keys()):
				items.append([str(s), pb.get(s, {})])
		for it in items:
			var b: Dictionary = it[1]
			if b.has("when") and not bool(owned.call(str(b["when"]))):
				continue
			out.append([str(para), str(it[0]), b])
	return out


static func case02_answer(b: Dictionary, level: String, pool: Dictionary = {}) -> String:
	var ans: Variant = b.get("answer", [])
	if typeof(ans) == TYPE_DICTIONARY:
		ans = ans.get(level, [])
	if bool(b.get("any_of", false)) and not pool.is_empty():
		for a in ans:                     # zone 6 (CASE-03 brooch_proof): the first of the answers the player owns
			if pool.has(str(a)):
				return str(a)
	return str(ans[0]) if Array(ans).size() > 0 else ""


## Is the chip right for the blank? any_of (zone 6, CASE-03 brooch_proof): any answer the board offers (owned).
static func case02_fits(b: Dictionary, level: String, pool: Dictionary, chip: String) -> bool:
	if bool(b.get("any_of", false)):
		var ans: Variant = b.get("answer", [])
		if typeof(ans) == TYPE_DICTIONARY:
			ans = ans.get(level, [])
		return chip != "" and Array(ans).has(chip) and pool.has(chip)
	return chip == case02_answer(b, level)


## placed: {blank: chip}. Easy (per_blank): every wrong blank is named; normal / hard (per_paragraph): the first
## paragraph with a wrong or empty blank → rule p1…p5 / verdict.
static func case02_check(v: Dictionary, level: String, owned: Callable, placed: Dictionary) -> Dictionary:
	var wrong: Array = []
	var first := ""
	var pool := case02_pool(v, level, owned)
	for row in case02_blanks(v, owned):
		if not case02_fits(row[2], level, pool, str(placed.get(row[1], ""))):
			wrong.append(row[1])
			if first == "":
				first = str(row[0])
	if wrong.is_empty():
		return _ok()
	return _bad(first, {"wrong": wrong})


# ------------------------------------------------------------ the answers (tests, smoke)

static func solution(data: GameData, pz: String, level: String, owned: Callable = Callable()) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-CONS-01":
			return [["hinges", "IT-OIL-CAN"], ["gap", "IT-POKER"]]
		"PZ-CONS-02":
			var placed := {}
			for p in cons02_pieces(v):
				if not str(p).begins_with("d"):
					placed[p] = {"sheet": str(p).substr(0, 1), "slot": int(str(p).substr(1)), "rot": 0, "flip": false}
			return placed
		"PZ-DOC-01":
			return [int(v["answer"]["shortfall"]), str(v["answer"]["dose"])]
		"PZ-DOC-02":
			return [Array(v["answer"]["left"]).duplicate(), Array(v["answer"]["right"]).duplicate()]
		"PZ-GAL-02":
			return int(v.get("cuckoo_weight", 0))
		"PZ-CONS-03":
			return cons03_answer(v)
		"PZ-MAZE-01":
			return Array(v.get("answer", [])).map(func(x: Variant) -> String: return str(x))
		"PZ-CASE-02":
			var out := {}
			var own := owned if owned.is_valid() else func(_s: String) -> bool: return true
			var pool := case02_pool(v, level, own)
			for row in case02_blanks(v, own):
				out[row[1]] = case02_answer(row[2], level, pool)
			return out
	return null


## A wrong answer of the same form (smoke: the first try is a mistake).
static func mistake(data: GameData, pz: String, level: String, owned: Callable = Callable()) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-CONS-01":
			return [["gap", "IT-POKER"]]
		"PZ-CONS-02":
			return {"a0": {"sheet": "a", "slot": 0, "rot": 0, "flip": false}, "b0": {"sheet": "a", "slot": 1, "rot": 0, "flip": false}}
		"PZ-DOC-01":
			return [int(v["answer"]["shortfall"]) + 5, str(v["answer"]["dose"])]
		"PZ-DOC-02":
			return [[], Array(v["answer"]["right"]).duplicate()]
		"PZ-GAL-02":
			for w in v.get("doctor_set", []):
				if int(w) != int(v.get("cuckoo_weight", 0)):
					return int(w)
		"PZ-CONS-03":
			var a := cons03_answer(v)
			a.append("1" if not a.has("1") else "4")
			return a
		"PZ-MAZE-01":
			return ["G", "X"]
		"PZ-CASE-02":
			var s: Dictionary = solution(data, pz, level, owned)
			s["verdict"] = "about_tarn" if level == "hard" else "about_drops"
			if level == "easy":
				s["verdict"] = ""
			return s
	return null
