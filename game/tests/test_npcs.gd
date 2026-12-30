extends TestCase
## v1.4 people in the world (spec 14.2–14.3, people/npcs.yaml), the map route (14.7) and the intro grants (14.2 п. 2).


func _start(level: String = "normal") -> GameState:
	var st := GameState.new(data, level)
	Game.grant_intro(st)
	NpcLogic.refresh(st)
	return st


func _ids(arr: Array) -> Array:
	return arr.map(func(p: Dictionary) -> String: return p["npc"])


func test_placements_follow_events() -> void:
	var st := _start()
	eq(NpcLogic.where(st, "MARTHA"), "gate", "start: Martha at the gate")
	eq(NpcLogic.where(st, "VERONICA"), "", "start: Veronica in the house")
	eq(_ids(NpcLogic.present(st, "VP-GATE-1")), ["MARTHA"], "gate: only Martha in view")
	eq(NpcLogic.props(st, "VP-GATE-1").size(), 1, "gate: Martha's car there")
	check(NpcLogic.present(st, "VP-ALLEY-1").is_empty(), "drive: nobody before the farewell")
	# the farewell: event, Martha gone, the hosts at the fountain, the car at the porch (seen from the drive and fork)
	NpcLogic.open_dialog(st, "GATE")
	var on_end := NpcLogic.finish_farewell(st, "GATE")
	eq(on_end.get("event"), "EV-MARTA-DRIVE", "farewell event")
	check(st.has("ev.EV-MARTA-DRIVE"), "ev.EV-MARTA-DRIVE set")
	check(not on_end.get("leave_anim", {}).is_empty(), "the car drives away in view (leave_anim)")
	eq(NpcLogic.where(st, "MARTHA"), "", "Martha left (no puzzle solved yet → not at the porch)")
	eq(_ids(NpcLogic.present(st, "VP-ALLEY-1")), ["VERONICA", "FELIX"], "hosts at the fountain")
	check(NpcLogic.props(st, "VP-GATE-1").is_empty(), "no car at the gate")
	eq(NpcLogic.props(st, "VP-ALLEY-1").size(), 1, "car at the porch (drive)")
	eq(NpcLogic.props(st, "VP-ALLEY-2").size(), 1, "car at the porch (fork)")
	# Martha comes back to the porch after any solved puzzle — on the next refresh (= entering a viewpoint)
	st.solve("PZ-GATE-01")
	eq(NpcLogic.where(st, "MARTHA"), "", "not yet: placements change only on refresh")
	var fired := NpcLogic.refresh(st)
	eq(fired, ["EV-MARTA-PORCH"], "first presence at the porch fires EV-MARTA-PORCH")
	eq(NpcLogic.where(st, "MARTHA"), "porch", "Martha at the porch")
	eq(NpcLogic.refresh(st), [], "the event fires once")
	# goodbye at the fountain: the hosts go
	NpcLogic.finish_farewell(st, "FOUNT")
	eq(NpcLogic.where(st, "VERONICA"), "", "Veronica gone after the farewell")
	eq(NpcLogic.where(st, "FELIX"), "", "Felix gone")
	eq(_ids(NpcLogic.present(st, "VP-ALLEY-1")), ["MARTHA"], "only Martha at the porch")


func test_topics_menu_heard_and_gives() -> void:
	var st := _start()
	var tids: Array = NpcLogic.topics(st, "GATE").map(func(t: Dictionary) -> String: return t["id"])
	eq(tids, ["MARTHA.what", "MARTHA.who", "MARTHA.guests", "MARTHA.gatehouse", "MARTHA.coat", "MARTHA.letter", "MARTHA.tower"], "7 gate topics in order")
	check(not tids.has("MARTHA.barrel"), "no barrel topic in the slice (decision 2)")
	eq(NpcLogic.open_dialog(st, "GATE"), ["DLG-GATEM-001", "DLG-GATEM-002", "DLG-GATEM-003", "DLG-GATEM-004"], "intro once")
	eq(NpcLogic.open_dialog(st, "GATE"), [], "intro not again")
	check(NpcLogic.has_unheard(st, "GATE"), "«…»: unheard topics")
	var given := NpcLogic.finish_topic(st, "GATE", "MARTHA.what")
	eq(given, ["Q-STUDY"], "«Что случилось?» gives Q-STUDY")
	check(NpcLogic.heard(st, "MARTHA.what") and st.has("line.DLG-INTRO-009"), "heard: flag and its lines")
	eq(NpcLogic.finish_topic(st, "GATE", "MARTHA.what"), [], "asked again: nothing new")
	NpcLogic.finish_topic(st, "GATE", "MARTHA.gatehouse")
	check(st.active_goals().has("G-01"), "«Сторожка» opens G-01 before the farewell (opens_on_any)")
	check(st.active_goals().has("G-00"), "G-00 still open until the farewell")
	for t in ["MARTHA.who", "MARTHA.guests", "MARTHA.coat", "MARTHA.letter", "MARTHA.tower"]:
		NpcLogic.finish_topic(st, "GATE", t)
	check(not NpcLogic.has_unheard(st, "GATE"), "all asked: no «…»")
	# Felix: the spare key appears only after the study topic
	var fids: Array = NpcLogic.topics(st, "FOUNT").map(func(t: Dictionary) -> String: return t["id"])
	check(not fids.has("FELIX.spare_keys"), "spare keys hidden before «Кабинет»")
	NpcLogic.finish_topic(st, "FOUNT", "FELIX.study")
	check(NpcLogic.topics(st, "FOUNT").any(func(t: Dictionary) -> bool: return t["id"] == "FELIX.spare_keys"), "then shown")
	# save keeps heard topics and placements
	var st2 := GameState.new(data, "normal")
	eq(st2.from_dict(JSON.parse_string(JSON.stringify(st.to_dict()))), "", "save loads")
	check(NpcLogic.heard(st2, "MARTHA.coat") and st2.has("met.GATE"), "heard / met survive save")
	eq(st2.people, st.people, "placements survive save")


func test_farewell_always_gives_direction_and_fair_play() -> void:
	# Case Г: goodbye without any topic — G-01, «к озеру никто не ходил», the gatehouse line
	var st := _start()
	NpcLogic.open_dialog(st, "GATE")
	eq(NpcLogic.farewell_lines(st, "GATE"), ["DLG-GATEM-091", "DLG-GATEM-090", "DLG-GATEM-092", "DLG-INTRO-026"], "farewell lines")
	NpcLogic.finish_farewell(st, "GATE")
	check(st.has("line.DLG-GATEM-090"), "«К озеру с утра никто не ходил» always said")
	check(st.active_goals().has("G-01") and not st.active_goals().has("G-00"), "G-00 closed, G-01 open")
	# Case Б: the gatehouse visited before the talk — no GATEM-091, G-01 never opens (its closes_on holds)
	var st2 := _start()
	st2.set_flag("vp.VP-GATE-2")
	eq(NpcLogic.farewell_lines(st2, "GATE"), ["DLG-GATEM-090", "DLG-GATEM-092", "DLG-INTRO-026"], "no «гляньте сторожку» after the gatehouse")
	NpcLogic.finish_farewell(st2, "GATE")
	check(not st2.active_goals().has("G-01"), "G-01 not shown: already done")


func test_forced_meeting_only_to_the_drive() -> void:
	var st := _start()
	eq(NpcLogic.forced_dialog(st, "VP-GATE-1", "VP-ALLEY-1"), "GATE", "walking to the drive opens the talk")
	eq(NpcLogic.forced_dialog(st, "VP-GATE-1", "VP-GATE-2"), "", "the gatehouse does not")
	NpcLogic.finish_farewell(st, "GATE")
	eq(NpcLogic.forced_dialog(st, "VP-GATE-1", "VP-ALLEY-1"), "", "after the farewell: free to go")
	eq(NpcLogic.forced_dialog(st, "VP-ALLEY-1", "VP-ALLEY-2"), "", "the fountain talk is never forced")


## Mirror rule (круглый стол п. 2): mandatory knowledge also lives in the world, or the person stays until heard.
func test_mirror_rule() -> void:
	var nodes := 0
	for nid in data.node_order:
		var n := data.node(nid)
		if n.get("kind") != "topic":
			continue
		nodes += 1
		var needs: bool = Array(n.get("gives", [])).any(func(g: Variant) -> bool: return str(g).begins_with("G-") or str(g).begins_with("Q-")) or not Array(n.get("fair_play", [])).is_empty()
		if needs:
			check(not Array(n.get("mirror", [])).is_empty() or n.get("stays_until_heard", false), "%s: mirror or stays" % nid)
	check(nodes >= 10, "topic nodes in progression: %d" % nodes)
	# the farewell is the stay-until-heard form: Martha does not leave the gate until it sounded
	var st := _start()
	for t in NpcLogic.topics(st, "GATE"):
		NpcLogic.finish_topic(st, "GATE", t["id"])
	NpcLogic.refresh(st)
	eq(NpcLogic.where(st, "MARTHA"), "gate", "all topics heard, no farewell: Martha stays")
	# the coat fair play: the farewell says it and so does the slide S6 (DLG-INTRO-028/029)
	var st2 := _start()
	check(st2.has("line.DLG-INTRO-028") and st2.active_goals().has("S-01"), "S6 lines noted → S-01 open")
	# the study question: also from the front door, without any talk
	var st3 := _start()
	Interactions.tap_hotspot(st3, "HS-ALLEY-FRONTDOOR")
	check(st3.questions.has("Q-STUDY"), "Q-STUDY from the front door")
	# no puzzle requires a topic
	for nid in data.node_order:
		for dep in data.node(nid).get("requires", {}).get("all_of", []):
			check(not str(dep).contains("."), "%s requires %s — not a topic" % [nid, dep])


func test_porch_carries_unheard_gate_topics_and_end_beat() -> void:
	var st := _start()
	NpcLogic.finish_topic(st, "GATE", "MARTHA.who")
	NpcLogic.finish_farewell(st, "GATE")
	st.solve("PZ-PIER-01")
	NpcLogic.refresh(st)
	eq(NpcLogic.where(st, "MARTHA"), "porch", "porch after PIER-01")
	var tids: Array = NpcLogic.topics(st, "PORCH").map(func(t: Dictionary) -> String: return t["id"])
	eq(tids[0], "MARTHA.car", "own topics first")
	check(not tids.has("MARTHA.prints") and not tids.has("MARTHA.study"), "later topics hidden")
	check(tids.has("MARTHA.what") and not tids.has("MARTHA.who"), "unheard gate topics carried, heard ones not")
	st.solve("PZ-ALLEY-01")
	check(NpcLogic.topics(st, "PORCH").any(func(t: Dictionary) -> bool: return t["id"] == "MARTHA.prints"), "prints after ALLEY-01")
	st.give("IT-STUDY-KEY")
	eq(NpcLogic.end_beat(st), ["DLG-PORCH-040", "DLG-PORCH-041"], "at the door Martha leads into the house")
	eq(NpcLogic.end_beat(st), [], "only once")


func test_figures_have_sprites_and_low_priority() -> void:
	var st := _start()
	for p in NpcLogic.present(st, "VP-GATE-1"):
		check(ResourceLoader.exists("res://assets/people/%s.png" % p["sprite"]["image"]), "sprite image %s" % p["sprite"]["image"])
	NpcLogic.finish_farewell(st, "GATE")
	st.solve("PZ-GATE-01")
	NpcLogic.refresh(st)
	eq(NpcLogic.present(st, "VP-ALLEY-1").size(), 3, "drive: Veronica, Felix and Martha at once (different spots)")
	eq(NpcLogic.present(st, "VP-ALLEY-2").size(), 3, "fork: the same people far away")


## QA full-run r1 К-3: the doctor, seated Felix and evening Veronica stood as grey placeholders — npcs.yaml named
## figures the sprites do not have. Every placement must show a painted sprite: its figure has a sprite at its anchor,
## and from every viewpoint where a sprite of that anchor is painted the person is that sprite, not a placeholder.
func test_every_placement_shows_its_painted_sprite() -> void:
	var anchors: Dictionary = data.raw.get("npc_anchors", {})
	var n_checked := 0
	for nid in NpcLogic.npc_ids(data):
		for pl in NpcLogic.npc(data, nid).get("placements", []):
			if bool(pl.get("gone", false)):
				continue
			var pw := "%s/%s" % [nid, str(pl.get("id", ""))]
			var anc := str(pl.get("anchor", ""))
			var fig := NpcLogic.figure_of(data, nid, pl)
			var views := {}
			var own := false
			for s in data.people_sprites():
				if str(s.get("anchor")) != anc:
					continue
				views[str(s.get("vp"))] = true
				if str(s.get("figure")) == fig:
					own = true
					check(ResourceLoader.exists("res://assets/people/%s.png" % s["image"]), "%s: image %s" % [pw, s["image"]])
			check(own, "%s: figure %s has no sprite at %s" % [pw, fig, anc])
			views[str(anchors.get(anc, {}).get("vp", ""))] = true
			for vp in views.keys():
				var st := GameState.new(data, "normal")
				st.people = {nid: str(pl["id"])}
				var mine: Array = NpcLogic.present(st, vp).filter(func(p: Dictionary) -> bool: return p["npc"] == nid)
				check(not mine.is_empty(), "%s: not seen from %s" % [pw, vp])
				for p in mine:
					check(not p.get("placeholder", false),
						"%s: placeholder at %s although a sprite of %s is painted for that view" % [pw, vp, anc])
				n_checked += 1
	check(n_checked >= 40, "placements checked: %d" % n_checked)


# ------------------------------------------------------------ map route

func test_map_route_walks_transitions() -> void:
	eq(MapRoute.path(data, "VP-GATE-2", "VP-PIER-1"), ["VP-GATE-2", "VP-GATE-1", "VP-ALLEY-1", "VP-ALLEY-2", "VP-PATH-1", "VP-PIER-1"], "gatehouse → pier: 5 steps (spec 14.7)")
	eq(MapRoute.path(data, "VP-PIER-1", "VP-PIER-1"), ["VP-PIER-1"], "here")
	eq(MapRoute.next_step(data, "VP-ALLEY-1", "VP-PIER-1"), "VP-ALLEY-2", "next mark: to the fork")
	eq(MapRoute.next_step(data, "VP-PIER-1", "VP-PIER-1"), "", "arrived")
	var p := MapRoute.path(data, "VP-GATE-1", "VP-PIER-1")
	var keys := MapRoute.step_keys(data, p)
	eq(keys.size(), 4, "one label per transition")
	for k in keys:
		check(data.raw.get("strings", {}).has(k), "label %s is a string" % k)
	var txt := MapRoute.directions(data, p, "ru")
	check(txt.contains(" → ") and not txt.contains("["), "directions text: " + txt)
	# every place reachable from every place (no teleport needed)
	for a in data.ids("viewpoints"):
		for b in data.ids("viewpoints"):
			check(not MapRoute.path(data, a, b).is_empty(), "route %s → %s" % [a, b])


# ------------------------------------------------------------ intro

## Owner 04.12: in the intro the slides ran ahead of the voice. A slide lasts at least until each of its voiced lines
## is said (the real voice file, RU and EN) + a pause, and the next line never starts over the voice before it.
func test_intro_slide_not_shorter_than_its_voice() -> void:
	var map := SoundMap.new(data.raw.get("audio", {}))
	var slides: Array = data.event("EV-INTRO").get("slides", [])
	var voiced := 0
	for lang in ["ru", "en"]:
		for sl in slides:
			var lines: Array = sl.get("lines", [])
			var d: Array = []
			for id in lines:
				var ln := data.line(str(id))
				var path := map.voice_path(ln, str(id), lang)
				var stream: AudioStream = load(path) if path != "" and str(ln.get("style", "")) != "letter" else null
				d.append(stream.get_length() if stream else 0.0)
			var sc := IntroPlayer.schedule(sl, d)
			var at: Array = sc["at"]
			check(float(sc["seconds"]) >= float(sl.get("seconds", 0)), "%s: never shorter than its cue" % sl["id"])
			for k in lines.size():
				if float(d[k]) <= 0.0:
					continue
				voiced += 1
				var said := float(at[k]) + float(d[k])
				check(float(sc["seconds"]) >= said + 0.4, "%s %s %s: the slide (%.2f s) outlasts the voice (ends %.2f s)" % [
					lang, sl["id"], lines[k], float(sc["seconds"]), said])
				if k + 1 < lines.size():
					check(float(at[k + 1]) >= said + 0.4, "%s %s: %s starts after %s is said" % [lang, sl["id"], lines[k + 1], lines[k]])
	check(voiced >= 8, "the intro's voiced lines are found in RU and EN (%d)" % voiced)
	# without a voice — the old timing by the text: lines spread over the slide's seconds, the slide keeps its seconds
	var s6 := {"lines": ["A", "B"], "seconds": 5.5}
	var silent := IntroPlayer.schedule(s6, [])
	near(float(silent["seconds"]), 5.5, 0.001, "no voice: the slide keeps its seconds")
	near(float(silent["at"][1]), 0.4 + 4.9 / 2.0, 0.001, "no voice: the old spread")
	var loud := IntroPlayer.schedule(s6, [4.0, 3.0])
	near(float(loud["at"][1]), 0.4 + 4.0 + IntroPlayer.VOICE_GAP_S, 0.001, "the second line waits for the first voice + the gap")
	near(float(loud["seconds"]), 0.4 + 4.0 + 3.0 + 2.0 * IntroPlayer.VOICE_GAP_S, 0.001, "the slide waits for the last voice + the gap")


func test_intro_slides_and_skip_grants() -> void:
	var ev := data.event("EV-INTRO")
	eq(ev.get("kind"), "slideshow", "intro is a slideshow")
	var slides: Array = ev.get("slides", [])
	eq(slides.size(), 7, "7 slides")
	var total := 0.0
	for sl in slides:
		total += float(sl.get("seconds", 0))
	near(total, 30.0, 0.01, "~30 s")
	var cues: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/audio/music/intro_theme.cues.json"))
	var acc := 0.0
	for i in slides.size():
		near(float(cues["slides"][i]["start_s"]), acc, 0.01, "slide %s starts at its cue" % slides[i]["id"])
		acc += float(slides[i]["seconds"])
	check(float(slides[2].get("min_seconds", 0)) >= 2.5, "owl base ≥ 2.5 s")
	check(not data.raw.get("events", {}).has("EV-GATE-DIALOG"), "the linear gate conversation is gone")
	# «Пропустить» = everything the slides give
	var st := GameState.new(data, "normal")
	Game.grant_intro(st)
	for it in ["IT-OWL", "IT-TICKET", "IT-GLASSES"]:
		check(st.inventory.has(it), "skip gives %s" % it)
	check(st.documents.has("DOC-LETTER") and st.snapshots.has("SNAP-OWL-BASE"), "letter and the owl's base snapshot")
	for sl in slides:
		for ln in sl.get("lines", []):
			check(st.has("line." + str(ln)), "line %s marked heard" % ln)
	check(st.has("ev.EV-INTRO"), "ev.EV-INTRO")
	var goals := st.active_goals()
	check(goals.has("G-00") and goals.has("S-01"), "G-00 «Поговорить с Мартой» and S-01 open: %s" % str(goals))
	check(not goals.has("G-01"), "G-01 waits for the talk")
	# granting slide by slide then at the end gives the same (idempotent)
	var st2 := GameState.new(data, "normal")
	for i in slides.size():
		Game.grant_slide(st2, slides[i])
	Game.grant_intro(st2)
	var b1 := st.inventory.duplicate()
	var b2 := st2.inventory.duplicate()
	b1.sort()
	b2.sort()
	eq(b2, b1, "same bag")
	eq(st2.active_goals(), st.active_goals(), "same goals")
