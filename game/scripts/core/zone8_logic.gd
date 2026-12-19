class_name Zone8
extends RefCounted
## Zone 8 «Вечер дня 2: „Полночь“, кабинет секретаря, музыкальный салон» rules over GameState
## (docs/levels/slice-08-spec.md v0.2): the hand-over from zone 7 (no «Конец зоны 7» screen — the supper of day 2 over
## its frame, then the dining room, the hall clock strikes eight, G-29 / G-30), the hall clock at eight / nine / ten,
## the documents built from values (the calendar and the schedule of Felix, the carbon, the telegraph directory, the
## bottoms of the music boxes), the doctor who heard the voice from the salon, and the end: the nursery door with the
## key (П28) after SEC-03 and the fork Ф-IV-1 (ARCH-04 in zone 7 or the safe SEC-02 here).
## Data: slices/slice_08.yaml (raw["slice8"]), progression.yaml (zone: 8), people/npcs.yaml. Pure logic —
## tests/test_zone8.gd.

const ENTER := "EV-ZONE8-ENTER"
const END := "EV-ZONE8-END"
## Set by enter(), cleared when the entry scene was played: a save in between plays it again.
const ENTRY_UNSEEN := "zone8.entry_unseen"
## DLG-CORD8-020 — the doctor heard the voice from the salon (the first time in the living room after MUS-02).
const DOCTOR_SAID := "zone8.doctor_heard"
const NURSERY_GATE := "GT-P28"
const NURSERY_KEY := "IT-NURSERY-KEY"


static func slice8(data: GameData) -> Dictionary:
	return data.raw.get("slice8", {})


static func available(data: GameData) -> bool:
	return not slice8(data).get("enter", {}).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


# ------------------------------------------------------------ the entry (spec 2.1)

## After Martha's bell of zone 7 (EV-ZONE7-END) when zone 8 is in the data: EV-ZONE8-ENTER (→ П17, the salon), G-29,
## G-30. Returns what the screen plays: {frame, scene (the supper of day 2), to, lines, sound, autosave}.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice8(st.data).get("enter", {})
	for ev in en.get("events", [ENTER]):
		st.set_flag("ev." + str(ev))
	st.set_flag(ENTRY_UNSEEN)
	st.slice_ended = false
	var given: Array = st.solve(ENTER)
	NpcLogic.refresh(st)
	var sc: Dictionary = en.get("scene", {})
	return {"frame": str(sc.get("frame", "")), "scene": Array(sc.get("lines", [])).duplicate(),
		"to": str(en.get("to", "VP-DIN-1")), "lines": Array(en.get("lines", [])).duplicate(),
		"sound": str(en.get("sound", "")), "autosave": bool(en.get("autosave", true)), "given": given}


## A save made on the «Конец зоны 7» screen of an earlier build (or during the supper scene): the game goes on.
static func pending_entry(st: GameState) -> bool:
	if not available(st.data):
		return false
	if st.has(ENTRY_UNSEEN):
		return true
	return st.has("ev." + str(Zone7.end_cfg(st.data).get("event", Zone7.END))) and not in_zone(st)


static func entry_seen(st: GameState) -> void:
	st.flags.erase(ENTRY_UNSEEN)


## The hour on the hall clock: eight after the supper, nine once the secretary's door is open, ten at the end.
static func clock_hour(st: GameState) -> int:
	var h := 0
	for c in slice8(st.data).get("clock", []):
		if st.cond_ok(c.get("when")):
			h = maxi(h, int(c.get("hour", 20)))
	return h


## Arriving at a viewpoint in zone 8: the doctor by the fire heard the voice from the salon — the first time in the
## living room after MUS-02 (DLG-CORD8-020).
## The first time in the study in zone 8 — «Кабинет пуст» (slice_08.yaml first_enter).
static func on_enter(st: GameState, vp_id: String) -> Array:
	var out: Array = []
	if not in_zone(st) or st.has("ev." + END):
		return out
	var fe: Variant = slice8(st.data).get("first_enter", {}).get(vp_id)
	if fe != null and not st.has("zone8.first." + vp_id):
		st.set_flag("zone8.first." + vp_id)
		out.append(str(fe))
	var dh: Dictionary = slice8(st.data).get("doctor_heard", {})
	if dh.is_empty() or st.has(DOCTOR_SAID):
		return out
	if vp_id != str(dh.get("vp", "VP-LIV-1")) or not st.cond_ok(dh.get("after")):
		return out
	st.set_flag(DOCTOR_SAID)
	out.append(str(dh.get("line", "DLG-CORD8-020")))
	return out


## Clara's thoughts right after a solve, after its on_solved_line (slice_08.yaml solved_lines).
static func solved_lines(st: GameState, pz: String) -> Array:
	if not in_zone(st):
		return []
	return Array(slice8(st.data).get("solved_lines", {}).get(pz, [])).duplicate()


## Tarn's voice on a cylinder, right after the solve (slice_08.yaml voices): the lines of the scene, or [].
static func solved_scene(st: GameState, pz: String) -> Array:
	var v: Dictionary = slice8(st.data).get("voices", {}).get(pz, {})
	if v.is_empty() or not in_zone(st):
		return []
	var out: Array = Array(v.get("lines", [])).duplicate()
	out.append_array(Array(Dictionary(v.get("after_by_level", {})).get(st.difficulty, [])))
	return out


# ------------------------------------------------------------ text params and documents

static func num(x: Variant) -> String:
	return Zone6.num(x)


## Is the safe a bonus (Ф-IV-1 closed in zone 7 by ARCH-04)? slice_08.yaml bonus_if.
static func is_bonus(st: GameState, pz: String) -> bool:
	var c: Variant = slice8(st.data).get("bonus_if", {}).get(pz)
	return c != null and st.cond_ok(c)


## The words of Tarn's order (DLG-TARN-1893-003 {song_order}): the boxes by name (easy / normal) or by what they are
## (hard, named_by: trait).
static func song_order(data: GameData, level: String, tr: Callable) -> String:
	var v := data.values("PZ-MUS-03", level)
	var pre := "box.trait." if str(v.get("named_by", "name")) == "trait" else "box.name."
	var parts: Array = []
	for b in v.get("order", []):
		parts.append(str(tr.call(pre + str(b), {})))
	return (str(tr.call("song.join", {})) + " ").join(parts)


## Numbers of the zone-8 texts from values (slice-08-spec 10.1).
static func text_params(data: GameData, level: String) -> Dictionary:
	var p := {}
	var s1 := data.values("PZ-SEC-01", level)
	for k in ["telegram_time", "decoy_day", "decoy_time"]:
		if s1.has(k):
			p[k] = num(s1[k])
	var s3 := data.values("PZ-SEC-03", level)
	for k in ["line_no", "meter_now"]:
		if s3.has(k):
			p[k] = str(s3[k])
	var win: Dictionary = s3.get("window", {})
	if win.has("open"):
		p["window_open"] = str(win["open"])
	if win.has("close"):
		p["window_close"] = str(win["close"])
	var led := data.values("DOC-MARTHA-LEDGER", level)
	if led.has("meter_time"):
		p["meter_time"] = str(led["meter_time"])
	var s2 := data.values("PZ-SEC-02", level)
	for k in ["grimm_sum_a", "grimm_sum_b", "grimm_sum_c"]:
		if s2.has(k):
			p[k] = num(s2[k])
	# {felix_reg_no} — Zone7.text_params (decision 72: one key for the ARCH-04 stamp, the letters and PASS-04)
	var m1 := data.values("PZ-MUS-01", level)
	if m1.has("box_mark_rpm"):
		p["box_mark_rpm"] = num(m1["box_mark_rpm"])
		p["answer_rps"] = num(m1.get("answer", 0)) if str(m1.get("unit", "")) == "rps" \
			else num(float(m1["box_mark_rpm"]) / 60.0)
	return p                              # {song_order} — in the language of the text (GameData._lang_fill)


## The calendar of October 1931 as text: a row per week, the day numbers with the marks of the level
## (● Felix's violet dot, · a black dot of Tarn, ○ Felix's violet circle) — the drawn page shows the inks (Zone8Snaps).
static func calendar_rows(v: Dictionary) -> Array:
	var m: Dictionary = v.get("month", {})
	var first := Zone8Puzzles.WEEK.find(str(m.get("first_weekday", "mon")))
	var days := int(m.get("days", 31))
	var rows: Array = []
	var row: Array = []
	for i in first:
		row.append(0)
	for d in range(1, days + 1):
		row.append(d)
		if row.size() == 7:
			rows.append(row)
			row = []
	if not row.is_empty():
		while row.size() < 7:
			row.append(0)
		rows.append(row)
	return rows


static func calendar_mark(v: Dictionary, day: int) -> String:
	if Zone8Puzzles._ints(v.get("felix_dots", [])).has(day):
		return "dot_violet"
	if Zone8Puzzles._ints(v.get("tarn_dots", [])).has(day):
		return "dot_black"
	if Zone8Puzzles._ints(v.get("felix_circles", [])).has(day):
		return "circle_violet"
	return ""


## The parts of the carbon the level shows read (A with its note; B; C on hard) — DOC-SEC-CARBON.
static func carbon_lines(data: GameData, level: String, tr: Callable) -> Array:
	var v := data.values("PZ-SEC-01", level)
	var out: Array = [str(tr.call("doc.sec.carbon.a", {})), str(tr.call("doc.sec.carbon.a_note", {}))]
	var texts := Zone8Puzzles._strs(v.get("texts", []))
	if texts.has("B"):
		out.append("")
		out.append(str(tr.call("doc.sec.carbon.b", {})))
		out.append(str(tr.call("doc.sec.carbon.b_note", {})))
	if texts.has("C"):
		out.append("")
		out.append(str(tr.call("doc.sec.carbon.c", {})))
	return out


## A zone-8 document built from values (document_view.gd). "" — not a zone-8 builder.
static func doc_text(data: GameData, level: String, doc_id: String, tr: Callable) -> String:
	var d := data.document(doc_id)
	match str(d.get("builder", "")):
		"sec_calendar":
			var v := data.values("PZ-SEC-02", level)
			var sym := {"dot_violet": "●", "dot_black": "·", "circle_violet": "○", "": " "}
			var head: Array = []
			for w in Zone8Puzzles.WEEK:
				head.append(str(tr.call("wd." + str(w), {})))
			var out: Array = ["  ".join(head)]
			for row in calendar_rows(v):
				var cells: Array = []
				for dd in row:
					cells.append("  " if int(dd) == 0 else ("%2d%s" % [int(dd), sym[calendar_mark(v, int(dd))]]))
				out.append(" ".join(cells))
			return "\n".join(out)
		"sec_schedule":
			var v2 := data.values("PZ-SEC-02", level)
			var rows: Array = []
			for w in v2.get("schedule", []):
				rows.append(str(tr.call("doc.sec.schedule." + str(w), {})))
			return "\n".join(rows)
		"sec_carbon":
			return "\n".join(carbon_lines(data, level, tr))
		"lib_handbook":
			var v3 := data.values("PZ-SEC-03", level)
			var out3: Array = [str(tr.call("doc.lib.handbook.marks", {}))]
			for cid in Dictionary(v3.get("chips", {})).get("mark", {}):
				var c: Variant = v3["chips"]["mark"][cid]
				if typeof(c) == TYPE_DICTIONARY and c.has("levels") and not Array(c["levels"]).has(level):
					continue
				out3.append(str(tr.call("doc.lib.handbook.mark." + str(cid), {})))
			out3.append("")
			out3.append(str(tr.call("doc.lib.handbook.hours", {})))
			for k in ["window", "phone", "sub"]:
				out3.append(str(tr.call("doc.lib.handbook.hours." + k, {})))
			return "\n".join(out3)
		"mus_boxes":
			return str(tr.call(str(d.get("text", "doc.mus.plate")), {}))
	return ""


# ------------------------------------------------------------ the end of the zone (spec 7.3)

static func end_cfg(data: GameData) -> Dictionary:
	return slice8(data).get("end", {})


## Is a thing of the end's list still open? F-IV-1 — neither ARCH-04 nor SEC-02 solved.
static func _missing(st: GameState, what: String) -> bool:
	if what == "F-IV-1":
		for f in slice8(st.data).get("forks", []):
			if str(f.get("id", "")) == what:
				for p in f.get("any_of", []):
					if st.is_solved(str(p)):
						return false
				return true
		return false
	return not st.is_solved(what)


static func end_ready(st: GameState) -> bool:
	var cfg := end_cfg(st.data)
	if cfg.is_empty() or not in_zone(st) or st.has("ev." + END):
		return false
	return st.requirements_met({"requires": cfg.get("requires", {})})


## Clara's thought at the unlocked nursery door when the evening is not done: by the first open thing (hard — one).
static func not_yet_line(st: GameState) -> String:
	var cfg := end_cfg(st.data)
	if st.difficulty == "hard" and cfg.has("not_yet_hard"):
		return str(cfg["not_yet_hard"])
	for n in cfg.get("not_yet", []):
		if _missing(st, str(n.get("missing", ""))):
			return str(n.get("line", ""))
	return ""


## A tap on the nursery door in zone 8 (explore_screen): with the key — П28 (the key stays in the lock); the door
## unlocked — the end, or Clara's thought on what is left. {handled: false} — the door's own lines (no key yet).
static func nursery_door(st: GameState) -> Dictionary:
	var out := {"handled": false, "lines": [], "given": [], "end": false}
	if not in_zone(st) or st.has("ev." + END):
		return out
	if not st.gate_open(NURSERY_GATE):
		if not st.inventory.has(NURSERY_KEY):
			return out
		st.give(NURSERY_GATE)
		st.inventory.erase(NURSERY_KEY)
		out["given"].append(NURSERY_GATE)
	out["handled"] = true
	if end_ready(st):
		out["end"] = true
		return out
	var ln := not_yet_line(st)
	if ln != "":
		out["lines"].append(ln)
	return out


## Bonuses left (UI-END8-05…07): the puzzles of confirm_if_unsolved not solved that are bonuses now (SEC-02 only when
## ARCH-04 was solved in zone 7); on easy / normal their rooms.
static func end_unsolved(st: GameState) -> Dictionary:
	var pz: Array = []
	var rooms: Array = []
	var names: Array = []                 # the string keys the confirm card lists
	for p in end_cfg(st.data).get("confirm_if_unsolved", []):
		if st.is_solved(p):
			continue
		if slice8(st.data).get("bonus_if", {}).has(p) and not is_bonus(st, p):
			continue
		pz.append(p)
		var loc := str(st.data.node(p).get("location", ""))
		if st.difficulty != "hard" and loc != "" and not rooms.has(loc):
			rooms.append(loc)
			# QA zone8-blockout-r1 В-6: a room already walked is not «не осмотрено» — the card names the thing left
			#   (the safe), by its puzzle title
			names.append("pz.title." + p if _visited(st, loc) else "end.zone." + loc)
	return {"puzzles": pz, "rooms": rooms, "names": names, "all_done": pz.is_empty()}


## A viewpoint of the location has been stood at.
static func _visited(st: GameState, loc: String) -> bool:
	for vid in st.data.raw.get("viewpoints", {}):
		if str(st.data.raw["viewpoints"][vid].get("location", "")) == loc and st.has("vp." + str(vid)):
			return true
	return false


## Statistics of the end screen (UI-END8-03/04).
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
