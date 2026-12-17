class_name Zone6
extends RefCounted
## Zone 6 «После обеда: комната Иды» rules over GameState (docs/levels/slice-06-spec.md v0.3): the hand-over from zone 5
## (no «Конец зоны 5» screen — after the lunch the hall at one o'clock, Martha with her keys, the talk AFTN), Martha
## unlocking Ida's door (П25), her leaving on Clara's first exit from the room, the facts of the catalogue by where they
## lie, the cabinet's stages (WORK-05), Ida's confession in the library after the board (EV-IDA-CONF) and the end.
## Data: slices/slice_06.yaml (raw["slice6"]), progression.yaml (zone: 6), people/npcs.yaml. Pure logic —
## tests/test_zone6.gd.

const ENTER := "EV-ZONE6-ENTER"
const CONF := "EV-IDA-CONF"
const END := "EV-ZONE6-END"
## Set by enter(), cleared when the hall talk was opened: a save in between opens it again.
const HALL_UNSEEN := "zone6.hall_unseen"
## Martha has left Ida's room (Clara's first exit after П25, DLG-IDAM6-010).
const MARTHA_LEFT := "seen.z6_martha_left"
## The pocket of the catalogue cover was looked at (S-19 opens).
const POCKET := "seen.z6_pocket"
## WORK-05: the drawer is open (stages 1–2 done) — the tracings and F3 lie in it; stage 3 waits on the light table.
const STAGE2 := "seen.z6_work05_stage2"
## The first opening of the cabinet with the drawer known (DLG-WORK-100 is said once).
const CABINET_SAID := "zone6.cabinet_said"


static func slice6(data: GameData) -> Dictionary:
	return data.raw.get("slice6", {})


static func available(data: GameData) -> bool:
	return not slice6(data).get("enter", {}).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


# ------------------------------------------------------------ the entry (spec 2.1)

## After the lunch (EV-ZONE5-END) when zone 6 is in the data: EV-ZONE6-ENTER, Martha in the hall with her keys (her
## talk AFTN opens by itself), the clock at one. Returns what the screen plays: {to, dialog, npc, autosave}.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice6(st.data).get("enter", {})
	for ev in en.get("events", [ENTER]):
		st.set_flag("ev." + str(ev))
	st.set_flag(HALL_UNSEEN)
	st.slice_ended = false
	NpcLogic.refresh(st)
	return {"to": str(en.get("to", "VP-HALL-1")), "dialog": str(en.get("dialog", "AFTN")), "npc": "MARTHA",
		"autosave": bool(en.get("autosave", true))}


## A save made on the «Конец зоны 5» screen of an earlier build (or before the hall talk): the game goes on.
static func pending_entry(st: GameState) -> bool:
	if not available(st.data):
		return false
	if st.has(HALL_UNSEEN):
		return true
	return st.has("ev." + str(Zone5.end_cfg(st.data).get("event", "EV-ZONE5-END"))) and not in_zone(st)


static func hall_seen(st: GameState) -> void:
	st.flags.erase(HALL_UNSEEN)


## The hour on the hall clock: one in the afternoon (slice_06.yaml clock).
static func clock_hour(st: GameState) -> int:
	var h := 13
	for c in slice6(st.data).get("clock", []):
		if st.cond_ok(c.get("when")):
			h = maxi(h, int(c.get("hour", 13)))
	return h


# ------------------------------------------------------------ derived progression

## After any change: the event nodes of the zone whose ev. flag is set are solved (EV-P25 → GT-P25).
static func update(st: GameState) -> Dictionary:
	var out := {"given": [], "lines": [], "sound": ""}
	if not in_zone(st):
		return out
	for id in st.data.node_order:
		var n := st.data.node(id)
		if int(n.get("zone", 0)) != 6 or str(n.get("kind", "")) != "event" or st.is_solved(id) or id in [CONF, END]:
			continue
		if st.has("ev." + id):
			out["given"].append_array(st.solve(id))
	# the letters with the chapel's photograph known: the same sign as Veld's in 1901 (DLG-IDAR-023, after 022)
	if st.is_solved("PZ-IDA-02") and st.clues.has("CL-WELD-BROOCH") and not st.has("zone6.letters_said"):
		st.set_flag("zone6.letters_said")
		out["lines"].append("DLG-IDAR-023")
	# the window: «Значит, был другой лист. И давно» right after DLG-IDAR-032
	if st.is_solved("PZ-IDA-03") and not st.has("zone6.window_said"):
		st.set_flag("zone6.window_said")
		out["lines"].append("DLG-IDAR-032-B")
	return out


## Clara leaves a viewpoint: the first time out of Ida's room after П25 Martha stays to finish and says so
## (DLG-IDAM6-010); she is gone from there the next time. Returns the lines to say.
static func on_exit(st: GameState, from_vp: String, _to_vp: String) -> Array:
	var ml: Dictionary = slice6(st.data).get("martha_leaves", {})
	if ml.is_empty() or not in_zone(st) or from_vp != str(ml.get("from", "VP-IDA-1")):
		return []
	var flag := str(ml.get("flag", MARTHA_LEFT))
	if st.has(flag) or not st.cond_ok(ml.get("requires")):
		return []
	st.set_flag(flag)
	return [str(ml.get("line", "DLG-IDAM6-010"))]


# ------------------------------------------------------------ the catalogue (PZ-IDA-01): the entries by where they lie

## Is a place of entries read: the desk (the cards — always, the catalogue is on it), the tag of the tray
## (DOC-IDA-TAG), Ida's working notebook (DOC-IDA-NOTEBOOK).
static func place_read(st: GameState, where: String) -> bool:
	match where:
		"desk":
			return true
		"tag":
			return st.documents.has("DOC-IDA-TAG")
		"notebook":
			return st.documents.has("DOC-IDA-NOTEBOOK")
	return false


## The entries of the level the player has read (values PZ-IDA-01.facts by where).
static func facts_visible(st: GameState) -> Array:
	var out: Array = []
	for f in st.data.values("PZ-IDA-01", st.difficulty).get("facts", []):
		if place_read(st, str(f.get("where", "desk"))):
			out.append(f)
	return out


## The params of the entries' texts (f.*): the gaps and the year from values, the drawer picture as a text grid
## (▫ / ▪, the rows top-down — the engine draws the same grid on the screen).
static func fact_params(data: GameData, level: String, f: Dictionary) -> Dictionary:
	var v := data.values("PZ-IDA-01", level)
	var p := {}
	for k in ["gap_scribe_bird", "gap_gate_musician", "bellows_before"]:
		if v.has(k):
			p[k] = num(v[k])
	var row := str(f.get("row", ""))
	var ans: Dictionary = v.get("answer", {}).get(row, {})
	if str(f.get("year", "")) == "answer" and ans.has("year"):
		p["year"] = num(ans["year"])
	if str(f.get("drawer", "")) == "answer" and ans.has("drawer"):
		p["drawer_icon"] = drawer_icon(v, Array(ans["drawer"]))
	return p


## A number of values as the text shows it: JSON brings ints as floats (5.0) — a whole number loses its «.0» (QA r1 М-1).
static func num(x: Variant) -> String:
	if typeof(x) == TYPE_FLOAT and is_equal_approx(float(x), roundf(float(x))):
		return str(int(roundf(float(x))))
	return str(x)


## The drawer pictogram as text: the cabinet front rows × places, the drawer [row, place] (1-based) filled.
static func drawer_icon(v: Dictionary, at: Array) -> String:
	var grid: Array = v.get("grid", [4, 6])
	var rows: Array = []
	for r in int(grid[0]):
		var s := ""
		for c in int(grid[1]):
			s += "▪" if at.size() == 2 and int(at[0]) == r + 1 and int(at[1]) == c + 1 else "▫"
		rows.append(s)
	return "\n" + "\n".join(rows)


## A document of entries (notebook.yaml builder ida_facts): its own text, then the entries that lie there.
static func facts_text(data: GameData, level: String, doc_id: String, tr: Callable) -> String:
	var d := data.document(doc_id)
	var where := str(d.get("where", "desk"))
	var out: Array = []
	if where != "desk" and str(d.get("text", "")) != "":
		out.append(str(tr.call(str(d["text"]), {})))
	for f in data.values("PZ-IDA-01", level).get("facts", []):
		if str(f.get("where", "desk")) == where:
			out.append("— " + str(tr.call(str(f["id"]), fact_params(data, level, f))))
	return "\n".join(out)


# ------------------------------------------------------------ the confession (spec 7.2, B8)

static func conf_cfg(data: GameData) -> Dictionary:
	return slice6(data).get("confession", {})


## Entering the library after the board, once.
static func conf_ready(st: GameState, to_vp: String) -> bool:
	var c := conf_cfg(st.data)
	if c.is_empty() or st.has("ev." + CONF) or not in_zone(st):
		return false
	return to_vp == str(c.get("enter", "VP-LIB-1")) and st.cond_ok(Array(c.get("requires", [])))


## The lines of the scene: DLG-IDAC-021 only if the photo on the bedside table was looked at (DLG-IDAR-040).
static func conf_lines(st: GameState) -> Array:
	var c := conf_cfg(st.data)
	var skip := {}
	for cl in c.get("conditional_lines", []):
		if not st.has("line." + str(cl.get("if_heard", ""))):
			skip[str(cl.get("line", ""))] = true
	var out: Array = []
	for ln in c.get("lines", []):
		if not skip.has(str(ln)):
			out.append(str(ln))
	return out


## The scene was seen: EV-IDA-CONF — the punched card, the phonograph crank, Q-PUNCH-CARD, her full name and the mark
## on the night chronicle (both by ev.EV-IDA-CONF in notebook.yaml). Returns the given ids.
static func conf_done(st: GameState) -> Array:
	var c := conf_cfg(st.data)
	st.set_flag("ev." + CONF)
	for f in c.get("set", []):
		st.set_flag(str(f))
	for cl in c.get("closes", []):
		st.set_flag("closed." + str(cl))
	var given: Array = st.solve(CONF)
	for g in c.get("gives", []):
		if st.give(str(g)) != "":
			given.append(g)
	NpcLogic.refresh(st)
	return given


# ------------------------------------------------------------ the end of the zone (spec 2.2 п. 8)

static func end_cfg(data: GameData) -> Dictionary:
	return slice6(data).get("end", {})


static func end_ready(st: GameState) -> bool:
	return st.has("ev." + CONF) and not st.has("ev." + END)


## Statistics of the end screen (UI-END6-03/04).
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
	NpcLogic.refresh(st)
