class_name Zone13
extends RefCounted
## Zone 13 «Обсерватория и обвинение» — the finale — rules over GameState (docs/levels/slice-13-spec.md v0.3; brief 87,
## 88, 90): «Дальше» on the «Конец зоны 12» screen leads up through П39 into the observatory (VP-OBS-1, G-53); the
## eyepiece (OBS-01, the glasses), the rings (OBS-02), the table (OBS-03), the globe pins (OBS-04), the crown (OBS-05)
## → the three documents; Felix at the hatch (EV-FELIX-ARRIVES) → the accusation (CASE-05, in the notebook) → Felix
## runs, the grilles hold (EV-FELIX-RUNS, CL-LOCK-SET) → the night (EV-NIGHT-WAIT) → EV-ZONE13-END → the epilogue
## (scenes E1…E6, Tarn's gift STUDY-07 or «Открою в поезде», the film) → the final screen → the credits → the main
## menu with «Дело закрыто» (a profile mark: a new game keeps it). Data: slices/slice_13.yaml (raw["slice13"]),
## progression.yaml (zone: 13). Pure logic — tests/test_zone13.gd.

const ENTER := "EV-ZONE13-ENTER"
const END := "EV-ZONE13-END"
const GAME_END := "EV-GAME-END"
const FELIX := "EV-FELIX-ARRIVES"
const RUNS := "EV-FELIX-RUNS"
const NIGHT := "EV-NIGHT-WAIT"
const OBS05 := "PZ-OBS-05"
const CASE05 := "PZ-CASE-05"
const STUDY07 := "PZ-STUDY-07"
const OBS_VP := "VP-OBS-1"
## Set by enter(), cleared when the entry lines were played: a save in between plays them again.
const ENTRY_UNSEEN := "zone13.entry_unseen"
## The epilogue was started (a save in it starts it again from E1 — it is watching, not play).
const EPILOGUE := "zone13.epilogue"
## STUDY-07 skipped: «Открою в поезде».
const GIFT_LATER := "zone13.gift_later"
## The profile mark (Game.settings): survives a new game (spec 15.2, 14.3 B8 — a flag of the profile, not a slot).
const CASE_CLOSED := "case_closed"


static func slice13(data: GameData) -> Dictionary:
	return data.raw.get("slice13", {})


static func available(data: GameData) -> bool:
	return not slice13(data).get("enter", {}).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


static func _live(st: GameState) -> bool:
	return in_zone(st) and not st.has("ev." + END)


# ------------------------------------------------------------ the entry (spec 2.1)

## «Дальше» on «Конец зоны 12»: EV-ZONE13-ENTER, the observatory, G-53. Returns {to, lines, autosave, given}.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice13(st.data).get("enter", {})
	for ev in en.get("events", [ENTER]):
		st.set_flag("ev." + str(ev))
	st.set_flag(ENTRY_UNSEEN)
	st.slice_ended = false
	var given: Array = st.solve(ENTER)
	NpcLogic.refresh(st)
	return {"to": str(en.get("to", OBS_VP)), "lines": Array(en.get("lines", [])).duplicate(),
		"autosave": bool(en.get("autosave", true)), "given": given}


## A save made on the «Конец зоны 12» screen goes on there (its «Дальше»); one made after it — straight into zone 13.
static func pending_entry(st: GameState) -> bool:
	if not available(st.data):
		return false
	if st.has(ENTRY_UNSEEN):
		return true
	return st.has("ev." + str(Zone12.end_cfg(st.data).get("event", Zone12.END))) and not in_zone(st) and not st.slice_ended


## QA zone 13 r1 Н-2: a step up into the observatory (the grate of П39 after «Конец зоны 12») before the zone was
## entered is the entry itself — EV-ZONE13-ENTER, G-53, Clara's line — never a bare move round it.
static func entry_by_move(st: GameState, to: String) -> bool:
	return available(st.data) and to == str(slice13(st.data).get("enter", {}).get("to", OBS_VP)) and not in_zone(st) \
		and st.has("ev." + str(Zone12.end_cfg(st.data).get("event", Zone12.END)))


static func entry_seen(st: GameState) -> void:
	st.flags.erase(ENTRY_UNSEEN)


# ------------------------------------------------------------ before the cards (spec 3.2)

static func event_cfg(data: GameData, id: String) -> Dictionary:
	for e in slice13(data).get("events", []):
		if str(e.get("id", "")) == id:
			return e
	return {}


## A tap on a puzzle of the observatory: "" — open as usual; a line — Clara's thought, no screen (slice_13
## blocked_lines: the previous puzzle is not solved yet).
static func blocked_line(st: GameState, hs_id: String) -> String:
	if not _live(st):
		return ""
	var bl: Dictionary = slice13(st.data).get("blocked_lines", {})
	for pz in bl:
		if str(st.data.node(str(pz)).get("hotspot", "")) != hs_id or st.is_solved(str(pz)):
			continue
		for b in bl[pz]:
			if not st.cond_ok(b.get("missing")):
				return str(b.get("line", ""))
	return ""


## The line that follows another on this level (slice_13 then_on_hard: the table's glass rod after DLG-OBS-031).
static func then_line(st: GameState, line: String) -> String:
	if st.difficulty != "hard":
		return ""
	return str(slice13(st.data).get("then_on_hard", {}).get(line, ""))


## OBS-05 on hard: the line on the feather whose sign is smeared (texts 2.5).
static func smeared_line(data: GameData) -> String:
	return str(slice13(data).get("smeared_line", ""))


# ------------------------------------------------------------ Felix (spec 7.2)

static func felix_ready(st: GameState, pz: String) -> bool:
	return _live(st) and pz == OBS05 and st.is_solved(OBS05) and not st.has("ev." + FELIX)


## Felix at the hatch: the lines; EV-FELIX-ARRIVES (G-55 opens, the accusation can be opened). Returns {lines}.
static func felix_lines(data: GameData) -> Array:
	return Array(event_cfg(data, FELIX).get("lines", [])).duplicate()


static func felix_done(st: GameState) -> Array:
	for ln in felix_lines(st.data):
		st.note_line(str(ln))
	st.set_flag("ev." + FELIX)
	var given: Array = st.solve(FELIX)
	NpcLogic.refresh(st)
	return given


## The accusation can be opened now (after the scene, until it is solved).
static func case_open(st: GameState) -> bool:
	return _live(st) and st.has("ev." + FELIX) and not st.is_solved(CASE05)


# ------------------------------------------------------------ the accusation (spec 6.6; decision 88)

## A wrong accused (step 1): the refutation — the person's line and Clara's — then FB-CASE05-WHO. {lines, cards}.
static func refutation(st: GameState, who: String) -> Dictionary:
	var r := Zone13Puzzles.refute(st.data, st.difficulty, who)
	var lines: Array = Array(r.get("lines", [])).duplicate()
	var wl := str(slice13(st.data).get("wrong_who_line", ""))
	if wl != "":
		lines.append(wl)
	return {"lines": lines, "cards": Array(r.get("cards", [])).duplicate()}


## The mistakes of the accusation (wrong accused + wrong sheets / chips): shown on the final screen on every level
## (decision 88), no score.
static func accusation_mistakes(st: GameState) -> int:
	return int(st.stats_for(CASE05).get("errors", 0))


# ------------------------------------------------------------ the run and the night (spec 7.3, 7.4)

static func runs_ready(st: GameState, pz: String) -> bool:
	return _live(st) and pz == CASE05 and st.is_solved(CASE05) and not st.has("ev." + RUNS)


## Felix runs; the grilles G1, G2 come down (the lock mode of zone 12, CL-LOCK-SET); EV-FELIX-RUNS, EV-TOWER-LOCK,
## CL-ACCUSED; the questions «Заперто изнутри?» close. Returns {lines, video, after, closeup, given}.
static func felix_runs(st: GameState) -> Dictionary:
	var cfg := event_cfg(st.data, RUNS)
	st.set_flag("ev." + RUNS)
	for f in cfg.get("sets", []):
		st.set_flag(str(f))
	var given: Array = st.solve(RUNS)
	for g in cfg.get("gives", []):
		if st.give(str(g)) != "":
			given.append(str(g))
	NpcLogic.refresh(st)
	return {"lines": Array(cfg.get("lines", [])).duplicate(), "video": str(cfg.get("video", "")),
		"after": Array(cfg.get("after_video", [])).duplicate(), "closeup": str(cfg.get("to", "")), "given": given}


static func night_ready(st: GameState) -> bool:
	return _live(st) and st.has("ev." + RUNS) and not st.has("ev." + NIGHT)


static func night_lines(data: GameData) -> Array:
	return Array(event_cfg(data, NIGHT).get("lines", [])).duplicate()


static func night_done(st: GameState) -> Array:
	for ln in night_lines(st.data):
		st.note_line(str(ln))
	st.set_flag("ev." + NIGHT)
	var given: Array = st.solve(NIGHT)
	NpcLogic.refresh(st)
	return given


# ------------------------------------------------------------ text params

## {felix_reg_no}, {telegram_time} — slice_13 text_params (values of zones 8 and 11).
static func text_params(data: GameData, level: String) -> Dictionary:
	var p := {}
	var tp: Dictionary = slice13(data).get("text_params", {})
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


# ------------------------------------------------------------ the end of the zone and the epilogue (spec 15)

static func end_cfg(data: GameData) -> Dictionary:
	return slice13(data).get("end", {})


static func end_ready(st: GameState) -> bool:
	return _live(st) and st.has("ev." + NIGHT)


## EV-ZONE13-END: the epilogue starts (no free walk after it, decision 87 п. 5).
static func finish_zone(st: GameState) -> void:
	st.set_flag("ev." + str(end_cfg(st.data).get("event", END)))
	st.solve(END)
	st.set_flag(EPILOGUE)
	NpcLogic.refresh(st)


static func in_epilogue(st: GameState) -> bool:
	return st.has("ev." + END) and not st.has("ev." + GAME_END)


static func epilogue_cfg(data: GameData) -> Dictionary:
	return slice13(data).get("epilogue", {})


## The lines of E3 — one per optional find the player has (spec 19.2), with the person's answer after it.
static func optional_lines(st: GameState) -> Array:
	var out: Array = []
	for e in slice13(st.data).get("epilogue_optional", []):
		if st.cond_ok(e.get("when")):
			out.append(str(e.get("line", "")))
			out.append_array(Array(e.get("then", [])))
	return out


## The scenes of the epilogue in order: [{id, bg, lines, gift?, gift_lines, skip_lines, then}] — E3 only when something
## optional was found.
static func epilogue_scenes(st: GameState) -> Array:
	var out: Array = []
	for s in epilogue_cfg(st.data).get("scenes", []):
		var sc: Dictionary = (s as Dictionary).duplicate(true)
		if sc.get("optional", false):
			sc["lines"] = optional_lines(st)
		if Array(sc.get("lines", [])).is_empty() and str(sc.get("gift", "")) == "":
			continue
		out.append(sc)
	return out


static func film(data: GameData) -> Array:
	return Array(epilogue_cfg(data).get("film", [])).duplicate()


## «Открою в поезде» — the gift stays shut; the final case page is the «nogift» one.
static func gift_later(st: GameState) -> void:
	st.set_flag(GIFT_LATER)


static func final_casepage(st: GameState) -> String:
	var cfg := epilogue_cfg(st.data)
	if st.is_solved(STUDY07):
		return str(cfg.get("casepage", "nb.casepage.final"))
	return str(cfg.get("casepage_nogift", "nb.casepage.final.nogift"))


## The film has played: EV-GAME-END, the case is closed for the profile (the caller saves the settings).
static func game_end(st: GameState, settings: Dictionary) -> void:
	st.set_flag("ev." + GAME_END)
	st.flags.erase(EPILOGUE)
	st.slice_ended = true
	settings[CASE_CLOSED] = true


static func game_ended(st: GameState) -> bool:
	return st.has("ev." + GAME_END)


## The final screen (15.2): puzzles of the whole game (mandatory solved of all), optional finds (bonus puzzles solved
## of those open on this level), the mistakes of the accusation (every level, decision 88).
static func final_stats(st: GameState) -> Dictionary:
	var n := 0
	var m := 0
	var on := 0
	var om := 0
	for id in st.data.node_order:
		var nd := st.data.node(str(id))
		if str(nd.get("kind", "")) != "puzzle":
			continue
		var lv: Variant = nd.get("levels")
		if typeof(lv) == TYPE_ARRAY and not Array(lv).has(st.difficulty):
			continue
		if nd.get("mandatory", false):
			m += 1
			if st.is_solved(str(id)):
				n += 1
		else:
			om += 1
			if st.is_solved(str(id)):
				on += 1
	return {"puzzles": n, "puzzles_total": m, "optional": on, "optional_total": om,
		"mistakes": accusation_mistakes(st)}
