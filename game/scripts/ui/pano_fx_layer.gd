class_name PanoFxLayer
extends Control
## «Живая картинка» over the panorama, the part that is not in the shader: falling leaves and a distant bird.
## Leaves live in world directions (yaw/pitch), so they stay where the trees are when the player turns the head:
## they start under the crowns (sectors from world/pano_fx.yaml, generated from the 3D blockout) and fall past the
## camera. Birds now and then cross the sky near the current view. Everything is drawn with a few polygons —
## no textures, no particles node; ~0.1 ms CPU per frame. Configured by PanoramaView.set_fx (world/ambient_fx.yaml).

const LEAF_COLORS := [Color("#C39A3E"), Color("#A4472F"), Color("#B8762F"), Color("#6E6233"), Color("#D0A955")]

var view: PanoramaView
var rng := RandomNumberGenerator.new()
var leaves: Array = []            # [{yaw, pitch, fall, drift, phase, size, spin, rot, col, near}]
var birds: Array = []             # [{yaw, pitch, vyaw, vpitch, life, size, flap}]
var _sectors: Array = []          # [[yaw, weight]]
var _sector_total := 0.0
var _leaf_count := 0
var _leaf_speed := 1.0
var _bird_every := Vector2.ZERO   # seconds, min/max; 0 = no birds
var _bird_pitch := Vector2(8, 22)
var _bird_t := 0.0
var _time := 0.0
const DEFAULT_LEAF_SPRITE := "fx_leaves_v2"   # assets/fx: painted leaves, the light cut-out fringe removed (art-v3 №3)
const DRAW_MARGIN := 64.0         # px beyond the screen edge a leaf/bird is still drawn (bigger than any of them)
var _leaf_tex: Texture2D = null   # art pilot 01: painted leaves (atlas of square cells in a row), ambient_fx sprite
var _bird_tex: Texture2D = null   # painted bird: flap frames in a row (beak to the right)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	rng.randomize()


## cfg = the viewpoint's leaves/birds blocks; empty → nothing.
func configure(leaves_cfg: Dictionary, birds_cfg: Dictionary) -> void:
	leaves.clear()
	birds.clear()
	_sectors = leaves_cfg.get("sectors", [])
	_sector_total = 0.0
	for s in _sectors:
		_sector_total += float(s[1])
	_leaf_count = int(leaves_cfg.get("count", 0)) if _sector_total > 0.0 else 0
	_leaf_speed = float(leaves_cfg.get("speed", 1.0))
	# art-v3 №3: painted leaves everywhere (the polygon leaf only if the picture is missing)
	_leaf_tex = _sprite(str(leaves_cfg.get("sprite", DEFAULT_LEAF_SPRITE)))
	_bird_tex = _sprite(str(birds_cfg.get("sprite", "fx_bird")))      # painted bird everywhere (art-v3 №3, as the leaves)
	for i in _leaf_count:
		leaves.append(_new_leaf(true))
	var every: Array = birds_cfg.get("every_s", [])
	_bird_every = Vector2(float(every[0]), float(every[1])) if every.size() == 2 else Vector2.ZERO
	var bp: Array = birds_cfg.get("pitch", [8, 22])
	_bird_pitch = Vector2(float(bp[0]), float(bp[1]))
	_bird_t = rng.randf_range(4.0, maxf(5.0, _bird_every.x)) if _bird_every.y > 0.0 else 0.0


static func _sprite(name: String) -> Texture2D:
	if name == "":
		return null
	var p := "res://assets/fx/%s.png" % name
	return load(p) as Texture2D if ResourceLoader.exists(p) else null


func active() -> bool:
	return _leaf_count > 0 or _bird_every.y > 0.0


func _pick_sector_yaw() -> float:
	# most leaves fall where the player looks (if trees are there) — few leaves, but always some in view
	if view != null and rng.randf() < 0.65:
		var half := view.vfov * 0.5 * maxf(size.x / maxf(size.y, 1.0), 1.0) + 8.0
		var near: Array = _sectors.filter(func(s: Array) -> bool: return absf(PanoMath.yaw_delta(view.yaw, float(s[0]))) < half)
		if not near.is_empty():
			var s2: Array = near[rng.randi() % near.size()]
			return float(s2[0]) + rng.randf_range(-6.0, 6.0)
	var r := rng.randf() * _sector_total
	for s in _sectors:
		r -= float(s[1])
		if r <= 0.0:
			return float(s[0]) + rng.randf_range(-6.0, 6.0)
	return float(_sectors[0][0])


func _new_leaf(scatter: bool) -> Dictionary:
	var near := rng.randf()
	return {
		"yaw": _pick_sector_yaw(),
		"pitch": rng.randf_range(-30.0, 30.0) if scatter else rng.randf_range(18.0, 34.0),
		"fall": lerpf(2.2, 6.5, near) * rng.randf_range(0.8, 1.2),       # deg/s
		"drift": rng.randf_range(-1.5, 1.5),
		"phase": rng.randf() * TAU,
		"size": lerpf(9.0, 24.0, near),
		"spin": rng.randf_range(1.5, 4.0) * (1.0 if rng.randf() < 0.5 else -1.0),
		"rot": rng.randf() * TAU,
		"col": LEAF_COLORS[rng.randi() % LEAF_COLORS.size()],
		"cell": rng.randi() % 64,
		"near": near,
		# art-v3 №3: each painted leaf its own shade (a little lighter / darker, warmer / browner) and a little see-through
		"tint": Color(1, 1, 1).lerp(Color(1.0, 0.82, 0.62), rng.randf() * 0.5).darkened(rng.randf() * 0.25),
		"alpha": rng.randf_range(0.78, 0.95),
	}


func step(delta: float) -> void:
	_time += delta
	for i in leaves.size():
		var l: Dictionary = leaves[i]
		l["pitch"] -= l["fall"] * _leaf_speed * delta
		l["yaw"] += (l["drift"] + sin(_time * 1.3 + l["phase"]) * 3.0 * (0.4 + l["near"])) * _leaf_speed * delta
		l["rot"] += l["spin"] * delta
		if l["pitch"] < -38.0:
			leaves[i] = _new_leaf(false)
	if _bird_every.y > 0.0:
		_bird_t -= delta
		if _bird_t <= 0.0:
			_spawn_birds()
			_bird_t = rng.randf_range(_bird_every.x, _bird_every.y)
	for b in birds:
		b["yaw"] += b["vyaw"] * delta
		b["pitch"] += b["vpitch"] * delta
		b["life"] -= delta
	birds = birds.filter(func(b: Dictionary) -> bool: return b["life"] > 0.0)
	queue_redraw()


## One to three birds crossing the sky, starting just outside the current view so the player tends to see them.
func _spawn_birds() -> void:
	if view == null:
		return
	var dir := 1.0 if rng.randf() < 0.5 else -1.0
	var half := view.vfov * 0.5 * maxf(size.x / maxf(size.y, 1.0), 1.0)
	var yaw0 := view.yaw - dir * (half + rng.randf_range(4.0, 14.0))
	var pitch0 := rng.randf_range(_bird_pitch.x, _bird_pitch.y)
	var speed := rng.randf_range(7.0, 11.0)      # deg/s: far away, slow
	var n := 1 + int(rng.randf() < 0.45) + int(rng.randf() < 0.25)
	for k in n:
		birds.append({"yaw": yaw0 - dir * k * rng.randf_range(2.0, 4.0), "pitch": pitch0 + rng.randf_range(-1.5, 1.5),
			"vyaw": dir * speed, "vpitch": rng.randf_range(-0.4, 0.6), "life": (2.0 * half + 30.0) / speed,
			"size": rng.randf_range(7.0, 11.0), "flap": rng.randf_range(7.0, 10.0) + k})


## A projected point worth drawing: in front of the camera and on screen (with a margin for the sprite).
## A point just in front of the camera plane projects to ~1e5–1e6 px; there float precision breaks the leaf
## polygon and Godot logs «Invalid polygon data, triangulation failed» (QA zone1-gate-r5, М9).
static func drawable(s: Dictionary, view_size: Vector2) -> bool:
	return PanoMath.on_screen(s, view_size, DRAW_MARGIN)


## The fallback leaf when the painted one is missing (art-v3 №3: not a flat rhombus): a five-lobed maple outline,
## sz the half-length, turned by a, squashed across by tumble. A simple polygon (star-shaped around p).
static func leaf_shape(p: Vector2, sz: float, a: float, tumble: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := 30
	for i in n:
		var t := TAU * i / n
		# five lobes (the top one longest), deep notches between them, a narrow base at the stalk
		var lobe := absf(cos(t * 2.5))
		var r := 0.45 + 0.55 * pow(lobe, 0.6)
		r *= 0.75 + 0.25 * cos(t)                # longer toward the tip (t = 0 along a)
		if absf(t - PI) < 0.5:
			r *= 0.55                              # the base by the stalk
		var v := Vector2(cos(t) * r * sz, sin(t) * r * sz * 0.95 * tumble)
		pts.append(p + v.rotated(a))
	return pts


## The fallback (unpainted) leaf: a kite of size sz turned by a, squashed by tumble.
static func leaf_quad(p: Vector2, sz: float, a: float, tumble: float) -> PackedVector2Array:
	var ax := Vector2(cos(a), sin(a)) * sz
	var ay := Vector2(-sin(a), cos(a)) * sz * 0.55 * tumble
	return PackedVector2Array([p - ax, p - ay, p + ax * 0.9, p + ay])


func _draw() -> void:
	if view == null:
		return
	# no size yet (before the first layout) — the projection would divide by zero; see drawable() for the rest
	if view.size.x < 1.0 or view.size.y < 1.0:
		return
	for l in leaves:
		var s := view.screen_pos(l["yaw"], l["pitch"])
		if not drawable(s, view.size):
			continue
		var p: Vector2 = s["pos"]
		var sz: float = l["size"]
		var tumble := absf(cos(l["rot"] * 0.7)) * 0.6 + 0.4      # the leaf turns its edge to the camera
		var a: float = l["rot"]
		var ax := Vector2(cos(a), sin(a)) * sz
		var col: Color = l["col"]
		col.a = lerpf(0.55, 0.95, l["near"])
		if _leaf_tex != null:
			var cs := float(_leaf_tex.get_height())
			var cells := maxi(1, int(_leaf_tex.get_width() / cs))
			var src := Rect2(float(int(l["cell"]) % cells) * cs, 0, cs, cs)
			draw_set_transform(p, a, Vector2(1.0, tumble))
			var tint: Color = l.get("tint", Color(1, 1, 1))
			tint.a = col.a * float(l.get("alpha", 1.0))
			draw_texture_rect_region(_leaf_tex, Rect2(-sz, -sz, sz * 2.0, sz * 2.0), src, tint)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			continue
		draw_colored_polygon(leaf_shape(p, sz, a, tumble), col)
		draw_line(p - ax * 0.75, p + ax * 0.8, Color(col.darkened(0.45), col.a), 1.0)     # the midrib
		draw_line(p - ax * 0.75, p - ax * 1.05, Color(col.darkened(0.55), col.a), 1.5)    # the stalk
	for b in birds:
		var s2 := view.screen_pos(b["yaw"], b["pitch"])
		if not drawable(s2, view.size):
			continue
		var c: Vector2 = s2["pos"]
		var w: float = b["size"]
		var f := sin(_time * b["flap"]) * 0.8
		if _bird_tex != null:
			var fh := float(_bird_tex.get_height())
			var fw := fh * 4.0 / 3.0
			var frames := maxi(1, int(_bird_tex.get_width() / fw))
			var fi := int(_time * b["flap"] * 0.6 + b["size"]) % frames
			var bh := w * 1.5
			draw_set_transform(c, 0.0, Vector2(signf(b["vyaw"]) if b["vyaw"] != 0.0 else 1.0, 1.0))
			draw_texture_rect_region(_bird_tex, Rect2(-bh * 2.0 / 3.0, -bh * 0.5, bh * 4.0 / 3.0, bh), Rect2(fi * fw, 0, fw, fh), Color(1, 1, 1, 0.9))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			continue
		var col2 := Color(0.16, 0.17, 0.19, 0.75)
		var l1 := c + Vector2(-w, -w * 0.35 * f - w * 0.1)
		var r1 := c + Vector2(w, -w * 0.35 * f - w * 0.1)
		draw_polyline(PackedVector2Array([l1, c + Vector2(-w * 0.45, -w * 0.2 * f), c, c + Vector2(w * 0.45, -w * 0.2 * f), r1]), col2, 2.0, true)
