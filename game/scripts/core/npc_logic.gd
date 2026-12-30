class_name NpcLogic
extends RefCounted
## People in the world (spec 14.2–14.3, data/people/npcs.yaml): who stands where, which topics are open, what a
## topic or a farewell gives. Pure logic over GameState (no nodes) — covered by tests/test_npcs.gd.
##
## Rules (круглый стол 29.11 п. 2):
##   • a person stands at the first placement whose `when` holds; none — not in the world. Placements are recomputed
##     only by refresh(), which the game calls on entering a viewpoint (the screen is faded), on load and right after
##     a farewell (the dialog covers the panorama) — so nobody appears or vanishes in view; the one exception is the
##     car driving away (farewell on_end.leave_anim, played by the screen);
##   • a topic is heard when its last line sounded (flag heard.<TOPIC>); the dialog's intro once (flag met.<DIALOG>);
##   • «…» over a figure while its dialog has unheard topics; the farewell button is always there;
##   • the only forced meeting is the gate one (meeting.forced): walking to the drive opens it.
## Figures are sprites of world/people_sprites.yaml: a placement is visible from every viewpoint that has a sprite
## of the person's figure at the placement's anchor; patches (Martha's car) name their sprite. A placement may name
## its own figure (`figure:` in npcs.yaml — seated Felix at the desk, evening Veronica by the fire; QA full-run r1 К-3).


static func _root(data: GameData) -> Dictionary:
	return data.raw.get("npcs", {})


static func npc(data: GameData, id: String) -> Dictionary:
	return _root(data).get("npcs", {}).get(id, {})


static func npc_ids(data: GameData) -> Array:
	return _root(data).get("npcs", {}).keys()


static func dialog(data: GameData, id: String) -> Dictionary:
	return _root(data).get("dialogs", {}).get(id, {})


static func placement(data: GameData, npc_id: String, pl_id: String) -> Dictionary:
	for pl in npc(data, npc_id).get("placements", []):
		if str(pl.get("id", "")) == pl_id:
			return pl
	return {}


# ------------------------------------------------------------ placements

## The figure a placement shows: its own `figure` (a pose or dress of that scene) or the person's.
static func figure_of(data: GameData, npc_id: String, pl: Dictionary) -> String:
	return str(pl.get("figure", npc(data, npc_id).get("figure", "")))


## Recomputes who stands where and which props are shown (GameState.people). Fires on_first_present events
## (EV-MARTA-PORCH). Returns the event IDs fired now.
static func refresh(st: GameState) -> Array:
	var fired: Array = []
	var out := {}
	for nid in npc_ids(st.data):
		var n := npc(st.data, nid)
		for pl in n.get("placements", []):
			if st.cond_ok(pl.get("when")):
				if bool(pl.get("gone", false)):
					break                  # zone 9: gone for the night (the doctor at 23:00) — earlier placements stay off
				out[nid] = str(pl.get("id", ""))
				var ev: Variant = pl.get("on_first_present", {}).get("event")
				if ev != null and not st.has("ev." + str(ev)):
					st.set_flag("ev." + str(ev))
					fired.append(str(ev))
				break
		for pt in n.get("patches", []):
			if st.cond_ok(pt.get("when")):
				out["patch:" + str(pt.get("id", ""))] = true
	st.people = out
	return fired


## Where a person stands now ("" — not in the world).
static func where(st: GameState, npc_id: String) -> String:
	return str(st.people.get(npc_id, ""))


## People seen from a viewpoint: [{npc, placement, dialog, anchor, sprite}] — one entry per sprite (two people of a
## group share their dialog).
static func present(st: GameState, vp_id: String) -> Array:
	var out: Array = []
	for nid in npc_ids(st.data):
		var pl_id := where(st, nid)
		if pl_id == "":
			continue
		var pl := placement(st.data, nid, pl_id)
		var fig := figure_of(st.data, nid, pl)
		var found := false
		for s in st.data.people_sprites(vp_id):
			if s.get("anchor") == pl.get("anchor") and str(s.get("figure")) == fig:
				found = true
				out.append({"npc": nid, "placement": pl_id, "dialog": str(pl.get("dialog", "")),
					"anchor": str(pl.get("anchor", "")), "sprite": s})
		if not found:
			# zone 2: the figure is not rendered yet (people_sprites.yaml, programmer A) — a placeholder at the anchor
			# target of npcs.yaml, so the person stands and talks in the house already
			var an: Dictionary = st.data.raw.get("npc_anchors", {}).get(str(pl.get("anchor", "")), {})
			if str(an.get("vp", "")) == vp_id and not an.is_empty():
				var t: Dictionary = an.get("target", {})
				var sz := float(t.get("size_deg", 8))
				out.append({"npc": nid, "placement": pl_id, "dialog": str(pl.get("dialog", "")),
					"anchor": str(pl.get("anchor", "")), "placeholder": true,
					"sprite": {"id": "ph_" + nid, "figure": fig, "anchor": pl.get("anchor"), "vp": vp_id,
						"image": "", "yaw": float(t.get("yaw", 0)), "pitch": float(t.get("pitch", 0)) + sz * 0.4,
						"width_deg": sz * 0.55, "height_deg": sz * 1.6}})
	return out


## Props shown from a viewpoint (Martha's car): [{patch, npc, sprite}].
static func props(st: GameState, vp_id: String) -> Array:
	var out: Array = []
	for nid in npc_ids(st.data):
		for pt in npc(st.data, nid).get("patches", []):
			if str(pt.get("vp", "")) != vp_id or not st.people.get("patch:" + str(pt.get("id", "")), false):
				continue
			for s in st.data.people_sprites(vp_id):
				if s.get("id") == pt.get("sprite"):
					out.append({"patch": str(pt["id"]), "npc": nid, "sprite": s})
	return out


# ------------------------------------------------------------ topics

## Topics on the menu now, in order: the dialog's own (when holds), then unheard `carry` topics of carried_from
## dialogs. [{id, label, lines, speaker?, gives?, facts?, carry?, carried: bool}]
static func topics(st: GameState, dialog_id: String) -> Array:
	var dl := dialog(st.data, dialog_id)
	var out: Array = []
	for t in dl.get("topics", []):
		if st.cond_ok(t.get("when")):
			var e: Dictionary = t.duplicate()
			e["carried"] = false
			# zone 3 (JULIAN.money): the level's own lines (lines_by_level.hard — the hard admission)
			var by_level: Dictionary = t.get("lines_by_level", {})
			if by_level.has(st.difficulty):
				e["lines"] = by_level[st.difficulty]
			out.append(e)
	# carried_from: [DIALOG…] or (zone 2) {DIALOG: {speaker: X}} — only the topics of that speaker move with them
	var cf: Variant = dl.get("carried_from", [])
	var froms: Array = Array(cf) if typeof(cf) == TYPE_ARRAY else Dictionary(cf).keys()
	for from in froms:
		var only_sp := ""
		if typeof(cf) == TYPE_DICTIONARY and typeof(cf[from]) == TYPE_DICTIONARY:
			only_sp = str(cf[from].get("speaker", ""))
		for t in dialog(st.data, str(from)).get("topics", []):
			if only_sp != "" and str(t.get("speaker", "")) != only_sp:
				continue
			if t.get("carry", false) and not heard(st, str(t["id"])) and st.cond_ok(t.get("when")):
				var e2: Dictionary = t.duplicate()
				e2["carried"] = true
				out.append(e2)
	return out


static func topic(st: GameState, dialog_id: String, topic_id: String) -> Dictionary:
	for t in topics(st, dialog_id):
		if str(t["id"]) == topic_id:
			return t
	return {}


static func heard(st: GameState, topic_id: String) -> bool:
	return st.has("heard." + topic_id)


## «…» over the figure: there are topics not asked yet (the farewell does not count).
static func has_unheard(st: GameState, dialog_id: String) -> bool:
	for t in topics(st, dialog_id):
		if not heard(st, str(t["id"])):
			return true
	return false


## A topic that appeared after the dialog was last opened (UI-TOPIC-NEW): not heard and not yet shown on the menu.
static func is_new(st: GameState, topic_id: String) -> bool:
	return not heard(st, topic_id) and not st.has("shown." + topic_id) and st.has("menu_seen")


## Marks the topics on the menu as shown (the «new» dot goes after the first look).
static func mark_shown(st: GameState, dialog_id: String) -> void:
	for t in topics(st, dialog_id):
		st.set_flag("shown." + str(t["id"]))
	st.set_flag("menu_seen")


## Lines of the dialog's intro if it was never met; marks it met.
static func open_dialog(st: GameState, dialog_id: String) -> Array:
	var dl := dialog(st.data, dialog_id)
	if dl.is_empty():
		return []
	# zone 5 (slice-05-texts 1.2): a greeting of a new day — once, instead of the intro / intro_again
	var go: Dictionary = dl.get("greet_once", {})
	if not go.is_empty() and st.cond_ok(go.get("when")) and not st.has("greeted." + dialog_id):
		st.set_flag("greeted." + dialog_id)
		st.set_flag("met." + dialog_id)
		return Array(go.get("lines", [])).duplicate()
	if st.has("met." + dialog_id):
		# zone 3 (GALJUL): a short greeting on each later opening (intro_again)
		return Array(dl.get("intro_again", [])).duplicate()
	st.set_flag("met." + dialog_id)
	return Array(dl.get("intro", [])).duplicate()


## The topic sounded to its last line: heard flag, lines noted, what it gives (question by level; goals open by
## their own flags, e.g. G-01 opens_on_any line.DLG-GATEM-040). Returns the given IDs (for toasts after the dialog).
static func finish_topic(st: GameState, dialog_id: String, topic_id: String) -> Array:
	var t := topic(st, dialog_id, topic_id)
	if t.is_empty():
		return []
	for ln in t.get("lines", []):
		if not st.has("line." + str(ln)):
			st.note_line(str(ln))
	st.set_flag("heard." + topic_id)
	var given: Array = []
	var q: Variant = t.get("gives", {}).get("question")
	if q != null and st.give_question(str(q)):
		given.append(q)
	# zone 2: a card from the talk (MARTHA.cups → CL-FAMILY-CUPS); an event when the topic sounded (VERONICA.notstroll → EV-P21)
	var cl: Variant = t.get("gives", {}).get("clue")
	if cl != null and st.give(str(cl)) != "":
		given.append(cl)
	var ev: Variant = t.get("on_end", {}).get("event")
	if ev != null and not st.has("ev." + str(ev)):
		st.set_flag("ev." + str(ev))
		given.append_array(talk_goal_unlocks(st))
	return given


## A talk goal (progression kind goal_talk, e.g. G-06 «Это не прогулка») done by the event of its topic gives its
## unlocks (G-06 → GT-P21, the stairs: QA zone 3 r1 Р5). Returns what was given.
static func talk_goal_unlocks(st: GameState) -> Array:
	var given: Array = []
	for id in st.data.node_order:
		var n := st.data.node(id)
		if str(n.get("kind", "")) != "goal_talk" or not st.has(str(n.get("done_when", "-"))):
			continue
		for u in n.get("unlocks", []):
			if st.give(str(u)) != "":
				given.append(u)
	return given


## «!» over the figure (spec 6): an important topic (mark: important) is on the menu and not heard yet.
static func has_important(st: GameState, dialog_id: String) -> bool:
	for t in topics(st, dialog_id):
		if str(t.get("mark", "")) == "important" and not heard(st, str(t["id"])):
			return true
	return false


## A scene without a menu (FELIX_OUT): plays its intro once, sets met.<DIALOG>.
static func is_scene(data: GameData, dialog_id: String) -> bool:
	return bool(dialog(data, dialog_id).get("scene", false))


# ------------------------------------------------------------ farewell and the forced meeting

static func farewell(data: GameData, dialog_id: String) -> Dictionary:
	return dialog(data, dialog_id).get("farewell", {})


## Farewell lines that hold now (GATEM-091 only if the gatehouse was not visited). An item with `cycle: [a, b, c]`
## says the next line of its circle each time (zone 3 DLG-JULB-001/B/C); the circle moves on in finish_farewell.
static func farewell_lines(st: GameState, dialog_id: String) -> Array:
	var out: Array = []
	var items: Array = farewell(st.data, dialog_id).get("lines", [])
	for i in items.size():
		var it: Dictionary = items[i]
		if not st.cond_ok(it.get("when")):
			continue
		if it.has("cycle"):
			var cyc: Array = it["cycle"]
			out.append(str(cyc[_farewell_turn(st, dialog_id, i, cyc.size())]))
		else:
			out.append(str(it["line"]))
	return out


static func _farewell_turn(st: GameState, dialog_id: String, item: int, n: int) -> int:
	return (int(st.line_cycle.get("farewell.%s.%d" % [dialog_id, item], -1)) + 1) % n


## The circles of the farewell said now move on (after farewell_lines was played).
static func _advance_farewell_cycles(st: GameState, dialog_id: String) -> void:
	var items: Array = farewell(st.data, dialog_id).get("lines", [])
	for i in items.size():
		var it: Dictionary = items[i]
		if it.has("cycle") and st.cond_ok(it.get("when")):
			st.line_cycle["farewell.%s.%d" % [dialog_id, i]] = _farewell_turn(st, dialog_id, i, (it["cycle"] as Array).size())


## The farewell sounded: its lines noted (G-00 closes, G-01 opens by DLG-INTRO-026), its event set, people
## recomputed (the dialog still covers the panorama). Returns on_end ({event, leave_anim, sound}).
static func finish_farewell(st: GameState, dialog_id: String) -> Dictionary:
	for ln in farewell_lines(st, dialog_id):
		if not st.has("line." + ln):
			st.note_line(ln)
	_advance_farewell_cycles(st, dialog_id)
	var on_end: Dictionary = farewell(st.data, dialog_id).get("on_end", {})
	if on_end.get("event") != null:
		st.set_flag("ev." + str(on_end["event"]))
	refresh(st)
	return on_end


## Has this dialog been closed by its farewell (its on_end event is set)?
static func farewell_done(st: GameState, dialog_id: String) -> bool:
	var ev: Variant = farewell(st.data, dialog_id).get("on_end", {}).get("event")
	return ev != null and st.has("ev." + str(ev))


## Walking from `from_vp` to `to_vp`: the dialog that opens by itself (Martha calls out), "" if none.
static func forced_dialog(st: GameState, from_vp: String, to_vp: String) -> String:
	for did in _root(st.data).get("dialogs", {}).keys():
		var forced: Dictionary = dialog(st.data, did).get("meeting", {}).get("forced", {})
		if forced.is_empty() or not (to_vp in forced.get("on_exit_to", [])) or farewell_done(st, did):
			continue
		for p in present(st, from_vp):
			if p["dialog"] == did and p["npc"] == str(forced.get("on_tap", p["npc"])):
				return did
	return ""


## At the slice-end door (spec 14.3 MARTHA.study, end_beat): Martha at the porch says the study topic herself if it
## was not asked. Returns its lines (and marks it heard) or [].
static func end_beat(st: GameState) -> Array:
	for did in _root(st.data).get("dialogs", {}).keys():
		var eb: Dictionary = dialog(st.data, did).get("end_beat", {})
		if eb.is_empty():
			continue
		var tid := str(eb.get("topic", ""))
		var here := false
		for nid in npc_ids(st.data):
			var pl_id := where(st, nid)
			if pl_id != "" and str(placement(st.data, nid, pl_id).get("dialog", "")) == did:
				here = true
		if not here or heard(st, tid):
			continue
		var t := topic(st, did, tid)
		if t.is_empty():
			continue
		var lines: Array = Array(t.get("lines", [])).duplicate()
		finish_topic(st, did, tid)
		return lines
	return []


## Speaker of a dialog line for the portraits.
static func speaker_of(data: GameData, line_id: String) -> String:
	return str(data.line(line_id).get("speaker_id", ""))
