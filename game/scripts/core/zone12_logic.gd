class_name Zone12
extends RefCounted
## Zone 12 «Башня: Тихая камера и механизм» rules over GameState (docs/levels/slice-12-spec.md v0.2; brief 85):
## «Дальше» on the «Конец зоны 11» screen leads here — the tower's lower landing (VP-TOW-LANDING, the cheap panorama of
## 4.1 / 14.3 C1), G-50; the door П37 (QUIET-01) → Clara walks in → the scene with Tarn (EV-TARN-FOUND: the signet,
## CL-BELL-HOUR, CL-TARN-ASK, G-51); the notes on the wall (QUIET-02 → CL-LOCK-MODE); up the newel stair to the
## mechanism room: the drive (MECH-01), the high lever (MECH-02, the hook pole), the clock (MECH-04), the «lock» panel
## (MECH-03), the bells (MECH-05) with Clara's lines before their cards; the bells strike (EV-BELLS) → П39 up → the
## window «Всё ли собрано?» → «Конец зоны 12». Data: slices/slice_12.yaml (raw["slice12"]), progression.yaml
## (zone: 12), people/npcs.yaml (TARN12). Pure logic — tests/test_zone12.gd.

const ENTER := "EV-ZONE12-ENTER"
const END := "EV-ZONE12-END"
const TARN := "EV-TARN-FOUND"
const BELLS := "EV-BELLS"
const MECH05 := "PZ-MECH-05"
const QUIET_VP := "VP-QUIET-1"
## Set by enter(), cleared when the entry lines were played: a save in between plays them again.
const ENTRY_UNSEEN := "zone12.entry_unseen"


static func slice12(data: GameData) -> Dictionary:
	return data.raw.get("slice12", {})


static func available(data: GameData) -> bool:
	return not slice12(data).get("enter", {}).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


static func _live(st: GameState) -> bool:
	return in_zone(st) and not st.has("ev." + END)


# ------------------------------------------------------------ the entry (spec 2.1)

## «Дальше» on «Конец зоны 11»: EV-ZONE12-ENTER, the landing, G-50. Returns {to, lines, autosave, given}.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice12(st.data).get("enter", {})
	for ev in en.get("events", [ENTER]):
		st.set_flag("ev." + str(ev))
	st.set_flag(ENTRY_UNSEEN)
	st.slice_ended = false
	var given: Array = st.solve(ENTER)
	NpcLogic.refresh(st)
	return {"to": str(en.get("to", "VP-TOW-LANDING")), "lines": Array(en.get("lines", [])).duplicate(),
		"autosave": bool(en.get("autosave", true)), "given": given}


## A save made on the «Конец зоны 11» screen goes on there (its «Дальше»); one made after it — straight into zone 12.
static func pending_entry(st: GameState) -> bool:
	if not available(st.data):
		return false
	if st.has(ENTRY_UNSEEN):
		return true
	return st.has("ev." + str(Zone11.end_cfg(st.data).get("event", Zone11.END))) and not in_zone(st) and not st.slice_ended


static func entry_seen(st: GameState) -> void:
	st.flags.erase(ENTRY_UNSEEN)


## The first time in the mechanism room (slice_12.yaml first_enter, first_enter_if).
static func on_enter(st: GameState, vp_id: String) -> Array:
	if not _live(st) or st.has("zone12.first." + vp_id):
		return []
	var s := slice12(st.data)
	var fe: Variant = s.get("first_enter", {}).get(vp_id)
	if fe == null:
		return []
	st.set_flag("zone12.first." + vp_id)
	var out: Array = Array(fe).duplicate()
	for c in s.get("first_enter_if", {}).get(vp_id, []):
		if not st.cond_ok(c.get("unless")):
			out.append(str(c.get("line", "")))
	return out


# ------------------------------------------------------------ the scene with Tarn (spec 6.2, 7.1)

static func event_cfg(data: GameData, id: String) -> Dictionary:
	for e in slice12(data).get("events", []):
		if str(e.get("id", "")) == id:
			return e
	return {}


## Clara stands in the chamber for the first time with the door open.
static func tarn_ready(st: GameState, vp_id: String) -> bool:
	return _live(st) and vp_id == QUIET_VP and st.gate_open("GT-P37") and not st.has("ev." + TARN)


## The lines of the scene by the level (016 not on hard, 015-H only on hard).
static func tarn_lines(st: GameState) -> Array:
	var cfg := event_cfg(st.data, TARN)
	var hard := st.difficulty == "hard"
	var out: Array = []
	for ln in cfg.get("lines", []):
		if hard and Array(cfg.get("skip_on_hard", [])).has(ln):
			continue
		if not hard and Array(cfg.get("only_on_hard", [])).has(ln):
			continue
		out.append(str(ln))
	return out


## The scene in parts: [{lines, gives}] — each part ends on a line that gives something (gives_on).
static func tarn_parts(st: GameState) -> Array:
	var gives: Dictionary = event_cfg(st.data, TARN).get("gives_on", {})
	var parts: Array = []
	var cur: Array = []
	for ln in tarn_lines(st):
		cur.append(ln)
		if gives.has(ln):
			parts.append({"lines": cur, "gives": Array(gives[ln]).duplicate()})
			cur = []
	if not cur.is_empty():
		parts.append({"lines": cur, "gives": []})
	return parts


## A part's gifts: the item, the cards (goals open by their conditions). Returns what was given.
static func tarn_give(st: GameState, ids: Array) -> Array:
	var out: Array = []
	for g in ids:
		if str(g).begins_with("G-"):
			continue                                     # G-51 opens on ev.EV-TARN-FOUND (notebook.yaml)
		if st.give(str(g)) != "":
			out.append(str(g))
	return out


## The scene played to its end: EV-TARN-FOUND (G-51, the fact), what is left of its gifts. Returns what was given.
static func tarn_done(st: GameState) -> Array:
	for ln in tarn_lines(st):
		st.note_line(ln)
	st.set_flag("ev." + TARN)
	var given: Array = st.solve(TARN)
	NpcLogic.refresh(st)
	return given


# ------------------------------------------------------------ before the cards (spec 3.2)

## A tap on a puzzle of the mechanism room: "" — open as usual; a line — Clara's thought, no screen (the first
## missing card of slice_12 blocked_lines).
static func blocked_line(st: GameState, hs_id: String) -> String:
	if not _live(st):
		return ""
	var bl: Dictionary = slice12(st.data).get("blocked_lines", {})
	for pz in bl:
		if str(st.data.node(str(pz)).get("hotspot", "")) != hs_id or st.is_solved(str(pz)):
			continue
		for b in bl[pz]:
			if not st.cond_ok(b.get("missing")):
				return str(b.get("line", ""))
	return ""


# ------------------------------------------------------------ the bells and П39 (spec 7.3)

static func bells_ready(st: GameState, pz: String) -> bool:
	return _live(st) and pz == MECH05 and st.is_solved(MECH05) and not st.has("ev." + BELLS)


## The bells strike: EV-BELLS, П39 up (GT-P39). Returns {sfx, lines, given}.
static func bells(st: GameState) -> Dictionary:
	var cfg := event_cfg(st.data, BELLS)
	st.set_flag("ev." + BELLS)
	var given: Array = st.solve(BELLS)
	var gate := str(cfg.get("opens", "GT-P39"))
	if not st.gate_open(gate) and st.give(gate) != "":
		given.append(gate)
	NpcLogic.refresh(st)
	return {"sfx": str(cfg.get("sfx", "")), "lines": Array(cfg.get("lines", [])).duplicate(), "given": given}


static func p39_cfg(data: GameData) -> Dictionary:
	return slice12(data).get("p39", {})


## The grate П39 tapped: {} — not this zone's; {line} — shut (before the bells); {confirm, missing: [title keys]} —
## the window «Всё ли собрано?».
static func p39(st: GameState, hs_id: String) -> Dictionary:
	var cfg := p39_cfg(st.data)
	if not _live(st) or hs_id != str(cfg.get("hotspot", "HS-MECH-GRATE")):
		return {}
	if not st.gate_open(str(cfg.get("gate", "GT-P39"))):
		return {"line": str(cfg.get("before", ""))}
	return {"confirm": cfg.get("confirm", {}), "missing": optional_missing(st), "stay": str(cfg.get("stay_line", ""))}


## What is optional and still not found in the house (bible 5.7): the bonus puzzles of zones 1–12 open now and not
## solved. On easy / normal — their titles; on hard — the list stays empty of names (the count only).
static func optional_missing(st: GameState) -> Array:
	var out: Array = []
	for id in st.data.node_order:
		var n := st.data.node(str(id))
		if str(n.get("kind", "")) != "puzzle" or n.get("mandatory", false) or int(n.get("zone", 0)) > 12:
			continue
		if st.is_solved(str(id)) or not st.requirements_met(n):
			continue
		var lv: Variant = n.get("levels")
		if typeof(lv) == TYPE_ARRAY and not Array(lv).has(st.difficulty):
			continue
		# QA zone12-blockout-r1 С-4: a bonus puzzle with no title string yet (zone 3: PZ-BIL-02, PZ-JUL-02) is named by
		#   its room (data_build warns; the writer adds pz.title.*)
		var key := "pz.title." + str(id)
		if not st.data.raw.get("strings", {}).has(key):
			var loc: Dictionary = st.data.raw.get("locations", {}).get(str(n.get("location", "")), {})
			if not loc.is_empty():
				key = str(loc.get("name_key", key))
		out.append(key)
	return out


# ------------------------------------------------------------ text params

## {found_at} (the cutting's time, DOC-CLIP-001.all.found_at) — slice_12 text_params.
static func text_params(data: GameData, level: String) -> Dictionary:
	var p := {}
	var tp: Dictionary = slice12(data).get("text_params", {})
	for k in tp:
		var path := str(tp[k]).split(".")
		if path.size() < 3:
			continue
		var cur: Variant = data.values(path[0], level)
		for i in range(2, path.size()):
			cur = cur.get(path[i]) if typeof(cur) == TYPE_DICTIONARY else null
		if cur != null:
			p[str(k)] = Zone6.num(cur)
	return p


# ------------------------------------------------------------ the end of the zone (spec 7.3)

static func end_cfg(data: GameData) -> Dictionary:
	return slice12(data).get("end", {})


static func finish_zone(st: GameState) -> void:
	st.set_flag("ev." + str(end_cfg(st.data).get("event", END)))
	st.solve(END)
	NpcLogic.refresh(st)


## Statistics of the end screen (UI-END12-03/04).
static func end_stats(st: GameState) -> Dictionary:
	var cfg := end_cfg(st.data)
	var pz: Array = Array(cfg.get("puzzles_counted", [])).duplicate()
	var n := 0
	for p in pz:
		if st.is_solved(str(p)):
			n += 1
	return {"puzzles": n, "puzzles_total": pz.size(), "clues": st.clues_found(Array(cfg.get("clues_counted", [])))}
