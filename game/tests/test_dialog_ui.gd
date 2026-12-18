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


## Owner/director review r4: a transition mark and its label are never under a corner button (Карта, Сумка, Блокнот,
## the menu, the hint) — the mark steps aside the shortest way and stays on screen.
func test_marks_step_aside_from_corner_buttons() -> void:
	var p := _pano()
	var buttons := [Rect2(24, 8, 120, 120), Rect2(1456, 8, 120, 120), Rect2(24, 584, 220, 112), Rect2(1084, 584, 220, 112), Rect2(1320, 584, 256, 112)]
	p.avoid_rects = buttons
	var spots := [[-40.0, 22.0], [40.0, 22.0], [-38.0, -24.0], [20.0, -26.0], [33.0, -26.0], [0.0, 0.0]]
	for sp in spots:
		p.exits = [{"index": 0, "to": "VP-X", "yaw": sp[0], "pitch": sp[1], "label": "Сторожка"}]
		var raw := p.screen_pos(sp[0], sp[1])
		if not raw["visible"]:
			continue
		var m := p.mark_pos(p.exits[0])
		var b := p.mark_bounds(m["pos"], p.exits[0])
		eq(p.marks_under_buttons(), [], "mark at %s: clear of the buttons (bounds %s)" % [str(sp), str(b)])
		check(Rect2(Vector2.ZERO, p.size).grow(1.0).encloses(b) or Rect2(Vector2.ZERO, p.size).intersects(b), "mark at %s stays on screen" % str(sp))
		var under := false
		for r in buttons:
			if (r as Rect2).intersects(p.mark_bounds(raw["pos"], p.exits[0])):
				under = true
		if not under:
			check((m["pos"] as Vector2).is_equal_approx(raw["pos"]), "a free mark at %s is not moved" % str(sp))
	p.free()


## QA zone 7 paint r2 (3): two marks close together, both lifted over the bottom buttons to one height — the gallery's
## «В комнату Иды» and «Вниз, в холл» — never cover each other's label; the first stays where it was.
func test_marks_step_aside_from_each_other() -> void:
	var p := _pano()
	p.avoid_rects = [Rect2(24, 584, 220, 112), Rect2(1084, 584, 220, 112), Rect2(1320, 584, 256, 112)]
	for d in [6.0, 12.0, 18.0]:
		p.exits = [{"index": 0, "to": "VP-A", "yaw": 20.0, "pitch": -26.0, "label": "В комнату Иды"},
			{"index": 1, "to": "VP-B", "yaw": 20.0 + d, "pitch": -26.0, "label": "Вниз, в холл"}]
		var m0 := p.mark_pos(p.exits[0])
		var m1 := p.mark_pos(p.exits[1])
		var b0 := p.mark_bounds(m0["pos"], p.exits[0])
		var b1 := p.mark_bounds(m1["pos"], p.exits[1])
		check(not b0.intersects(b1), "marks %s° apart: the labels apart (%s / %s)" % [d, b0, b1])
		eq(p.marks_under_buttons(), [], "marks %s° apart: clear of the buttons" % d)
		var alone := {"index": 0, "to": "VP-A", "yaw": 20.0, "pitch": -26.0, "label": "В комнату Иды"}
		p.exits = [alone]
		check((p.mark_pos(alone)["pos"] as Vector2).is_equal_approx(m0["pos"]), "%s°: the first mark is not moved" % d)
	p.free()


# round 7: the difficulty emblems are drawn; the moon's crescent is a simple polygon (else «triangulation failed»)
func test_difficulty_moon_crescent_triangulates() -> void:
	for u in [0.5, 1.0, 2.0, 3.3]:
		var c := Vector2(30, 30)
		var poly: PackedVector2Array = DifficultyScreen.LevelEmblem.crescent(c + Vector2(-3, -5) * u, 15.0 * u, c + Vector2(3, -7) * u, 12.0 * u)
		check(poly.size() > 20, "crescent has points at scale %s" % u)
		check(not Geometry2D.triangulate_polygon(poly).is_empty(), "crescent triangulates at scale %s" % u)
		var area := 0.0
		for i in poly.size():
			area += poly[i].cross(poly[(i + 1) % poly.size()])
		area = absf(area) * 0.5
		var want: float = PI * 15.0 * 15.0 * u * u               # less than the full disc, more than a sliver
		check(area < want * 0.8 and area > want * 0.15, "crescent area %.0f of disc %.0f at scale %s" % [area, want, u])
	check(DifficultyScreen.LevelEmblem.crescent(Vector2.ZERO, 10, Vector2(40, 0), 5).is_empty(), "discs apart: no crescent")
