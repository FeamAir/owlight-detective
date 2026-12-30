extends TestCase
## Zone layout from the 3D blockout: viewpoint graph, transition marks, map, gaze carried between viewpoints.


func test_every_viewpoint_on_map_with_heading() -> void:
	for vp_id in data.ids("viewpoints"):
		# a viewpoint is on the map page of its location (zones 2–4: the floor plans f1, f2 and the garden sheet)
		var m: Dictionary = data.map_page_of(vp_id).get("viewpoints", {}).get(vp_id, {})
		check(not m.is_empty(), "%s on the zone map" % vp_id)
		if m.is_empty():
			continue
		check(float(m["u"]) > 0.0 and float(m["u"]) < 1.0 and float(m["v"]) > 0.0 and float(m["v"]) < 1.0, "%s inside the map image" % vp_id)
	check(data.texture_path("map", str(data.map_data().get("image", ""))) != "", "map image present")


func test_panoramas_are_rendered() -> void:
	for vp_id in data.ids("viewpoints"):
		var pan: String = data.viewpoint(vp_id).get("panorama", "")
		var p := data.texture_path("pano", pan)
		check(p.begins_with("res://assets/pano/"), "%s uses the rendered panorama, got '%s'" % [vp_id, p])


func test_exits_are_two_way_and_labelled() -> void:
	for vp_id in data.ids("viewpoints"):
		for ex in data.viewpoint(vp_id).get("exits", []):
			var back := _leads_to(ex["to"], vp_id)
			check(back, "%s → %s has a way back" % [vp_id, ex["to"]])
			check(ex.get("label_key") != null and data.ui(ex["label_key"], "ru") != "" and not data.ui(ex["label_key"], "ru").begins_with("["),
				"%s → %s labelled" % [vp_id, ex["to"]])
			check(float(ex["pitch"]) < 15.0 and float(ex["pitch"]) > -40.0, "%s → %s mark near the ground (uphill may be above the horizon) and reachable by tilt" % [vp_id, ex["to"]])


## A way from one viewpoint to another: a transition mark, a door zone that becomes a passage (states kind move: the
## terrace, the study door) or the zone 1 → house handoff at the front door (slice.handoff).
func _leads_to(from_vp: String, to_vp: String) -> bool:
	for ex in data.viewpoint(from_vp).get("exits", []):
		if ex["to"] == to_vp:
			return true
	for hid in data.viewpoint(from_vp).get("hotspots", []):
		var act: Dictionary = data.hotspot(hid).get("action", {})
		for stt in act.get("states", []):
			if stt.get("kind") == "move" and stt.get("to") == to_vp:
				return true
	var ho: Dictionary = data.slice().get("handoff", {})
	return not ho.is_empty() and ho.get("after", {}).get("to") == to_vp \
		and data.hotspot(str(ho.get("trigger", {}).get("tap", ""))).get("vp") == from_vp


func test_path_to_lake_between_fountain_and_pier() -> void:
	# v1.4 (spec 3.6, 14.9 п. 2): fountain → the fork VP-ALLEY-2 → path → pier; no direct fountain ↔ path
	var st := new_state("normal")
	var tos1: Array = Interactions.exits_of(st, "VP-ALLEY-1").map(func(e: Dictionary) -> String: return e["to"])
	check("VP-ALLEY-2" in tos1 and not ("VP-PATH-1" in tos1), "fountain leads to the fork, not straight to the path: %s" % str(tos1))
	var ex: Dictionary = Interactions.exits_of(st, "VP-ALLEY-2")[0]
	eq(ex["to"], "VP-PATH-1", "fork → path")
	var r := Interactions.use_exit(st, ex)
	eq(r["kind"], "move", "walks")
	check(r["lines"].has("DLG-ALLEY-011"), "first descent line on the way down (from the fork)")
	var tos: Array = Interactions.exits_of(st, "VP-PATH-1").map(func(e: Dictionary) -> String: return e["to"])
	check("VP-PIER-1" in tos and "VP-ALLEY-2" in tos and not ("VP-ALLEY-1" in tos), "path leads to the pier and up to the fork: %s" % str(tos))
	eq(data.viewpoint("VP-ALLEY-2").get("hotspots", []), ["HS-ALLEY-GRAVEL", "HS-ALLEY-RUTS"], "fork: prints and ruts")
	check(not ("HS-ALLEY-GRAVEL" in data.viewpoint("VP-ALLEY-1").get("hotspots", [])), "the gravel left the fountain point")
	check(data.viewpoint("VP-ALLEY-1").get("on_enter_once_when") == null, "DLG-ALLEY-010 moved to the fork")
	eq(data.ui("vp.VP-ALLEY-2", "ru"), "Развилка", "place name")


## v1.4: arriving at the fork from the path — first time face the drive; once after PIER-01 turn to the prints
## with DLG-ALLEY-010; never again after that.
func test_fork_entry_views() -> void:
	var st := new_state("normal")
	eq(Interactions.entry_view(st, "VP-PATH-1", "VP-ALLEY-2", true), {"yaw": 180.0, "pitch": 0.0}, "first time from the path: face the drive")
	eq(Interactions.entry_view(st, "VP-PATH-1", "VP-ALLEY-2", false), {}, "later: the gaze is carried")
	eq(Interactions.entry_view(st, "VP-ALLEY-1", "VP-ALLEY-2", true), {}, "from the fountain: entry_yaw 0")
	st.solve("PZ-PIER-01")
	var v := Interactions.entry_view(st, "VP-PATH-1", "VP-ALLEY-2", false)
	eq([v.get("yaw"), v.get("pitch"), v.get("line")], [0.0, -25.0, "DLG-ALLEY-010"], "after the pier: turn to the prints, once")
	eq(Interactions.entry_view(st, "VP-PATH-1", "VP-ALLEY-2", false), {}, "only once")
	var res := Interactions.tap_hotspot(st, "HS-ALLEY-RUTS")
	check(res["lines"].has("DLG-ALLEY-013"), "ruts: Martha's car line")


## Mark direction from the data = direction to the target on the map (no hand-placed angles drift).
func test_marks_point_towards_targets_on_map() -> void:
	var md := data.map_data()
	for vp_id in data.ids("viewpoints"):
		var a := data.map_vp(vp_id)
		if a.is_empty() or data.viewpoint(vp_id).get("location") == "":
			continue
		for ex in data.viewpoint(vp_id).get("exits", []):
			if vp_id == "VP-GATE-2" or ex["to"] == "VP-GATE-2" or ex.get("bend", false):
				continue          # door of the gatehouse / house doors marked bend: the target is round a corner
			var b := data.map_vp(ex["to"])
			var dx := (float(b["u"]) - float(a["u"])) * float(md["size_px"][0])
			var dy := (float(b["v"]) - float(a["v"])) * float(md["size_px"][1])
			var world := rad_to_deg(atan2(dx, -dy))
			var yaw := PanoMath.wrap_yaw(world - float(a["heading"]))
			check(absf(PanoMath.yaw_delta(yaw, float(ex["yaw"]))) < 30.0,
				"%s → %s: mark yaw %.0f, target on the map at %.0f" % [vp_id, ex["to"], float(ex["yaw"]), yaw])


func test_gaze_is_carried_between_viewpoints() -> void:
	near(data.carry_yaw(0.0, "VP-GATE-1", "VP-ALLEY-1"), 0.0, 0.01, "same heading → same yaw")
	var h_alley := float(data.map_vp("VP-ALLEY-1")["heading"])
	var h_path := float(data.map_vp("VP-PATH-1")["heading"])
	near(data.carry_yaw(270.0, "VP-ALLEY-1", "VP-PATH-1"), PanoMath.wrap_yaw(270.0 + h_alley - h_path), 0.01, "west stays west")
	near(data.carry_yaw(data.carry_yaw(123.0, "VP-PIER-1", "VP-GATE-2"), "VP-GATE-2", "VP-PIER-1"), 123.0, 0.01, "round trip")


func test_wallclock_overlay_only_on_hard() -> void:
	var ov: Dictionary = {}
	for o in data.viewpoint("VP-GATE-2").get("overlays", []):
		if o["id"] == "wallclock":
			ov = o
	check(not ov.is_empty(), "wall clock overlay exists")
	check(not new_state("normal").cond_ok(ov.get("only_if")), "hidden on normal")
	check(new_state("hard").cond_ok(ov.get("only_if")), "shown on hard")
	var hs: Dictionary = data.hotspot("HS-GATE-WALLCLOCK")["pos"]
	check(PanoMath.angular_distance(hs["yaw"], hs["pitch"], ov["yaw"], ov["pitch"]) < 1.0, "drawn where the hotspot is")


## Playtest 29.11 (п. 9, 20 — blocker): the front door could not be tapped from the fountain on any level, every
## tap went to the fountain. For every viewpoint and level, every active zone and every mark (transition or a
## zone's mark) must have a ≥ 48 dp spot (96 units on the 1600×720 base) where a tap picks exactly it.
func test_every_target_has_a_48dp_spot_where_it_wins() -> void:
	var pv := PanoramaView.new()
	pv.size = Vector2(1600, 720)
	for lvl in GameData.LEVELS:
		for solved in [[], ["PZ-GATE-01", "PZ-GATE-03", "PZ-PIER-01", "PZ-ALLEY-01", "PZ-GATE-02"]]:
			var st := new_state(lvl)
			for pz in solved:
				st.solve(pz)
			for vp_id in data.ids("viewpoints"):
				var tg := Interactions.pano_targets(st, vp_id)
				pv.set_projection(data.viewpoint(vp_id).get("projection", {}))   # decision 52: as in the game
				# v1.4: all the figures that can stand here, as zones of priority 0 (spec 14.8 п. 2)
				pv.hotspots = tg["hotspots"] + _figures(vp_id)
				pv.exits = tg["exits"]
				for h in tg["hotspots"]:
					check(_wins_somewhere(pv, h["yaw"], h["pitch"], "hotspot", h["id"], -1),
						"%s %s: zone %s has a 48 dp spot where it wins" % [lvl, vp_id, h["id"]])
				for e in tg["exits"]:
					var hs: String = e.get("hotspot", "")
					check(_wins_somewhere(pv, e["yaw"], e["pitch"], "hotspot" if hs != "" else "exit", hs, -1 if hs != "" else int(e["index"])),
						"%s %s: mark to %s has a 48 dp spot where it wins" % [lvl, vp_id, e["to"]])
	pv.free()


## Figure sprites of a viewpoint (people_sprites.yaml) as tap zones of priority 0 (an ellipse ~ the sprite).
func _figures(vp_id: String) -> Array:
	var out: Array = []
	for s in data.raw.get("people_sprites", []):
		if s["vp"] == vp_id and str(s["figure"]) != "car":
			out.append({"id": "FIG:" + str(s["id"]), "yaw": float(s["yaw"]), "pitch": float(s["pitch"]),
				"size_deg": float(s["width_deg"]), "priority": 0.0,
				"hit": {"left": float(s["width_deg"]) * 0.5, "right": float(s["width_deg"]) * 0.5,
					"up": float(s["height_deg"]) * 0.5, "down": float(s["height_deg"]) * 0.5}})
	return out


## Figures never take a door, a transition mark or a puzzle zone (priority 0): where they overlap, the zone wins.
func test_figures_never_win_over_zones() -> void:
	var pv := PanoramaView.new()
	pv.size = Vector2(1600, 720)
	var st := new_state("normal")
	check(not data.raw.get("people_sprites", []).is_empty(), "figure sprites rendered")
	for vp_id in data.ids("viewpoints"):
		var tg := Interactions.pano_targets(st, vp_id)
		var figs := _figures(vp_id)
		pv.set_projection(data.viewpoint(vp_id).get("projection", {}))
		pv.hotspots = tg["hotspots"] + figs
		pv.exits = tg["exits"]
		for f in figs:
			for h in tg["hotspots"]:
				pv.look_at_angles(h["yaw"], h["pitch"])
				var pk := pv.pick(pv.screen_pos(h["yaw"], h["pitch"])["pos"])
				check(pk["id"] != f["id"], "%s: figure %s does not take the centre of %s" % [vp_id, f["id"], h["id"]])
	pv.free()


## Decision 52 (per-viewpoint projection): on every viewpoint, in both modes (the street's level camera with the
## pitch as a shift, the house's turned camera) and at pitch 0 and +20, a tap on the screen point of a zone's centre
## is read back as that direction, and picks the same target as at pitch 0 in the turned camera — the zone where it
## is the zone's own centre. The marks and zones drawn are where a tap finds them, whatever the projection.
func test_tap_on_zone_centre_hits_it_in_both_modes() -> void:
	var pv := PanoramaView.new()
	pv.size = Vector2(1600, 720)
	var st := new_state("normal")
	var modes := [{}, {"pannini": 0.6, "squeeze": 0.2, "pitch": "shift"}]
	for vp_id in data.ids("viewpoints"):
		var tg := Interactions.pano_targets(st, vp_id)
		pv.hotspots = tg["hotspots"]
		pv.exits = tg["exits"]
		for h in tg["hotspots"]:
			pv.set_projection({})
			pv.look_at_angles(h["yaw"], 0.0)
			var own: Dictionary = pv.pick(pv.screen_pos(h["yaw"], h["pitch"])["pos"])
			for m in modes:
				pv.set_projection(m)
				for cam_p in [0.0, 20.0]:
					pv.look_at_angles(h["yaw"], cam_p)
					var sp := pv.screen_pos(h["yaw"], h["pitch"])
					if not sp["visible"] or not Rect2(Vector2.ZERO, pv.size).has_point(sp["pos"]):
						continue
					var pk := pv.pick(sp["pos"])
					var w := "%s %s %s pitch %s" % [vp_id, h["id"], "street" if not m.is_empty() else "turn", cam_p]
					near(PanoMath.angular_distance(pk["yaw"], pk["pitch"], h["yaw"], h["pitch"]), 0.0, 0.05, w + ": the tap reads back the centre")
					eq([pk["type"], pk["id"]], [own["type"], own["id"]], w + ": the same target as in the default view")
	pv.free()


## Decision 52: in the street mode a drag keeps the picture under the finger at any pitch (no jerk, no slip).
## The view starts to move once the finger leaves the tap slop (TAP_SLOP): from that point on the picture that was
## under the finger stays under it.
func test_street_drag_keeps_the_picture_under_the_finger() -> void:
	var pv := PanoramaView.new()
	pv.size = Vector2(1600, 720)
	pv.set_projection({"pannini": 0.6, "squeeze": 0.2, "pitch": "shift"})
	for start_p in [0.0, 20.0, -20.0]:
		for dir in [1.0, -1.0]:
			pv.look_at_angles(30.0, start_p)
			var a := Vector2(800, 360)
			var press := InputEventScreenTouch.new()
			press.pressed = true
			press.position = a
			pv._gui_input(press)
			var pos := a
			var grip := Vector3.ZERO          # the world direction under the finger when the view starts to follow
			for k in 8:
				var nxt := pos + Vector2(0, 12.0 * dir)
				if grip == Vector3.ZERO and nxt.distance_to(a) > PanoramaView.TAP_SLOP:
					grip = _dir_at(pv, pos)
				var drag := InputEventScreenDrag.new()
				drag.position = nxt
				pv._gui_input(drag)
				pos = nxt
			var under := _dir_at(pv, pos)
			near(rad_to_deg(under.angle_to(grip)), 0.0, 0.05,
				"street, pitch %s, drag %s: the picture stays under the finger (now pitch %.1f)" % [start_p, dir, pv.pitch])
			var release := InputEventScreenTouch.new()
			release.pressed = false
			release.position = pos
			pv._gui_input(release)
	pv.free()


func _dir_at(pv: PanoramaView, pos: Vector2) -> Vector3:
	var pj := pv.projection()
	var m := pv.projection_mode()
	return PanoMath.screen_to_dir(pos, pv.size, pv.yaw, pv.pitch, pj.x, pj.y, float(m["s"]), bool(m["shift"]))


## Is there a disc of 48 dp (radius 48 units) on screen, with the camera on the target, where every tap picks it?
func _wins_somewhere(pv: PanoramaView, y: float, p: float, type: String, id: String, index: int) -> bool:
	pv.look_at_angles(y, p)
	var sp: Dictionary = pv.screen_pos(y, p)
	if not sp["visible"]:
		return false
	var c0: Vector2 = sp["pos"]
	var cands: Array = []
	for dx in range(-192, 193, 16):
		for dy in range(-192, 193, 16):
			cands.append(Vector2(dx, dy))
	cands.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.length() < b.length())
	var samples: Array = [Vector2.ZERO]
	for k in 16:
		samples.append(Vector2.from_angle(TAU * k / 16.0) * 47.0)
	for k in 8:
		samples.append(Vector2.from_angle(TAU * k / 8.0 + 0.3) * 24.0)
	for off in cands:
		var c: Vector2 = c0 + off
		if c.x < 48 or c.y < 48 or c.x > pv.size.x - 48 or c.y > pv.size.y - 48:
			continue
		var ok := true
		for s in samples:
			var pk := pv.pick(c + s)
			if pk["type"] != type or (type == "hotspot" and pk["id"] != id) or (type == "exit" and pk["index"] != index):
				ok = false
				break
		if ok:
			return true
	return false


func test_front_door_wins_over_the_fountain_behind_it() -> void:
	# the door (портик) sits behind the owl on the fountain: above the bowls the house is the door, the bowls
	# stay the fountain; the «К дому» mark next to the fountain opens the door as well
	var pv := PanoramaView.new()
	pv.size = Vector2(1600, 720)
	for lvl in GameData.LEVELS:
		var st := new_state(lvl)
		var tg := Interactions.pano_targets(st, "VP-ALLEY-1")
		pv.hotspots = tg["hotspots"]
		pv.exits = tg["exits"]
		pv.look_at_angles(0.0, 3.0)
		for yp in [Vector2(0, 1.2), Vector2(-5, 4), Vector2(5, 4), Vector2(0, 8), Vector2(-6, 0)]:
			var pk := pv.pick(pv.screen_pos(yp.x, yp.y)["pos"])
			eq(pk["id"], "HS-ALLEY-FRONTDOOR", "%s: house at %s → door" % [lvl, str(yp)])
		for yp in [Vector2(0, -10), Vector2(-12, -6), Vector2(12, -9), Vector2(0, -20)]:
			var pk2 := pv.pick(pv.screen_pos(yp.x, yp.y)["pos"])
			eq(pk2["id"], "HS-ALLEY-FOUNTAIN", "%s: bowls at %s → fountain" % [lvl, str(yp)])
		var mark: Dictionary = {}
		for e in tg["exits"]:
			if e.get("hotspot", "") == "HS-ALLEY-FRONTDOOR":
				mark = e
		check(not mark.is_empty() and mark["label_key"] == "mark.to_house", "%s: «К дому» mark at the fountain" % lvl)
		if not mark.is_empty():
			check(mark["locked"], "%s: without the key the mark shows a lock" % lvl)
			var sp: Dictionary = pv.screen_pos(mark["yaw"], mark["pitch"])
			eq(pv.pick(sp["pos"] + Vector2(0, 40))["id"], "HS-ALLEY-FRONTDOOR", "%s: the label of the mark opens the door" % lvl)
		st.give("IT-STUDY-KEY")
		check(not Interactions.pano_targets(st, "VP-ALLEY-1")["exits"].filter(func(e: Dictionary) -> bool: return e.get("hotspot", "") != "")[0]["locked"],
			"%s: with the key the mark is open" % lvl)
	pv.free()


## Playtest 29.11 (п. 8): the rain barrel opened an empty screen. Every close-up of the slice (zones and notebook
## snapshots) shows a real picture of the object — rendered from the 3D blockout — not a flat placeholder.
func test_no_closeup_is_an_empty_screen() -> void:
	var assets := {}
	for hid in data.ids("hotspots"):
		var act: Dictionary = data.hotspot(hid).get("action", {})
		if act.get("kind") == "closeup":
			check(act.has("asset"), "%s: a close-up names its picture (else the generic one)" % hid)
		if act.has("asset"):
			assets[str(act["asset"])] = hid
	for sid in data.ids("snapshots"):
		var a := str(data.snapshot(sid).get("asset", ""))
		if a.begins_with("cu_"):
			assets[a] = sid
	check(assets.size() >= 7, "close-ups found: %s" % str(assets.keys()))
	for a in assets:
		var p := data.texture_path("cu", a)
		check(p.begins_with("res://assets/cu/"), "%s (%s): rendered close-up, got '%s'" % [a, assets[a], p])
		if p == "":
			continue
		var tex: Texture2D = load(p)
		var img: Image = tex.get_image() if tex else null
		check(img != null and not img.is_empty(), "%s: picture loads" % a)
		if img == null or img.is_empty():
			continue
		if img.is_compressed():
			img.decompress()
		# not a flat screen: the luminance varies across the picture
		var lum: Array = []
		for i in 12:
			for j in 8:
				var c := img.get_pixel(int(img.get_width() * (i + 0.5) / 12.0), int(img.get_height() * (j + 0.5) / 8.0))
				lum.append(c.get_luminance())
		var mean: float = lum.reduce(func(s: float, v: float) -> float: return s + v, 0.0) / lum.size()
		var sd := sqrt(lum.reduce(func(s: float, v: float) -> float: return s + (v - mean) * (v - mean), 0.0) / lum.size())
		check(sd > 0.06, "%s: the picture is not an empty screen (luminance sd %.3f)" % [a, sd])


## Playtest 29.11 (п. 7): variants of a line for repeated taps — line first, then `lines` in turn, never the same
## line twice in a row; the turn is kept in the save.
func test_repeated_taps_cycle_line_variants() -> void:
	var st := new_state("normal")
	var spec := {"line": "DLG-A", "lines": ["DLG-B", "DLG-C"]}
	var got: Array = []
	for i in 7:
		got.append(Interactions.cycle_line(st, "HS-X", spec))
	eq(got, ["DLG-A", "DLG-B", "DLG-C", "DLG-A", "DLG-B", "DLG-C", "DLG-A"], "line, then the variants in turn")
	for i in range(1, got.size()):
		check(got[i] != got[i - 1], "no repeat in a row at %d" % i)
	eq(Interactions.cycle_line(st, "HS-Y", {"line": "DLG-A"}), "DLG-A", "one line: always it")
	eq(Interactions.cycle_line(st, "HS-Y", {"line": "DLG-A"}), "DLG-A", "one line: again")
	eq(Interactions.cycle_line(st, "HS-Z", {"lines": ["DLG-B", "DLG-C"]}), "DLG-B", "only variants: the first")
	var st2 := GameState.new(data, "normal")
	eq(st2.from_dict(JSON.parse_string(JSON.stringify(st.to_dict()))), "", "save loads")
	eq(Interactions.cycle_line(st2, "HS-X", spec), "DLG-B", "the turn survives save/load")
	# the real locked terrace door: one line per tap, three phrases in turn (v1.4, круглый стол п. 11)
	var r1 := Interactions.tap_hotspot(st, "HS-ALLEY-TERRACE")
	var r2 := Interactions.tap_hotspot(st, "HS-ALLEY-TERRACE")
	eq(r1["lines"].size(), 1, "terrace: one line")
	eq(r1["lines"], ["DLG-ALLEY-012"], "terrace: the base line first")
	eq(r2["lines"], ["DLG-ALLEY-012B"], "terrace: then variant B")
	eq(r1["hotspot"], "HS-ALLEY-TERRACE", "result names its zone (subtitle source)")


## Locked doors (круглый стол п. 11): terrace, front door before the key, tower, shed, wicket — 3 phrases each,
## in turn, never the same twice in a row; the front door without the key also gives the study question (14.9 п. 3).
func test_locked_doors_cycle_three_phrases() -> void:
	var st := new_state("normal")
	var doors := {"HS-ALLEY-TERRACE": "DLG-ALLEY-012", "HS-ALLEY-FRONTDOOR": "DLG-ALLEY-005",
		"HS-ALLEY-TOWERDOOR": "DLG-ALLEY-004", "HS-PIER-SHED": "DLG-PIER-002", "HS-ALLEY-GARDENGATE": "DLG-ALLEY-008"}
	for hs in doors:
		var got: Array = []
		for i in 6:
			var r := Interactions.tap_hotspot(st, hs)
			eq(r["kind"], "locked", "%s: locked" % hs)
			got.append(r["lines"][0] if r["lines"].size() > 0 else "")
		var base: String = doors[hs]
		eq(got, [base, base + "B", base + "C", base, base + "B", base + "C"], "%s: three phrases in turn" % hs)
		for ln in got:
			check(data.has_line(ln), "%s: line %s exists" % [hs, ln])
	check(st.questions.has("Q-STUDY"), "front door without the key: Q-STUDY")


## Zone 2 (programmer A stubs): the house is walkable — the study door opens with the key from the gatehouse (zone or
## transition mark), the terrace door opens from inside on the first tap and is then a passage both ways.
## Zone 2 (slice-02-spec 1.2 п. 8, 3.5 — programmer B): the first touch of the study door with the key — DLG-CORR-003,
## the key is used up, EV-STUDY-OPEN, Felix comes out (FELIX_OUT), then Clara walks in; afterwards a plain passage.
func test_house_study_door_and_terrace() -> void:
	var st := new_state("normal")
	var r := Interactions.tap_hotspot(st, "HS-CORR-STUDYDOOR")
	eq(r["kind"], "locked", "no key: locked")
	var ex: Dictionary = {}
	for e in Interactions.exits_of(st, "VP-CORR-1"):
		if e["to"] == "VP-STUDY-1":
			ex = e
	check(not ex.is_empty() and ex["locked"], "study mark locked without the key")
	st.vp = "VP-CORR-1"
	var r1 := Interactions.use_exit(st, ex)
	eq(r1["kind"], "locked", "mark without the key: locked")
	st.give("IT-STUDY-KEY")
	r = Interactions.tap_hotspot(st, "HS-CORR-STUDYDOOR")
	eq([r["kind"], r["to"], r["dialog"]], ["door_open", "VP-STUDY-1", "FELIX_OUT"], "key: the door opens, Felix comes out")
	check(r["lines"].has("DLG-CORR-003"), "DLG-CORR-003 (the study key)")
	check(st.gate_open("GT-P18") and st.has("ev.EV-STUDY-OPEN"), "П18 open, EV-STUDY-OPEN")
	check(not st.inventory.has("IT-STUDY-KEY"), "the key is used up")
	eq([Interactions.tap_hotspot(st, "HS-CORR-STUDYDOOR")["kind"], Interactions.tap_hotspot(st, "HS-CORR-STUDYDOOR")["to"]],
		["move", "VP-STUDY-1"], "afterwards: a passage")
	var st2 := new_state("normal")
	st2.give("IT-STUDY-KEY")
	st2.vp = "VP-CORR-1"
	var r2 := Interactions.use_exit(st2, ex)
	eq([r2["kind"], r2["to"]], ["door_open", "VP-STUDY-1"], "the mark opens with the key too")
	check(st2.gate_open("GT-P18") and not st2.inventory.has("IT-STUDY-KEY"), "gate open, the key used up (consumed_by)")
	# terrace (director 11.12): ONE tap — DLG-STUDY-016, the door opens and Clara is out on the drive; then a passage;
	# from the drive into the alcove arch (v2.1-B.2)
	var t1 := Interactions.tap_hotspot(st, "HS-STUDY-TERRACE")
	eq([t1["kind"], t1["to"], t1["lines"]], ["door_open", "VP-ALLEY-1", ["DLG-STUDY-016"]],
		"one tap: DLG-STUDY-016, the door opens and leads out")
	check(st.gate_open("GT-P19"), "П19 opened from inside")
	for ln in t1["lines"]:
		st.set_flag("line." + str(ln))
	var t2 := Interactions.tap_hotspot(st, "HS-STUDY-TERRACE")
	eq([t2["kind"], t2["to"]], ["move", "VP-ALLEY-1"], "then: out to the drive")
	var t3 := Interactions.tap_hotspot(st, "HS-ALLEY-TERRACE")
	eq([t3["kind"], t3["to"]], ["move", "VP-STUDY-2"], "from the drive: into the alcove arch (spec v2.1-B.2, director 06.12)")
	var t4 := Interactions.tap_hotspot(new_state("normal"), "HS-ALLEY-TERRACE")
	eq(t4["kind"], "locked", "closed from outside before that")


## Zone 2: every house viewpoint is on the grounds map and on the floor plan page (floorplan_f1.json).
func test_house_on_the_floor_plan() -> void:
	var fp: Dictionary = data.raw.get("map", {}).get("pages", {}).get("f1", {})
	check(not fp.is_empty(), "floor plan page f1 in the data")
	for vp_id in ["VP-HALL-1", "VP-CORR-1", "VP-LIV-1", "VP-DIN-1", "VP-KIT-1", "VP-STUDY-1", "VP-STUDY-2"]:
		check(data.ids("viewpoints").has(vp_id), "%s exists" % vp_id)
		check(fp.get("viewpoints", {}).has(vp_id), "%s on the floor plan" % vp_id)
	check(data.texture_path("map", str(fp.get("image", ""))) != "", "floor plan image present")


func _wallclock_overlay() -> Dictionary:
	for ov in data.viewpoint("VP-GATE-2").get("overlays", []):
		if ov.get("kind") == "wallclock":
			return ov
	return {}


## Блокер zone1-gate-r8 Б3: the ходики on hard show the decoy time of the active values (spec 1670: 10:35 test,
## 11:05 release), not a time drawn into the code.
func test_wallclock_hands_show_values_time() -> void:
	var ov := _wallclock_overlay()
	check(not ov.is_empty(), "VP-GATE-2 has the wallclock overlay")
	var keep := data.values_profile
	for prof in [["test", "10:35", 317.5, 210.0], ["release", "11:05", 332.5, 30.0]]:
		data.values_profile = prof[0]
		var t := PanoramaView.wallclock_time(data, ov, "hard")
		eq(t, str(data.values("PZ-GATE-03", "hard")["decoys"]["wall_clock"]), "%s: time from values" % prof[0])
		eq(t, prof[1], "%s: wall clock time" % prof[0])
		var a := PanoramaView.wallclock_hands(t)
		near(rad_to_deg(a.x), prof[2], 0.01, "%s %s hour hand" % [prof[0], t])
		near(rad_to_deg(a.y), prof[3], 0.01, "%s %s minute hand" % [prof[0], t])
	data.values_profile = keep
	# the hands follow the time: 3:00 — hour at 90°, minute at 12
	near(rad_to_deg(PanoramaView.wallclock_hands("03:00").x), 90.0, 0.01, "03:00 hour hand")
	near(rad_to_deg(PanoramaView.wallclock_hands("03:00").y), 0.0, 0.01, "03:00 minute hand")
	near(rad_to_deg(PanoramaView.wallclock_hands("12:45").x), 22.5, 0.01, "12:45 hour hand")
	near(rad_to_deg(PanoramaView.wallclock_hands("12:45").y), 270.0, 0.01, "12:45 minute hand")


# ---------------------------------------------------------------- item cards (owner 10.12, world/item_cards.yaml)

## Every tap that shows a card has its picture (cut from the panorama or its own; never the placeholder) or is a live
## card of a thing the engine draws; taps with a screen of their own, doors and the bag's things have none.
func test_item_cards_have_pictures() -> void:
	var n := 0
	for hid in data.ids("hotspots"):
		var card := data.item_card(hid)
		var kind := str(data.hotspot(hid).get("action", {}).get("kind", ""))
		if card.is_empty():
			continue                    # not a card kind, or skipped in item_cards.yaml (data_build checks that list)
		n += 1
		check(kind == "line", "%s: a card only for a line tap, got %s" % [hid, kind])
		var view: Dictionary = card.get("view", {})
		check(float(view.get("tan_w", 0.0)) > 0.0 and float(view.get("tan_h", 0.0)) > 0.0, "%s: card view" % hid)
		if bool(card.get("live", false)):
			var drawn := false
			for ov in data.viewpoint(str(data.hotspot(hid)["vp"])).get("overlays", []):
				drawn = drawn or absf(PanoMath.yaw_delta(float(ov["yaw"]), float(view["yaw"]))) < 5.0
			var pls: Dictionary = data.raw.get("patch_layers", {})
			for pid in pls:                  # zone 5: or a patch layer of that viewpoint (the poker by the orangery door)
				for sh in pls[pid].get("shown_in", []):
					drawn = drawn or (str(sh.get("vp", "")) == str(data.hotspot(hid)["vp"])
						and absf(PanoMath.yaw_delta(float(sh["yaw"]), float(view["yaw"]))) < 5.0)
			check(drawn, "%s: a live card looks at a thing the engine draws there (viewpoint overlay or patch layer)" % hid)
			continue
		var p := data.texture_path("cu", str(card.get("asset", "")))
		check(p.begins_with("res://assets/cu/") and not p.begins_with("res://assets/placeholder/"), "%s: card picture %s" % [hid, p])
		var tex := data.texture("cu", str(card.get("asset", "")))
		check(tex != null and tex.get_width() >= 480 and tex.get_height() >= 480, "%s: card picture loads, ≥ 480 px" % hid)
	for hid in ["HS-LIV-POKER", "HS-LIV-MIRROR", "HS-ALLEY-BARREL", "HS-ALLEY-TOWERDOOR", "HS-GATE-WEATHERLOG"]:
		check(data.item_card(hid).is_empty(), "%s: no card (take / close-up / door / document)" % hid)
	check(n >= 10, "zones 1–2 have their cards (%d)" % n)


## Director 11.12 (owner: «раньше нажималась»): the terrace door is the same door from both study viewpoints —
## VP-STUDY-1 has it (the twin on the scene's anchor HS-STUDY-TERRACE), one tap opens П19 and leads out, and a door
## mark stands in front of it on both points, before and after it is opened.
func test_terrace_door_from_both_study_points() -> void:
	for vp in ["VP-STUDY-1", "VP-STUDY-2"]:
		var st := new_state("normal")
		st.give("GT-P18")
		st.vp = vp
		var hid := ""
		for h in data.viewpoint(vp).get("hotspots", []):
			if str(h).begins_with("HS-STUDY-TERRACE"):
				hid = str(h)
		check(hid != "", "%s: a terrace door zone" % vp)
		var tg := Interactions.pano_targets(st, vp)
		var zone: Array = tg["hotspots"].filter(func(t: Dictionary) -> bool: return t["id"] == hid)
		check(zone.size() == 1, "%s: the zone is active" % vp)
		var mark: Array = tg["exits"].filter(func(e: Dictionary) -> bool: return str(e.get("hotspot", "")) == hid)
		check(mark.size() == 1 and mark[0]["icon"] == "door", "%s: a door mark before it is opened" % vp)
		if mark.size() == 1 and zone.size() == 1:
			check(absf(float(mark[0]["pitch"]) - (float(zone[0]["pitch"]) - 20.0)) < 0.01, "%s: the mark in front of the door (dpitch −20)" % vp)
		var r := Interactions.tap_hotspot(st, hid)
		eq([r["kind"], r["to"], r["lines"]], ["door_open", "VP-ALLEY-1", ["DLG-STUDY-016"]], "%s: one tap opens and leads out" % vp)
		check(st.gate_open("GT-P19"), "%s: П19 open" % vp)
		var tg2 := Interactions.pano_targets(st, vp)
		check(tg2["exits"].any(func(e: Dictionary) -> bool: return str(e.get("hotspot", "")) == hid), "%s: the mark stays after" % vp)
		var r2 := Interactions.tap_hotspot(st, hid)
		eq([r2["kind"], r2["to"]], ["move", "VP-ALLEY-1"], "%s: then a passage" % vp)
	var tw := data.hotspot("HS-STUDY-TERRACE-1")
	check(str(tw.get("anchor", "")) == "HS-STUDY-TERRACE", "the twin names the scene's anchor")
	eq([float(tw["pos"]["yaw"]), float(tw["pos"]["pitch"])], [132.6, -6.2], "the twin sits on the VP-STUDY-1 door anchor")


## QA zone 8 r1 В-5: on the phone (map panel ≈ 940 × 600 at 1600 × 720) every place label of every sheet is
## readable — inside the map control, clear of the other labels, the other markers and the compass — with every
## place visited and each in turn «you are here», in RU and EN.
func test_map_labels_do_not_overlap() -> void:
	var view := Vector2(940, 600)
	var font := ThemeDB.fallback_font
	var md := data.map_data()
	var pages: Array = [md]
	for k in md.get("pages", {}):
		pages.append(md["pages"][k])
	for pg: Dictionary in pages:
		# every point of the sheet as the map draws it (QA zone 8 r2 В-r2-1: the grounds sheet lists the house and the
		# garden points too — the house is one place there, the garden is on its own sheet: MapView.place_of)
		var vps := {}
		for id in pg.get("viewpoints", {}):
			var pl := MapView.place_of(data, pg, str(id))
			if pl != "":
				vps[pl] = pg["viewpoints"][pl]
		if vps.is_empty():
			continue
		var ts := Vector2(float(pg["size_px"][0]), float(pg["size_px"][1]))
		var k := minf(view.x / ts.x, view.y / ts.y)
		var r := Rect2((view - ts * k) * 0.5, ts * k)
		var bounds := Rect2(Vector2.ZERO, view).grow(-4.0)
		for lang in ["ru", "en"]:
			for cur in vps:
				var taken: Array = [MapView.compass_rect(r, view)]
				var markers := {}
				var items: Array = []
				for id in vps:
					var p := r.position + Vector2(float(vps[id]["u"]), float(vps[id]["v"])) * r.size
					markers[id] = Rect2(p - Vector2(MapView.MARKER_R, MapView.MARKER_R), Vector2(MapView.MARKER_R, MapView.MARKER_R) * 2.0)
					taken.append(markers[id])
					var text := data.ui(MapView.place_key(data, pg, str(id)), lang)
					if id == cur:
						text += " · " + data.ui("map.you_are_here", lang)
					items.append({"id": id, "p": p, "text": text, "rank": 0 if id == cur else 1})
				var out := MapView.layout_labels(items, bounds, taken, font)
				var where := "%s, %s, here %s" % [str(pg.get("page", "grounds")), lang, cur]
				for i in out.size():
					var a: Rect2 = out[i]["rect"]
					check(bounds.encloses(a), "%s: label %s inside the map" % [where, out[i]["id"]])
					check(not a.intersects(MapView.compass_rect(r, view)), "%s: label %s clear of the compass" % [where, out[i]["id"]])
					for id in markers:
						if id != out[i]["id"]:
							check(not a.intersects(markers[id]), "%s: label %s clear of marker %s" % [where, out[i]["id"], id])
					for j in range(i + 1, out.size()):
						check(not a.intersects(out[j]["rect"]), "%s: labels %s and %s apart" % [where, out[i]["id"], out[j]["id"]])
	var gr := {}
	for id in md.get("viewpoints", {}):
		gr[MapView.place_of(data, md, str(id))] = true
	check(gr.has("VP-HALL-1") and not gr.has("VP-GARD-1") and not gr.has("VP-LIV-1") and not gr.has("VP-MUS-1") and not gr.has("VP-GAL-1")
		and not gr.has("VP-MAZE-C") and gr.has("VP-ALLEY-1"), "grounds sheet: the house is one place, the garden is on its own sheet (В-r2-1)")
	eq(MapView.place_key(data, md, "VP-HALL-1"), "map.house", "grounds sheet: the house's label")
	eq(MapView.place_of(data, data.map_page_of("VP-LIV-1"), "VP-LIV-1"), "VP-LIV-1", "floor sheet: rooms stay rooms")
	# slice-13-spec v0.5 4.3: the tower's top is one icon; its label is the last tower point — the observatory after zone 13 starts
	var tp := data.map_page_of("VP-OBS-1")
	eq(data.map_page_of("VP-MECH-1").get("page", "grounds"), tp.get("page", "grounds"), "the mechanism room and the observatory on one sheet")
	var st := GameState.new(data)
	eq([MapView.place_of(data, tp, "VP-MECH-1", st), MapView.place_of(data, tp, "VP-OBS-1", st)], ["VP-MECH-1", "VP-MECH-1"], "tower: one icon (zone 12)")
	eq(MapView.place_key(data, tp, "VP-OBS-1", st), "room.mech", "tower label before zone 13: the mechanism room")
	st.set_flag("ev.EV-ZONE13-ENTER")
	eq([MapView.place_of(data, tp, "VP-MECH-1", st), MapView.place_of(data, tp, "VP-OBS-1", st)], ["VP-OBS-1", "VP-OBS-1"], "tower: one icon (zone 13)")
	eq(MapView.place_key(data, tp, "VP-MECH-1", st), "room.obs", "tower label after EV-ZONE13-ENTER: the observatory")
	for lang in ["ru", "en"]:
		check(data.ui("room.mech", lang) != "room.mech" and data.ui("room.obs", lang) != "room.obs", "tower labels in the texts (%s)" % lang)


## Zone 8 (slice-08-spec 4.5): the evening tone of the engine — on for the painted day panoramas once zone 8 is
## entered, never on a panorama painted for its own hour, off in the day zones before it.
func test_evening_tone_of_zone8() -> void:
	var st := GameState.new(data)
	eq(PanoLight.of(st, "pan_din_n1_day"), "", "new game: as painted")
	st.set_flag("ev.EV-ZONE7-ENTER")
	eq(PanoLight.zone_light(st), "day", "zone 7: day")
	eq(PanoLight.of(st, "pan_din_n1_day"), "", "zone 7: no tone")
	st.set_flag("ev.EV-ZONE8-ENTER")
	eq(PanoLight.zone_light(st), "evening", "zone 8: evening")
	for pan in ["pan_din_n1_day", "pan_hall_n1_day", "pan_study_n1_day", "pan_liv_n1_day", "pan_gal_n1_day"]:
		eq(PanoLight.of(st, pan), "evening", "zone 8: %s toned" % pan)
	for pan in ["pan_sec_1_eve", "pan_mus_1_eve", "pan_gard_n1_dusk", "pan_maze_c_dusk", "pan_nurs_1_lantern", "pan_boud_1_eve"]:
		eq(PanoLight.of(st, pan), "", "zone 8: %s painted for its hour — not toned" % pan)


## Zone 9 (slice-09-spec 2.1 п. 3): in the evening Ida's door is shut (the strip of light under it); it stands open
## only while Ida is on the threshold with the lantern — the same leaf as after П25 (idadoor_open).
func test_ida_door_in_zone9() -> void:
	var st := GameState.new(data)
	st.set_flag("gate.GT-P25")
	check(PatchLayers.shown(st, "idadoor_open"), "after П25: open")
	st.set_flag("ev.EV-ZONE9-ENTER")
	check(not PatchLayers.shown(st, "idadoor_open"), "zone 9: shut")
	check(PatchLayers.shown(st, "ida_light_strip"), "zone 9: the strip of light under it")
	st.set_flag("seen.z9_ida_at_door")
	check(PatchLayers.shown(st, "idadoor_open"), "the lantern scene: open")
	st.flags.erase("seen.z9_ida_at_door")
	st.set_flag("ev.EV-LANTERN")
	check(not PatchLayers.shown(st, "idadoor_open") and not PatchLayers.shown(st, "ida_light_strip"), "after the scene: shut, no strip")


## QA full-run r1 Н-5: an overview with no viewpoint (vp = "") broke in _set_figures — the item layers of close-ups have
## no vp and matched "". No layer of either kind belongs to an empty viewpoint, and every viewpoint layer has a place.
func test_no_layers_for_an_empty_viewpoint() -> void:
	var st := new_state("normal")
	eq(ItemLayers.for_vp(st, ""), [], "item layers: none for vp \"\"")
	eq(PatchLayers.for_vp(st, ""), [], "patch layers: none for vp \"\"")
	for vid in data.ids("viewpoints"):
		for L in ItemLayers.for_vp(st, str(vid)):
			check(L.has("yaw") and L.has("pitch") and L.has("width_deg"), "%s: item layer %s placed" % [vid, L.get("id")])
