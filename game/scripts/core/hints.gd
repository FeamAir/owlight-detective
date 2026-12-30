class_name Hints
extends RefCounted
## «Мысли» Клары — navigation hints (brief №5, №13; каркас 3.5; дизайн 3.11; spec 7.3).
## Easy: instant. Normal: request → wait (5 min [ТЕСТ]) → "ready" → content chosen at opening time.
## Hard: no button. Hints never give solutions: they only choose a line from node.nav.


static func mode(st: GameState) -> String:
	return str(st.data.difficulty_profile(st.difficulty).get("hint", {}).get("mode", "none"))


static func wait_seconds(st: GameState, precise: bool) -> float:
	var h: Dictionary = st.data.difficulty_profile(st.difficulty).get("hint", {})
	var minutes := float(h.get("precise_wait_minutes" if precise else "wait_minutes", 5))
	return minutes * 60.0


## Front of the slice graph (каркас 3.5 п.1–3), in priority order:
## the puzzle the player touched last and left → mandatory puzzles in data order → others → slice end.
static func front(st: GameState) -> Array:
	if Zone13.in_zone(st):
		return _front_zone13(st)
	if Zone12.in_zone(st):
		return _front_zone12(st)
	if Zone11.in_zone(st):
		return _front_zone11(st)
	if Zone10.in_zone(st):
		return _front_zone10(st)
	if Zone9.in_zone(st):
		return _front_zone9(st)
	if Zone8.in_zone(st):
		return _front_zone8(st)
	if Zone7.in_zone(st):
		return _front_zone7(st)
	if Zone6.in_zone(st):
		return _front_zone6(st)
	if Zone5.in_zone(st):
		return _front_zone5(st)
	if Zone4.in_zone(st):
		return _front_zone4(st)
	if Zone2.in_house(st):
		return _front_house(st)
	var mandatory: Array = []
	var optional: Array = []
	var tail: Array = []
	for id in st.data.node_order:
		var n := st.data.node(id)
		if int(n.get("zone", 1)) == 2:
			continue                      # zone 2 starts behind the front door
		if n.get("kind") in ["puzzle", "action"]:
			if st.is_solved(id) or not st.requirements_met(n):
				continue
			if n.get("mandatory", false):
				mandatory.append(id)  # "any_of:F-I-3" is non-empty → mandatory for act I (spec 7.3)
			else:
				optional.append(id)
		elif n.get("kind") == "goal":
			if not st.slice_ended and st.requirements_met(n):
				tail.append(id)
	var out: Array = mandatory + optional + tail
	if st.last_puzzle != "" and out.has(st.last_puzzle):
		out.erase(st.last_puzzle)
		out.push_front(st.last_puzzle)
	return out


## Zone 2 queue (slice-02-spec 7.3): the left puzzle → П18 → mandatory puzzles that can be played → sources of what
## is missing (the -M stages) → the talk П21 → unfinished zone 1 → the doors of the end → bonuses only when the
## mandatory ones are over. An M* puzzle whose branch was closed another way (LIV-01 after the tile sketch) is left out.
static func _front_house(st: GameState) -> Array:
	var head: Array = []
	var mand: Array = []
	var missing: Array = []
	var talk: Array = []
	var z1: Array = []
	var doors: Array = []
	var bonus: Array = []
	for id in st.data.node_order:
		var n := st.data.node(id)
		var kind := str(n.get("kind", ""))
		if n.has("done_when") and st.has(str(n["done_when"])):
			continue
		if kind in ["puzzle", "action"]:
			if st.is_solved(id) or _closed(st, n):
				continue
			if int(n.get("zone", 1)) != 2:
				if st.requirements_met(n):
					z1.append(id)
			elif st.requirements_met(n):
				(mand if n.get("mandatory", false) else bonus).append(id)
			elif n.get("mandatory", false) and n.get("nav", {}).get("missing") != null:
				missing.append(id)
		elif int(n.get("zone", 1)) == 2 and (kind == "goal" or kind == "goal_talk"):
			if not _req_any_ok(st, n):
				continue
			if str(n.get("priority", "")) == "first":
				head.append(id)
			elif kind == "goal_talk":
				talk.append(id)
			else:
				doors.append(id)
	var out: Array = head + mand + missing + talk + z1 + doors
	if mand.is_empty() and missing.is_empty():
		out += bonus
	if st.last_puzzle != "" and not st.is_solved(st.last_puzzle) and st.requirements_met(st.data.node(st.last_puzzle)):
		out.erase(st.last_puzzle)
		out.push_front(st.last_puzzle)
	return out


## Zone 4 queue (slice-04-spec 8.3, QA zone 4 r1 С1): the doctor and the residue (П23: «вернулся к ужину» → «внизу, у
## камина») → his room (DOC-01 or DOC-02, one is enough) → the orangery (CONS-01, CONS-02) → the key to the signs (GAL-02
## or CONS-03, the nearer one) → the maze → the board → Martha («Пора спать»). Only zone 4: the bonuses of zones 2–3 are
## never named; the second branch of a fork of zone 4 comes after Martha. A step that cannot be opened yet stays in the
## queue — its «-M» line (missing_line_z4) says what holds it.
static func _front_zone4(st: GameState) -> Array:
	var out: Array = []
	if not st.has("ev.EV-P23"):
		out.append("EV-P23")
	var bonus: Array = []
	for fork in [["PZ-DOC-01", "PZ-DOC-02"], ["PZ-GAL-02", "PZ-CONS-03"]]:
		if st.is_solved(fork[0]) or st.is_solved(fork[1]):
			for f in fork:
				if not st.is_solved(f) and st.requirements_met(st.data.node(f)):
					bonus.append(f)
	if not (st.is_solved("PZ-DOC-01") or st.is_solved("PZ-DOC-02")):
		out.append("PZ-DOC-02" if st.last_puzzle == "PZ-DOC-02" else "PZ-DOC-01")
	for id in ["PZ-CONS-01", "PZ-CONS-02"]:
		if not st.is_solved(id):
			out.append(id)
	if not st.clues.has("CL-MAZE-LEGEND") and not (st.is_solved("PZ-GAL-02") or st.is_solved("PZ-CONS-03")):
		out.append("PZ-CONS-03" if _legend_by_orangery(st) else "PZ-GAL-02")
	for id in ["PZ-MAZE-01", "PZ-CASE-02"]:
		if not st.is_solved(id):
			out.append(id)
	if st.is_solved("PZ-MAZE-01") and st.is_solved("PZ-CASE-02") and not st.has("ev.EV-NIGHT1"):
		out.append("EV-NIGHT1")
	out += bonus
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)) and not bonus.has(lp):
		out.erase(lp)
		out.push_front(lp)
	return out


## The key to the signs: by the orangery (CONS-03) when it is open and nearer — Clara is downstairs or outside, or the
## doctor's room is still shut; else the cuckoo (GAL-02) (spec 6.7: «-M» — the nearer branch, chosen when said).
static func _legend_by_orangery(st: GameState) -> bool:
	if not st.gate_open("GT-P11"):
		return false
	if not st.gate_open("GT-P23"):
		return true
	var loc := str(st.data.viewpoint(st.vp).get("location", ""))
	return not loc in ["LOC-GAL", "LOC-DOC", "LOC-JUL", "LOC-LIB"]


## Zone 4: the line of a step that cannot be played yet ("" — it can: its own area / precise lines).
static func missing_line_z4(st: GameState, id: String) -> String:
	var nav: Dictionary = st.data.node(id).get("nav", {})
	match id:
		"PZ-CONS-01":
			if not st.inventory.has("IT-OIL-CAN") and not st.is_solved(id):
				return "HINT-NAV-OIL-A1"
		"PZ-CONS-02", "PZ-CONS-03":
			if not st.gate_open("GT-P11"):
				return str(nav.get("missing", ""))
		"PZ-DOC-01", "PZ-DOC-02", "PZ-GAL-02":
			if not st.gate_open("GT-P23"):
				return str(nav.get("missing", "HINT-NAV-DOC01-M"))
		"PZ-MAZE-01":
			if not st.clues.has("CL-MAZE-LEGEND"):
				return str(nav.get("missing_cons", "")) if _legend_by_orangery(st) else str(nav.get("missing", ""))
		"PZ-CASE-02":
			if not st.has("ev.EV-P23"):
				return str(nav.get("missing", ""))
			if not (st.is_solved("PZ-DOC-01") or st.is_solved("PZ-DOC-02")):
				return str(nav.get("missing_doc", ""))
			if not st.is_solved("PZ-CONS-02"):
				return str(nav.get("missing_cons", ""))
		"EV-NIGHT1":
			var ml: Dictionary = st.data.node(id).get("missing_lines", {})
			for pz in ["PZ-MAZE-01", "PZ-CASE-02"]:
				if not st.is_solved(pz) and ml.has(pz):
					return str(ml[pz])
	return ""


## Zone 5 queue (slice-05-spec 8.3): the workshop door → the machine (WORK-02, WORK-03) → the vice → the sundial (the
## gnomon: the spare on the bench or the statues, the nearer branch) → the chapel door → the window → the slabs → home
## (Ida on the way out, then Martha's lunch). Only zone 5; the bonuses (CHAP-04, the second gnomon branch) come last.
static func _front_zone5(st: GameState) -> Array:
	var out: Array = []
	for id in ["PZ-WORK-01", "PZ-WORK-02", "PZ-WORK-03", "PZ-WORK-06", "PZ-MAZE-03", "PZ-CHAP-01", "PZ-CHAP-02",
			"PZ-CHAP-03"]:
		if not st.is_solved(id):
			out.append(id)
	if st.is_solved("PZ-CHAP-03") and not st.has("ev." + Zone5.IDA):
		out.append(Zone5.IDA)
	if st.has("ev." + Zone5.IDA) and not st.has("ev." + Zone5.END):
		out.append(Zone5.END)
	for id in ["PZ-CHAP-04", "PZ-MAZE-02"]:
		if not st.is_solved(id) and st.requirements_met(st.data.node(id)) and not (id == "PZ-MAZE-02" and st.has(Zone5.GNOMON_SET)):
			out.append(id)
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)):
		out.erase(lp)
		out.push_front(lp)
	return out


## Zone 5: the line of a step that cannot be played yet ("" — it can: its own area / precise lines).
static func missing_line_z5(st: GameState, id: String) -> String:
	var nav: Dictionary = st.data.node(id).get("nav", {})
	var signs := st.clues.has("CL-SIGNS-1") and st.clues.has("CL-SIGNS-2")
	match id:
		"PZ-WORK-02":
			if st.gate_open("GT-P10") and not st.inventory.has("IT-CLOCK-KEY"):
				return str(nav.get("missing", ""))
		"PZ-WORK-03":
			if st.is_solved("PZ-WORK-02") and not signs:
				return str(nav.get("missing", ""))
		"PZ-WORK-06":
			if st.gate_open("GT-P10") and not st.inventory.has("IT-POKER"):
				return str(nav.get("missing", ""))
		"PZ-MAZE-03":
			if not (st.inventory.has("IT-GNOMON") or st.inventory.has("IT-GNOMON-SPARE") or st.has(Zone5.GNOMON_SET)):
				# Ф-III-2: the nearer branch — the bench when Clara is in the workshop yard or inside, else the statues
				var loc := str(st.data.viewpoint(st.vp).get("location", ""))
				return "HINT-NAV-GNOMON-P-BENCH" if st.gate_open("GT-P10") and loc == "LOC-WORK" else "HINT-NAV-GNOMON-P-STATUES"
			if not signs:
				return str(nav.get("missing_sides", ""))
		Zone5.END:
			var ml: Dictionary = st.data.node(id).get("missing_lines", {})
			for pz in ["PZ-WORK-03", "PZ-WORK-06"]:
				if not st.is_solved(pz) and ml.has(pz):
					return str(ml[pz])
	return ""


## Zone 6 queue (slice-06-spec 3.3, 8.3): Martha at Ida's door (П25) → the catalogue → the cabinet (WORK-05) → the
## window (IDA-03) → the letters when Ф-III-1 is still open → the board → Ida in the library. Only zone 6.
static func _front_zone6(st: GameState) -> Array:
	var out: Array = []
	if not st.gate_open("GT-P25"):
		out.append("EV-P25")
	for id in ["PZ-IDA-01", "PZ-WORK-05", "PZ-IDA-03"]:
		if not st.is_solved(id):
			out.append(id)
	if not st.is_solved("PZ-IDA-02") and not st.is_solved("PZ-CHAP-04") and st.gate_open("GT-P25"):
		out.append("PZ-IDA-02")
	if not st.is_solved("PZ-CASE-03"):
		out.append("PZ-CASE-03")
	elif not st.has("ev." + Zone6.CONF):
		out.append(Zone6.CONF)
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)):
		out.erase(lp)
		out.push_front(lp)
	return out


## Zone 7 queue (slice-07-spec 3.1, 3.3, 8.3): the doorman (WORK-04) → the hoist (PIER-02) → the corner of the coat
## (PIER-03) → the hatch (ARCH-01) → the chest (ARCH-02) → the skylight (ARCH-03) → Ida → the supper. Bonuses and the
## fork ARCH-04 are not hinted. Only zone 7.
static func _front_zone7(st: GameState) -> Array:
	var out: Array = []
	for id in ["PZ-WORK-04", "PZ-PIER-02", "PZ-PIER-03", "PZ-ARCH-01", "PZ-ARCH-02", "PZ-ARCH-03"]:
		if not st.is_solved(id):
			out.append(id)
	if st.is_solved("PZ-ARCH-03") and not st.has("ev." + Zone7.FRAG):
		out.append(Zone7.FRAG)
	if st.has("ev." + Zone7.FRAG) and not st.has("ev." + Zone7.END):
		out.append(Zone7.END)
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)):
		out.erase(lp)
		out.push_front(lp)
	return out


## Zone 8 (slice-08-spec 8.3): the mandatory puzzles that can be played now, then the ones still waiting; the safe
## only while it closes Ф-IV-1 (a bonus is not led to); the nursery door at the end.
static func _front_zone8(st: GameState) -> Array:
	var ready: Array = []
	var later: Array = []
	for id in ["PZ-STUDY-05", "PZ-SEC-01", "PZ-SEC-02", "PZ-SEC-03", "PZ-MUS-01", "PZ-MUS-02", "PZ-MUS-03"]:
		if st.is_solved(id):
			continue
		if id == "PZ-SEC-02" and (Zone8.is_bonus(st, id) or not Zone8._missing(st, "F-IV-1")):
			continue
		if st.requirements_met(st.data.node(id)):
			ready.append(id)
		else:
			later.append(id)
	var out: Array = ready + later
	if out.is_empty() and not st.has("ev." + Zone8.END):
		out.append(Zone8.END)
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)):
		out.erase(lp)
		out.push_front(lp)
	return out


## Zone 9 (slice-09-spec 8.3): Ida's lantern, then the mandatory puzzles that can be played now, then the ones still
## waiting (the ballerina's box is a bonus — not led to); Martha in the hall at the end.
static func _front_zone9(st: GameState) -> Array:
	var out: Array = []
	if not st.has("ev." + Zone9.LANTERN):
		out.append(Zone9.LANTERN)
	var later: Array = []
	for id in ["PZ-NURS-01", "PZ-NURS-02", "PZ-NURS-03", "PZ-BOUD-01", "PZ-BOUD-03", "PZ-CASE-04"]:
		if st.is_solved(id):
			continue
		if st.requirements_met(st.data.node(id)):
			out.append(id)
		else:
			later.append(id)
	out.append_array(later)
	if st.has("ev." + Zone9.CALL) and not st.has("ev." + Zone9.END):
		out.append(Zone9.END)
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)):
		out.erase(lp)
		out.push_front(lp)
	return out


## Zone 10 (slice-10-spec 8.3): the morning scene, then the cellar and the boiler room in their order, the passage
## (both branches of Ф-V-1 until one is open; then only the open one's); the firebox is a bonus — not led to.
## After the bell — Martha in the kitchen (EV-ZONE10-END); before it the lunch event leads to what is still open.
static func _front_zone10(st: GameState) -> Array:
	var out: Array = []
	if st.has(Zone10.ENTRY_UNSEEN):
		out.append(Zone10.ENTER)
	var ids: Array = ["PZ-CEL-02", "PZ-CEL-04", "PZ-CEL-05", "PZ-BOIL-03", "PZ-BOIL-02", "PZ-BOIL-01"]
	var west := st.gate_open("GT-P33")
	var east := st.gate_open("GT-P32")
	if not east:
		ids.append_array(["PZ-CEL-01", "PZ-CEL-03"])
	if not west:
		ids.append_array(["PZ-BIL-03", "PZ-STUDY-06"])
	var later: Array = []
	for id in ids:
		if st.is_solved(id):
			continue
		if st.requirements_met(st.data.node(id)):
			out.append(id)
		else:
			later.append(id)
	out.append_array(later)
	if st.has("ev." + Zone10.LUNCH) and not st.has("ev." + Zone10.END):
		out.push_front(Zone10.END)
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)):
		out.erase(lp)
		out.push_front(lp)
	return out


## Zone 13 (slice-13-spec 8.2): the entry (the telescope) until the eyepiece is looked at, then the chain OBS-01 → … →
## OBS-05, the accusation (after Felix's scene). One front (3.3).
static func _front_zone13(st: GameState) -> Array:
	var out: Array = []
	if not st.is_solved("PZ-OBS-01") and not st.has("seen.hs.HS-OBS-EYEPIECE") and not st.has("line.DLG-OBS-010"):
		out.append(Zone13.ENTER)
	var later: Array = []
	for id in ["PZ-OBS-01", "PZ-OBS-02", "PZ-OBS-03", "PZ-OBS-04", Zone13.OBS05, Zone13.CASE05]:
		if st.is_solved(id):
			continue
		if st.requirements_met(st.data.node(id)):
			out.append(id)
		else:
			later.append(id)
	out.append_array(later)
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)):
		out.erase(lp)
		out.push_front(lp)
	return out


## Normal: the puzzle left with its source not beside it — where the source is (-M-*); OBS-01 — the glasses in the
## bag; CASE-05 — the cards in the notebook.
static func missing_line_z13(st: GameState, id: String) -> String:
	if st.difficulty != "normal" or st.last_puzzle != id or st.is_solved(id):
		return ""
	var src := {"PZ-OBS-02": ["SNAP-HALL-PAINTING"], "PZ-OBS-03": ["SNAP-HALL-PAINTING"],
		"PZ-OBS-04": ["SNAP-HALL-PAINTING"], "PZ-OBS-05": ["CL-HALL-DIAL", "SNAP-HALL-DIAL"]}
	if not src.has(id):
		return ""
	for s in src[id]:
		if st.has("attached.%s.%s" % [id, s]) or st.has("viewed." + str(s)):
			return ""
	return str(st.data.node(id).get("nav", {}).get("missing", ""))


## Zone 12 (slice-12-spec 8.3): the door (QUIET-01), then the scene, the wall, the mechanism room in the order of the
## cards (MECH-01, MECH-02, MECH-04, MECH-03, MECH-05), the grate П39 (the end).
static func _front_zone12(st: GameState) -> Array:
	var out: Array = []
	var ids: Array = ["PZ-QUIET-01", Zone12.TARN, "PZ-QUIET-02", "PZ-MECH-01", "PZ-MECH-02", "PZ-MECH-04", "PZ-MECH-03",
		Zone12.MECH05]
	var later: Array = []
	for id in ids:
		if st.is_solved(id) or st.has("ev." + str(id)):
			continue
		if st.requirements_met(st.data.node(id)):
			out.append(id)
		else:
			later.append(id)
	out.append_array(later)
	if st.gate_open("GT-P39") and not st.has("ev." + Zone12.END):
		out.push_front(Zone12.END)
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)):
		out.erase(lp)
		out.push_front(lp)
	return out


## Zone 12: the «-M» line ("" — its own lines): on normal, a puzzle left with its source not looked at — the base of
## the owl, the clock's legend, the cutting, the pole in the bag (8.3). Easy shows the sources at once.
static func missing_line_z12(st: GameState, id: String) -> String:
	if st.difficulty != "normal" or st.last_puzzle != id or st.is_solved(id):
		return ""
	var src := {"PZ-QUIET-01": ["SNAP-OWL-BASE"], "PZ-QUIET-02": ["CL-HALL-DIAL", "SNAP-HALL-DIAL"],
		"PZ-MECH-04": ["DOC-CLIP-001"], "PZ-MECH-03": ["CL-LOCK-MODE"]}
	if not src.has(id):
		return ""
	for s in src[id]:
		if st.has("attached.%s.%s" % [id, s]) or st.has("viewed." + str(s)):
			return ""
	return str(st.data.node(id).get("nav", {}).get("missing", ""))


## Zone 11 (slice-11-spec 8.3): the entry (until a node of the passages is reached), the west and the east node, the
## house (BIL-03 if zone 10 did not have it, GATE-04, DIN-02), the call, the maze, the landing. PASS-01 is a bonus —
## not led to; PASS-02 only while BOIL-04 did not give the route (Ф-V-2).
static func _front_zone11(st: GameState) -> Array:
	var out: Array = []
	if st.has(Zone11.ENTRY_UNSEEN) or not (st.has("vp.VP-PASS-1") or st.has("vp.VP-PASS-2")):
		out.append(Zone11.ENTER)
	var ids: Array = ["PZ-PASS-04", "PZ-PASS-03"]
	if not st.is_solved("PZ-BOIL-04"):
		ids.append("PZ-PASS-02")
	ids.append_array(["PZ-BIL-03", "PZ-GATE-04", "PZ-DIN-02", Zone11.CALL, Zone11.PASS05])
	var later: Array = []
	for id in ids:
		if st.is_solved(id) or st.has("ev." + str(id)):
			continue
		if st.requirements_met(st.data.node(id)):
			out.append(id)
		else:
			later.append(id)
	out.append_array(later)
	if Zone11.end_ready(st):
		out.push_front(Zone11.END)
	var lp := st.last_puzzle
	if lp != "" and out.has(lp) and not st.is_solved(lp) and st.requirements_met(st.data.node(lp)):
		out.erase(lp)
		out.push_front(lp)
	return out


## Zone 11: the «-M» line ("" — its own lines): on normal, a puzzle left with its source not put beside — where the
## source is (the letters' number, the clock's windows, the tape, the place cards; 8.3). Easy shows them at once.
static func missing_line_z11(st: GameState, id: String) -> String:
	if st.difficulty != "normal" or st.last_puzzle != id or st.is_solved(id):
		return ""
	var src := {"PZ-PASS-04": ["CL-GRIMM-LETTERS", "SNAP-ARCH-INVOICE"], "PZ-PASS-02": ["CL-HALL-DIAL", "SNAP-HALL-DIAL"],
		"PZ-GATE-04": ["SNAP-GATE-TAPE"], "PZ-DIN-02": ["SNAP-DIN-SEATING"]}
	if not src.has(id):
		return ""
	for s in src[id]:
		if st.has("attached.%s.%s" % [id, s]) or st.has("viewed." + str(s)):
			return ""
	# PASS-04 (С-4): the line names the source the player has — the letters, or the invoice snapshot (Ф-IV-1 via ARCH-04)
	var nav: Dictionary = st.data.node(id).get("nav", {})
	var by_src: Dictionary = nav.get("missing_by_source", {})
	for s in src[id]:
		if by_src.has(s) and (st.clues.has(s) or st.snapshots.has(s) or st.documents.has(s)):
			return str(by_src[s])
	return str(nav.get("missing", ""))


## Zone 9: the «-M» line ("" — its own lines): the sign rose for the blocks, the doctor's note for the date lock.
static func missing_line_z9(st: GameState, id: String) -> String:
	var nav: Dictionary = st.data.node(id).get("nav", {})
	match id:
		"PZ-NURS-01":
			if not st.clues.has("CL-SIGNS-3"):
				return str(nav.get("missing", ""))
		"PZ-BOUD-01":
			if not st.documents.has("DOC-CONS-NOTE-A") and Zone9.boud01_stage(st) == 3:
				return str(nav.get("missing", ""))
	return ""


## Zone 8: the «-M» line of a step that cannot be played yet ("" — its own lines): the hall dial / the signs for
## Midnight, Martha's book for the telephone, the portrait for the cylinder (spec 8.3).
static func missing_line_z8(st: GameState, id: String) -> String:
	var nav: Dictionary = st.data.node(id).get("nav", {})
	match id:
		"PZ-STUDY-05":
			for c in ["CL-HALL-DIAL", "CL-SIGNS-1", "CL-SIGNS-2"]:
				if not st.clues.has(c):
					return str(nav.get("missing", ""))
		"PZ-SEC-03":
			if not st.documents.has("DOC-MARTHA-LEDGER"):
				return str(nav.get("missing", ""))
		"PZ-MUS-02":
			if not st.snapshots.has("SNAP-GAL-TARN"):
				return str(nav.get("missing", ""))
	return ""


## Zone 7: the «-M» line of a step that cannot be played yet ("" — its own lines): the pole for the hatch, a plate for
## the chest, the boathouse before the supper (spec 8.3).
static func missing_line_z7(st: GameState, id: String) -> String:
	var n := st.data.node(id)
	var nav: Dictionary = n.get("nav", {})
	match id:
		"PZ-ARCH-01":
			if not st.inventory.has("IT-HOOK-POLE"):
				return str(nav.get("missing", ""))
		"PZ-ARCH-02":
			if not st.clues.has("CL-PATENT-NO"):
				return str(nav.get("missing", ""))
		Zone7.END:
			for dep in n.get("missing_lines", {}):
				if not st.is_solved(str(dep)):
					return str(n["missing_lines"][dep])
	return ""


## Zone 6: the line of a step that cannot be played yet, or of what the open screen still lacks ("" — its own lines).
static func missing_line_z6(st: GameState, id: String, stage: String) -> String:
	var nav: Dictionary = st.data.node(id).get("nav", {})
	match id:
		"PZ-IDA-01":
			# normal / hard: entries lie on the tag and in the notebook too — once the table was looked at
			if st.has("line.DLG-IDAR-011"):
				for f in st.data.values(id, st.difficulty).get("facts", []):
					if not Zone6.place_read(st, str(f.get("where", "desk"))):
						return str(nav.get("missing", ""))
		"PZ-IDA-02":
			if st.has(Zone6.POCKET) and not st.has("seen.hs.HS-IDA-SEWING") \
					and not Array(st.data.values(id, st.difficulty).get("sewing", [])).is_empty():
				return str(nav.get("missing", ""))
		"PZ-WORK-05":
			if not st.clues.has("CL-CABINET-DRAWER"):
				return str(nav.get("missing", ""))
			if st.has(Zone6.STAGE2):           # stage 3: the light table (HINT-NAV-WORK05-S3-*)
				var s3: Array = nav.get("stage3", [])
				if s3.size() >= 2:
					return str(s3[1] if stage == "precise" else s3[0])
		"PZ-IDA-03":
			if not st.inventory.has("IT-BLUEPRINT-FRAG"):
				return str(nav.get("missing", ""))
		"PZ-CASE-03":
			if not (st.is_solved("PZ-IDA-02") or st.is_solved("PZ-CHAP-04")):
				return str(nav.get("missing", ""))
	return ""


static func _closed(st: GameState, n: Dictionary) -> bool:
	var c: Dictionary = n.get("closed_by", {})
	if c.is_empty():
		return false
	for cl in c.get("clues", []):
		if not st.clues.has(cl):
			return false
	return true


## requires, or any of requires_any (END2: the library key or EV-P21).
static func _req_any_ok(st: GameState, n: Dictionary) -> bool:
	if n.has("requires_any"):
		for r in n["requires_any"]:
			if st.requirements_met({"requires": r}):
				return true
		return false
	return st.requirements_met(n)


## The «-M» line of a mandatory puzzle that cannot be opened yet: by the missing item (HALL-01), the rain branch
## (CASE-01: neither the tape nor the barrel), else nav.missing.
static func missing_line(st: GameState, id: String) -> String:
	var nav: Dictionary = st.data.node(id).get("nav", {})
	var by_item: Dictionary = nav.get("missing_by_item", {})
	for it in by_item:
		if not st.inventory.has(it):
			return str(by_item[it])
	if nav.has("missing_rain") and not st.is_solved("PZ-GATE-02") and not st.clues.has("CL-BARREL"):
		var others := true
		for dep in st.data.node(id).get("requires", {}).get("all_of", []):
			others = others and st.is_solved(str(dep))
		if others:
			return str(nav["missing_rain"])
	return str(nav.get("missing", ""))


## Chooses the thought now. current_puzzle — the puzzle screen the player is on ("" if none).
## Returns {target, stage, line} (line "" when there is nothing to say).
static func select(st: GameState, current_puzzle: String = "") -> Dictionary:
	var fr := front(st)
	if current_puzzle != "" and fr.has(current_puzzle):
		var n := st.data.node(current_puzzle)
		var nav: Dictionary = n.get("nav", {})
		if st.knows_met(n):
			return {"target": current_puzzle, "stage": "ready", "line": str(nav.get("ready", ""))}
		if nav.get("missing") != null:
			return {"target": current_puzzle, "stage": "missing", "line": str(nav["missing"])}
	if fr.is_empty():
		return {"target": "", "stage": "", "line": ""}
	var target: String = fr[0]
	var stage := "area"
	if st.hint.get("last_target", "") == target:
		if st.hint.get("last_stage", "") == "area":
			stage = "precise"
		elif fr.size() > 1:
			target = fr[1]          # the same target goes to the end of the queue (каркас 3.5 п.3)
			stage = "area"
			if st.hint.get("last_target", "") == target and st.hint.get("last_stage", "") == "area":
				stage = "precise"
		else:
			stage = "precise"
	var tn := st.data.node(target)
	if Zone13.in_zone(st):
		var m13 := missing_line_z13(st, target)
		if m13 != "":
			return {"target": target, "stage": "missing", "line": m13}
	elif Zone12.in_zone(st):
		var m12 := missing_line_z12(st, target)
		if m12 != "":
			return {"target": target, "stage": "missing", "line": m12}
	elif Zone11.in_zone(st):
		var m11 := missing_line_z11(st, target)
		if m11 != "":
			return {"target": target, "stage": "missing", "line": m11}
		if target == "PZ-BIL-03" and stage == "area":
			return {"target": target, "stage": stage, "line": "HINT-NAV-BIL03-A1-Z11"}   # decision 81: its own ID
	elif Zone9.in_zone(st):
		var m9 := missing_line_z9(st, target)
		if m9 != "":
			return {"target": target, "stage": "missing", "line": m9}
		if target == "PZ-BOUD-01" and stage == "precise":
			# the secretaire's precise thought follows its stage (the drawers, the tray, the date lock)
			var pl: Array = tn.get("nav", {}).get("precise", [])
			if not pl.is_empty():
				return {"target": target, "stage": stage, "line": str(pl[mini(Zone9.boud01_stage(st), pl.size()) - 1])}
	elif Zone8.in_zone(st):
		var m8 := missing_line_z8(st, target)
		if m8 != "":
			return {"target": target, "stage": "missing", "line": m8}
	elif Zone7.in_zone(st):
		var m7 := missing_line_z7(st, target)
		if m7 != "":
			return {"target": target, "stage": "missing", "line": m7}
	elif Zone6.in_zone(st):
		var m6 := missing_line_z6(st, target, stage)
		if m6 != "":
			return {"target": target, "stage": "missing" if not m6.contains("-S3-") else stage, "line": m6}
	elif Zone5.in_zone(st):
		var m5 := missing_line_z5(st, target)
		if m5 != "":
			return {"target": target, "stage": "missing", "line": m5}
	elif Zone4.in_zone(st):
		var m4 := missing_line_z4(st, target)
		if m4 != "":
			return {"target": target, "stage": "missing", "line": m4}
	elif Zone2.in_house(st) and tn.get("kind") in ["puzzle", "action"] and not st.requirements_met(tn) and tn.get("nav", {}).has("missing"):
		var ml := missing_line(st, target)
		if ml != "":
			return {"target": target, "stage": "missing", "line": ml}
	var nav2: Dictionary = st.data.node(target).get("nav", {})
	var lines: Array = nav2.get(stage, [])
	if lines.is_empty():
		lines = nav2.get("area", [])
	if lines.is_empty():                  # a step with one precise line only (END4: «Поздно. Марта ждёт в холле»)
		lines = nav2.get("precise", [])
	var key := "%s:%s" % [target, stage]
	var counts: Dictionary = st.hint.get("counts", {})
	var idx := int(counts.get(key, 0))
	var line := str(lines[idx % lines.size()]) if not lines.is_empty() else ""
	return {"target": target, "stage": stage, "line": line}


## Records that a thought was shown (journal, stats, rotation).
static func commit(st: GameState, sel: Dictionary) -> void:
	if sel.get("line", "") == "":
		return
	st.hint["last_target"] = sel["target"]
	st.hint["last_stage"] = sel["stage"]
	var key := "%s:%s" % [sel["target"], sel["stage"]]
	var counts: Dictionary = st.hint.get("counts", {})
	counts[key] = int(counts.get(key, 0)) + 1
	st.hint["counts"] = counts
	st.hints_used += 1
	st.thoughts_log.append({"line": sel["line"], "vp": st.vp})
	if sel["target"] != "" and st.data.node(sel["target"]).get("kind") in ["puzzle", "action"]:
		var s := st.stats_for(sel["target"])
		s["hints"] = int(s["hints"]) + 1


## Button press. Returns {action, lines}:
##   easy:   action "show", lines [thought]
##   normal: "wait_started" [HINT-WAIT-0x] | "busy" [HINT-WAIT-BUSY] | "ready" (UI shows the ready card)
##   hard:   "none"
static func request(st: GameState, current_puzzle: String = "") -> Dictionary:
	match mode(st):
		"instant":
			var sel := select(st, current_puzzle)
			commit(st, sel)
			return {"action": "show", "lines": [sel["line"]] if sel["line"] != "" else [], "sel": sel}
		"wait":
			if st.hint.get("ready", false):
				return {"action": "ready", "lines": []}
			if st.hint.get("pending", false):
				return {"action": "busy", "lines": ["HINT-WAIT-BUSY"]}
			var preview := select(st, current_puzzle)
			st.hint["pending"] = true
			st.hint["remaining"] = wait_seconds(st, preview.get("stage", "") == "precise")
			st.hint["pending_target"] = preview.get("target", "")
			var n := int(st.hint.get("requests", 0))
			st.hint["requests"] = n + 1
			return {"action": "wait_started", "lines": ["HINT-WAIT-0%d" % (n % 3 + 1)]}
	return {"action": "none", "lines": []}


## Called every frame with game time; speed > 1 is the debug acceleration.
static func tick(st: GameState, delta: float) -> bool:
	if not st.hint.get("pending", false):
		return false
	st.hint["remaining"] = float(st.hint["remaining"]) - delta
	if st.hint["remaining"] <= 0.0:
		st.hint["pending"] = false
		st.hint["remaining"] = 0.0
		st.hint["ready"] = true
		return true
	return false


static func cancel(st: GameState) -> void:
	st.hint["pending"] = false
	st.hint["ready"] = false
	st.hint["remaining"] = 0.0


## "Подумать" on a ready thought: content is chosen now (каркас 3.5 п.4).
static func open_ready(st: GameState, current_puzzle: String = "") -> Array:
	var lines: Array = []
	var pending_target := str(st.hint.get("pending_target", ""))
	if pending_target != "" and st.is_solved(pending_target):
		lines.append("HINT-SELF-01")
	var sel := select(st, current_puzzle)
	commit(st, sel)
	if sel["line"] != "":
		lines.append(sel["line"])
	st.hint["ready"] = false
	st.hint["pending_target"] = ""
	return lines
