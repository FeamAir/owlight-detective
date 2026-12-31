class_name Zone2
extends RefCounted
## Zone 2 «Дом, первый этаж, акт I» rules over GameState (docs/levels/slice-02-spec.md v1.0): the house zones that
## zone 1 did not have (take, door, zone_end, door_dialog, close-ups with child zones), CL-BARREL in either order,
## EV-P21-READY, the entry into the house (EV-ZONE2-ENTER), fronts by room, the end of the zone and its statistics.
## Data: slices/slice_02.yaml (raw["slice2"]), world/hotspots.yaml + viewpoints.yaml (zone kinds take, door, zone_end, door_dialog,
## data_build), progression.yaml (zone: 2), people/npcs.yaml. Pure logic — tests/test_zone2_flow.gd.

const ENTER := "EV-ZONE2-ENTER"


static func slice2(data: GameData) -> Dictionary:
	return data.raw.get("slice2", {})


static func in_house(st: GameState) -> bool:
	return st.has("ev." + ENTER)


## A zone of the house (its viewpoint is in a location of zone 2).
static func house_hotspot(data: GameData, hs_id: String) -> bool:
	var vp := data.viewpoint(str(data.hotspot(hs_id).get("vp", "")))
	var loc := str(vp.get("location", ""))
	return loc in Array(slice2(data).get("locations", [])) or loc in Array(Zone3.slice3(data).get("locations", [])) \
		or loc in Zone4.HOUSE_LOCS


# ------------------------------------------------------------ zone kinds (Interactions.tap_hotspot)

## Handles the zone-2 kinds of a zone or state `a` of zone `hs_id`. Returns true when handled.
static func tap_kind(st: GameState, hs_id: String, a: Dictionary, res: Dictionary) -> bool:
	match str(a.get("kind", "")):
		"take":
			# v2.0-C.1 (owner notes 5, 11): the pick-up card — «Взять» / «Оставить»; the thing vanishes when taken
			var it := str(a.get("item", ""))
			res["kind"] = "line"
			Interactions._add_line(res, a.get("line"))
			if it != "" and not st.has("taken." + it):
				res["kind"] = "pickup"
				res["item"] = it
			return true
		"door":
			open_door(st, a, res, hs_id)
			return true
		"zone_end":
			if st.cond_ok(a.get("requires")):
				if end_ready(st) and not Zone3.handoff(st.data).is_empty():
					# decision 55 / slice-03-spec 2.1: the continuous game — zone 3 begins at this door (no end screen);
					# brief 97 п. 2: a bonus of zone 2 left — first the confirm card (UI-END2-05…08), as in the other zones
					var u := end_unsolved(st, hs_id)
					if u["all_done"]:
						Zone3.enter(st, hs_id, res)
					else:
						res["kind"] = "zone3_enter_confirm"
						res["unseen_zones"] = u["rooms"]
						res["optional_zones"] = u["optional_rooms"]
				elif end_ready(st):
					zone_end(st, hs_id, res)
				else:
					# v2.0-B.3: this door is open, the other branch is not done — one line, the door stays shut
					res["kind"] = "line"
					Interactions._add_line(res, early_line(st, hs_id))
			else:
				var el: Dictionary = a.get("else", {})
				res["kind"] = "locked"
				Interactions._add_line(res, door_line(st, hs_id, el))
			return true
		"door_dialog":
			if st.cond_ok(a.get("when")):
				res["kind"] = "talk"
				res["dialog"] = str(a.get("dialog", ""))
				res["npc"] = str(a.get("npc", "FELIX"))      # zone 3: Ida behind the guest-room door
				res["knock"] = bool(a.get("knock", false))
			else:
				res["kind"] = "locked"
				var el: Dictionary = a.get("else", {})
				if bool(el.get("knock", false)):
					res["knock"] = true          # owner note 1: Clara knocks first (UI-KNOCK), then her thought
				Interactions._add_line(res, door_line(st, hs_id, el))
			return true
	return false


## A locked door: three phrases in turn (a, b, c, b, c… — spec 1.3); lines_when replaces a (the cellar after KIT-01).
static func door_line(st: GameState, key: String, spec: Dictionary) -> Variant:
	var s := spec.duplicate()
	for lw in spec.get("lines_when", []):
		if st.cond_ok(lw.get("when")):
			s["line"] = lw.get("line")
	var pool: Array = []
	if s.get("line") != null:
		pool.append(s["line"])
	for ln in s.get("lines", []):
		pool.append(ln)
	if pool.size() < 3:
		return Interactions.cycle_line(st, key, s)
	var i := int(st.line_cycle.get(key, -1)) + 1
	if i >= pool.size():
		i = 1                              # after c comes b again (a only the first time)
	st.line_cycle[key] = i
	return pool[i]


## A door that opens (spec 1.2 п. 8, 3.5): the gate (and the key, used up) → the line, the event, then a scene
## and/or a move. res.kind door_open {to, dialog, gate}; without the key — locked.
static func open_door(st: GameState, door: Dictionary, res: Dictionary, key: String = "") -> void:
	var gate := str(door.get("gate", ""))
	if gate != "" and st.gate_open(gate):
		res["kind"] = "move" if str(door.get("to", "")) != "" else "line"
		res["to"] = str(door.get("to", ""))
		return
	var item := str(door.get("item", ""))
	if item != "" and not st.inventory.has(item):
		res["kind"] = "locked"
		Interactions._add_line(res, door_line(st, key, door.get("else", {})))
		return
	Interactions._add_line(res, door.get("line"))
	if gate != "":
		st.give(gate)
	if item != "" and bool(door.get("consumes", false)):
		st.remove_item(item)
	var ev := str(door.get("event", ""))
	if ev != "":
		st.set_flag("ev." + ev)
	res["kind"] = "door_open"
	res["to"] = str(door.get("to", ""))
	res["dialog"] = str(door.get("then_dialog", ""))
	res["gate"] = gate


# ------------------------------------------------------------ the end of the zone (spec 2.5)

static func end_cfg(data: GameData) -> Dictionary:
	return slice2(data).get("end", {})


## v2.0-B.3: the zone ends only after both branches (the clock and Veronica's word).
static func end_ready(st: GameState) -> bool:
	return st.requirements_met({"requires": end_cfg(st.data).get("requires", {})})


## The line of an open end door while the other branch is not done (DLG-END2-010 / 011).
static func early_line(st: GameState, hs_id: String) -> Variant:
	for e in end_cfg(st.data).get("early_lines", []):
		if str(e.get("tap", "")) == hs_id:
			return e.get("line")
	return null


## Exits of the end that are open now (by hotspot).
static func end_door_open(st: GameState, hs_id: String) -> bool:
	for t in end_cfg(st.data).get("trigger_any", []):
		if str(t.get("tap", "")) != hs_id:
			continue
		var ok := true
		for it in t.get("items", []):
			ok = ok and st.inventory.has(it)
		if t.get("flag") != null:
			ok = ok and st.has(str(t["flag"]))
		if ok:
			return true
	return false


## «Продолжить» on the confirm card at the library door / the stairs (brief 97 п. 2): zone 3 begins at that door.
## «Остаться» changes nothing — the next touch asks again.
static func enter_zone3(st: GameState, hs_id: String) -> Dictionary:
	var res := Interactions._result()
	res["hotspot"] = hs_id
	Zone3.enter(st, hs_id, res)
	return res


## What is not done at the end (the confirm card): puzzles of the list unsolved, the other door still closed.
## {puzzles: [PZ], other_exit: bool, rooms: [LOC] (easy, normal), all_done: bool}
static func end_unsolved(st: GameState, hs_id: String) -> Dictionary:
	var conf: Dictionary = end_cfg(st.data).get("confirm_if_unsolved", {})
	var pz: Array = []
	for p in conf.get("puzzles", []):
		if not st.is_solved(p):
			pz.append(p)
	var other := false
	if bool(conf.get("other_exit", false)):
		for t in end_cfg(st.data).get("trigger_any", []):
			var tap := str(t.get("tap", ""))
			if tap != hs_id and not end_door_open(st, tap):
				other = true
	var rooms: Array = []
	var optional: Array = []          # QA m11: rooms where only a bonus is left (named «только необязательное»)
	if bool(conf.get("list_unsolved", {}).get(st.difficulty, false)):
		for p in pz:
			var loc := str(st.data.node(p).get("location", ""))
			if loc != "" and not rooms.has(loc):
				rooms.append(loc)
				optional.append(loc)
			if st.data.node(p).get("mandatory", false):
				optional.erase(loc)
		if other:
			rooms.append("OTHER_EXIT")
	return {"puzzles": pz, "other_exit": other, "rooms": rooms, "optional_rooms": optional,
		"all_done": pz.is_empty() and not other}


static func zone_end(st: GameState, hs_id: String, res: Dictionary) -> void:
	var u := end_unsolved(st, hs_id)
	res["kind"] = "zone_end" if u["all_done"] else "zone_end_confirm"
	res["unseen_zones"] = u["rooms"]
	res["optional_zones"] = u["optional_rooms"]


## Statistics of the end screen (UI-END2-03/04): puzzles n of m, clues of act I (CL-RAIN or CL-BARREL count once).
static func end_stats(st: GameState) -> Dictionary:
	var cfg := end_cfg(st.data)
	var pz: Array = cfg.get("puzzles_counted", [])
	var n := 0
	for p in pz:
		if st.is_solved(p):
			n += 1
	var c := 0
	for e in cfg.get("clues_counted", []):
		if typeof(e) == TYPE_ARRAY:
			for alt in e:
				if st.clues.has(alt):
					c += 1
					break
		elif st.clues.has(e):
			c += 1
	return {"puzzles": n, "puzzles_total": pz.size(), "clues": c}


static func finish_zone(st: GameState) -> void:
	st.set_flag("ev." + str(end_cfg(st.data).get("event", "EV-ZONE2-END")))


# ------------------------------------------------------------ derived progression

## After any change: CL-BARREL (spec 5.11 — the barrel seen and Martha's book read, in either order), S-08 (3 board
## cards), EV-P21-READY (STUDY-02 + CASE-01). Returns {given: [ids], lines: [line ids]}. `from` — the zone just tapped
## ("HS-ALLEY-BARREL": the barrel line DLG-ALLEY-003B was already said instead of ALLEY-003).
static func update(st: GameState, from: String = "") -> Dictionary:
	var out := {"given": [], "lines": [], "sound": ""}
	var cl := st.data.clue("CL-BARREL")
	if not cl.is_empty() and not st.clues.has("CL-BARREL") and st.has("seen.alley_barrel") \
			and st.documents.has("DOC-MARTHA-LEDGER"):
		if st.give("CL-BARREL") != "":
			# v2.0-B.4: one neutral line when the second of the two facts is known, wherever the player is
			out["given"].append("CL-BARREL")
			if str(cl.get("line", "")) != "":
				out["lines"].append(str(cl["line"]))
	var case_v := st.data.values("PZ-CASE-01", st.difficulty)
	# S-08: three board cards in the notebook — once in the house (zone 1 has no board yet)
	if in_house(st) and not st.has("seen.board_cards3") and BoardLogic.board_cards_owned(case_v, st.clues) >= 3:
		st.set_flag("seen.board_cards3")
	var ready := st.data.node("EV-P21-READY")
	if not ready.is_empty() and not st.has("ev.EV-P21-READY") and st.requirements_met(ready):
		st.set_flag("ev.EV-P21-READY")
	var z3 := Zone3.update(st)          # zone 3: the key after П22, the slammed door, the supper bell
	out["given"].append_array(z3["given"])
	out["lines"].append_array(z3["lines"])
	out["sound"] = z3["sound"]
	var z4 := Zone4.update(st)          # zone 4: П23 → the doctor's room, Night 1
	out["given"].append_array(z4["given"])
	out["lines"].append_array(z4["lines"])
	var z5 := Zone5.update(st)          # zone 5: Q-STATUES closes, what the column held (MAZE-02)
	out["given"].append_array(z5["given"])
	out["lines"].append_array(z5["lines"])
	var z6 := Zone6.update(st)          # zone 6: П25 → Ida's room; what Clara adds after the letters and the window
	out["given"].append_array(z6["given"])
	out["lines"].append_array(z6["lines"])
	var z7 := Zone7.update(st)          # zone 7: the patent number from either plate (Ф-IV-2)
	out["given"].append_array(z7["given"])
	out["lines"].append_array(z7["lines"])
	return out


# ------------------------------------------------------------ the entry (spec 1.2)

static func entry_event(data: GameData) -> Dictionary:
	return data.event(ENTER)


## Everything the entry scene gives (also on «Пропустить» and when the game was left in the middle of it — spec
## 10.1): the hall and corridor lines are noted, Martha goes to the kitchen, the player stands in the corridor.
static func grant_entry(st: GameState) -> void:
	var ev := entry_event(st.data)
	st.set_flag("ev." + ENTER)
	for ln in Array(ev.get("lines", [])) + Array(ev.get("then_lines", [])):
		if not st.has("line." + str(ln)):
			st.note_line(str(ln))
	var walk: Dictionary = ev.get("guided_walk", {})
	st.set_flag("vp." + str(ev.get("at", {}).get("vp", "VP-HALL-1")))
	if walk.has("to"):
		st.set_flag("vp." + str(walk["to"]))
		st.vp = str(walk["to"])
		st.yaw = float(walk.get("yaw", 0))
	var on_end: Variant = ev.get("on_end", {}).get("event")
	if on_end != null:
		st.set_flag("ev." + str(on_end))
	NpcLogic.refresh(st)


## The entry was started but its scene did not finish (the app was closed): finish it (spec 10.1 «Выход посреди сцены
## входа — загрузка в VP-CORR-1 после сцены»).
static func entry_unfinished(st: GameState) -> bool:
	var on_end: Variant = entry_event(st.data).get("on_end", {}).get("event")
	return in_house(st) and on_end != null and not st.has("ev." + str(on_end))


# ------------------------------------------------------------ fronts (spec 2.2)

## Rooms of zone 2 where a mandatory or M* puzzle can be played now; the board and zone 1 do not count.
static func fronts(st: GameState) -> Array:
	var rooms: Array = []
	if not in_house(st):
		return rooms
	for id in st.data.node_order:
		var n := st.data.node(id)
		if n.get("kind") != "puzzle" or int(n.get("zone", 1)) != 2 or not n.get("mandatory", false):
			continue
		if str(n.get("location", "")) == "NOTEBOOK" or st.is_solved(id) or not st.requirements_met(n):
			continue
		var closed: Dictionary = n.get("closed_by", {})
		if not closed.is_empty():
			var all_in := true
			for c in closed.get("clues", []):
				all_in = all_in and st.clues.has(c)
			if all_in:
				continue
		var loc := str(n.get("location", ""))
		if not st.gate_open("GT-P18") and n.has("alt_locations"):
			loc = str(n["alt_locations"][0])
		if not rooms.has(loc):
			rooms.append(loc)
	if not st.gate_open("GT-P18") and not rooms.has("LOC-CORR"):
		rooms.append("LOC-CORR")
	return rooms


# ------------------------------------------------------------ STUDY-01 (spec 5.7)

## The branch of the sample (cup / teapot) — the description of the jar in the bag follows it.
static func sediment_desc(st: GameState) -> String:
	var v := st.data.values("PZ-STUDY-01", st.difficulty)
	var branch := "teapot" if st.has("sample.teapot") else "cup"
	return str(v.get("item_desc", {}).get(branch, "item.sediment_jar.desc"))


# ------------------------------------------------------------ v2.0 «Дом живёт» (texts 4.7)

## A tap on a person: the house reaction to say first, if any — but never while their talk holds an important topic
## not heard yet («!»): QA full-run r2 С-5 — П21 «Это не прогулка» opened only on the fourth tap of Veronica, the
## first three said HOOK-003 / -004 / -017. The mandatory topic goes first; the small talk waits for a later tap.
static func talk_reactions(st: GameState, npc_id: String, dialog_id: String) -> Dictionary:
	if dialog_id != "" and NpcLogic.has_important(st, dialog_id):
		return {"lines": [], "toasts": []}
	return reactions(st, "talk", npc_id)


## One-time reactions of the house (slice_02.yaml house_reactions) for a trigger: on = enter / talk / solved / tap,
## key = the viewpoint / npc / puzzle / hotspot. Returns {lines, toasts}; at most one reaction per call (the next one
## waits). Marks hook.<id>. A zone's list ends with its `reactions_until` flag (slice: — QA full-run r1 Н-8: Veronica's
## «Это вы стучали у камина?» of zone 2 came days later instead of her talk).
static func reactions(st: GameState, on: String, key: String) -> Dictionary:
	var out := {"lines": [], "toasts": []}
	if on == "enter":
		st.line_cycle["enter." + key] = int(st.line_cycle.get("enter." + key, 0)) + 1
	var live: Array = []
	for sl: Dictionary in [slice2(st.data), Zone3.slice3(st.data), Zone4.slice4(st.data)]:
		var until := str(sl.get("reactions_until", ""))
		if until == "" or not st.has(until):
			live.append_array(sl.get("house_reactions", []))
	for r in live:
		if str(r.get("on", "")) != on or st.has("hook." + str(r["id"])):
			continue
		var k := str(r.get({"enter": "vp", "talk": "npc", "solved": "pz", "tap": "hotspot"}.get(on, "vp"), ""))
		if k != key:
			continue
		if r.has("enter_count") and int(st.line_cycle.get("enter." + key, 0)) < int(r["enter_count"]):
			continue
		if not st.cond_ok(r.get("when")):
			continue
		st.set_flag("hook." + str(r["id"]))
		for ln in r.get("lines", []):
			out["lines"].append(str(ln))
		if r.get("toast") != null:
			out["toasts"].append(str(r["toast"]))
		break
	return out
