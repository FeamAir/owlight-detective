class_name Zone9
extends RefCounted
## Zone 9 «Поздний вечер дня 2: детская, будуар, „Ночь 2“» rules over GameState (docs/levels/slice-09-spec.md v0.2;
## brief 74, 75): the hand-over from zone 8 (no «Конец зоны 8» screen — the gallery at ten, a strip of light under
## Ida's door, G-35), Ida's lantern (the knock on her door), the nursery door with the lantern (GT-NURS), Veronica's
## confession right after the secretaire, eleven o'clock once the board and the nursery are done, Martha in the hall →
## «Ночь 2» (still frames, the fragment stolen) → «Конец зоны 9».
## Data: slices/slice_09.yaml (raw["slice9"]), progression.yaml (zone: 9), people/npcs.yaml. Pure logic —
## tests/test_zone9.gd.

const ENTER := "EV-ZONE9-ENTER"
const END := "EV-ZONE9-END"
const LANTERN := "EV-LANTERN"
const CONF := "EV-VER-CONF"
const CALL := "EV-NIGHT2-CALL"
const NIGHT := "EV-NIGHT2"
## Set by enter(), cleared when the entry was played: a save in between plays it again.
const ENTRY_UNSEEN := "zone9.entry_unseen"
## The scenes' people (npcs.yaml patches ida_door_scene / ver_boud_scene) — only while the scene plays.
const IDA_AT_DOOR := "seen.z9_ida_at_door"
const VER_HERE := "seen.z9_ver_here"
## The secretaire's stages done (BOUD-01 saves after each — T21).
const BOUD01_STAGE := "zone9.boud01.stage"
const FRAG := "IT-BLUEPRINT-FRAG"


static func slice9(data: GameData) -> Dictionary:
	return data.raw.get("slice9", {})


static func available(data: GameData) -> bool:
	return not slice9(data).get("enter", {}).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


static func _live(st: GameState) -> bool:
	return in_zone(st) and not st.has("ev." + END)


# ------------------------------------------------------------ the entry (spec 2.1)

## After the nursery door of zone 8 («темно, часы бьют десять»): EV-ZONE9-ENTER, G-35. Returns {to, lines, autosave,
## given}: the gallery, DLG-Z9-001.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice9(st.data).get("enter", {})
	for ev in en.get("events", [ENTER]):
		st.set_flag("ev." + str(ev))
	st.set_flag(ENTRY_UNSEEN)
	st.slice_ended = false
	var given: Array = st.solve(ENTER)
	NpcLogic.refresh(st)
	return {"to": str(en.get("to", "VP-GAL-1")), "lines": Array(en.get("lines", [])).duplicate(),
		"autosave": bool(en.get("autosave", true)), "given": given}


## A save made on the «Конец зоны 8» screen of an earlier build: the game goes on into zone 9.
static func pending_entry(st: GameState) -> bool:
	if not available(st.data):
		return false
	if st.has(ENTRY_UNSEEN):
		return true
	return st.has("ev." + str(Zone8.end_cfg(st.data).get("event", Zone8.END))) and not in_zone(st)


static func entry_seen(st: GameState) -> void:
	st.flags.erase(ENTRY_UNSEEN)


## The hour on the hall clock: ten, eleven after the board and the nursery.
static func clock_hour(st: GameState) -> int:
	var h := 0
	for c in slice9(st.data).get("clock", []):
		if st.cond_ok(c.get("when")):
			h = maxi(h, int(c.get("hour", 22)))
	return h


## The first time in the nursery / the boudoir (slice_09.yaml first_enter).
static func on_enter(st: GameState, vp_id: String) -> Array:
	if not _live(st):
		return []
	var fe: Variant = slice9(st.data).get("first_enter", {}).get(vp_id)
	if fe == null or st.has("zone9.first." + vp_id):
		return []
	st.set_flag("zone9.first." + vp_id)
	return Array(fe).duplicate()


# ------------------------------------------------------------ Ida's lantern (spec 2.1 п. 3)

static func lantern_cfg(data: GameData) -> Dictionary:
	return slice9(data).get("lantern", {})


## The tap on Ida's door mark (the exit GAL-1 → IDA-1, closed for the night) before the lantern: the knock.
static func lantern_ready(st: GameState, from_vp: String, to_vp: String) -> bool:
	if not _live(st) or st.has("ev." + LANTERN):
		return false
	var ex: Array = lantern_cfg(st.data).get("exit", ["VP-GAL-1", "VP-IDA-1"])
	return from_vp == str(ex[0]) and to_vp == str(ex[1])


## Ida comes out on the threshold with the lantern (patch ida_door_scene): the lines of the scene.
static func lantern_start(st: GameState) -> Array:
	st.set_flag(IDA_AT_DOOR)
	NpcLogic.refresh(st)
	return Array(lantern_cfg(st.data).get("lines", [])).duplicate()


## The scene played (or skipped): EV-LANTERN, the lantern in the bag, Ida back behind her door. Returns the given ids.
static func lantern_done(st: GameState) -> Array:
	st.flags.erase(IDA_AT_DOOR)
	st.set_flag("ev." + LANTERN)
	var given: Array = st.solve(LANTERN)
	for it in lantern_cfg(st.data).get("gives", []):
		if st.give(str(it)) != "":
			given.append(it)
	NpcLogic.refresh(st)
	return given


# ------------------------------------------------------------ the nursery door (spec 3.2)

## A tap on the nursery door in zone 9: without the lantern — «Без света туда не пойду»; with it — the lantern on the
## hook (GT-NURS, it stays in the bag) and Clara walks in. {handled, lines, given, to}.
static func nursery_door(st: GameState) -> Dictionary:
	var out := {"handled": false, "lines": [], "given": [], "to": ""}
	if not _live(st):
		return out
	var cfg: Dictionary = slice9(st.data).get("nursery_door", {})
	out["handled"] = true
	var gate := str(cfg.get("gate", "GT-NURS"))
	if not st.gate_open(gate):
		if not st.inventory.has(str(cfg.get("item", "IT-LANTERN"))):
			out["lines"].append(str(cfg.get("dark", "")))
			return out
		st.give(gate)
		out["given"].append(gate)
		out["lines"].append(str(cfg.get("lit", "")))
	out["to"] = str(cfg.get("to", "VP-NURS-1"))
	return out


# ------------------------------------------------------------ the secretaire's stages and the confession (6.4)

static func boud01_stage(st: GameState) -> int:
	for k in [3, 2]:
		if st.has(BOUD01_STAGE + str(k)):
			return k
	return 1


static func boud01_stage_done(st: GameState, stage: int) -> void:
	st.set_flag(BOUD01_STAGE + str(stage + 1))


static func conf_cfg(data: GameData) -> Dictionary:
	return slice9(data).get("confession", {})


## Right after the secretaire (BOUD-01): Veronica comes in from her door.
static func conf_ready(st: GameState, pz: String) -> bool:
	return _live(st) and pz == str(conf_cfg(st.data).get("after", "PZ-BOUD-01")) and not st.has("ev." + CONF)


static func conf_start(st: GameState) -> Array:
	st.set_flag(VER_HERE)
	NpcLogic.refresh(st)
	return Array(conf_cfg(st.data).get("lines", [])).duplicate()


## The confession heard (or skipped): CL-VER-SALE, Veronica goes to her rooms; then Clara's bridge to BOUD-03.
## Returns {given, lines}.
static func conf_done(st: GameState) -> Dictionary:
	st.flags.erase(VER_HERE)
	st.set_flag("ev." + CONF)
	var given: Array = st.solve(CONF)
	for it in conf_cfg(st.data).get("gives", []):
		if st.give(str(it)) != "":
			given.append(it)
	NpcLogic.refresh(st)
	return {"given": given, "lines": Array(conf_cfg(st.data).get("then", [])).duplicate()}


# ------------------------------------------------------------ eleven o'clock (spec 7.3)

static func call_cfg(data: GameData) -> Dictionary:
	return slice9(data).get("night2_call", {})


## After a solve: the board, the cubes and the doll's house done → the clock strikes eleven, Martha in the hall.
## Returns {line, sound, given} or {} when nothing happens; a board solved with the nursery left — Clara's thought.
static func after_solved(st: GameState, pz: String) -> Dictionary:
	if not _live(st) or st.has("ev." + CALL):
		return {}
	var cfg := call_cfg(st.data)
	if st.requirements_met({"requires": cfg.get("requires", {})}):
		st.set_flag("ev." + CALL)
		var given: Array = st.solve(CALL)
		NpcLogic.refresh(st)
		return {"line": str(cfg.get("line", "")), "sound": str(cfg.get("sound", "")), "given": given}
	if st.is_solved("PZ-CASE-04") and pz in ["PZ-CASE-04", "PZ-NURS-01", "PZ-NURS-02"]:
		var ln := not_yet_line(st)
		if ln != "":
			return {"line": ln, "sound": "", "given": []}
	return {}


## The board solved, the nursery not: the first open thing (hard — one line).
static func not_yet_line(st: GameState) -> String:
	var s9 := slice9(st.data)
	if st.difficulty == "hard" and s9.has("not_yet_hard"):
		return str(s9["not_yet_hard"])
	for n in s9.get("not_yet", []):
		if not st.is_solved(str(n.get("missing", ""))):
			return str(n.get("line", ""))
	return ""


## Clara's thoughts right after a solve, after its on_solved_line (slice_09.yaml solved_lines).
static func solved_lines(st: GameState, pz: String) -> Array:
	if not in_zone(st):
		return []
	return Array(slice9(st.data).get("solved_lines", {}).get(pz, [])).duplicate()


# ------------------------------------------------------------ text params and documents

static func num(x: Variant) -> String:
	return Zone6.num(x)


## Numbers of the zone-9 texts from values (slice-09-spec 10.1): the contract's sum; {grimm_sum_*} — Zone8,
## {felix_reg_no} — Zone7.
static func text_params(data: GameData, level: String) -> Dictionary:
	var p := {}
	var b3 := data.values("PZ-BOUD-03", level)
	if b3.has("veronica_sum"):
		p["veronica_sum"] = num(b3["veronica_sum"])
	return p


## The colours of the carriages on the crayon drawing, left to right — the colours of the answer's signs.
static func drawing_signs(data: GameData, level: String) -> Array:
	return Array(data.values("PZ-NURS-01", level).get("answer", [])).duplicate()


## A zone-9 document built from values (document_view.gd). "" — not a zone-9 builder.
static func doc_text(data: GameData, level: String, doc_id: String, tr: Callable) -> String:
	var d := data.document(doc_id)
	match str(d.get("builder", "")):
		"nurs_frieze":
			var rows: Array = []
			for s in data.ids("signs"):
				var sd := data.sign_def(s)
				rows.append("%d · %s · %s · %s" % [int(sd.get("number", 0)), str(tr.call("sign." + s, {})),
					str(tr.call("colour." + s, {})), str(tr.call("compass." + str(sd.get("side", "")), {}))])
			return "\n".join(rows)
		"nurs_drawing":
			var cars: Array = []
			for s in drawing_signs(data, level):
				cars.append(str(tr.call("colour." + str(s), {})))
			return " · ".join(cars) + "\n" + str(tr.call("doc.nurs.drawing.sign", {}))
		"boud_contract":
			var out: Array = [str(tr.call("doc.boud.contract", {}))]
			if level == "hard":                   # the decoy «talks since 1930» and the «one person» fact (6.6)
				out.append(str(tr.call("doc.boud.contract.talks", {})))
				out.append(str(tr.call("doc.boud.contract.supplier", {})))
			return "\n".join(out)
		"boud_list":
			var v := data.values("PZ-BOUD-03", level)
			var out2: Array = [str(tr.call("doc.boud.list.head", {}))]
			for r in ["A", "B", "C", "D"]:
				if r == "C" and not Array(v.get("rows_used", [])).has("C"):
					continue
				out2.append(str(tr.call("doc.boud.list.row_" + r.to_lower(), {})))
			out2.append(str(tr.call("doc.boud.list.rule_" + level, {})))
			if level == "normal":
				out2.append(str(tr.call("doc.boud.list.extra_normal", {})))
			out2.append(str(tr.call("doc.boud.list.close", {})))
			return "\n".join(out2)
	return ""


# ------------------------------------------------------------ the end of the zone (spec 7.2, 7.3)

static func end_cfg(data: GameData) -> Dictionary:
	return slice9(data).get("end", {})


static func end_ready(st: GameState) -> bool:
	return _live(st) and st.has("ev." + CALL)


## Bonuses left (UI-END9-05…07): the ballerina's box; on easy / normal its room.
static func end_unsolved(st: GameState) -> Dictionary:
	var pz: Array = []
	var names: Array = []
	for p in end_cfg(st.data).get("confirm_if_unsolved", []):
		if st.is_solved(p):
			continue
		pz.append(p)
		if st.difficulty != "hard":
			names.append("pz.title." + str(p))
	return {"puzzles": pz, "names": names, "all_done": pz.is_empty()}


## «Остаться» on the confirm card: Martha's «Дальше» is taken back.
static func cancel_end(st: GameState) -> void:
	st.flags.erase("ev." + NIGHT)
	st.flags.erase("met.END9")
	NpcLogic.refresh(st)


## The frames of «Ночь 2»: [{frame, lines}] for the scene player, then the still frames [{frame, hold_s}].
static func night_frames(data: GameData) -> Dictionary:
	var spoken: Array = []
	var still: Array = []
	for f in end_cfg(data).get("frames", []):
		if Array(f.get("lines", [])).is_empty():
			still.append(f)
		else:
			spoken.append(f)
	return {"spoken": spoken, "still": still}


## The fragment is gone from Ida's desk (stolen; its copy stays in «Снимки»), EV-ZONE9-END.
static func finish_zone(st: GameState) -> void:
	var sets: Dictionary = end_cfg(st.data).get("sets", {})
	st.set_flag("ev." + NIGHT)
	for it in sets.get("stolen", []):
		st.set_flag("stolen." + str(it))
		if st.inventory.has(str(it)):
			st.remove_item(str(it))
	st.set_flag("ev." + str(end_cfg(st.data).get("event", END)))
	st.solve(END)
	NpcLogic.refresh(st)


## Statistics of the end screen (UI-END9-03/04).
static func end_stats(st: GameState) -> Dictionary:
	var cfg := end_cfg(st.data)
	var pz: Array = cfg.get("puzzles_counted", [])
	var n := 0
	for p in pz:
		if st.is_solved(p):
			n += 1
	return {"puzzles": n, "puzzles_total": int(cfg.get("stats_total", pz.size())),
		"clues": st.clues_found(cfg.get("clues_counted", []))}
