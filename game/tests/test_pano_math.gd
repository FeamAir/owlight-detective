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
