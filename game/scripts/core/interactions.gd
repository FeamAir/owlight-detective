class_name Interactions
extends RefCounted
## What happens on a tap at a hotspot or a transition mark, entering a viewpoint, the slice end.
## Mutates GameState and returns a description for the UI:
##   {kind, lines: [line_id], given: [ids], puzzle, asset, doc, to, tutorial, unseen_zones, boundary_label}
## kind: closeup | puzzle | line | document | locked | move | slice_end | slice_end_confirm | zone_enter | zone3_enter | none


static func _result() -> Dictionary:
	return {"kind": "none", "lines": [], "given": [], "puzzle": "", "asset": "", "doc": "",
			"to": "", "tutorial": "", "unseen_zones": [], "boundary_label": false, "hotspot": ""}


static func _add_line(res: Dictionary, line_id: Variant) -> void:
	if line_id != null and str(line_id) != "" and not res["lines"].has(line_id):
		res["lines"].append(line_id)


static func _give(st: GameState, res: Dictionary, id: String) -> void:
	if st.give(id) != "":
		res["given"].append(id)


## Effects block (on_first / state): line (line_by_level), lines, set, set_if, give, question, autosnap, autocode, tutorial_if.
static func apply_effects(st: GameState, eff: Dictionary, res: Dictionary) -> void:
	# v1.3 line_by_level: the level's own line instead of `line` (spec 5.1 п. 5); a level not listed → line
	var by_level: Dictionary = eff.get("line_by_level", {})
	var base: Variant = eff.get("line")
	# zone 2: line_if — another first line when the condition holds (the barrel after Martha's book: DLG-ALLEY-003B)
	var li: Dictionary = eff.get("line_if", {})
	if not li.is_empty() and st.cond_ok(li.get("when")):
		base = li.get("line")
	_add_line(res, by_level.get(st.difficulty, base))
	for ln in eff.get("lines_by_level", {}).get(st.difficulty, []):   # zone 8: a level's own extra lines (DLG-SEC-010B)
		_add_line(res, ln)
	for ln in eff.get("lines", []):
		_add_line(res, ln)
	var once: Variant = eff.get("line_once")
	if once != null and not st.has("line." + str(once)):
		_add_line(res, once)
	for f in eff.get("set", []):
		st.set_flag(f)
	# set_if: flags set only when the condition holds at this moment (the order of things seen; brief 97 п. 5 — the
	# newspaper thought only when the «Midnight» note was read before the newspaper)
	for si in eff.get("set_if", []):
		if st.cond_ok(si.get("when")):
			for f in si.get("set", []):
				st.set_flag(f)
	for g in eff.get("give", []):
		_give(st, res, g)
	var q: Variant = eff.get("question")
	if q != null:
		var qid: String = q["id"] if typeof(q) == TYPE_DICTIONARY else str(q)
		var allowed: bool = true
		if typeof(q) == TYPE_DICTIONARY and q.has("levels"):
			allowed = st.difficulty in q["levels"]
		if allowed and st.give_question(qid):
			res["given"].append(qid)
	var snap: Variant = GameState.level_rule(eff.get("autosnap"), st.difficulty)
	if typeof(snap) == TYPE_STRING:
		_give(st, res, snap)
	var code: Variant = GameState.level_rule(eff.get("autocode"), st.difficulty)
	if typeof(code) == TYPE_STRING:
		_give(st, res, code)
	var tut: Variant = eff.get("tutorial_if")
	if tut != null and st.cond_ok(tut):
		res["tutorial"] = tut.get("ui", "")


## Line of a tap on an object (spec: `line`, variants for repeated taps: `lines`, playtest 29.11 п. 7):
## line first, then the variants in turn — never the same line twice in a row when there are ≥ 2.
static func cycle_line(st: GameState, key: String, spec: Dictionary) -> Variant:
	var pool: Array = []
	if spec.get("line") != null:
		pool.append(spec["line"])
	for ln in spec.get("lines", []):
		if ln != null and not pool.has(ln):
			pool.append(ln)
	if pool.is_empty():
		return null
	var i := (int(st.line_cycle.get(key, -1)) + 1) % pool.size()
	st.line_cycle[key] = i
	return pool[i]


## Hotspot visible at this level (only_if, e.g. wall clock only on hard).
static func hotspot_active(st: GameState, hs: Dictionary) -> bool:
	return st.cond_ok(hs.get("only_if"))


static func tap_hotspot(st: GameState, hs_id: String) -> Dictionary:
	var res := _result()
	res["hotspot"] = hs_id
	var hs := st.data.hotspot(hs_id)
	if hs.is_empty() or not hotspot_active(st, hs):
		return res
	var act: Dictionary = hs.get("action", {})
	var first := not st.has("seen.hs." + hs_id)
	st.set_flag("seen.hs." + hs_id)
	if first and hs.has("on_first"):
		apply_effects(st, hs["on_first"], res)
	if not HouseLife.detail(st.data, hs_id).is_empty():
		# v2.1 «Живой дом» (slice_02.yaml life.details): a thing of the house's life — its line once, then the caption
		res["kind"] = "line"
		_add_line(res, HouseLife.tap_detail(st, hs_id))
		_after_tap(st, res, hs_id)
		return res
	# pick the state whose condition holds
	var a: Dictionary = act
	for state in act.get("states", []):
		if st.cond_ok(state.get("when")):
			a = state
			break
	var kind: String = str(a.get("kind", act.get("kind", "line")))
	match kind:
		"closeup":
			res["kind"] = "closeup"
			res["asset"] = str(a.get("asset", act.get("asset", "cu_generic")))   # zone 5: a state's own picture (day twins)
			var snap: Variant = GameState.level_rule(act.get("autosnap"), st.difficulty)
			if typeof(snap) == TYPE_STRING:
				_give(st, res, snap)
			if a != act:
				apply_effects(st, a, res)
			if a.has("open_puzzle"):
				res["puzzle"] = a["open_puzzle"]
				res["puzzle_arg"] = str(a.get("puzzle_arg", ""))     # zone 2: STUDY-01 — cup / teapot
			if a.get("melody", false):
				res["sound"] = "clock_melody"                         # zone 2: the hall clock after HALL-01
			if act.has("children"):
				res["children"] = true                                # zone 2: a close-up with child zones
		"puzzle":
			var pz: String = str(a.get("puzzle", act.get("puzzle", "")))
			var after: Dictionary = hs.get("after_solved", {})
			if st.is_solved(pz) and after.get("kind") == "exit":
				res["kind"] = "move"
				res["to"] = after["to"]
			else:
				res["kind"] = "puzzle"
				res["puzzle"] = pz
				# zone 3 LIB-04: which wall of bookcases was tapped (hotspots.yaml puzzle_arg N / E / S / W, QA r2 Н-р2-2)
				res["puzzle_arg"] = str(a.get("puzzle_arg", act.get("puzzle_arg", "")))
				if not st.is_solved(pz):
					st.last_puzzle = pz            # QA full-run r2 С-6: a solved one opened again is a review, not «the last»
		"line":
			res["kind"] = "line"
			_add_line(res, cycle_line(st, hs_id, a))
			if a.has("sound"):
				res["sound"] = str(a["sound"])                        # zone 2: the bell cord rings in the kitchen
		"move":                                # zone 2: a door that became a passage (terrace, study door)
			res["kind"] = "move"
			res["to"] = str(a.get("to", ""))
			if a != act:
				apply_effects(st, a, res)              # e.g. the study key: line + give GT-P18
		"document":
			res["kind"] = "document"
			res["doc"] = str(a.get("doc", act.get("doc", "")))     # zone 7: a state's own document (the maker's plate)
			res["picture"] = str(a.get("asset", act.get("asset", "")))   # zone 7: the plate's close-up above its text
			_give(st, res, res["doc"])
			if a != act:
				apply_effects(st, a, res)              # zone 7: the plate gives CL-PATENT-NO and Clara's line
		"locked":
			res["kind"] = "locked"
			# zone 2 doors (spec 1.3): a, then b, c, b, c…; lines_when replaces a (the cellar after KIT-01)
			_add_line(res, Zone2.door_line(st, hs_id, act) if Zone2.house_hotspot(st.data, hs_id) else cycle_line(st, hs_id, act))
			var q: Variant = act.get("question")
			if q != null and st.give_question(q):
				res["given"].append(q)
		"slice_boundary":
			_boundary(st, hs_id, res)
		_:
			Zone2.tap_kind(st, hs_id, a, res)          # zone 2: take, door, zone_end, door_dialog
	if str(res["kind"]) in ["line", "locked", "talk"]:
		var hk := Zone2.reactions(st, "tap", hs_id)      # v2.0 «Дом живёт»: Julian behind the door after the clock
		if not hk["lines"].is_empty():
			res["lines"] = hk["lines"]
			if str(res["kind"]) == "talk":
				# v2.1 (slice_02.yaml HOOK-016): a door that opens a talk through it (door_dialog) — this tap the
				# person speaks first (the knock stays); the talk opens on the next tap
				res["kind"] = "line"
				res.erase("dialog")
	_after_tap(st, res, hs_id)
	return res


## Zone 2: what a tap changed elsewhere (CL-BARREL in either order, S-08, EV-P21-READY) — spec 5.11, 2.3.
static func _after_tap(st: GameState, res: Dictionary, from: String) -> void:
	var up := Zone2.update(st, from)
	for g in up["given"]:
		res["given"].append(g)
	for ln in up["lines"]:
		_add_line(res, ln)
	if str(up.get("sound", "")) != "":
		res["sound"] = str(up["sound"])            # zone 3: the supper bell


## Brief 99 auto-grant (QA full-run r2 Н-11): the skipped source was handed over by the mandatory step — its first
## touch counts as done, silently: its on_first flags and gifts (seen.placecards → Martha's seating topic), no lines.
## A later tap opens the thing without repeating the «find» line («Ворота открывали в 23:10… Запишу»). `from` is a
## hotspot ID or «HS-ID.child».
static func visit_silently(st: GameState, from: String) -> void:
	var parts := from.split(".", false, 1)
	var eff: Dictionary = {}
	var key := "seen.hs." + from
	if parts.size() == 2:
		eff = child(st.data, parts[0], parts[1]).get("on_first", {})
	else:
		eff = st.data.hotspot(from).get("on_first", {})
	if st.has(key):
		return
	st.set_flag(key)
	apply_effects(st, eff, _result())


## Zone 2: a tap on a child zone of a close-up (the desk of Tarn, the spice shelf — hotspots.yaml children): its
## on_first (once), then the first state whose condition holds; kinds as on a zone (line, open_puzzle, take,
## document). Returns the same result dictionary as tap_hotspot.
static func tap_child(st: GameState, hs_id: String, child_id: String) -> Dictionary:
	var res := _result()
	res["hotspot"] = hs_id + "." + child_id
	var ch := child(st.data, hs_id, child_id)
	if ch.is_empty() or not st.cond_ok(ch.get("only_if")):
		return res
	var key := "seen.hs.%s.%s" % [hs_id, child_id]
	var first := not st.has(key)
	st.set_flag(key)
	res["kind"] = "line"
	if first and ch.has("on_first"):
		apply_effects(st, ch["on_first"], res)
	elif ch.get("line") != null and ch.get("take") == null:
		_add_line(res, ch["line"])
	if ch.get("take") != null:
		var it := str(ch["take"])
		if not st.has("taken." + it):
			# v2.0-C.1 / designer 2.2: the thing is shown large — «Взять» / «Оставить» (take_item when taken)
			res["kind"] = "pickup"
			res["item"] = it
			_add_line(res, ch.get("line"))
	for state in ch.get("states", []):
		if st.cond_ok(state.get("when")):
			apply_effects(st, state, res)
			if state.has("open_puzzle"):
				res["kind"] = "puzzle"
				res["puzzle"] = str(state["open_puzzle"])
				res["puzzle_arg"] = str(state.get("puzzle_arg", ""))
				st.last_puzzle = res["puzzle"]
			break
	if ch.get("document") != null:
		res["kind"] = "document"
		res["doc"] = str(ch["document"])
	elif ch.get("view_snap") != null and str(res["kind"]) == "line" and st.snapshots.has(str(ch["view_snap"])):
		res["kind"] = "snapshot"                  # owner notes v3: the cup opens again and again (a source)
		res["snap"] = str(ch["view_snap"])
	_after_tap(st, res, hs_id)
	return res


static func child(data: GameData, hs_id: String, child_id: String) -> Dictionary:
	for ch in data.hotspot(hs_id).get("action", {}).get("children", []):
		if str(ch.get("id", "")) == child_id:
			return ch
	return {}


## Child zones of a close-up visible now: [{id, x, y, size}].
static func children_of(st: GameState, hs_id: String) -> Array:
	var out: Array = []
	for ch in st.data.hotspot(hs_id).get("action", {}).get("children", []):
		if st.cond_ok(ch.get("only_if")):
			out.append({"id": str(ch["id"]), "x": float(ch["x"]), "y": float(ch["y"]), "size": float(ch["size"])})
	return out


static func _boundary(st: GameState, hs_id: String, res: Dictionary) -> void:
	var sl := st.data.slice()
	var end := end_config(st)
	var b: Dictionary = {}
	for e in sl.get("boundary_exits", []):
		if e["hotspot"] == hs_id:
			b = e
	res["boundary_label"] = bool(sl.get("debug", {}).get("label_boundary", false))
	# zone 2 (round table 30.11, decision 2; slice-02-spec 8.1 slice.handoff): the front door with the key leads into
	# the house — no end screen, no «enter / stay» card. First time: kind zone_enter (the handoff event,
	# EV-ZONE2-ENTER: Martha's porch beat, line_on_enter), then a plain move (`after`). Stub of programmer A: the full
	# entry sequence of slice_02.yaml (hall lines, guided walk) is programmer B's.
	var ho: Dictionary = sl.get("handoff", {})
	if not ho.is_empty() and end_door_open(st, hs_id):
		res["to"] = str(ho.get("after", {}).get("to", "VP-HALL-1"))
		var ev := str(ho.get("event", ""))
		if ev != "" and not st.has("ev." + ev):
			st.set_flag("ev." + ev)
			res["kind"] = "zone_enter"
			_add_line(res, end.get("line_on_enter"))
		else:
			res["kind"] = "move"
		return
	if end_door_open(st, hs_id):
		var unsolved: Array = []
		var conf: Dictionary = end.get("confirm_if_unsolved", {})
		for pz in conf.get("puzzles", []):
			if not st.is_solved(pz):
				unsolved.append(pz)
		if unsolved.is_empty():
			res["kind"] = "slice_end"
			_add_line(res, end.get("line_on_enter"))
		else:
			res["kind"] = "slice_end_confirm"
			_add_line(res, conf.get("line"))
			if conf.get("list_unsolved", {}).get(st.difficulty, false):
				for pz in unsolved:
					var loc: String = str(st.data.node(pz).get("location", ""))
					if loc != "" and not res["unseen_zones"].has(loc):
						res["unseen_zones"].append(loc)
	else:
		res["kind"] = "locked"
		_add_line(res, cycle_line(st, hs_id, b))
		# v1.4: the front door without the key is a copy of the study question from the talks (spec 14.9 п. 3)
		var q: Variant = b.get("question")
		if q != null and st.give_question(str(q)):
			res["given"].append(q)


## Tap on a transition mark.
static func use_exit(st: GameState, ex: Dictionary) -> Dictionary:
	var res := _result()
	if exit_closed(st, ex):
		# zone 8 (slice-08-spec 1.3, night_closed): a passage shut for the night for a reason in the world — its line
		res["kind"] = "locked"
		# zone 9: the same closed door says another line later (line_when — the first matching wins)
		var cl_line: Variant = ex["closed"].get("line")
		for alt in ex["closed"].get("line_when", []):
			if st.cond_ok(alt.get("when")):
				cl_line = alt.get("line")
				break
		_add_line(res, cl_line)
		return res
	var gate: Variant = ex.get("gate")
	if gate != null and not st.gate_open(gate) and ex.get("on_locked", {}).has("door"):
		# zone 2 (viewpoints.yaml exit on_locked.door): the study door with the key (П18) — DLG-CORR-003, the key is used up,
		# EV-STUDY-OPEN, Felix comes out, Clara walks in; the terrace door opens from inside on the first tap (П19)
		Zone2.open_door(st, ex["on_locked"]["door"], res, "exit:%s>%s" % [st.vp, ex["to"]])
		_after_tap(st, res, "")
		return res
	if gate != null and not st.gate_open(gate):
		# a door locked by an item opens when the item is in the bag (zone 2 stub: the study key, П18); the item
		# is used up if it lists the gate in consumed_by
		var g := st.data.gate(str(gate))
		var key := str(g.get("by", ""))
		if g.get("kind") == "item" and st.inventory.has(key):
			_give(st, res, str(gate))
			if str(gate) in st.data.item(key).get("consumed_by", []):
				st.inventory.erase(key)
			res["kind"] = "move"
			res["to"] = ex["to"]
			_add_line(res, ex.get("first_use_line"))
			return res
		var pz: Variant = ex.get("on_locked", {}).get("open_puzzle")
		if pz != null:
			res["kind"] = "puzzle"
			res["puzzle"] = pz
			st.last_puzzle = pz
		else:
			res["kind"] = "locked"
			var ol: Dictionary = ex.get("on_locked", {})
			if ol.has("line") or ol.has("lines"):
				_add_line(res, cycle_line(st, "exit:%s>%s" % [st.vp, ex["to"]], ol))
		return res
	var once: Variant = ex.get("first_use_line")
	if once != null and not st.has("line." + str(once)) and ex.get("first_use_stay", false):
		# zone 12 (QA zone12-blockout-r1 Н-2): the line is a look at the way from here — the first tap says it and
		#   stays, the next one goes
		res["kind"] = "line"
		_add_line(res, once)
		return res
	res["kind"] = "move"
	res["to"] = ex["to"]
	if once != null and not st.has("line." + str(once)):
		_add_line(res, once)
	return res


## Arriving at a viewpoint: visited flag, first-entry line, "on_enter_once_when" line.
static func enter_viewpoint(st: GameState, vp_id: String) -> Array:
	var lines: Array = []
	var vp := st.data.viewpoint(vp_id)
	st.vp = vp_id
	var first := not st.has("vp." + vp_id)
	st.set_flag("vp." + vp_id)
	if first and vp.get("first_entry_line") != null:
		lines.append(vp["first_entry_line"])
	if first:
		lines.append_array(vp.get("first_entry_lines", []))    # zone 5: the workshop's second first-entry line
	var eo: Variant = vp.get("on_enter_once_when")
	if eo != null and not first and st.cond_ok(eo) and not st.has("once." + vp_id):
		st.set_flag("once." + vp_id)
		lines.append(eo["line"])
	elif eo != null and first and st.cond_ok(eo):
		st.set_flag("once." + vp_id)
	if Zone2.in_house(st):
		var hk := Zone2.reactions(st, "enter", vp_id)      # v2.0 «Дом живёт»
		lines.append_array(hk["lines"])
		st.set_meta("hook_toasts", hk["toasts"])
	return lines


## Where to look when arriving at `to_vp` from `from_vp` (v1.4, viewpoints.yaml): entry_override — once, when its
## once_when holds (VP-ALLEY-2 after PIER-01: Clara turns to the prints, DLG-ALLEY-010); entry_from — on the
## first visit from that viewpoint. {} — keep the default (entry_yaw / gaze carried over). {yaw, pitch, line?}.
static func entry_view(st: GameState, from_vp: String, to_vp: String, first: bool) -> Dictionary:
	var vp := st.data.viewpoint(to_vp)
	var ovs: Array = vp.get("entry_override", [])
	for i in ovs.size():
		var ov: Dictionary = ovs[i]
		var key := "entry.%s.%d" % [to_vp, i]
		if str(ov.get("from", "")) == from_vp and not st.has(key) and st.cond_ok(ov.get("once_when")):
			st.set_flag(key)
			return {"yaw": float(ov.get("yaw", 0.0)), "pitch": float(ov.get("pitch", 0.0)), "line": ov.get("line")}
	var ef: Dictionary = vp.get("entry_from", {})
	if first and ef.has(from_vp):
		return {"yaw": float(ef[from_vp].get("yaw", 0.0)), "pitch": float(ef[from_vp].get("pitch", 0.0))}
	return {}


## Tap targets of a viewpoint for the panorama (PanoramaView.hotspots / .exits), without UI texts:
##   hotspots: active zones [{id, yaw, pitch, size_deg, hit?}];
##   exits: transition marks [{index, yaw, pitch, locked, icon, to, label_key, fresh}] (index → exits_of())
##          + marks of zones (hotspots.yaml `mark`, e.g. «К дому» at the fountain): {index: -1, hotspot, …};
##          a mark sits at the zone centre + (dyaw, dpitch), so it follows the zone when the panorama is re-rendered.
static func pano_targets(st: GameState, vp_id: String) -> Dictionary:
	var vp := st.data.viewpoint(vp_id)
	var hs_list: Array = []
	var marks: Array = []
	for hid in vp.get("hotspots", []):
		var hs := st.data.hotspot(hid)
		if not hotspot_active(st, hs):
			continue
		var pos: Dictionary = hs["pos"]
		var t := {"id": hid, "yaw": float(pos["yaw"]), "pitch": float(pos["pitch"]), "size_deg": float(pos["size_deg"])}
		if hs.has("hit"):
			t["hit"] = hs["hit"]
		t["priority"] = float(hs.get("priority", 1))      # spec 14.9 п. 1: zones 1+, figures 0
		if hs.has("min_touch_dp"):
			t["min_touch_dp"] = float(hs["min_touch_dp"])     # zone 2 (QA m6): key small items ≥ 56 dp
		if bool(hs.get("over_people", false)):
			t["over_people"] = true                           # wins over a person standing in front (PanoramaView.pick_hotspot)
		hs_list.append(t)
		var mk: Dictionary = hs.get("mark", {})
		var mw: Dictionary = hs.get("mark_when", {})          # zone 2: the terrace becomes a passage after П19
		if mk.is_empty() and not mw.is_empty() and st.has(str(mw.get("when", ""))):
			mk = mw
		if not mk.is_empty():
			marks.append({"index": -1, "hotspot": hid, "yaw": PanoMath.wrap_yaw(float(pos["yaw"]) + float(mk.get("dyaw", 0.0))),
				"pitch": float(pos["pitch"]) + float(mk.get("dpitch", 0.0)), "icon": str(mk.get("icon", "door")),
				"label_key": mk.get("label_key"), "to": "mark:" + str(hid), "fresh": not st.has("seen.hs." + str(hid)),
				"locked": hs.get("action", {}).get("kind") == "slice_boundary" and not end_door_open(st, hid)})
	var ex_list: Array = []
	var exits := exits_of(st, vp_id)
	for i in exits.size():
		var e: Dictionary = exits[i]
		# the mark may sit off the exit's direction (mark {dyaw, dpitch}: on the ground, not on an object — art-v3 №14)
		var emk: Dictionary = e.get("mark", {}) if e.get("mark") is Dictionary else {}
		ex_list.append({"index": i, "yaw": PanoMath.wrap_yaw(float(e["yaw"]) + float(emk.get("dyaw", 0.0))),
			"pitch": float(e.get("pitch", -22.0)) + float(emk.get("dpitch", 0.0)), "locked": e["locked"],
			"icon": e.get("icon", ""), "to": e["to"], "label_key": e.get("label_key"), "fresh": not st.has("vp." + str(e["to"])),
			"lock_kind": lock_kind(st, str(e.get("gate", "")))})
	return {"hotspots": hs_list, "exits": ex_list + marks, "badges": door_badges(st, vp_id)}


## Zone 2 (director decision 6, spec 1.3): the sign of a closed door — «keyhole» (needs a key), «hand» (closed by an
## event), «?» over a door not yet passed. A gate of kind item → keyhole, any other gate → hand.
static func lock_kind(st: GameState, gate: String) -> String:
	if gate == "":
		return ""
	return "keyhole" if str(st.data.gate(gate).get("kind", "")) == "item" else "hand"


## Signs over the door zones of a viewpoint (hotspots.yaml badge / badge_until; a passable door whose place is not
## visited yet gets «?»): [{id, yaw, pitch, size_deg, kind}].
static func door_badges(st: GameState, vp_id: String) -> Array:
	var out: Array = []
	for hid in st.data.viewpoint(vp_id).get("hotspots", []):
		var hs := st.data.hotspot(hid)
		if hs.is_empty() or not hotspot_active(st, hs):
			continue
		var kind := ""
		var b := str(hs.get("badge", ""))
		if b != "" and not (hs.has("badge_until") and st.cond_ok(hs["badge_until"])):
			kind = b
		else:
			var to := _door_destination(st, hs)
			var has_mark := false                   # the exit mark of the same door already shows its «?» (QA N4)
			for ex in st.data.viewpoint(vp_id).get("exits", []):
				has_mark = has_mark or str(ex.get("to", "")) == to
			# … and so does the door's own mark (mark / mark_when once open): one sign, the doorway stays in view
			#   (QA release-v14 С-2, Н-3, Н-4: the «?» badge sat on the passage mark over the open door)
			var own_mw: Dictionary = hs.get("mark_when", {})
			has_mark = has_mark or not (hs.get("mark", {}) as Dictionary).is_empty() \
				or (not own_mw.is_empty() and st.has(str(own_mw.get("when", ""))))
			if to != "" and not st.has("vp." + to) and not has_mark:
				kind = "unvisited"
		if kind == "":
			continue
		var pos: Dictionary = hs["pos"]
		out.append({"id": hid, "yaw": float(pos["yaw"]), "pitch": float(pos["pitch"]), "size_deg": float(pos["size_deg"]),
			"kind": kind})
	return out


## Where a door zone leads now (a state of kind move), "" when it is not a passage.
static func _door_destination(st: GameState, hs: Dictionary) -> String:
	for state in hs.get("action", {}).get("states", []):
		if state.get("kind") == "move" and st.cond_ok(state.get("when")):
			return str(state.get("to", ""))
	return ""


## Zone 1 → house: slice.handoff (zone 2 data), or the old slice.end of the zone 1 build.
static func end_config(st: GameState) -> Dictionary:
	var sl := st.data.slice()
	return sl.get("handoff", sl.get("end", {}))


## The slice-end door opens (the key is in the bag).
static func end_door_open(st: GameState, hs_id: String) -> bool:
	var end := end_config(st)
	if end.get("trigger", {}).get("tap", "") != hs_id:
		return false
	# owner notes v3 2: once in the house (the key was used on the study, P18) the front door stays open for good
	var ho: Dictionary = st.data.slice().get("handoff", {})
	if not ho.is_empty() and st.has("ev." + str(ho.get("event", "EV-ZONE2-ENTER"))):
		return true
	for it in end.get("requires", {}).get("items", []):
		if not st.inventory.has(it):
			return false
	return true


## Exit list with "locked" state for drawing marks.
static func exits_of(st: GameState, vp_id: String) -> Array:
	var out: Array = []
	for ex in st.data.viewpoint(vp_id).get("exits", []):
		if not st.cond_ok(ex.get("only_if")):
			continue                       # zone 5: a mark that leads elsewhere now (GARD-1 → the workshop yard)
		var e: Dictionary = ex.duplicate()
		e["locked"] = (ex.get("gate") != null and not st.gate_open(ex["gate"])) or exit_closed(st, ex)
		out.append(e)
	return out


## Zone 8 (slice-08-spec 1.3): an exit `closed: {when, line}` is shut while `when` holds (the front door, the hatch,
## Ida's door for the night) — the mark stays, a tap says why; the map route does not lead through it.
static func exit_closed(st: GameState, ex: Dictionary) -> bool:
	var c: Variant = ex.get("closed")
	return typeof(c) == TYPE_DICTIONARY and st != null and st.cond_ok(c.get("when"))


## A thing of the world is taken (the pick-up card «Взять»): into the bag, gone from the world (taken.<IT> hides its
## layers, item_layers.yaml). Returns true when it was not in the bag yet.
static func take_item(st: GameState, it: String) -> bool:
	st.set_flag("taken." + it)
	return st.give(it) != ""
