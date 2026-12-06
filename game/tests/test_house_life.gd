extends TestCase
## v2.1 engine gaps found by the level designer (slice_02.yaml): a tap reaction on a door that opens a talk through
## it (HOOK-016 at the secretary's door) and the «Живой дом» block `life` (HouseLife): details once, background
## phrases with their interval, in turn, never over a talk.


func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	return r


## HOOK-016: after the study is open the secretary's door leads to a talk (door_dialog); the first tap after STUDY-02
## gives Felix's reaction (with the knock) instead of the talk, the next tap opens the talk.
func test_tap_reaction_on_a_talk_door() -> void:
	var st := new_state("normal")
	st.set_flag("ev.EV-STUDY-OPEN")
	var r0 := Interactions.tap_hotspot(st, "HS-CORR-SECRDOOR")
	eq(str(r0["kind"]), "talk", "before STUDY-02: the door opens the talk")
	st.solve("PZ-STUDY-02")
	var r1 := Interactions.tap_hotspot(st, "HS-CORR-SECRDOOR")
	eq(str(r1["kind"]), "line", "after STUDY-02: the reaction first")
	check("DLG-HOOK-016" in r1["lines"], "HOOK-016 is said: %s" % [r1["lines"]])
	check(bool(r1.get("knock", false)), "Clara still knocks")
	check(not r1.has("dialog"), "no talk on the same tap")
	check(st.has("hook.HOOK-016"), "the reaction is marked")
	var r2 := Interactions.tap_hotspot(st, "HS-CORR-SECRDOOR")
	eq(str(r2["kind"]), "talk", "the next tap opens the talk")
	eq(str(r2.get("dialog", "")), "FELIXDOOR", "the talk through the door")
	check(not ("DLG-HOOK-016" in r2.get("lines", [])), "the reaction is said once")


func test_life_block_is_loaded() -> void:
	var life := HouseLife.life(data)
	eq(life.get("details", []).size(), 12, "12 details (LIFE-001, 003…013)")
	eq(life.get("ambient", []).size(), 3, "3 background voices (Martha, Veronica, Julian)")
	eq(str(HouseLife.detail(data, "HS-KIT-CAT").get("line")), "DLG-LIFE-010", "the cat's line")
	check(HouseLife.detail(data, "HS-CORR-SECRDOOR").is_empty(), "a door is not a detail")


## A detail: the line once, afterwards only the caption — through the real tap (the zone itself comes with the
## new panorama: here a temporary zone of the kitchen).
func test_detail_line_once() -> void:
	var st := new_state("easy")
	var hss: Dictionary = data.raw["hotspots"]
	var had := hss.has("HS-KIT-CAT")
	if not had:
		hss["HS-KIT-CAT"] = {"id": "HS-KIT-CAT", "vp": "VP-KIT-1", "action": {"kind": "line"}}
	var r1 := Interactions.tap_hotspot(st, "HS-KIT-CAT")
	eq(str(r1["kind"]), "line", "a detail answers with a line")
	eq(r1["lines"], ["DLG-LIFE-010"], "the line the first time")
	var r2 := Interactions.tap_hotspot(st, "HS-KIT-CAT")
	eq(r2["lines"], [], "afterwards only the caption")
	check(r1.get("given", []).is_empty() and r2.get("given", []).is_empty(), "no notebook entry, nothing given")
	if not had:
		hss.erase("HS-KIT-CAT")
	eq(HouseLife.tap_detail(new_state("easy"), "HS-NOT-A-DETAIL"), null, "not a detail: nothing")


## Background phrases: none before the interval, then the lines in turn, one interval apart.
func test_ambient_interval_and_turn() -> void:
	var st := new_state("normal")
	var life := HouseLife.new()
	var rng := _rng()
	eq(life.tick(st, "VP-KIT-1", 0.0, false, rng), {}, "entry: the clock starts, nothing said")
	eq(life.tick(st, "VP-KIT-1", 170.0, false, rng), {}, "not before every_s min (180 s)")
	var said: Array = []
	for i in 6:
		var due := life.tick(st, "VP-KIT-1", 241.0, false, rng)
		check(not due.is_empty(), "a phrase within every_s max (240 s), step %d" % i)
		eq(str(due.get("npc", "")), "MARTHA", "Martha in the kitchen")
		said.append(str(due.get("line", "")))
	eq(said, ["DLG-LIFE-020", "DLG-LIFE-021", "DLG-LIFE-022", "DLG-LIFE-020", "DLG-LIFE-021", "DLG-LIFE-022"], "in turn")
	eq(life.tick(st, "VP-KIT-1", 1.0, false, rng), {}, "not twice in a row")
	eq(life.tick(st, "VP-CORR-1", 500.0, false, rng), {}, "a viewpoint without background voices: nothing")


## Never over a talk: a phrase that falls due while a talk / line is on is skipped (not kept for later), the turn
## does not advance; the next one comes a whole interval later.
func test_ambient_never_interrupts() -> void:
	var st := new_state("normal")
	var life := HouseLife.new()
	var rng := _rng()
	life.tick(st, "VP-DIN-1", 0.0, false, rng)
	eq(life.tick(st, "VP-DIN-1", 241.0, true, rng), {}, "busy: skipped")
	eq(life.tick(st, "VP-DIN-1", 0.0, false, rng), {}, "not said right after the talk ends")
	check(life.next_in("VP-DIN-1") >= 179.0, "the next one a whole interval later (%.0f s)" % life.next_in("VP-DIN-1"))
	var due := life.tick(st, "VP-DIN-1", 241.0, false, rng)
	eq(str(due.get("line", "")), "DLG-LIFE-026", "the skipped phrase did not use up the turn")


## Veronica's phrases in the hall stop once she has let Clara upstairs (when: not ev.EV-P21).
func test_ambient_condition() -> void:
	var st := new_state("hard")
	var life := HouseLife.new()
	var rng := _rng()
	life.tick(st, "VP-HALL-1", 0.0, false, rng)
	eq(str(life.tick(st, "VP-HALL-1", 241.0, false, rng).get("npc", "")), "VERONICA", "Veronica in the hall")
	st.set_flag("ev.EV-P21")
	life.tick(st, "VP-HALL-1", 0.0, false, rng)
	eq(life.tick(st, "VP-HALL-1", 241.0, false, rng), {}, "after EV-P21: silent")
