extends TestCase


func test_yaw_convention() -> void:
	# yaw 0 = forward (-Z), 90 = right (+X), pitch up = +Y
	var f := PanoMath.dir_from(0, 0)
	near(f.z, -1.0, 1e-5, "forward z")
	var r := PanoMath.dir_from(90, 0)
	near(r.x, 1.0, 1e-5, "right x")
	var u := PanoMath.dir_from(0, 90)
	near(u.y, 1.0, 1e-5, "up y")


func test_roundtrip_angles() -> void:
	for yaw in [0.0, 30.0, 179.0, 181.0, 255.0, 359.0]:
		for pitch in [-40.0, -10.0, 0.0, 25.0]:
			var yp := PanoMath.yaw_pitch_from(PanoMath.dir_from(yaw, pitch))
			near(absf(PanoMath.yaw_delta(yp.x, yaw)), 0.0, 1e-3, "yaw %f" % yaw)
			near(yp.y, pitch, 1e-3, "pitch %f" % pitch)


func test_screen_roundtrip() -> void:
	var size := Vector2(1600, 720)
	for cam in [Vector2(0, 0), Vector2(255, -25), Vector2(350, 30)]:
		for p in [Vector2(800, 360), Vector2(100, 50), Vector2(1500, 700)]:
			var d := PanoMath.screen_to_dir(p, size, cam.x, cam.y, 75.0)
			var s := PanoMath.dir_to_screen(d, size, cam.x, cam.y, 75.0)
			check(s["visible"], "visible %s" % str(p))
			near((s["pos"] as Vector2).distance_to(p), 0.0, 0.01, "screen roundtrip %s cam %s" % [str(p), str(cam)])


func test_centre_of_screen_is_camera_direction() -> void:
	var size := Vector2(1600, 720)
	var d := PanoMath.screen_to_dir(size * 0.5, size, 30.0, -5.0, 75.0)
	var yp := PanoMath.yaw_pitch_from(d)
	near(yp.x, 30.0, 1e-3, "yaw")
	near(yp.y, -5.0, 1e-3, "pitch")


func test_point_right_of_centre_has_bigger_yaw() -> void:
	var size := Vector2(1600, 720)
	var d := PanoMath.screen_to_dir(Vector2(1200, 360), size, 0.0, 0.0, 75.0)
	check(PanoMath.yaw_pitch_from(d).x > 10.0 and PanoMath.yaw_pitch_from(d).x < 90.0, "right half → positive yaw")


func test_uv_contract() -> void:
	near(PanoMath.uv_from(0, 0).x, 0.5, 1e-6, "centre u")
	near(PanoMath.uv_from(90, 0).x, 0.75, 1e-6, "right u")
	near(PanoMath.uv_from(270, 0).x, 0.25, 1e-6, "left u")
	near(PanoMath.uv_from(0, 45).y, 0.25, 1e-6, "up v")


func test_angular_distance_wraps() -> void:
	near(PanoMath.angular_distance(355, 0, 5, 0), 10.0, 1e-3, "wrap")
	near(PanoMath.yaw_delta(350, 10), 20.0, 1e-3, "delta wrap")


# QA zone1-gate-r5 М9: a leaf just in front of the camera plane projected to ~1e5 px and its polygon failed to
# triangulate («Invalid polygon data»). Every leaf the fx layer accepts for drawing must triangulate.
func test_fx_leaf_drawn_only_where_it_triangulates() -> void:
	var size := Vector2(1600, 720)
	var rng := RandomNumberGenerator.new()
	rng.seed = 51
	var drawn := 0
	var far := 0
	var bad := 0
	for i in 4000:
		var cam := Vector2(rng.randf_range(0.0, 360.0), rng.randf_range(-40.0, 40.0))
		var vfov := rng.randf_range(25.0, 75.0)
		var s := PanoMath.dir_to_screen(PanoMath.dir_from(rng.randf_range(0.0, 360.0), rng.randf_range(-38.0, 40.0)),
			size, cam.x, cam.y, vfov)
		if s["visible"] and (s["pos"] as Vector2).length() > 1e5:
			far += 1
		if not PanoFxLayer.drawable(s, size):
			continue
		drawn += 1
		var q := PanoFxLayer.leaf_quad(s["pos"], rng.randf_range(9.0, 24.0), rng.randf() * 100.0, rng.randf_range(0.4, 1.0))
		if Geometry2D.triangulate_polygon(q).is_empty():
			bad += 1
	check(far > 0, "the sample has points projected far off screen (%d)" % far)
	check(drawn > 200, "enough leaves on screen (%d)" % drawn)
	check(bad == 0, "every drawable leaf triangulates (%d failed)" % bad)
	check(not PanoFxLayer.drawable({"visible": true, "pos": Vector2(NAN, 10)}, size), "NaN is not drawable")
	check(not PanoFxLayer.drawable({"visible": true, "pos": Vector2(2e5, 10)}, size), "far point is not drawable")
	check(PanoFxLayer.drawable({"visible": true, "pos": Vector2(-30, 700)}, size), "edge point is drawable")


# round 6b: item layers / figures are drawn as a perspective mesh. Corners stay where the flat quad put them
# (yaw ± w/2, pitch ± h/2), so a centred view is unchanged; the image stays a projective (straight-line) picture.
func test_sprite_frame_corners_match_angular_box() -> void:
	for box in [[0.0, -21.0, 20.0, 7.0], [348.6, -18.4, 5.0, 1.7], [120.0, 4.0, 3.0, 9.0]]:
		var fr := PanoMath.sprite_frame(box[0], box[1], box[2], box[3])
		var i := 0
		for c in [Vector2(-0.5, 0.5), Vector2(0.5, 0.5), Vector2(0.5, -0.5), Vector2(-0.5, -0.5)]:
			var uv: Vector2 = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)][i]
			var want := PanoMath.dir_from(box[0] + c.x * box[2], box[1] + c.y * box[3])
			near(rad_to_deg(PanoMath.sprite_dir(fr, uv).angle_to(want)), 0.0, 1e-4, "corner %d of %s" % [i, str(box)])
			i += 1
	# the breath grows the box up from its bottom edge
	var f2 := PanoMath.sprite_frame(10.0, 0.0, 2.0, 10.0, 1.1)
	near(PanoMath.yaw_pitch_from(PanoMath.sprite_dir(f2, Vector2(0.5, 1))).y, -5.0, 1e-3, "breath keeps the feet")
	near(PanoMath.yaw_pitch_from(PanoMath.sprite_dir(f2, Vector2(0.5, 0))).y, 6.0, 1e-3, "breath grows up")


func test_sprite_mesh_centre_view_like_flat_quad_and_straight_at_edge() -> void:
	var size := Vector2(1600, 720)
	var fr := PanoMath.sprite_frame(0.0, -21.0, 20.0, 7.0)
	for cam in [Vector2(0, -21), Vector2(45, -21), Vector2(315, -40)]:
		var vfov := 75.0
		var sp := func(uv: Vector2) -> Vector2:
			return PanoMath.dir_to_screen(PanoMath.sprite_dir(fr, uv), size, cam.x, cam.y, vfov)["pos"]
		var tl: Vector2 = sp.call(Vector2(0, 0))
		var tr: Vector2 = sp.call(Vector2(1, 0))
		var br: Vector2 = sp.call(Vector2(1, 1))
		var bl: Vector2 = sp.call(Vector2(0, 1))
		# image lines stay straight on screen (a pinhole re-projection of a plane is projective)
		for t in [0.25, 0.5, 0.75]:
			var top: Vector2 = sp.call(Vector2(t, 0))
			var left: Vector2 = sp.call(Vector2(0, t))
			near(absf((tr - tl).normalized().cross(top - tl)), 0.0, 0.5, "top edge straight, cam %s" % str(cam))
			near(absf((bl - tl).normalized().cross(left - tl)), 0.0, 0.5, "left edge straight, cam %s" % str(cam))
		if cam == Vector2(0, -21):
			# centred: the mesh is the old flat quad within a pixel
			var mid: Vector2 = sp.call(Vector2(0.5, 0.5))
			near(mid.distance_to((tl + tr + br + bl) * 0.25), 0.0, 1.0, "centre of the image")
			# the middle of an angular box is not exactly its centre direction (≈3 px here at pitch −21°)
			near(mid.distance_to(size * 0.5), 0.0, 4.0, "the coat is in the middle of the screen")


# art-v3 №3: the fallback leaf is a lobed outline (not a rhombus) and a simple polygon at any turn and tumble
func test_fx_fallback_leaf_shape() -> void:
	for a in [0.0, 0.7, 2.0, 4.4]:
		for tumble in [0.4, 0.7, 1.0]:
			var q := PanoFxLayer.leaf_shape(Vector2(300, 200), 20.0, a, tumble)
			check(q.size() >= 20, "leaf outline has lobes (%d points)" % q.size())
			check(not Geometry2D.triangulate_polygon(q).is_empty(), "leaf triangulates (a %s, tumble %s)" % [a, tumble])


# ---- projection variants (owner 04.12.2026: 2340×1080 phone, edges stretched). The shader and every layer use
# PanoMath.view_projection → screen_to_dir / dir_to_screen; these tests hold the math of all variants, not only the
# one in PROJECTION, so the comparison variants stay correct until the owner decides.

const PHONE := Vector2(2340, 1080)
const HD := Vector2(1920, 1080)


func test_projection_variants_are_known() -> void:
	check(PanoMath.PROJECTIONS.has(PanoMath.PROJECTION), "PROJECTION %s is one of PROJECTIONS" % PanoMath.PROJECTION)
	eq(PanoMath.projection, PanoMath.PROJECTION, "the game runs the variant of PROJECTION")
	for v in ["rect", "A", "B", "C"]:
		check(PanoMath.PROJECTIONS.has(v), "variant %s kept for comparison" % v)


func test_rect_is_the_old_projection() -> void:
	# d = 0 is exactly the projection before 04.12 (pinhole, tan(vfov/2) on the half height)
	var size := PHONE
	var t := tan(deg_to_rad(37.5))
	var d := PanoMath.screen_to_dir(Vector2(0, size.y * 0.5), size, 0.0, 0.0, 75.0, 0.0)
	near(PanoMath.yaw_pitch_from(d).x, 360.0 - rad_to_deg(atan(t * size.x / size.y)), 1e-3, "left edge azimuth")
	var pv := PanoMath.view_projection(size, 75.0, "rect")
	near(pv.x, 75.0, 1e-6, "rect keeps vfov")
	near(pv.y, 0.0, 1e-6, "rect is not Pannini")


func test_variant_fields() -> void:
	# A: width capped at 100°; C: 105° with Pannini 0.5; B: vfov kept, Pannini 0.8 (a wider view)
	for size in [PHONE, HD]:
		var a := PanoMath.view_projection(size, 75.0, "A")
		near(PanoMath.hfov(size, a.x, a.y), 100.0, 1e-3, "A width on %s" % str(size))
		check(a.x < 75.0, "A narrows vfov on %s (%.1f)" % [str(size), a.x])
		var c := PanoMath.view_projection(size, 75.0, "C")
		near(PanoMath.hfov(size, c.x, c.y), 105.0, 1e-3, "C width on %s" % str(size))
		near(c.y, 0.5, 1e-6, "C Pannini d")
		var b := PanoMath.view_projection(size, 75.0, "B")
		near(b.x, 75.0, 1e-6, "B keeps vfov on %s" % str(size))
		check(b.y >= 0.7 and b.y <= 1.0, "B Pannini d in 0.7..1")
	# a zoomed view (intro, close-up shots) is never widened by the cap
	near(PanoMath.view_projection(PHONE, 30.0, "A").x, 30.0, 1e-6, "zoom-in untouched by the cap")
	# a narrow (portrait-ish) screen keeps the asked vfov
	near(PanoMath.view_projection(Vector2(1080, 1080), 75.0, "A").x, 75.0, 1e-6, "square screen keeps vfov")


func test_screen_roundtrip_all_variants() -> void:
	for v in PanoMath.PROJECTIONS:
		for size in [PHONE, HD]:
			var pv := PanoMath.view_projection(size, 75.0, v)
			for cam in [Vector2(0, 0), Vector2(255, -25), Vector2(350, 40), Vector2(100, -40)]:
				for p in [size * 0.5, Vector2(0, 0), Vector2(size.x, size.y), Vector2(3, size.y * 0.5), Vector2(size.x * 0.8, 40)]:
					var d := PanoMath.screen_to_dir(p, size, cam.x, cam.y, pv.x, pv.y)
					var s := PanoMath.dir_to_screen(d, size, cam.x, cam.y, pv.x, pv.y)
					check(s["visible"], "%s visible %s" % [v, str(p)])
					near((s["pos"] as Vector2).distance_to(p), 0.0, 0.01, "%s roundtrip %s cam %s size %s" % [v, str(p), str(cam), str(size)])
				var yp := PanoMath.yaw_pitch_from(PanoMath.screen_to_dir(size * 0.5, size, cam.x, cam.y, pv.x, pv.y))
				near(absf(PanoMath.yaw_delta(yp.x, cam.x)), 0.0, 1e-3, "%s centre yaw" % v)
				near(yp.y, cam.y, 1e-3, "%s centre pitch" % v)


func test_pannini_keeps_verticals_straight() -> void:
	# level camera: a vertical edge of the world (one yaw, any pitch) is one screen column in every variant
	for v in PanoMath.PROJECTIONS:
		var pv := PanoMath.view_projection(PHONE, 75.0, v)
		for wy in [-50.0, -30.0, 12.0, 45.0]:
			var x0: float = PanoMath.dir_to_screen(PanoMath.dir_from(wy, -20.0), PHONE, 0.0, 0.0, pv.x, pv.y)["pos"].x
			var x1: float = PanoMath.dir_to_screen(PanoMath.dir_from(wy, 25.0), PHONE, 0.0, 0.0, pv.x, pv.y)["pos"].x
			near(x1, x0, 0.01, "%s vertical at yaw %s" % [v, wy])


## Horizontal / vertical screen scale at the middle row at screen x (1 = shapes keep their proportions).
func _stretch(v: String, size: Vector2, x: float) -> float:
	var pv := PanoMath.view_projection(size, 75.0, v)
	var d := PanoMath.screen_to_dir(Vector2(x, size.y * 0.5), size, 0.0, 0.0, pv.x, pv.y)
	var yp := PanoMath.yaw_pitch_from(d)
	var sh := func(dy: float, dp: float) -> Vector2:
		return PanoMath.dir_to_screen(PanoMath.dir_from(yp.x + dy, yp.y + dp), size, 0.0, 0.0, pv.x, pv.y)["pos"]
	var hx: float = (sh.call(0.05, 0.0) - sh.call(-0.05, 0.0)).length()
	var hy: float = (sh.call(0.0, 0.05) - sh.call(0.0, -0.05)).length()
	return hx / hy


func test_edge_stretch_by_variant() -> void:
	# the owner's complaint in numbers: at the left edge of 2340×1080 the rectilinear view widens shapes ~1.9×
	var r := _stretch("rect", PHONE, 20.0)
	check(r > 1.8, "rect stretches the edge (%.2f)" % r)
	near(_stretch("A", PHONE, 20.0), 1.54, 0.05, "A at the edge")
	check(_stretch("B", PHONE, 20.0) < 1.2, "B at the edge (%.2f)" % _stretch("B", PHONE, 20.0))
	check(_stretch("C", PHONE, 20.0) < 1.2, "C at the edge (%.2f)" % _stretch("C", PHONE, 20.0))
	for v in PanoMath.PROJECTIONS:
		near(_stretch(v, PHONE, PHONE.x * 0.5), 1.0, 0.01, "%s: no stretch at the centre" % v)


func test_touch_target_never_shrinks() -> void:
	# pick() sizes a 48 dp target in degrees by the centre scale (px_per_degree_centre). Away from the centre every
	# variant only magnifies: one screen pixel never spans more angle than at the centre → 48 dp stays ≥ 48 dp.
	for v in PanoMath.PROJECTIONS:
		for size in [PHONE, HD]:
			var pv := PanoMath.view_projection(size, 75.0, v)
			var deg_per_px := 1.0 / PanoMath.px_per_degree_centre(size, pv.x)
			# the centre scale is what it says
			var c0 := PanoMath.screen_to_dir(size * 0.5, size, 30.0, 0.0, pv.x, pv.y)
			var c1 := PanoMath.screen_to_dir(size * 0.5 + Vector2(1, 0), size, 30.0, 0.0, pv.x, pv.y)
			near(rad_to_deg(c0.angle_to(c1)), deg_per_px, deg_per_px * 0.01, "%s centre scale" % v)
			for cam_p in [0.0, 40.0, -40.0]:
				var worst := 0.0
				for i in 13:
					for j in 7:
						var p := Vector2(size.x * i / 12.0, size.y * j / 6.0)
						var a := PanoMath.screen_to_dir(p, size, 30.0, cam_p, pv.x, pv.y)
						for dlt in [Vector2(1, 0), Vector2(0, 1), Vector2(0.7071, 0.7071)]:
							var b := PanoMath.screen_to_dir(p + dlt, size, 30.0, cam_p, pv.x, pv.y)
							worst = maxf(worst, rad_to_deg(a.angle_to(b)) / deg_per_px)
				check(worst <= 1.01, "%s %s pitch %s: a pixel spans ≤ the centre angle (%.3f)" % [v, str(size), cam_p, worst])


# ---------------------------------------------------------------- per-viewpoint projection (decision 52, 06.12)
const STREET := {"pannini": 0.6, "squeeze": 0.2, "pitch": "shift"}


func test_view_mode_from_yaml() -> void:
	var m := PanoMath.view_mode(STREET)
	eq([m["d"], m["s"], m["shift"]], [0.6, 0.2, true], "street mode")
	var dflt := PanoMath.view_mode(null)
	eq([dflt["d"], dflt["s"], dflt["shift"]], [-1.0, 0.0, false], "no projection: the game's variant, turned camera")
	eq(PanoMath.view_mode({})["shift"], false, "empty map: turned camera")


func test_street_screen_roundtrip_and_centre() -> void:
	for size in [PHONE, Vector2(1600, 720)]:
		for cam in [Vector2(0, 0), Vector2(90, 20), Vector2(250, -30), Vector2(10, 40)]:
			for p in [size * 0.5, Vector2(60, 40), Vector2(size.x - 60, size.y - 40), Vector2(size.x * 0.3, size.y * 0.8)]:
				var d := PanoMath.screen_to_dir(p, size, cam.x, cam.y, 75.0, 0.6, 0.2, true)
				var s := PanoMath.dir_to_screen(d, size, cam.x, cam.y, 75.0, 0.6, 0.2, true)
				check(s["visible"], "street visible %s" % str(p))
				near((s["pos"] as Vector2).distance_to(p), 0.0, 0.01, "street roundtrip %s cam %s" % [str(p), str(cam)])
			var yp := PanoMath.yaw_pitch_from(PanoMath.screen_to_dir(size * 0.5, size, cam.x, cam.y, 75.0, 0.6, 0.2, true))
			near(absf(PanoMath.yaw_delta(yp.x, cam.x)), 0.0, 1e-3, "street: centre yaw = camera yaw")
			near(yp.y, cam.y, 1e-3, "street: centre pitch = camera pitch")


func test_street_keeps_verticals_at_any_pitch() -> void:
	for cam_p in [0.0, 20.0, 40.0, -30.0]:
		for wy in [-50.0, -20.0, 35.0]:
			var x0: float = PanoMath.dir_to_screen(PanoMath.dir_from(wy, -20.0), PHONE, 0.0, cam_p, 75.0, 0.6, 0.2, true)["pos"].x
			var x1: float = PanoMath.dir_to_screen(PanoMath.dir_from(wy, 30.0), PHONE, 0.0, cam_p, 75.0, 0.6, 0.2, true)["pos"].x
			near(x1, x0, 0.01, "street: vertical at yaw %s, pitch %s" % [wy, cam_p])


func test_street_touch_target_never_shrinks() -> void:
	for size in [PHONE, HD]:
		var deg_per_px := 1.0 / PanoMath.px_per_degree_centre(size, 75.0)
		for cam_p in [0.0, 40.0, -40.0]:
			var worst := 0.0
			for i in 13:
				for j in 7:
					var p := Vector2(size.x * i / 12.0, size.y * j / 6.0)
					var a := PanoMath.screen_to_dir(p, size, 30.0, cam_p, 75.0, 0.6, 0.2, true)
					for dlt in [Vector2(1, 0), Vector2(0, 1), Vector2(0.7071, 0.7071)]:
						var b := PanoMath.screen_to_dir(p + dlt, size, 30.0, cam_p, 75.0, 0.6, 0.2, true)
						worst = maxf(worst, rad_to_deg(a.angle_to(b)) / deg_per_px)
			check(worst <= 1.01, "street %s pitch %s: a pixel spans ≤ the centre angle (%.3f)" % [str(size), cam_p, worst])


## QA zone 4 (artist): a patch layer is a crop of a perspective render; the game maps it back through that camera
## (patch_layers.yaml `cam` → PanoMath.cam_frame), not through the corner quad that drifted up to 3.1° on wide
## layers. Every panorama layer of the game data: the frame's centre and edge midpoints land on the angular box the
## bake measured through the same camera (the bake itself checks `cam` against the render's rays, < 0.2°), and
## for wide layers the corner quad would have missed.
func test_patch_layers_mapped_by_their_camera() -> void:
	var f := FileAccess.open("res://content/game_data.json", FileAccess.READ)
	check(f != null, "game_data.json built")
	if f == null:
		return
	var all: Dictionary = (JSON.parse_string(f.get_as_text()) as Dictionary).get("patch_layers", {})
	var n := 0
	for pid in all:
		for sh: Dictionary in all[pid].get("shown_in", []):
			if not sh.has("vp"):
				continue
			n += 1
			var w := "%s @ %s" % [pid, sh["vp"]]
			check(sh.has("cam"), "%s: cam" % w)
			if not sh.has("cam"):
				continue
			var fr := PanoMath.cam_frame(sh["cam"])
			var c := PanoMath.yaw_pitch_from(PanoMath.sprite_dir(fr, Vector2(0.5, 0.5)))
			near(absf(PanoMath.yaw_delta(c.x, float(sh["yaw"]))), 0.0, 0.02, "%s: centre yaw" % w)
			near(c.y, float(sh["pitch"]), 0.02, "%s: centre pitch" % w)
			var wd := rad_to_deg(PanoMath.sprite_dir(fr, Vector2(0, 0.5)).angle_to(PanoMath.sprite_dir(fr, Vector2(1, 0.5))))
			var hd := rad_to_deg(PanoMath.sprite_dir(fr, Vector2(0.5, 0)).angle_to(PanoMath.sprite_dir(fr, Vector2(0.5, 1))))
			near(wd, float(sh["width_deg"]), 0.02, "%s: width" % w)
			near(hd, float(sh["height_deg"]), 0.02, "%s: height" % w)
	check(n >= 10, "panorama patch layers checked: %d" % n)


func test_cam_frame_is_the_pinhole() -> void:
	# a camera at yaw 30 / pitch −10, 40° × 20° picture; the layer its right-bottom quarter
	var ty := tan(deg_to_rad(10.0))
	var tx := tan(deg_to_rad(20.0))
	var fr := PanoMath.cam_frame({"yaw": 30.0, "pitch": -10.0, "tx": tx, "ty": ty, "rect": [0.5, 0.5, 1.0, 1.0]})
	var c := PanoMath.yaw_pitch_from(PanoMath.sprite_dir(fr, Vector2(0, 0)))   # the crop's top-left = the camera's axis
	near(absf(PanoMath.yaw_delta(c.x, 30.0)), 0.0, 1e-3, "axis yaw")
	near(c.y, -10.0, 1e-3, "axis pitch")
	var bas := Basis.looking_at(PanoMath.dir_from(30.0, -10.0), Vector3.UP)
	var want := (bas * Vector3(tx, -ty, -1.0)).normalized()                     # the picture's bottom-right corner
	near(rad_to_deg(PanoMath.sprite_dir(fr, Vector2(1, 1)).angle_to(want)), 0.0, 1e-3, "corner")


## sprite_uv is the inverse of sprite_dir (people tap test), for a corner-quad frame and a camera frame.
func test_sprite_uv_inverts_sprite_dir() -> void:
	var frames := [PanoMath.sprite_frame(37.0, -8.0, 6.0, 18.0), PanoMath.sprite_frame(350.0, 12.0, 30.0, 10.0),
		PanoMath.cam_frame({"yaw": 120.0, "pitch": -5.0, "tx": 0.7, "ty": 0.35, "rect": [0.2, 0.1, 0.6, 0.9]})]
	for fr in frames:
		for uv in [Vector2(0.1, 0.1), Vector2(0.5, 0.5), Vector2(0.9, 0.3), Vector2(0.25, 0.95)]:
			var back := PanoMath.sprite_uv(fr, PanoMath.sprite_dir(fr, uv))
			check(back.distance_to(uv) < 1e-4, "uv %s → %s" % [uv, back])
	check(PanoMath.sprite_uv(frames[0], -PanoMath.dir_from(37.0, -8.0)).x < 0.0, "behind the frame: no uv")


## Revisit 30.12 (fountain over Martha on ALLEY-1): a person wins over an overlapping zone where her pixels are seen;
## on the transparent part of her box, and away from her, the zone wins as before.
func test_person_wins_where_her_pixels_are_seen() -> void:
	var img := Image.create(40, 120, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(0, 0, 20, 120), Color(0.5, 0.4, 0.3, 1.0))       # the left half of the picture is the person
	var fig := {"id": "NPC:MARTHA", "tex": ImageTexture.create_from_image(img), "yaw": 100.0, "pitch": 0.0,
		"width_deg": 4.0, "height_deg": 12.0, "alpha": 1.0}
	var npc := {"id": "NPC:MARTHA", "yaw": 100.0, "pitch": 0.0, "size_deg": 4.0, "priority": 0.0,
		"hit": {"left": 2.0, "right": 2.0, "up": 8.0, "down": 6.0}}
	var fountain := {"id": "HS-ALLEY-FOUNTAIN", "yaw": 101.0, "pitch": -2.0, "size_deg": 20.0}
	var hss := [fountain, npc]
	eq(PanoramaView.pick_hotspot(hss, [fig], Vector2(99.0, 0.0), 1.0), "NPC:MARTHA", "on her pixels: Martha")
	eq(PanoramaView.pick_hotspot(hss, [fig], Vector2(101.0, 0.0), 1.0), "HS-ALLEY-FOUNTAIN", "her box, no pixels: the fountain")
	eq(PanoramaView.pick_hotspot(hss, [fig], Vector2(106.0, -2.0), 1.0), "HS-ALLEY-FOUNTAIN", "away from her: the fountain")
	fig["alpha"] = 0.0
	eq(PanoramaView.pick_hotspot(hss, [fig], Vector2(99.0, 0.0), 1.0), "HS-ALLEY-FOUNTAIN", "a figure not drawn wins nothing")
	eq(PanoramaView.pick_hotspot([npc], [], Vector2(99.0, 0.0), 1.0), "NPC:MARTHA", "no figure picture: her zone as before")


## Regression (smoke_ui, 30.12): on ALLEY-1 with the people at the fountain, a tap on the centre of the tower door
## (Felix stood in front of it until 30.12 — now beside it on the paving; the zone stays over_people) and on the barrel opens them; a tap on Felix's legs and on
## Martha at the porch opens the person. The figures are built as explore_screen.gd _set_figures builds them.
func test_alley1_taps_with_the_people() -> void:
	var st := new_state("normal")
	var hss: Array = Interactions.pano_targets(st, "VP-ALLEY-1")["hotspots"]
	var figs: Array = []
	var npc_of := {"felix_fount": "NPC:FELIX", "martha_porch": "NPC:MARTHA", "veronica_fount": "NPC:VERONICA"}
	for s in data.people_sprites("VP-ALLEY-1"):
		if not npc_of.has(str(s["id"])):
			continue
		var w := float(s["width_deg"])
		var h := float(s["height_deg"])
		figs.append({"id": npc_of[s["id"]], "tex": load("res://assets/people/%s.png" % str(s["image"])), "yaw": float(s["yaw"]),
			"pitch": float(s["pitch"]), "width_deg": w, "height_deg": h, "alpha": 1.0})
		hss.append({"id": npc_of[s["id"]], "yaw": float(s["yaw"]), "pitch": float(s["pitch"]), "size_deg": maxf(w, 4.0),
			"priority": 0.0, "hit": {"left": maxf(w * 0.5, 2.0), "right": maxf(w * 0.5, 2.0), "up": h * 0.5 + 2.0, "down": h * 0.5}})
	eq(figs.size(), 3, "Felix, Veronica and Martha on ALLEY-1")
	for hid in ["HS-ALLEY-TOWERDOOR", "HS-ALLEY-BARREL"]:
		var p: Dictionary = data.hotspot(hid)["pos"]
		eq(PanoramaView.pick_hotspot(hss, figs, Vector2(float(p["yaw"]), float(p["pitch"])), 1.0), hid, "a tap on %s" % hid)
	var at := func(f: Dictionary, u: float, v: float) -> Vector2:
		var d := PanoMath.sprite_dir(PanoMath.sprite_frame(f["yaw"], f["pitch"], f["width_deg"], f["height_deg"]), Vector2(u, v))
		return PanoMath.yaw_pitch_from(d)
	var felix: Dictionary = figs.filter(func(f: Dictionary) -> bool: return f["id"] == "NPC:FELIX")[0]
	var martha: Dictionary = figs.filter(func(f: Dictionary) -> bool: return f["id"] == "NPC:MARTHA")[0]
	eq(PanoramaView.pick_hotspot(hss, figs, at.call(felix, 0.3, 0.8), 1.0), "NPC:FELIX", "a tap on Felix's legs")
	# the canvas also holds the cast shadow (people r7), so the tap goes to the middle of the body on that row, not of the canvas
	var body_u := func(f: Dictionary, v: float) -> float:
		var img := Image.load_from_file(ProjectSettings.globalize_path((f["tex"] as Texture2D).resource_path))
		var y := int(v * img.get_height())
		var xs: Array = []
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.9:
				xs.append(x)
		return (float(xs.front()) + float(xs.back())) * 0.5 / img.get_width() if xs.size() else 0.5
	eq(PanoramaView.pick_hotspot(hss, figs, at.call(martha, body_u.call(martha, 0.5), 0.5), 1.0), "NPC:MARTHA", "a tap on Martha at the porch")
