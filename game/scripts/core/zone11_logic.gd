class_name Zone11
extends RefCounted
## Zone 11 «День 3, после обеда: ходы, лента ворот, рассадка, звонок Хальд» rules over GameState
## (docs/levels/slice-11-spec.md v0.3; brief 80–82): «Дальше» on the «Конец зоны 10» screen leads here — the kitchen,
## Ida gives Clara's lantern back (filled up), G-47; the two nodes of the passages (first steps — G-48), the latch of
## П34 from inside (once with Julian in the billiard room), the lodge (GATE-04) and the dining room (DIN-02) with
## Clara's line before their card, the topics «Ужин четырнадцатого» after DLG-DIN11-002, the call to Hald on the hall
## phone (SEC-03, GATE-04, DIN-02; a fade after DLG-HALD5-000D) → G-49; the maze (PASS-05) blocked without the
## periscope / a route, the valve before the call; П36 → the tower landing → «Конец зоны 11».
## Data: slices/slice_11.yaml (raw["slice11"]), progression.yaml (zone: 11), people/npcs.yaml. Pure logic —
## tests/test_zone11.gd.

const ENTER := "EV-ZONE11-ENTER"
const END := "EV-ZONE11-END"
const CALL := "EV-HALD-CALL"
const P34 := "EV-P34"
const PASS05 := "PZ-PASS-05"
## Set by enter(), cleared when the scene with Ida was played: a save in between plays it again.
const ENTRY_UNSEEN := "zone11.entry_unseen"
## The P34 scene with Julian was played (once).
const JULIAN_SEEN := "zone11.p34_julian"
## PASS-05: Clara stood at the valve before the call (the path kept; «Дальше» after the call).
const AT_VALVE := "zone11.at_valve"


static func slice11(data: GameData) -> Dictionary:
	return data.raw.get("slice11", {})


static func available(data: GameData) -> bool:
	return not slice11(data).get("enter", {}).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


static func _live(st: GameState) -> bool:
	return in_zone(st) and not st.has("ev." + END)


# ------------------------------------------------------------ the entry (spec 2.1)

## «Дальше» on «Конец зоны 10»: EV-ZONE11-ENTER, the kitchen, Ida with the lantern (no choices), G-47.
## Returns {to, lines, autosave, given}.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice11(st.data).get("enter", {})
	if not in_zone(st) and st.is_solved("PZ-BIL-03"):
		st.set_flag("zone11.bil03_before")                # BIL-03 was zone 10's (Ф-V-1 «кабинет»): not counted here
	for ev in en.get("events", [ENTER]):
		st.set_flag("ev." + str(ev))
	st.set_flag(ENTRY_UNSEEN)
	st.slice_ended = false
	var given: Array = st.solve(ENTER)
	for it in en.get("gives", []):
		if st.give(str(it)) != "":
			given.append(it)
	NpcLogic.refresh(st)
	return {"to": str(en.get("to", "VP-KIT-1")), "lines": Array(en.get("lines", [])).duplicate(),
		"autosave": bool(en.get("autosave", true)), "given": given}


## A save made on the «Конец зоны 10» screen goes on there (its «Дальше»); one made after it, outside zone 11 (or in
## the middle of the scene with Ida) — straight into zone 11.
static func pending_entry(st: GameState) -> bool:
	if not available(st.data):
		return false
	if st.has(ENTRY_UNSEEN):
		return true
	return st.has("ev." + str(Zone10.end_cfg(st.data).get("event", Zone10.END))) and not in_zone(st) and not st.slice_ended


static func entry_seen(st: GameState) -> void:
	st.flags.erase(ENTRY_UNSEEN)


## The hour on the hall clock: one time the whole zone (clock_15) — values EV-ZONE11-ENTER.hall_clock (15:00); the
## entry itself is after lunch (clock 13:30, spec 1). Without the key — the slice's clock hour.
static func clock_hour(st: GameState) -> int:
	if not in_zone(st):
		return 0
	var hc := str(st.data.values(ENTER, st.difficulty).get("hall_clock", ""))
	if hc.contains(":"):
		return int(hc.get_slice(":", 0))
	var h := 0
	for c in slice11(st.data).get("clock", []):
		if st.cond_ok(c.get("when")):
			h = maxi(h, int(c.get("hour", 15)))
	return h


## The first time in a node of the passages (slice_11.yaml first_enter).
static func on_enter(st: GameState, vp_id: String) -> Array:
	if not _live(st):
		return []
	var fe: Variant = slice11(st.data).get("first_enter", {}).get(vp_id)
	if fe == null or st.has("zone11.first." + vp_id):
		return []
	st.set_flag("zone11.first." + vp_id)
	return Array(fe).duplicate()


# ------------------------------------------------------------ П34 (spec 7.2)

static func p34_cfg(data: GameData) -> Dictionary:
	return slice11(data).get("p34", {})


## The latch of П34 from inside the passage: «Отодвинуть щеколду» → GT-P34, DLG-PASS-051; the first time Julian is in
## the billiard room — the scene «Вы… откуда?» once (Clara walks up into the room). {lines, given, to, scene}.
static func open_p34(st: GameState) -> Dictionary:
	var cfg := p34_cfg(st.data)
	var out := {"lines": [], "given": [], "to": "", "scene": []}
	if not _live(st):
		return out
	var gate := str(cfg.get("gate", "GT-P34"))
	if not st.gate_open(gate):
		st.set_flag("ev." + str(cfg.get("event", P34)))
		out["given"].append_array(st.solve(str(cfg.get("event", P34))))
		if not st.gate_open(gate):
			st.give(gate)
		out["lines"].append(str(cfg.get("open", "DLG-PASS-051")))
	out["to"] = "VP-BIL-1"
	if not st.has(JULIAN_SEEN) and NpcLogic.where(st, "JULIAN") != "":
		st.set_flag(JULIAN_SEEN)
		out["scene"] = Array(cfg.get("julian", [])).duplicate()
		for dl in ["JUL11N", "JUL11"]:                     # «…ваш ход» was the scene's last line — the intro (texts 5.5)
			st.set_flag("met." + dl)
			st.set_flag("greeted." + dl)
	NpcLogic.refresh(st)
	return out


static func p34_open(st: GameState) -> bool:
	return st.gate_open(str(p34_cfg(st.data).get("gate", "GT-P34")))


# ------------------------------------------------------------ before the cards (spec 3.2)

## A tap on the gate recorder / the place cards in zone 11: {} — not this zone's; {line} — Clara's thought before the
## card (no screen); {line, puzzle} — the line on entering the screen, then the screen. hs → PZ by progression.
static func before(st: GameState, hs_id: String) -> Dictionary:
	if not _live(st):
		return {}
	for pz in slice11(st.data).get("before", {}):
		var n := st.data.node(str(pz))
		if str(n.get("hotspot", "")) != hs_id:
			continue
		var cfg: Dictionary = slice11(st.data)["before"][pz]
		if st.is_solved(str(pz)):
			return {}
		if not st.cond_ok(cfg.get("missing")):
			return {"line": str(cfg.get("line", "")), "puzzle": ""}
		if not st.requirements_met(n):
			return {}
		return {"line": str(cfg.get("enter", "")), "puzzle": str(pz)}
	return {}


# ------------------------------------------------------------ the maze entry (spec 6.9)

## HS-PASS-MAZE before the conditions: the line of the first block missing (on hard — DLG-Z11-OPEN-H); "" — open.
static func maze_block(st: GameState) -> String:
	if not _live(st) or st.is_solved(PASS05):
		return ""
	for b in slice11(st.data).get("entry_blocks", []):
		var missing := false
		if b.has("missing"):
			missing = not st.cond_ok(b["missing"])
		elif b.has("missing_all"):
			missing = true
			for c in b["missing_all"]:
				if st.cond_ok(c):
					missing = false
		if missing:
			return str(b.get("hard", b.get("line", ""))) if st.difficulty == "hard" else str(b.get("line", ""))
	return ""


## The valve (6.9): passed only after the call. The screen asks it when Clara stands at V.
static func valve_open(st: GameState) -> bool:
	return st.cond_ok(slice11(st.data).get("valve", {}).get("needs", "ev." + CALL))


static func valve_blocked_line(data: GameData) -> String:
	return str(slice11(data).get("valve", {}).get("blocked", "DLG-P36-001"))


# ------------------------------------------------------------ the call to Hald (spec 6.8)

static func call_cfg(data: GameData) -> Dictionary:
	return slice11(data).get("hald_call", {})


static func call_ready(st: GameState) -> bool:
	return _live(st) and not st.has("ev." + CALL) and st.requirements_met({"requires": call_cfg(st.data).get("requires", {})})


## The hall phone in zone 11: {} — not this zone's (the old close-up); {line} — before the conditions; {} after the
## call too (no line, 6.8 [РЕШЕНИЕ ЛД]: the close-up of the phone as before); {call: [lines], fade_after} — the call.
static func phone(st: GameState) -> Dictionary:
	if not _live(st):
		return {}
	var cfg := call_cfg(st.data)
	if st.has("ev." + CALL):
		return {}
	if not call_ready(st):
		return {"line": str(cfg.get("before", "DLG-HALL11-001"))}
	return {"call": Array(cfg.get("lines", [])).duplicate(), "fade_after": str(cfg.get("fade_after", "")),
		"frame": str(cfg.get("frame", ""))}


## The call was heard to its end: EV-HALD-CALL (G-49), the fact of the call. Returns what was given.
static func call_done(st: GameState) -> Array:
	var cfg := call_cfg(st.data)
	st.set_flag("ev." + str(cfg.get("event", CALL)))
	for ln in cfg.get("lines", []):
		st.note_line(str(ln))
	var given: Array = st.solve(str(cfg.get("event", CALL)))
	NpcLogic.refresh(st)
	return given


# ------------------------------------------------------------ the testimonies (DIN-02 step 2, spec 6.7)

## The fact keys of «Люди» (notebook.yaml people.fact_keys) the player has now.
static func facts_known(st: GameState) -> Array:
	var out: Array = []
	for pid in st.data.ids("people"):
		for fk in st.data.people_entry(pid).get("fact_keys", []):
			if st.cond_ok(fk.get("when")):
				out.append(str(fk["key"]))
	return out


static func fact_known(st: GameState, key: String) -> bool:
	return facts_known(st).has(key)


# ------------------------------------------------------------ text params

static func num(x: Variant) -> String:
	return Zone6.num(x)


## Numbers of the zone-11 texts from values (spec 6.8, 8.1): {felix_back_time}, {telegram_time} ({route_words} — route_words, by the language).
static func text_params(data: GameData, level: String) -> Dictionary:
	var p := {}
	var tp: Dictionary = slice11(data).get("text_params", {})
	for k in tp:
		var path := str(tp[k]).split(".")
		if path.size() < 3:
			continue
		var cur: Variant = data.values(path[0], level)
		for i in range(2, path.size()):
			cur = cur.get(path[i]) if typeof(cur) == TYPE_DICTIONARY else null
		if cur != null:
			p[str(k)] = num(cur)
	return p


## {route_words} in the language of the text (B11): «направо, направо, прямо…» — the route of PASS-02 by the level.
static func route_words(data: GameData, level: String, lang: String) -> String:
	var words: Array = []
	for t in data.values("PZ-PASS-02", level).get("answer", []):
		var w: String = {"L": "left", "S": "straight", "R": "right"}.get(str(t), "straight")
		words.append(data.ui("pz.pass02.route." + w, lang))
	return (data.ui("pz.pass02.route.join", lang).strip_edges() + " ").join(words)


# ------------------------------------------------------------ the end of the zone (spec 7.3)

static func end_cfg(data: GameData) -> Dictionary:
	return slice11(data).get("end", {})


## PASS-05 solved — П36 open: the tower landing and the end.
static func end_ready(st: GameState) -> bool:
	return _live(st) and st.gate_open("GT-P36")


static func end_lines(data: GameData) -> Array:
	return Array(end_cfg(data).get("then", [])).duplicate()


## What is left (UI-END11-05): the bonus wire (PASS-01). On easy / normal — the name.
static func end_unsolved(st: GameState) -> Dictionary:
	var pz: Array = []
	for p in end_cfg(st.data).get("optional_card", []):
		if not st.is_solved(str(p)) and st.requirements_met(st.data.node(str(p))):
			pz.append(str(p))
	var names: Array = []
	if st.difficulty != "hard":
		for p in pz:
			names.append("pz.title." + str(p))
	return {"puzzles": pz, "names": names, "all_done": pz.is_empty()}


static func finish_zone(st: GameState) -> void:
	st.set_flag("ev." + str(end_cfg(st.data).get("event", END)))
	st.solve(END)
	NpcLogic.refresh(st)


## Statistics of the end screen (UI-END11-03/04): BIL-03 counts only when it was this zone's.
static func end_stats(st: GameState) -> Dictionary:
	var cfg := end_cfg(st.data)
	var pz: Array = Array(cfg.get("puzzles_counted", [])).duplicate()
	if st.has("zone11.bil03_before"):
		pz.erase("PZ-BIL-03")
	if st.is_solved("PZ-BOIL-04") and not st.is_solved("PZ-PASS-02"):
		pz.erase("PZ-PASS-02")                             # Ф-V-2: the burnt plans of zone 10 gave the route
	var n := 0
	for p in pz:
		if st.is_solved(p):
			n += 1
	var clues: Array = Array(cfg.get("clues_counted", [])).duplicate()
	if st.has("zone11.bil03_before"):
		clues.erase("CL-FELIX-2330")
	return {"puzzles": n, "puzzles_total": pz.size(), "clues": st.clues_found(clues)}
