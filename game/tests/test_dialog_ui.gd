extends TestCase
## Owner notes on the zone 1 art v1 (brief 41): no interface marks over a talk or a window (п. 5), painted portraits
## with the vector draft as the only fallback (п. 4), the gate's signs as relief by level (п. 3).


func _pano() -> PanoramaView:
	var p := PanoramaView.new()
	p.size = Vector2(1600, 720)
	p.exits = [{"index": 0, "to": "VP-ALLEY-1", "yaw": 0.0, "pitch": -10.0, "label": "Аллея"}]
	p.badges = [{"kind": "keyhole", "yaw": 10.0, "pitch": 0.0, "size_deg": 6.0}]
	p.figures = [{"id": "NPC:MARTHA", "tex": null, "yaw": -10.0, "pitch": -4.0, "width_deg": 4.0, "height_deg": 12.0, "talk": true, "alpha": 1.0}]
	p.hotspots = [{"id": "HS-GATE-PILLARS", "yaw": 5.0, "pitch": 5.0, "size_deg": 20.0}]
	p.shimmer = true
	p.look_at_angles(0.0, 0.0)
	return p


func test_marks_drawn_when_the_view_is_free() -> void:
	var p := _pano()
	var kinds: Array = p.marks_on_screen().map(func(m: Dictionary) -> String: return m["kind"])
	for k in ["exit", "badge", "talk", "shimmer"]:
		check(kinds.has(k), "free view: %s mark on screen (%s)" % [k, str(kinds)])
	p.free()


func test_no_marks_while_a_dialog_or_window_is_open() -> void:
	var p := _pano()
	p.marks_hidden = true                    # a window / a scene / a talk is open (ExploreScreen)
	eq(p.marks_on_screen(), [], "marks hidden: nothing over the panorama")
	p.marks_hidden = false
	p.blur = 0.0025                          # the talk background: blurred
	eq(p.marks_on_screen(), [], "blurred for a talk: nothing over the panorama")
	check(not p.marks_allowed(), "no marks while blurred")
	p.blur = 0.0
	check(not p.marks_on_screen().is_empty(), "marks come back after the talk")
	p.free()


func test_portraits_are_paintings_or_the_vector_draft() -> void:
	var speakers: Dictionary = data.raw.get("speakers", {})
	check(speakers.size() >= 4, "speakers in the data")
	for id in speakers:
		var sp: Dictionary = speakers[id]
		var path := DialogueBox.portrait_path(id, "")
		check(path == "" or path.begins_with(DialogueBox.PORTRAITS_DIR), "%s: only a real painting (got %s)" % [id, path])
		check(not path.contains("placeholder"), "%s: the old flat placeholder is never shown" % id)
		eq(DialogueBox.has_portrait(id), sp.get("portrait") != null, "%s: has a portrait slot" % id)


func test_crescent_is_one_valid_polygon() -> void:
	for r in [8.0, 26.0, 58.0]:
		var pts := SignDraw.crescent(Vector2(100, 100), r * 0.62, Vector2(100 + r * 0.3, 100 - r * 0.12), r * 0.52)
		check(pts.size() >= 10, "crescent r %.0f: enough points" % r)
		check(not Geometry2D.triangulate_polygon(pts).is_empty(), "crescent r %.0f triangulates" % r)


func test_gate_signs_relief_by_level() -> void:
	# slice-01-spec 5.1: easy and normal — the medallions more noticeable by style (not size), hard — standard
	var want := {"easy": "prominent", "normal": "prominent", "hard": "standard"}
	for lvl in want:
		eq(str(data.value_path("PZ-GATE-01.medallions", lvl)), want[lvl], "%s medallions" % lvl)
	var pr := SignDraw.relief_style("prominent")
	var st := SignDraw.relief_style("standard")
	check((pr["face"] as Color).r > (st["face"] as Color).r and (pr["shadow"] as Color).r < (st["shadow"] as Color).r,
		"prominent: brighter face and deeper edge than standard")
	# light codes give the same colours as the shader on a known stone
	var stone := Color(0.5, 0.5, 0.5)
	var c := SignDraw.on_stone(SignDraw.light(1.0), stone)
	near(c.r, 0.5, 0.01, "factor 1: the stone unchanged")
