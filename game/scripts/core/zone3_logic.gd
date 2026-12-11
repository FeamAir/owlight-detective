class_name Zone3
extends RefCounted
## Zone 3 «Вечер дня 1: библиотека, галерея, Юлиан» rules over GameState (docs/levels/slice-03-spec.md v0.3):
## the hand-over from zone 2 (no «Конец зоны 2» screen — EV-ZONE3-ENTER, the clock strikes six, EV-EVENING-1),
## derived progression (EV-P22 → the key, EV-JCONF → the slammed door, the supper bell), the numbers of the texts
## from values, the loan book, the end of the zone and its statistics.
## Data: slices/slice_03.yaml (raw["slice3"]), progression.yaml (zone: 3), people/npcs.yaml. Pure logic —
## tests/test_zone3.gd.

const ENTER := "EV-ZONE3-ENTER"
const EVENING := "EV-EVENING-1"
const BELL := "EV-SUPPER-BELL"


static func slice3(data: GameData) -> Dictionary:
	return data.raw.get("slice3", {})


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


## The zone-2 end hands over to zone 3 (slice_02.yaml end.handoff).
static func handoff(data: GameData) -> Dictionary:
	return Zone2.end_cfg(data).get("handoff", {})


# ------------------------------------------------------------ the entry (spec 2.1)

## The first touch of the library door with the key or of the stairs after П21 (both branches of zone 2 done):
## EV-ZONE2-END (G-07 closes), EV-ZONE3-ENTER, the clock strikes six (EV-EVENING-1, DLG-EVE-001, the melody),
## П16 opens (the billiard room), the library door uses the key (П20). res: kind zone3_enter {to, lines, sound}.
static func enter(st: GameState, hs_id: String, res: Dictionary) -> void:
	Zone2.finish_zone(st)
	NpcLogic.talk_goal_unlocks(st)          # saves from before the fix: EV-P21 is there, GT-P21 was never given (QA r1 Р5)
	var en: Dictionary = slice3(st.data).get("enter", {})
	for ev in en.get("events", []):
		st.set_flag("ev." + str(ev))
	for g in en.get("gates", []):
		st.give(str(g))
	var door: Dictionary = en.get("by_door", {}).get(hs_id, {})
	if str(door.get("gate", "")) != "":
		st.give(str(door["gate"]))
	var it := str(door.get("item", ""))
	if it != "" and bool(door.get("consumes", false)):
		st.remove_item(it)
	res["kind"] = "zone3_enter"
	res["to"] = str(door.get("to", ""))
	for ln in en.get("lines", []):
		Interactions._add_line(res, ln)
	if str(en.get("sound", "")) != "":
		res["sound"] = str(en["sound"])
	NpcLogic.refresh(st)


# ------------------------------------------------------------ derived progression

## After any change: the events of the talks give what their nodes unlock (EV-P22 → IT-JUL-KEY, GT-P22; EV-JCONF →
## CL-STUDY-SLAM), a text read from a reward says its line (after_read_line), the supper bell rings when F2, clue 4
## and the admission are there. Returns {given: [ids], lines: [line ids], sound: ""}.
static func update(st: GameState) -> Dictionary:
	var out := {"given": [], "lines": [], "sound": ""}
	if not in_zone(st):
		return out
	for id in st.data.node_order:
		var n := st.data.node(id)
		if int(n.get("zone", 0)) != 3 or str(n.get("kind", "")) != "event" or st.is_solved(id) or id == BELL:
			continue
		if st.has("ev." + id):
			out["given"].append_array(st.solve(id))
	for did in st.documents:
		var ln: Variant = st.data.document(str(did)).get("after_read_line")
		if ln != null and st.data.has_line(str(ln)) and not st.has("line." + str(ln)):
			st.note_line(str(ln))
			out["lines"].append(str(ln))
	var bell := st.data.node(BELL)
	if not bell.is_empty() and not st.has("ev." + BELL) and st.requirements_met(bell):
		st.set_flag("ev." + BELL)
		st.solve(BELL)
		for ln in bell.get("lines", []):
			out["lines"].append(str(ln))
		out["sound"] = str(bell.get("sound", ""))
		NpcLogic.refresh(st)       # Martha goes to the hall under the bell (the player is elsewhere or the talk covers it)
	return out


# ------------------------------------------------------------ the numbers of the texts (spec 10.1)

static func _num(x: Variant) -> String:
	if typeof(x) == TYPE_FLOAT and float(x) == floorf(float(x)):
		return str(int(x))
	return str(x)


## {iou_sum}, {money}, {debt_club}, {debt_tailor}, {debt_pawn}, {plans_date}, {shelf_label}, {safe_code},
## {pocketed}, {veronica_year} of a level.
static func text_params(data: GameData, level: String) -> Dictionary:
	var p := {}
	var study := data.values("PZ-STUDY-04", level)
	if study.has("iou_sum"):
		p["iou_sum"] = _num(study["iou_sum"])
	var jul := data.values("PZ-JUL-01", level)
	if jul.has("money"):
		p["money"] = _num(jul["money"])
	var debts: Dictionary = jul.get("debts", {})
	for k in debts:
		p["debt_" + str(k)] = _num(debts[k])
	var lib01 := data.values("PZ-LIB-01", level)
	if lib01.has("plans_date"):
		p["plans_date"] = str(lib01["plans_date"])
	var lib04 := data.values("PZ-LIB-04", level)
	if lib04.has("answer"):
		p["shelf_label"] = str(lib04["answer"])
	var bil := data.values("PZ-BIL-01", level)
	if bil.has("code"):
		p["safe_code"] = ", ".join(Array(bil["code"]).map(func(x: Variant) -> String: return "%02d" % int(x)))
	if bil.has("balls_on_cloth"):
		p["pocketed"] = str(Zone3Puzzles.bil01_pocketed(bil))
	var mus := data.values("PZ-MUS-02", level)
	if mus.has("veronica_year"):
		p["veronica_year"] = _num(mus["veronica_year"])
	return p


# ------------------------------------------------------------ the loan book (spec 6.2, builder loanbook)

## Rows of the loan book of a level: «label · title · date · who · ✓/—», pages split by a rule line. `tr` — the
## string lookup (Game.t).
static func loanbook_text(data: GameData, level: String, tr: Callable) -> String:
	var v := data.values("PZ-LIB-01", level)
	var entries: Array = v.get("loan_entries", [])
	var pages := maxi(1, int(v.get("pages", 1)))
	var per := ceili(float(entries.size()) / pages)
	var out: Array = [str(tr.call("doc.lib.loanbook.cols", {}))]
	for i in entries.size():
		if i > 0 and per > 0 and i % per == 0:
			out.append("— %d —" % (i / per + 1))
		var e: Dictionary = entries[i]
		out.append(str(tr.call("doc.lib.loanbook.row", {"label": str(e.get("label", "")),
			"title": str(tr.call(str(e.get("title_key", "")), {})), "date": str(e.get("date", "")),
			"who": str(tr.call("who." + str(e.get("who", "")), {})), "returned": "✓" if bool(e.get("returned", false)) else "—"})))
	return "\n".join(out)


# ------------------------------------------------------------ the end of the zone (spec 2.2 п. 13)

static func end_cfg(data: GameData) -> Dictionary:
	return slice3(data).get("end", {})


static func end_ready(st: GameState) -> bool:
	return st.requirements_met({"requires": end_cfg(st.data).get("requires", {})})


## Bonuses left at the end (the confirm card UI-END3-05): {puzzles, rooms (easy, normal), all_done}.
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


## Statistics of the end screen (UI-END3-03/04).
static func end_stats(st: GameState) -> Dictionary:
	var cfg := end_cfg(st.data)
	var pz: Array = cfg.get("puzzles_counted", [])
	var n := 0
	for p in pz:
		if st.is_solved(p):
			n += 1
	return {"puzzles": n, "puzzles_total": pz.size(), "clues": st.clues_found(cfg.get("clues_counted", []))}


static func finish_zone(st: GameState) -> void:
	st.set_flag("ev." + str(end_cfg(st.data).get("event", "EV-ZONE3-END")))


## «Остаться» on the confirm card: the end event is taken back (Martha stays in the hall, her «Дальше» ends again).
static func cancel_end(st: GameState) -> void:
	st.flags.erase("ev." + str(end_cfg(st.data).get("event", "EV-ZONE3-END")))


# ------------------------------------------------------------ the notebook

## The title key of a clue card now: the first text_when that holds (CL-WORKSHOP-SIGNS after Tarn's note: «Знаки
## двери мастерской», spec 6.3 «После решения»), else `text`.
static func clue_text_key(st: GameState, id: String) -> String:
	var c := st.data.clue(id) if st else {}
	if st:
		for tw in c.get("text_when", []):
			if st.cond_ok(tw.get("when")):
				return str(tw.get("text", c.get("text", id)))
	return str(c.get("text", id))
