extends TestCase
## Projection variants (PanoMath.PROJECTIONS, owner 04.12.2026) seen from the panorama view: taps, figures / item
## layers, signs and the wall clock all go through PanoramaView.projection(), so in every variant and on every
## screen what is drawn is what is tapped — also at the left and right edge, where the variants differ most.

const SIZES := [Vector2(2340, 1080), Vector2(1920, 1080), Vector2(1600, 720)]


func _each_variant(body: Callable) -> void:
	var keep := PanoMath.projection
	for v in PanoMath.PROJECTIONS:
		PanoMath.projection = v
		body.call(v)
	PanoMath.projection = keep


## Camera yaws that put a target at the centre, near the left and near the right edge of the screen.
func _cams(pv: PanoramaView, y: float) -> Array:
	var half := pv.half_hfov()
	return [y, y + half - 6.0, y - half + 6.0]


func test_tap_finds_the_direction_drawn_there() -> void:
	var st := new_state("normal")
	var pv := PanoramaView.new()
	_each_variant(func(v: String) -> void:
		for size in SIZES:
			pv.size = size
			for vp_id in ["VP-ALLEY-1", "VP-GATE-2", "VP-PIER-1"]:
				var tg := Interactions.pano_targets(st, vp_id)
				pv.hotspots = tg["hotspots"]
				pv.exits = []
				for h in tg["hotspots"]:
					for cy in _cams(pv, float(h["yaw"])):
						pv.look_at_angles(cy, 0.0)
						var s := pv.screen_pos(h["yaw"], h["pitch"])
						if not s["visible"] or not Rect2(Vector2.ZERO, size).has_point(s["pos"]):
							continue
						var pk := pv.pick(s["pos"])
						# yaw / pitch compared directly: angular_distance (acos of a float32 dot) has a 0.02° floor
						var err := maxf(absf(PanoMath.yaw_delta(pk["yaw"], h["yaw"])), absf(float(pk["pitch"]) - float(h["pitch"])))
						check(err < 0.01, "%s %s %s: tap on the drawn point of %s is that direction (%.4f°, cam %.1f)" % [v, str(size), vp_id, h["id"], err, cy])
	)
	pv.free()


func test_touch_target_is_48dp_at_the_edges() -> void:
	# a tiny zone (min 48 dp): every tap within 47 units of its drawn point picks it, at the centre and at the edges
	var pv := PanoramaView.new()
	_each_variant(func(v: String) -> void:
		for size in SIZES:
			pv.size = size
			pv.exits = []
			pv.hotspots = [{"id": "HS-TINY", "yaw": 0.0, "pitch": -3.0, "size_deg": 0.5}]
			for cy in _cams(pv, 0.0):
				for cp in [0.0, 30.0, -30.0]:
					pv.look_at_angles(cy, cp)
					var s := pv.screen_pos(0.0, -3.0)
					if not s["visible"]:
						continue
					for k in 16:
						var off := Vector2.from_angle(TAU * k / 16.0) * (MIN_R - 1.0)
						eq(pv.pick(s["pos"] + off)["id"], "HS-TINY", "%s %s cam %.0f/%.0f: 48 dp target" % [v, str(size), cy, cp])
	)
	pv.free()

const MIN_R := 48.0     # PanoramaView.MIN_TOUCH_UNITS: the radius of the smallest target, screen units


func test_layers_sit_on_their_angular_box() -> void:
	# a figure / item layer mesh (sprite_mesh) puts its corners on the screen points of its angular box corners, and
	# a sign's scale follows the local magnification of the projection (1 at the centre)
	var pv := PanoramaView.new()
	_each_variant(func(v: String) -> void:
		for size in SIZES:
			pv.size = size
			var box := [40.0, -8.0, 6.0, 14.0]
			for cy in _cams(pv, box[0]):
				pv.look_at_angles(cy, 0.0)
				var m := pv.sprite_mesh(box[0], box[1], box[2], box[3])
				var pts: PackedVector2Array = m["points"]
				var nx := PanoramaView.SPRITE_GRID.x
				var last := pts.size() - 1
				var want := [pv.screen_pos(box[0] - box[2] * 0.5, box[1] + box[3] * 0.5)["pos"],
					pv.screen_pos(box[0] + box[2] * 0.5, box[1] - box[3] * 0.5)["pos"]]
				near(pts[0].distance_to(want[0]), 0.0, 0.5, "%s %s cam %.0f: top-left corner" % [v, str(size), cy])
				near(pts[last].distance_to(want[1]), 0.0, 0.5, "%s %s cam %.0f: bottom-right corner" % [v, str(size), cy])
				check(nx > 0, "grid")
			pv.look_at_angles(0.0, 0.0)
			near(pv.scale_at(0.0, 0.0), 1.0, 0.01, "%s %s: scale 1 at the centre" % [v, str(size)])
			pv.look_at_angles(pv.half_hfov() - 6.0, 0.0)
			check(pv.scale_at(0.0, 0.0) >= 1.0, "%s %s: the edge magnifies" % [v, str(size)])
	)
	pv.free()
