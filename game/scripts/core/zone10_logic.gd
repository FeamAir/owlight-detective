class_name Zone10
extends RefCounted
## Zone 10 «Утро дня 3: погреб, котельная, вход в ходы» rules over GameState (docs/levels/slice-10-spec.md v0.3;
## brief 78, 79): the morning after «Ночь 2» — «Дальше» on the «Конец зоны 9» screen leads here: the kitchen, Martha
## with the laundry (a scene without choices: the sheet stolen from Ida, the bread, the laundry list, the cellar key),
## G-42; the cellar door opens by itself with the key (П24, hotspots.yaml), the boiler-room door by the valve key after
## the gauges (CEL-05 → П31), the threshold of a passage (П33 / П32) — a close-up and Clara's thought until Martha is
## touched; lunch (F6, the crumbs and a way into the passages) → Martha's bell → «Садитесь» → «Конец зоны 10».
## Data: slices/slice_10.yaml (raw["slice10"]), progression.yaml (zone: 10), people/npcs.yaml. Pure logic —
## tests/test_zone10.gd.

const ENTER := "EV-ZONE10-ENTER"
const END := "EV-ZONE10-END"
const LUNCH := "EV-Z10-LUNCH"
const SIT := "EV-Z10-SIT"
const CEL05 := "PZ-CEL-05"
## Set by enter(), cleared when the morning scene was played: a save in between plays it again.
const ENTRY_UNSEEN := "zone10.entry_unseen"


static func slice10(data: GameData) -> Dictionary:
	return data.raw.get("slice10", {})


static func available(data: GameData) -> bool:
	return not slice10(data).get("enter", {}).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


static func _live(st: GameState) -> bool:
	return in_zone(st) and not st.has("ev." + END)


# ------------------------------------------------------------ the entry (spec 2.1, 7.2)

## «Дальше» on the «Конец зоны 9» screen: EV-ZONE10-ENTER, the morning scene in the kitchen (no choices) — its gives
## (the stolen sheet, the bread, the laundry list, the cellar key, Q-GREASE), G-42. Returns {to, lines, autosave,
## given}.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice10(st.data).get("enter", {})
	for ev in en.get("events", [ENTER]):
		st.set_flag("ev." + str(ev))
	st.set_flag(ENTRY_UNSEEN)
	st.slice_ended = false
	var given: Array = st.solve(ENTER)
	var mo := morning_cfg(st.data)
	for it in mo.get("gives", []):
		if st.give(str(it)) != "":
			given.append(it)
	var q := str(mo.get("question", ""))
	if q != "" and st.give_question(q):
		given.append(q)
	NpcLogic.refresh(st)
	return {"to": str(en.get("to", "VP-KIT-1")), "lines": Array(mo.get("lines", [])).duplicate(),
		"autosave": bool(en.get("autosave", true)), "given": given}


static func morning_cfg(data: GameData) -> Dictionary:
	return slice10(data).get("morning", {})


## A save made on the «Конец зоны 9» screen goes on there (its «Дальше»); one made after it, outside zone 10 (or in
## the middle of the morning scene) — straight into zone 10.
static func pending_entry(st: GameState) -> bool:
	if not available(st.data):
		return false
	if st.has(ENTRY_UNSEEN):
		return true
	return st.has("ev." + str(Zone9.end_cfg(st.data).get("event", Zone9.END))) and not in_zone(st) and not st.slice_ended


static func entry_seen(st: GameState) -> void:
	st.flags.erase(ENTRY_UNSEEN)


## The hour on the hall clock: nine, one o'clock after the bell.
static func clock_hour(st: GameState) -> int:
	var h := 0
	for c in slice10(st.data).get("clock", []):
		if st.cond_ok(c.get("when")):
			h = maxi(h, int(c.get("hour", 9)))
	return h


## The first time in the cellar / the boiler room (slice_10.yaml first_enter).
static func on_enter(st: GameState, vp_id: String) -> Array:
	if not _live(st):
		return []
	var fe: Variant = slice10(st.data).get("first_enter", {}).get(vp_id)
	if fe == null or st.has("zone10.first." + vp_id):
		return []
	st.set_flag("zone10.first." + vp_id)
	return Array(fe).duplicate()


# ------------------------------------------------------------ the boiler-room door (spec 3.2, 6.3)

## A tap on the heavy door in the cellar: before the gauges — «Не поддаётся» (with the valve key — «шток не идёт»);
## after CEL-04 the valve key goes on the stem by itself (CEL-05 → GT-P31) and Clara walks in. {handled, lines,
## given, to}.
static func boiler_door(st: GameState) -> Dictionary:
	var out := {"handled": false, "lines": [], "given": [], "to": ""}
	if not in_zone(st):
		return out
	var cfg: Dictionary = slice10(st.data).get("boiler_door", {})
	out["handled"] = true
	var gate := str(cfg.get("gate", "GT-P31"))
	if not st.gate_open(gate):
		var has_key := st.inventory.has(str(cfg.get("item", "IT-VALVE-KEY")))
		if not st.is_solved(str(cfg.get("needs", "PZ-CEL-04"))) or not has_key:
			out["lines"].append(str(cfg.get("shut", "")))
			if has_key:
				out["lines"].append(str(cfg.get("stuck", "")))
			return out
		var pz := str(cfg.get("puzzle", CEL05))
		st.record_attempt(pz, true)
		out["given"].append_array(st.solve(pz))
		out["lines"].append(str(cfg.get("open", "")))
	out["to"] = str(cfg.get("to", "VP-BOIL-1"))
	return out


# ------------------------------------------------------------ the threshold of a passage (spec 7.3)

## A tap on the open passage (the rack П33 / the bookcase П32) before Martha's «Садитесь»: the close-up by the light of
## Clara's lantern and her thought on the first thing not done (hard — one line; everything done — THRESH).
## {} — not a threshold now. {picture, line}.
static func threshold(st: GameState, hs_id: String) -> Dictionary:
	if not _live(st):
		return {}
	var s10 := slice10(st.data)
	var th: Dictionary = s10.get("thresholds", {}).get(hs_id, {})
	if th.is_empty() or not st.gate_open(str(th.get("gate", ""))):
		return {}
	return {"picture": str(th.get("picture", "")), "line": threshold_line(st)}


static func threshold_line(st: GameState) -> String:
	var s10 := slice10(st.data)
	for n in s10.get("threshold", []):
		if not st.has(str(n.get("missing", ""))):
			if st.difficulty == "hard" and s10.has("threshold_hard"):
				return str(s10["threshold_hard"])
			return str(n.get("line", ""))
	return str(s10.get("threshold_done", ""))


# ------------------------------------------------------------ lunch (spec 7.3)

static func lunch_cfg(data: GameData) -> Dictionary:
	return slice10(data).get("lunch", {})


## After a solve (or a gate opened): F6, the crumbs and a way into the passages → Martha's bell from upstairs, the hall
## clock strikes one, G-46. {line, sound, given} or {}.
static func after_solved(st: GameState, _pz: String = "") -> Dictionary:
	if not _live(st) or st.has("ev." + LUNCH):
		return {}
	var cfg := lunch_cfg(st.data)
	if not st.requirements_met({"requires": cfg.get("requires", {})}):
		return {}
	st.set_flag("ev." + LUNCH)
	var given: Array = st.solve(LUNCH)
	NpcLogic.refresh(st)
	var lines: Array = cfg.get("lines", [])
	return {"line": str(lines[0]) if not lines.is_empty() else "", "sound": str(cfg.get("sound", "")), "given": given}


## Clara's thoughts right after a solve, after its on_solved_line (slice_10.yaml solved_lines).
static func solved_lines(st: GameState, pz: String) -> Array:
	if not in_zone(st):
		return []
	return Array(slice10(st.data).get("solved_lines", {}).get(pz, [])).duplicate()


# ------------------------------------------------------------ text params

static func num(x: Variant) -> String:
	return Zone6.num(x)


## Numbers of the zone-10 texts from values (slice-10-spec 9, 10.4): {lunch_time}, {felix_back_time},
## {gate_evening}, {route_valve} / {route_tower} (the outlets of the level).
static func text_params(data: GameData, level: String) -> Dictionary:
	var p := {}
	for k in slice10(data).get("text_params", {}):
		var path := str(slice10(data)["text_params"][k]).split(".")
		if path.size() < 3:
			continue
		var cur: Variant = data.values(path[0], level)
		for i in range(2, path.size()):            # path[1] is the "all" block — values() has merged it
			if typeof(cur) == TYPE_DICTIONARY:
				cur = cur.get(path[i])
			elif typeof(cur) == TYPE_ARRAY and path[i].is_valid_int() and int(path[i]) < Array(cur).size():
				cur = cur[int(path[i])]
			else:
				cur = null
		if cur != null:
			p[str(k)] = num(cur)
	var o: Dictionary = data.values("PZ-BOIL-03", level).get("outlets", {})
	if not o.is_empty():
		p["route_valve"] = num(o.get("valve", 0))
		p["route_tower"] = num(o.get("tower", 0))
	return p


# ------------------------------------------------------------ the end of the zone (spec 7.3)

static func end_cfg(data: GameData) -> Dictionary:
	return slice10(data).get("end", {})


static func end_ready(st: GameState) -> bool:
	return _live(st) and st.has("ev." + LUNCH)


## What is left below (UI-END10-05…07): BOIL-04 and the other branch of Ф-V-1 (if its first step was not done, it is
## not named — the branch is not a «puzzle left»). On easy / normal — the names.
static func end_unsolved(st: GameState) -> Dictionary:
	var cfg := end_cfg(st.data)
	var pz: Array = []
	for p in cfg.get("confirm_if_unsolved", []):
		if not st.is_solved(str(p)):
			pz.append(str(p))
	if bool(cfg.get("confirm_other_branch", false)):
		for br in [["GT-P33", ["PZ-BIL-03", "PZ-STUDY-06"]], ["GT-P32", ["PZ-CEL-01", "PZ-CEL-03"]]]:
			if st.gate_open(str(br[0])):
				for p in br[1]:
					if not st.is_solved(str(p)) and st.requirements_met(st.data.node(str(p))):
						pz.append(str(p))
	var names: Array = []
	if st.difficulty != "hard":
		for p in pz:
			names.append("pz.title." + str(p))
	return {"puzzles": pz, "names": names, "all_done": pz.is_empty()}


## «Остаться» on the confirm card: Martha's «Садитесь» is taken back.
static func cancel_end(st: GameState) -> void:
	st.flags.erase("ev." + SIT)
	st.flags.erase("met.END10")
	NpcLogic.refresh(st)


## Martha's «Садитесь» was heard: Clara's thought before the end (slice_10.yaml end.then).
static func end_lines(data: GameData) -> Array:
	return Array(end_cfg(data).get("then", [])).duplicate()


static func finish_zone(st: GameState) -> void:
	st.set_flag("ev." + str(end_cfg(st.data).get("event", END)))
	st.solve(END)
	NpcLogic.refresh(st)


## Statistics of the end screen (UI-END10-03/04).
static func end_stats(st: GameState) -> Dictionary:
	var cfg := end_cfg(st.data)
	var pz: Array = cfg.get("puzzles_counted", [])
	var n := 0
	for p in pz:
		if st.is_solved(p):
			n += 1
	return {"puzzles": n, "puzzles_total": int(cfg.get("stats_total", pz.size())),
		"clues": st.clues_found(cfg.get("clues_counted", []))}
