class_name Zone7
extends RefCounted
## Zone 7 «День 2, ближе к вечеру: привратник, лодочный сарай, архив» rules over GameState
## (docs/levels/slice-07-spec.md v0.2): the hand-over from zone 6 (no «Конец зоны 6» screen — right after Ida's
## confession she takes the tray to the workshop, DLG-Z7-001…003), the hall clock at four, the documents built from
## values (the boathouse inventory, the maker's plate, Ida's gear cards on hard), the scene with the fragment in Ida's
## room after ARCH-03 (EV-FRAG-IDA: the sheet stays with her overnight) and the end: Martha's bell in the gallery.
## Data: slices/slice_07.yaml (raw["slice7"]), progression.yaml (zone: 7), people/npcs.yaml. Pure logic —
## tests/test_zone7.gd.

const ENTER := "EV-ZONE7-ENTER"
const FRAG := "EV-FRAG-IDA"
const SUPPER := "EV-SUPPER2"
const END := "EV-ZONE7-END"
## Set by enter(), cleared when the entry scene was played: a save in between plays it again.
const ENTRY_UNSEEN := "zone7.entry_unseen"
## DLG-Z7-004 «Четыре» — the first time in the hall in zone 7.
const HALL_SAID := "zone7.hall_said"
const PLATE_STUDY := "seen.z7_plate_study"
const PLATE_HALL := "seen.z7_plate_hall"


static func slice7(data: GameData) -> Dictionary:
	return data.raw.get("slice7", {})


static func available(data: GameData) -> bool:
	return not slice7(data).get("enter", {}).is_empty()


static func in_zone(st: GameState) -> bool:
	return st.has("ev." + ENTER)


# ------------------------------------------------------------ the entry (spec 2.1)

## After Ida's confession (EV-ZONE6-END) when zone 7 is in the data: EV-ZONE7-ENTER, G-24. Returns what the screen
## plays: {to, lines (Ida takes the tray; Clara's thought), autosave}.
static func enter(st: GameState) -> Dictionary:
	var en: Dictionary = slice7(st.data).get("enter", {})
	for ev in en.get("events", [ENTER]):
		st.set_flag("ev." + str(ev))
	st.set_flag(ENTRY_UNSEEN)
	st.slice_ended = false
	NpcLogic.refresh(st)
	return {"to": str(en.get("to", "VP-LIB-1")), "lines": Array(en.get("lines", [])),
		"autosave": bool(en.get("autosave", true))}


## A save made on the «Конец зоны 6» screen of an earlier build (or during the entry scene): the game goes on.
static func pending_entry(st: GameState) -> bool:
	if not available(st.data):
		return false
	if st.has(ENTRY_UNSEEN):
		return true
	return st.has("ev." + str(Zone6.end_cfg(st.data).get("event", "EV-ZONE6-END"))) and not in_zone(st)


static func entry_seen(st: GameState) -> void:
	st.flags.erase(ENTRY_UNSEEN)


## The hour on the hall clock: four in the afternoon (slice_07.yaml clock).
static func clock_hour(st: GameState) -> int:
	var h := 0
	for c in slice7(st.data).get("clock", []):
		if st.cond_ok(c.get("when")):
			h = maxi(h, int(c.get("hour", 16)))
	return h


## Arriving at a viewpoint in zone 7: «Четыре. До ужина ещё светло» — the first time in the hall.
static func on_enter(st: GameState, vp_id: String) -> Array:
	var hl: Dictionary = slice7(st.data).get("hall_line", {})
	if hl.is_empty() or not in_zone(st) or st.has(HALL_SAID) or vp_id != str(hl.get("vp", "VP-HALL-1")):
		return []
	st.set_flag(HALL_SAID)
	return [str(hl.get("line", "DLG-Z7-004"))]


# ------------------------------------------------------------ derived progression

## After any change: the event nodes of the zone whose ev. flag is set are solved; the patent number is known from
## either plate (Ф-IV-2).
static func update(st: GameState) -> Dictionary:
	var out := {"given": [], "lines": [], "sound": ""}
	if not in_zone(st):
		return out
	for id in st.data.node_order:
		var n := st.data.node(id)
		if int(n.get("zone", 0)) != 7 or str(n.get("kind", "")) != "event" or st.is_solved(id) or id in [FRAG, END]:
			continue
		if st.has("ev." + id):
			out["given"].append_array(st.solve(id))
	if (st.has(PLATE_STUDY) or st.has(PLATE_HALL)) and not st.clues.has("CL-PATENT-NO"):
		if st.give("CL-PATENT-NO") != "":
			out["given"].append("CL-PATENT-NO")
	return out


# ------------------------------------------------------------ the documents (notebook.yaml builders)

## Numbers of the zone-7 texts from values (slice-07-spec 10.1): the years of the tower photographs (ARCH-05;
## photo_year_late is only on hard — the texts that name it are hard-only).
static func text_params(data: GameData, level: String) -> Dictionary:
	var p := {}
	var v := data.values("PZ-ARCH-05", level)
	for k in ["photo_year", "photo_year_late"]:
		if v.has(k):
			p[k] = num(v[k])
	# ARCH-04: the year of the invoice is the year in its number (QA zone 7 r1: «1927» was in the card and the snapshot)
	var inv := str(data.values("PZ-ARCH-04", level).get("invoice_no", ""))
	if inv != "":
		p["invoice_year"] = inv.split("/")[0]
	var reg := felix_reg_no(data)
	if reg != "":
		p["felix_reg_no"] = reg
	return p


## Felix's registration number (decision 71 п. 6): one key, PZ-SEC-02.all.felix_reg_no — the stamp on the altered
## invoice of ARCH-04 (zone 7), the safe letters of SEC-02 and PASS-04 (act V) all read it here; same on every level.
static func felix_reg_no(data: GameData) -> String:
	return str(data.values("PZ-SEC-02", "easy").get("felix_reg_no", ""))


static func num(x: Variant) -> String:
	return Zone6.num(x)


static func digits(a: Variant) -> String:
	var s := ""
	for d in Array(a if a != null else []):
		s += str(int(d))
	return s


## The maker's plate of Midnight and of the hall clock (one plate, Ф-IV-2): maker, master, patent; serial on normal/hard.
static func plate_lines(data: GameData, level: String, tr: Callable) -> Array:
	var v := data.values("PZ-ARCH-02", level)
	var out: Array = [str(tr.call("plate.maker", {})), str(tr.call("plate.master", {})),
		str(tr.call("plate.patent", {"patent_no": digits(v.get("patent_no", []))}))]
	if v.has("serial_no"):
		out.append(str(tr.call("plate.serial", {"serial_no": digits(v["serial_no"])})))
	return out


## The route steps as the chart (or the inventory) writes them (map.route.*).
static func route_text(data: GameData, steps: Array, tr: Callable) -> String:
	var parts: Array = []
	for s in steps:
		var k := str(s.get("step", ""))
		var p := {}
		if k == "from_sign":
			p["sign"] = str(tr.call("sign." + str(data.values("PZ-PIER-04", "easy").get("sign_pile", {}).get("sign", "owl")), {}))
		elif k == "to_pile":
			p["n"] = num(s.get("n", 0))
		parts.append(str(tr.call("map.route." + k, p)))
	return " ".join(parts)


## Ida's gear cards (hard): the sums of the pairs below the torn edge of the drawing — numbers only (class A).
static func gearcards_lines(data: GameData, level: String) -> Array:
	var v := data.values("PZ-WORK-04", level)
	var dr: Dictionary = v.get("drawing", {})
	var wall: Array = dr.get("wall", [])
	var out: Array = []
	var axle := wall.size()                 # the first pair on the cards: axle C–D on hard (A = 1)
	for s in dr.get("ida_cards", []):
		out.append("%s–%s  %s" % [char(65 + axle - 1), char(65 + axle), num(s)])
		axle += 1
	return out


## A zone-7 document built from values (document_view.gd): the inventory of the boathouse (hard: + the unmarked
## weight, the tail of the route), the maker's plate, Ida's gear cards. "" — not a zone-7 builder.
static func doc_text(data: GameData, level: String, doc_id: String, tr: Callable) -> String:
	var d := data.document(doc_id)
	match str(d.get("builder", "")):
		"shed_inventory":
			var out: Array = [str(tr.call(str(d.get("text", "doc.shed.inventory")), {}))]
			var v2 := data.values("PZ-PIER-02", level)
			if v2.get("unmarked") != null:
				out.append(str(tr.call("doc.shed.inventory.unmarked", {"unmarked": num(v2["unmarked"])})))
			var tail := Zone7Puzzles.pier04_tail(data.values("PZ-PIER-04", level))
			if not tail.is_empty():
				out.append(str(tr.call("doc.shed.inventory.route", {"route_tail": route_text(data, tail, tr)})))
			return "\n".join(out)
		"maker_plate":
			return "\n".join(plate_lines(data, level, tr))
		"ida_gearcards":
			return "\n".join(gearcards_lines(data, level))
	return ""


# ------------------------------------------------------------ the fragment with Ida (spec 7.2)

static func frag_cfg(data: GameData) -> Dictionary:
	return slice7(data).get("fragment_scene", {})


## Entering Ida's room after ARCH-03, once.
static func frag_ready(st: GameState, to_vp: String) -> bool:
	var c := frag_cfg(st.data)
	if c.is_empty() or st.has("ev." + FRAG) or not in_zone(st):
		return false
	return to_vp == str(c.get("enter", "VP-IDA-1")) and st.cond_ok(Array(c.get("requires", [])))


static func frag_lines(st: GameState) -> Array:
	return Array(frag_cfg(st.data).get("lines", []))


## The scene was seen: the fragment stays with Ida (the copy SNAP-BLUEPRINT stays in «Снимки»). Returns the given ids.
static func frag_done(st: GameState) -> Array:
	var c := frag_cfg(st.data)
	st.set_flag("ev." + FRAG)
	for it in c.get("takes", []):
		st.inventory.erase(str(it))
	var given: Array = st.solve(FRAG)
	NpcLogic.refresh(st)
	return given


# ------------------------------------------------------------ the end of the zone (spec 2.2 п. 10)

static func end_cfg(data: GameData) -> Dictionary:
	return slice7(data).get("end", {})


## Into the gallery after the fragment scene and PIER-03: Martha with the bell (her talk SUPPER2 opens by itself).
static func end_ready(st: GameState, to_vp: String) -> bool:
	var cfg := end_cfg(st.data)
	if cfg.is_empty() or not in_zone(st) or st.has("ev." + END) or st.has("ev." + SUPPER):
		return false
	if to_vp != str(cfg.get("trigger", {}).get("enter", "VP-GAL-1")):
		return false
	return st.requirements_met({"requires": cfg.get("requires", {})})


## Bonuses left (UI-END7-05…07): the puzzles of confirm_if_unsolved not solved; on easy / normal their rooms.
static func end_unsolved(st: GameState) -> Dictionary:
	var pz: Array = []
	var rooms: Array = []
	for p in end_cfg(st.data).get("confirm_if_unsolved", []):
		if st.is_solved(p):
			continue
		pz.append(p)
		var loc := str(st.data.node(p).get("location", ""))
		if st.difficulty != "hard" and loc != "" and not rooms.has(loc):
			rooms.append(loc)
	return {"puzzles": pz, "rooms": rooms, "all_done": pz.is_empty()}


## «Остаться»: Martha's call is taken back — she rings again on the next way into the gallery.
static func cancel_end(st: GameState) -> void:
	st.flags.erase("ev." + SUPPER)
	st.flags.erase("met.SUPPER2")
	NpcLogic.refresh(st)


## Statistics of the end screen (UI-END7-03/04).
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
