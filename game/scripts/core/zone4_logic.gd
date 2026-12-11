class_name Zone4
extends RefCounted
## Zone 4 «Ужин, доктор, ночь 1» rules over GameState (docs/levels/slice-04-spec.md v0.4): the hand-over from zone 3
## (no «Конец зоны 3» screen — Martha's «Дальше» starts the supper scene, the clock strikes eight), derived progression
## (EV-P23 → the doctor's room, the clock of the hall), the doctor's scales, the numbers of the texts from values, the
## built documents (journal, prescriptions, watering chart), the end of the zone («Ночь 1») and its statistics.
## Data: slices/slice_04.yaml (raw["slice4"]), progression.yaml (zone: 4), people/npcs.yaml. Pure logic —
## tests/test_zone4.gd.

const ENTER := "EV-ZONE4-ENTER"
const SUPPER := "EV-SUPPER"
const AFTER := "EV-AFTER-SUPPER"
const NIGHT := "EV-NIGHT1"
const SCALES := "ACT-DOC-SCALES"
## Set by enter(), cleared when the supper scene has been seen to its end: a save in between replays it (QA r1 С6).
const SUPPER_UNSEEN := "zone4.supper_unseen"
## Locations of zone 4 inside the house (the garden and the maze are outdoors).
const HOUSE_LOCS := ["LOC-DOC", "LOC-CONS"]


static func slice4(data: GameData) -> Dictionary:
	return data.raw.get("slice4", {})


static func available(data: GameData) -> bool:
	return not slice4(data).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


# ------------------------------------------------------------ the entry (spec 2.1)

## Martha's «Дальше» in the hall (EV-ZONE3-END) when zone 4 is in the data: EV-ZONE4-ENTER, EV-SUPPER, EV-AFTER-SUPPER,
## П08 (the garden gate), the doctor in the drawing room, Martha in the kitchen. Returns what the screen plays:
## {scene: [line ids], frame, to, lines (after the scene: the clock strikes eight), sound, autosave}.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice4(st.data).get("enter", {})
	for ev in en.get("events", []):
		st.set_flag("ev." + str(ev))
	for g in en.get("gates", []):
		st.give(str(g))
	var sc: Dictionary = en.get("scene", {})
	if not Array(sc.get("lines", [])).is_empty():
		st.set_flag(SUPPER_UNSEEN)
	NpcLogic.refresh(st)
	return {"scene": Array(sc.get("lines", [])).duplicate(), "frame": str(sc.get("frame", "")),
		"to": str(en.get("to", "VP-DIN-1")), "lines": Array(en.get("lines", [])).duplicate(),
		"sound": str(en.get("sound", "")), "autosave": bool(en.get("autosave", true))}


## A save made on the «Конец зоны 3» screen of an earlier build (or between the end and the supper): the game goes on
## into zone 4.
## Also a save made during the supper scene (the game was closed before its end, QA zone 4 r1 С6): the scene plays again
## (enter() only sets what is set already).
static func pending_entry(st: GameState) -> bool:
	if available(st.data) and st.has(SUPPER_UNSEEN):
		return true
	return available(st.data) and st.has("ev." + Zone3.end_cfg(st.data).get("event", "EV-ZONE3-END")) and not in_zone(st)


## The supper scene has been seen to its end.
static func supper_seen(st: GameState) -> void:
	st.flags.erase(SUPPER_UNSEEN)


# ------------------------------------------------------------ derived progression

## After any change: the events of the talks give what their nodes unlock (EV-P23 → GT-P23, CL-DOC-SLEEP), a text read
## from a reward says its line. Returns {given: [ids], lines: [line ids], sound: ""}.
static func update(st: GameState) -> Dictionary:
	var out := {"given": [], "lines": [], "sound": ""}
	if not in_zone(st):
		return out
	for id in st.data.node_order:
		var n := st.data.node(id)
		if int(n.get("zone", 0)) != 4 or str(n.get("kind", "")) != "event" or st.is_solved(id) or id == NIGHT:
			continue
		if st.has("ev." + id):
			out["given"].append_array(st.solve(id))
	return out


## The hour on the hall clock (spec 7.1): 19 at supper, 20 after it, 21 with the orangery open, 22 at the end.
static func clock_hour(st: GameState) -> int:
	var h := 19
	for c in slice4(st.data).get("clock", []):
		if st.cond_ok(c.get("when")):
			h = maxi(h, int(c.get("hour", 19)))
	return h


# ------------------------------------------------------------ the doctor's scales (spec 6.5, 8.1)

## The doctor's set of weights (values PZ-GAL-02.doctor_set).
static func doctor_set(data: GameData, level: String) -> Array:
	return Array(data.values("PZ-GAL-02", level).get("doctor_set", [])).map(func(x: Variant) -> int: return int(x))


## The weight in Clara's hands (0 — none). One at a time: taking another puts the first back in the box.
static func held_weight(st: GameState) -> int:
	if not st.has("has.IT-DOC-WEIGHT"):
		return 0
	return int(st.puzzle_progress.get(SCALES, {}).get("weight", 0))


static func take_weight(st: GameState, mass: int) -> void:
	st.puzzle_progress[SCALES] = {"weight": mass}
	if not st.has("has.IT-DOC-WEIGHT"):
		st.give("IT-DOC-WEIGHT")


static func put_weight_back(st: GameState) -> void:
	st.puzzle_progress.erase(SCALES)
	st.remove_item("IT-DOC-WEIGHT")


## Hard: the cuckoo weight on the left pan, doctor's weights on the right — level when the sums are equal.
static func scales_level(st: GameState, right: Array) -> bool:
	var v := st.data.values("PZ-GAL-02", st.difficulty)
	var s := 0
	for x in right:
		s += int(x)
	return s == int(v.get("cuckoo_weight", -1))


# ------------------------------------------------------------ the numbers of the texts (spec 10.1)

static func _num(x: Variant) -> String:
	if typeof(x) == TYPE_FLOAT and float(x) == floorf(float(x)):
		return str(int(x))
	return str(x)


## {received}, {received_date}, {drops_per_ml}, {vial_reading}, {expected}, {shortfall}, {bag_in}, {bag_out},
## {dose_g} of a level.
static func text_params(data: GameData, level: String) -> Dictionary:
	var p := {}
	var d1 := data.values("PZ-DOC-01", level)
	for k in ["received", "received_date", "drops_per_ml", "vial_reading", "expected"]:
		if d1.has(k):
			p[k] = _num(d1[k])
	if d1.has("answer"):
		p["shortfall"] = _num(d1["answer"].get("shortfall", ""))
	var bag: Dictionary = d1.get("bag", {})
	if bag.has("in"):
		p["bag_in"] = str(bag["in"])
	if bag.has("out"):
		p["bag_out"] = str(bag["out"])
	var d2 := data.values("PZ-DOC-02", level)
	if d2.has("recipe_sleep"):
		p["dose_g"] = _num(d2["recipe_sleep"].get("dose_g", ""))
	return p


# ------------------------------------------------------------ built documents (notebook.yaml builder)

## The doctor's journal of a level: the drug line, the ml line, the rows (ml, struck), the bag line, the check line.
static func journal_text(data: GameData, level: String, tr: Callable) -> String:
	var v := data.values("PZ-DOC-01", level)
	var prm := text_params(data, level)
	var out: Array = [str(tr.call("doc.cord.journal.drug", prm)), str(tr.call("doc.cord.journal.ml", prm)),
		str(tr.call("doc.cord.journal.cols", {}))]
	for e in v.get("entries", []):
		var row := {"date": str(e.get("date", "")), "who": str(tr.call("journal.who." + str(e.get("who", "")), {})),
			"drops": _num(e.get("drops", "")), "ml": _num(e.get("ml", ""))}
		var key := "doc.cord.journal.row"
		if bool(e.get("struck", false)):
			key = "doc.cord.journal.row_struck"
		elif e.get("ml") != null:
			key = "doc.cord.journal.row_ml"
		out.append(str(tr.call(key, row)))
	var left: Array = v.get("left_column", [])
	if not left.is_empty():                          # easy: the remaining column is filled in
		out.append("%s: %s" % [str(tr.call("doc.cord.journal.col_left", {})), ", ".join(left.map(func(x: Variant) -> String: return _num(x)))])
	out.append(str(tr.call("doc.cord.journal.bag", prm)))
	out.append(str(tr.call("doc.cord.journal.check", prm)))
	return "\n".join(out)


## The dose table of the journal (DOC-01): «dose — N кап.».
static func dose_rows(data: GameData, level: String, tr: Callable) -> Array:
	var out: Array = []
	var t: Dictionary = data.values("PZ-DOC-01", level).get("dose_table", {})
	for k in t:
		out.append([str(k), str(tr.call("doc.cord.doses.row", {"dose": str(tr.call("dose." + str(k), {})), "drops": _num(t[k])}))])
	return out


## The prescriptions under the glass of the medicine chest (DOC-02); hard — without names (values names: false).
static func kit_table_text(data: GameData, level: String, tr: Callable) -> String:
	var v := data.values("PZ-DOC-02", level)
	var out: Array = [str(tr.call("doc.kit.table.cols", {}))]
	for r in v.get("recipes", []):
		var named := bool(v.get("names", true))
		var name := str(tr.call("kit.name." + str(r.get("name", "")), {})) if named else ""
		var row := str(tr.call("doc.kit.table.row", {"name": name, "a": _num(r.get("a", "")), "b": _num(r.get("b", "")),
			"dose_g": _num(r.get("dose_g", ""))}))
		if not named:                                # hard: the row is the pictogram and the numbers (QA zone 4 r1 С3)
			row = row.trim_prefix(" — ").trim_prefix("— ").strip_edges()
		out.append(row)
	return "\n".join(out)


## The watering chart of the orangery (CONS-03): one row per plant with its rule; hard — the last ticks.
static func schedule_text(data: GameData, level: String, tr: Callable) -> String:
	var v := data.values("PZ-CONS-03", level)
	var out: Array = []
	var rules: Dictionary = v.get("rules", {})
	var keys: Array = rules.keys()
	keys.sort_custom(func(a: Variant, b: Variant) -> bool: return int(str(a)) < int(str(b)))
	var last: Dictionary = v.get("last_ticks", {})
	for p in keys:
		var r: Dictionary = rules[p]
		var rule := str(tr.call("cons.rule." + str(r.get("kind", "")), {"k": _num(r.get("k", "")),
			"days": ", ".join(Array(r.get("days", [])).map(func(x: Variant) -> String: return _num(x)))}))
		var lt: Variant = last.get(str(p), null)
		if lt != null:
			rule += " (✓ %s)" % _num(lt)
		out.append(str(tr.call("doc.cons.schedule.row", {"n": str(p), "rule": rule})))
	return "\n".join(out)


# ------------------------------------------------------------ the board CASE-02 (spec 6.8)

## Is a chip / blank source owned now (CL- found, DOC- read, line. heard, PZ- solved, always)?
static func owned(st: GameState, src: String) -> bool:
	if src == "always" or src == "":
		return true
	if src.begins_with("CL-"):
		return st.has("has_clue." + src)
	if src.begins_with("DOC-"):
		return st.has("has_doc." + src)
	if src.begins_with("line."):
		return st.has(src)
	if src.begins_with("PZ-") or src.begins_with("EV-"):
		return st.is_solved(src)
	return st.has(src)


static func owned_fn(st: GameState) -> Callable:
	return func(src: String) -> bool: return owned(st, src)


# ------------------------------------------------------------ the end of the zone (spec 2.2 п. 9)

static func end_cfg(data: GameData) -> Dictionary:
	return slice4(data).get("end", {})


static func end_ready(st: GameState) -> bool:
	return st.requirements_met({"requires": end_cfg(st.data).get("requires", {})})


## The frames of «Ночь 1»: [{frame, lines}].
static func night_frames(data: GameData) -> Array:
	return end_cfg(data).get("scene", {}).get("frames", [])


## Bonuses left at the end (the confirm card UI-END4-05): {puzzles, rooms (easy, normal), all_done}.
static func end_unsolved(st: GameState) -> Dictionary:
	var conf: Dictionary = end_cfg(st.data).get("confirm_if_unsolved", {})
	var pz: Array = []
	var rooms: Array = []
	for p in conf.get("puzzles", []):
		if st.is_solved(p):
			continue
		pz.append(p)
		var loc := str(st.data.node(p).get("location", ""))
		if bool(conf.get("list_unsolved", {}).get(st.difficulty, false)) and loc != "" and not rooms.has(loc):
			rooms.append(loc)
	return {"puzzles": pz, "rooms": rooms, "all_done": pz.is_empty()}


## Statistics of the end screen (UI-END4-03/04).
static func end_stats(st: GameState) -> Dictionary:
	var cfg := end_cfg(st.data)
	var pz: Array = cfg.get("puzzles_counted", [])
	var n := 0
	for p in pz:
		if st.is_solved(p):
			n += 1
	return {"puzzles": n, "puzzles_total": int(cfg.get("stats_total", pz.size())),
		"clues": st.clues_found(cfg.get("clues_counted", []))}


static func finish_zone(st: GameState) -> void:
	st.set_flag("ev." + str(end_cfg(st.data).get("event", "EV-ZONE4-END")))
	# hard: the cuckoo weight taken off for weighing and never hung back (the key came from the orangery) goes back
	# on its hook for the night — the clock is whole again (QA zone 4 r1 N9)
	if st.inventory.has("IT-CUCKOO-WEIGHT"):
		st.remove_item("IT-CUCKOO-WEIGHT")
		st.flags.erase("taken.IT-CUCKOO-WEIGHT")


## «Остаться» on the confirm card: Night 1 is taken back (Martha stays in the hall, her «Дальше» ends again).
static func cancel_end(st: GameState) -> void:
	st.flags.erase("ev." + NIGHT)
	st.flags.erase("ev." + str(end_cfg(st.data).get("event", "EV-ZONE4-END")))
