class_name Zone5
extends RefCounted
## Zone 5 «Утро дня 2: мастерская, солнечные часы, часовня» rules over GameState (docs/levels/slice-05-spec.md v0.6):
## the hand-over from zone 4 (no «Конец зоны 4» screen — after Night 1 the morning frame, the kitchen, the clock strikes
## nine), the day twins of the garden and the maze centre, the poker taken again, the gnomon fork (Ф-III-2), Ida in the
## maze after the chapel (EV-IDA-MAZE), the lunch at noon (EV-ZONE5-END) and its statistics.
## Data: slices/slice_05.yaml (raw["slice5"]), progression.yaml (zone: 5), people/npcs.yaml. Pure logic —
## tests/test_zone5.gd.

const ENTER := "EV-ZONE5-ENTER"
const IDA := "EV-IDA-MAZE"
const LUNCH := "EV-LUNCH"
const END := "EV-ZONE5-END"
## Set by enter(), cleared when the morning has been seen to its end: a save in between replays it (as zone 4).
const MORNING_UNSEEN := "zone5.morning_unseen"
## The gnomon sits in the sundial's socket (the screen's stage 1, MAZE-03) — Q-GNOMON closes, the plugs' drawer is out.
const GNOMON_SET := "seen.z5_gnomon_set"
## Q-STATUES closes: the statues turned (MAZE-02) or not needed any more (the gnomon is in).
const STATUES_DONE := "seen.z5_statues_done"
## Which gnomon went into the socket (the other one stays a bonus in the bag).
const GNOMON_USED := "zone5.gnomon_used."


static func slice5(data: GameData) -> Dictionary:
	return data.raw.get("slice5", {})


static func available(data: GameData) -> bool:
	return not slice5(data).get("enter", {}).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


# ------------------------------------------------------------ the entry (spec 2.1)

## After Night 1 (EV-ZONE4-END) when zone 5 is in the data: EV-ZONE5-ENTER, Martha at the stove, the morning frame and
## her lines in the kitchen, the clock strikes nine. Returns what the screen plays:
## {scene: [line ids], frame, to, lines, sound, autosave}.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice5(st.data).get("enter", {})
	for ev in en.get("events", []):
		st.set_flag("ev." + str(ev))
	var sc: Dictionary = en.get("scene", {})
	if not Array(sc.get("lines", [])).is_empty():
		st.set_flag(MORNING_UNSEEN)
	st.slice_ended = false
	NpcLogic.refresh(st)
	return {"scene": Array(sc.get("lines", [])).duplicate(), "frame": str(sc.get("frame", "")),
		"to": str(en.get("to", "VP-KIT-1")), "lines": Array(en.get("lines", [])).duplicate(),
		"sound": str(en.get("sound", "")), "autosave": bool(en.get("autosave", true))}


## A save made on the «Конец зоны 4» screen of an earlier build (or during the morning frame): the game goes on.
static func pending_entry(st: GameState) -> bool:
	if not available(st.data):
		return false
	if st.has(MORNING_UNSEEN):
		return true
	return st.has("ev." + str(Zone4.end_cfg(st.data).get("event", "EV-ZONE4-END"))) and not in_zone(st)


static func morning_seen(st: GameState) -> void:
	st.flags.erase(MORNING_UNSEEN)


# ------------------------------------------------------------ the day (spec 4.2, 5.3)

## The panorama of a viewpoint now: the day twin of the garden and the maze centre in zone 5 (same geometry, same
## touch zones — viewpoints.yaml panorama_day), else its own.
static func panorama(st: GameState, vp_id: String) -> String:
	var vp := st.data.viewpoint(vp_id)
	if in_zone(st) and str(vp.get("panorama_day", "")) != "":
		return str(vp["panorama_day"])
	return str(vp.get("panorama", ""))


## The hour on the hall clock: 9 in the morning, 12 at the end (slice_05.yaml clock).
static func clock_hour(st: GameState) -> int:
	var h := 9
	for c in slice5(st.data).get("clock", []):
		if st.cond_ok(c.get("when")):
			h = maxi(h, int(c.get("hour", 9)))
	return h


# ------------------------------------------------------------ derived progression

## After any change: Q-STATUES closes when the statues are done or the gnomon is in; MAZE-02 says what the column held
## (with the spare already taken — the tin with the child's drawing, DOC-MAZE-BONUS). {given, lines, sound}.
static func update(st: GameState) -> Dictionary:
	var out := {"given": [], "lines": [], "sound": ""}
	if not in_zone(st):
		return out
	if (st.is_solved("PZ-MAZE-02") or st.has(GNOMON_SET)) and not st.has(STATUES_DONE):
		st.set_flag(STATUES_DONE)
	if st.is_solved("PZ-MAZE-02") and not st.has("zone5.column_said"):
		st.set_flag("zone5.column_said")
		if st.has("taken.IT-GNOMON-SPARE"):
			if st.give("DOC-MAZE-BONUS") != "":
				out["given"].append("DOC-MAZE-BONUS")
			out["lines"].append("DLG-MAZE-103")
		else:
			out["lines"].append("DLG-MAZE-101")
	if st.is_solved("PZ-CHAP-03") and st.inventory.has("IT-FEATHER-4") and not st.has("zone5.feather4_said"):
		st.set_flag("zone5.feather4_said")
		out["lines"].append("DLG-CHAP-032")     # the fourth feather before the third (texts 0.4 п. 1)
	return out


# ------------------------------------------------------------ the Owl Path (texts 0.4 п. 1)

## The feathers of the pouch «Совиный путь» by their number: F1 is the pouch itself (IT-OWLPATH), Fn — IT-FEATHER-n.
## A feather not found yet leaves a gap at its place ("" — F4 before F3 stays the fourth). {slots: [ids or ""], n}.
static func owl_path(st: GameState) -> Dictionary:
	var top := 0
	var have := {}
	for it in st.inventory:
		var id := str(it)
		var k := 1 if id == "IT-OWLPATH" else (int(id.substr(11)) if id.begins_with("IT-FEATHER-") else 0)
		if k > 0:
			have[k] = id
			top = maxi(top, k)
	var slots: Array = []
	for k in range(1, top + 1):
		slots.append(str(have.get(k, "")))
	return {"slots": slots, "n": have.size()}


## The sundial screen, stage 1: the gnomon goes into the socket (the item stays in the bag till MAZE-03 is solved — the
## node needs it; consumed_by takes it then). Returns false when there is no gnomon in the bag.
static func set_gnomon(st: GameState, item: String) -> bool:
	if not item in ["IT-GNOMON", "IT-GNOMON-SPARE"] or not st.inventory.has(item):
		return false
	st.set_flag(GNOMON_SET)
	st.set_flag(GNOMON_USED + item)
	update(st)
	return true


## After MAZE-03: consumed_by took both gnomons; the one that did not go into the socket comes back (a bonus, 3.3).
static func after_solved(st: GameState, pz: String) -> void:
	if pz != "PZ-MAZE-03":
		return
	for it in ["IT-GNOMON", "IT-GNOMON-SPARE"]:
		if st.has("taken." + it) and not st.has(GNOMON_USED + it) and not st.inventory.has(it):
			for other in ["IT-GNOMON", "IT-GNOMON-SPARE"]:
				if other != it and st.has(GNOMON_USED + other):
					st.give(it)


# ------------------------------------------------------------ Ida in the maze (spec 2.2 п. 10, 7.1)

static func ida_cfg(data: GameData) -> Dictionary:
	return slice5(data).get("ida_scene", {})


## Coming out of the chapel into the maze centre after CHAP-03, once.
static func ida_ready(st: GameState, from_vp: String, to_vp: String) -> bool:
	var c := ida_cfg(st.data)
	if c.is_empty() or st.has("ev." + IDA) or not in_zone(st):
		return false
	return to_vp == str(c.get("enter", "VP-MAZE-C")) and from_vp == str(c.get("from", "VP-CHAP-1")) \
		and st.cond_ok(Array(c.get("requires", [])))


## The scene was seen: EV-IDA-MAZE, her facts, Q-IDA-BROOCH. Returns the given ids.
static func ida_done(st: GameState) -> Array:
	var c := ida_cfg(st.data)
	st.set_flag("ev." + IDA)
	for f in c.get("set", []):
		st.set_flag(str(f))
	var given: Array = st.solve(IDA)
	for g in c.get("give", []):
		if st.give(str(g)) != "":
			given.append(g)
	NpcLogic.refresh(st)
	return given


# ------------------------------------------------------------ the end of the zone (spec 2.2 п. 11)

static func end_cfg(data: GameData) -> Dictionary:
	return slice5(data).get("end", {})


## The lunch frame after Martha's call: [{frame, sound, lines}] for ScenePlayer.setup_frames ([] — none in the data).
static func lunch_frames(data: GameData) -> Array:
	var l: Dictionary = end_cfg(data).get("lunch", {})
	if l.is_empty():
		return []
	return [{"frame": str(l.get("frame", "")), "sound": str(l.get("sound", "")), "lines": Array(l.get("lines", [])).duplicate()}]


static func end_ready(st: GameState) -> bool:
	return st.requirements_met({"requires": end_cfg(st.data).get("requires", {})})


## Bonuses left at the end (the confirm card UI-END5-05): {puzzles, rooms (easy, normal), all_done}.
static func end_unsolved(st: GameState) -> Dictionary:
	var conf: Dictionary = end_cfg(st.data).get("confirm_if_unsolved", {})
	var pz: Array = []
	var rooms: Array = []
	for p in conf.get("puzzles", []):
		if st.is_solved(p):
			continue
		if p == "PZ-MAZE-02" and st.has(GNOMON_SET):
			continue                 # the fork was taken by the spare gnomon: the statues are a bonus no one waits for
		pz.append(p)
		var loc := str(st.data.node(p).get("location", ""))
		if bool(conf.get("list_unsolved", {}).get(st.difficulty, false)) and loc != "" and not rooms.has(loc):
			rooms.append(loc)
	return {"puzzles": pz, "rooms": rooms, "all_done": pz.is_empty()}


## Statistics of the end screen (UI-END5-03/04).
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
	st.set_flag("ev." + str(end_cfg(st.data).get("event", END)))
	st.solve(END)


## «Остаться» on the confirm card: the lunch is taken back (Martha stays in the hall, her «Дальше» ends again).
static func cancel_end(st: GameState) -> void:
	st.flags.erase("ev." + LUNCH)
	st.flags.erase("ev." + str(end_cfg(st.data).get("event", END)))
	st.flags.erase("solved." + END)
	st.solved_order.erase(END)
