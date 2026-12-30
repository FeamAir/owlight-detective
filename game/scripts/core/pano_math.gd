class_name PanoMath
extends RefCounted
## Math of the 360° view. Pure functions, used by the panorama shader contract and unit tests.
##
## Angles (data contract, game/data/README.md):
##   yaw   0° = forward (entry direction of a viewpoint), grows clockwise seen from above (90° = right).
##   pitch up is positive, -90..90.
## World axes: forward = -Z, right = +X, up = +Y.
## Equirectangular image: u = 0.5 + yaw/360, v = 0.5 - pitch/180 (image centre = yaw 0).


static func wrap_yaw(yaw: float) -> float:
	var y := fmod(yaw, 360.0)
	if y < 0.0:
		y += 360.0
	return y


## Signed shortest difference b - a in degrees, -180..180.
static func yaw_delta(a: float, b: float) -> float:
	var d := fmod(b - a + 540.0, 360.0) - 180.0
	return d


static func dir_from(yaw_deg: float, pitch_deg: float) -> Vector3:
	var y := deg_to_rad(yaw_deg)
	var p := deg_to_rad(pitch_deg)
	return Vector3(sin(y) * cos(p), sin(p), -cos(y) * cos(p))


## Returns Vector2(yaw 0..360, pitch -90..90).
static func yaw_pitch_from(dir: Vector3) -> Vector2:
	var d := dir.normalized()
	var yaw := rad_to_deg(atan2(d.x, -d.z))
	var pitch := rad_to_deg(asin(clampf(d.y, -1.0, 1.0)))
	return Vector2(wrap_yaw(yaw), pitch)


static func uv_from(yaw_deg: float, pitch_deg: float) -> Vector2:
	var y := yaw_deg
	if y > 180.0:
		y -= 360.0
	return Vector2(0.5 + y / 360.0, 0.5 - pitch_deg / 180.0)


## Camera basis [forward, right, up] for a camera looking at (yaw, pitch). No roll.
static func basis_for(cam_yaw: float, cam_pitch: float) -> Array:
	var f := dir_from(cam_yaw, cam_pitch)
	var r := dir_from(cam_yaw + 90.0, 0.0)
	var u := r.cross(f)
	return [f, r, u]


## Projection of the view (owner, 04.12.2026: on a 2340×1080 phone the rectilinear view at vfov 75° is ~118° wide and
## stretches what stands near the left/right edge). Variants, switched by PROJECTION (one place for the shader and every
## layer — the view passes view_projection() to the shader and to all the functions below):
##   max_hfov — cap of the horizontal field (degrees, at the screen's middle row; 0 = none): on a wide screen the
##              vertical field shrinks so the width shows at most this angle; a narrower screen keeps vfov;
##   pannini  — d of the generalized Pannini projection (0 = rectilinear): vertical lines stay straight, the edges
##              are squeezed instead of stretched (d = 1: shapes on the horizon keep their proportions).
## "rect" is the projection before 04.12 (kept for comparison until the owner decides).
const PROJECTIONS := {
	"rect": {"max_hfov": 0.0, "pannini": 0.0},
	"A": {"max_hfov": 100.0, "pannini": 0.0},
	"B": {"max_hfov": 0.0, "pannini": 0.8},
	"C": {"max_hfov": 105.0, "pannini": 0.5},
}
const PROJECTION := "B"
## The variant in use (screenshot / comparison scripts may switch it; the game uses PROJECTION).
static var projection := PROJECTION


## Effective projection of a view of `size` asked for vertical field `vfov`: Vector2(vfov actually used, Pannini d).
static func view_projection(size: Vector2, vfov: float, variant: String = "") -> Vector2:
	var pv: Dictionary = PROJECTIONS.get(variant if variant != "" else projection, PROJECTIONS["rect"])
	var d := float(pv["pannini"])
	var cap := float(pv["max_hfov"])
	var v := vfov
	if cap > 0.0 and size.y > 0.0:
		# half-width on the projection plane that shows cap/2 at the middle row → the vertical field of that screen
		var ph := deg_to_rad(cap * 0.5)
		var x_edge := (d + 1.0) * sin(ph) / (d + cos(ph))
		v = minf(vfov, rad_to_deg(2.0 * atan(x_edge / (size.x / size.y))))
	return Vector2(v, d)


## Horizontal field of the view (degrees, at the middle row) for vfov and Pannini d.
static func hfov(size: Vector2, vfov: float, d: float = 0.0) -> float:
	var x := tan(deg_to_rad(vfov) * 0.5) * size.x / maxf(size.y, 1.0)
	return rad_to_deg(2.0 * _pannini_inv(x, d).x)


## Pannini plane point (X) → Vector2(azimuth φ in radians, S = (d+1)/(d+cos φ)) at the middle row. d = 0: rectilinear.
static func _pannini_inv(x: float, d: float) -> Vector2:
	if d <= 0.0:
		return Vector2(atan(x), sqrt(1.0 + x * x))
	var k := x * x / ((d + 1.0) * (d + 1.0))
	var c := (-k * d + sqrt(1.0 + k * (1.0 - d * d))) / (k + 1.0)
	return Vector2(signf(x) * acos(clampf(c, -1.0, 1.0)), (d + 1.0) / (d + c))


## Per-viewpoint projection (decision 52, 06.12: the street gets a level camera, the house keeps the turn).
## viewpoints.yaml `projection: {pannini: d, squeeze: s, pitch: shift}`; absent — the game's variant (PROJECTION).
##   pannini — Pannini d (overrides the variant's);
##   squeeze — s, 0..1: vertical compression of Sharpless' generalized Pannini, Y = tan θ · ((1 − s)·S + s / cos φ):
##             s = 1 keeps every horizontal line of a wall facing the camera straight, s = 0 — the plain Pannini;
##   pitch   — "turn" (default): the camera turns up/down, Pannini is taken in the tilted camera;
##             "shift": the camera stays level and looking up/down moves the image (Y − tan pitch): verticals stay
##             vertical at any pitch — the eaves of the street (owner, ALLEY-1 «кольцевое» крыло).
## Returns {d, s, shift}; d < 0 — keep the variant's d.
static func view_mode(proj: Variant) -> Dictionary:
	var m := {"d": -1.0, "s": 0.0, "shift": false}
	if proj is Dictionary:
		var pj: Dictionary = proj
		if pj.has("pannini"):
			m["d"] = float(pj["pannini"])
		m["s"] = clampf(float(pj.get("squeeze", 0.0)), 0.0, 1.0)
		m["shift"] = str(pj.get("pitch", "turn")) == "shift"
	return m


## Vertical scale of the projection at azimuth φ (radians) for Pannini S (its value at φ) and squeeze s.
static func _sy(phi: float, big_s: float, sq: float) -> float:
	if sq <= 0.0:
		return big_s
	return (1.0 - sq) * big_s + sq / maxf(cos(phi), 1e-4)


## Screen point → view direction. vfov — vertical field of view in degrees (at the middle column), d — Pannini d,
## sq — vertical squeeze, shift — level camera with the pitch as an image shift (view_mode).
## The shader (panorama.gdshader, fragment) does the same.
static func screen_to_dir(pos: Vector2, size: Vector2, cam_yaw: float, cam_pitch: float, vfov: float, d: float = 0.0,
		sq: float = 0.0, shift: bool = false) -> Vector3:
	var b := basis_for(cam_yaw, 0.0 if shift else cam_pitch)
	var t := tan(deg_to_rad(vfov) * 0.5)
	var aspect := size.x / maxf(size.y, 1.0)
	var nx := pos.x / size.x * 2.0 - 1.0
	var ny := 1.0 - pos.y / size.y * 2.0
	var px := nx * t * aspect
	var py := ny * t
	if shift:
		py += tan(deg_to_rad(cam_pitch))
	if d <= 0.0 and sq <= 0.0:
		var r: Vector3 = b[0] + b[1] * px + b[2] * py
		return r.normalized()
	var a := _pannini_inv(px, d)
	# camera frame: horizontal unit (sin φ, cos φ), height tan θ = Y / Sy
	var dd: Vector3 = b[0] * cos(a.x) + b[1] * sin(a.x) + b[2] * (py / _sy(a.x, a.y, sq))
	return dd.normalized()


## Direction → screen point. Returns {visible: bool, pos: Vector2}. "visible" = in front of the camera
## (the point may still be outside the screen rectangle). d, sq, shift — as screen_to_dir.
static func dir_to_screen(dir: Vector3, size: Vector2, cam_yaw: float, cam_pitch: float, vfov: float, d: float = 0.0,
		sq: float = 0.0, shift: bool = false) -> Dictionary:
	var b := basis_for(cam_yaw, 0.0 if shift else cam_pitch)
	var z := dir.dot(b[0])
	if z <= 0.01:
		return {"visible": false, "pos": Vector2.ZERO}
	var t := tan(deg_to_rad(vfov) * 0.5)
	var aspect := size.x / maxf(size.y, 1.0)
	var x := dir.dot(b[1])
	var y := dir.dot(b[2])
	var px := x / z
	var py := y / z
	if d > 0.0 or sq > 0.0:
		var hn := sqrt(x * x + z * z)
		var c := z / hn
		var big_s := (d + 1.0) / (d + c) if d > 0.0 else 1.0 / c
		px = big_s * x / hn
		py = (y / hn) * _sy(atan2(x, z), big_s, sq)
	if shift:
		py -= tan(deg_to_rad(cam_pitch))
	var nx := px / (t * aspect)
	var ny := py / t
	return {"visible": true, "pos": Vector2((nx + 1.0) * 0.5 * size.x, (1.0 - ny) * 0.5 * size.y)}


static func angular_distance(yaw_a: float, pitch_a: float, yaw_b: float, pitch_b: float) -> float:
	var a := dir_from(yaw_a, pitch_a)
	var b := dir_from(yaw_b, pitch_b)
	return rad_to_deg(acos(clampf(a.dot(b), -1.0, 1.0)))


## Pixels per degree, average over the screen height (vfov — the effective one of view_projection).
static func px_per_degree(size: Vector2, vfov: float) -> float:
	return size.y / vfov


## Exact screen pixels per degree at the screen centre of the perspective view (px_per_degree above is the
## average over the height and is ~15 % smaller at 75°). Used for touch targets: 48 dp must be 48 dp on screen.
## The same for every Pannini d (the projection is rectilinear at the centre), and away from the centre both
## projections only magnify (test_pano_math: touch scale), so a 48 dp target is at least 48 dp anywhere.
static func px_per_degree_centre(size: Vector2, vfov: float) -> float:
	return size.y * 0.5 / tan(deg_to_rad(vfov) * 0.5) * PI / 180.0


## A projected point (dir_to_screen result) worth drawing: in front of the camera, finite and on screen within
## margin px. Points just in front of the camera plane project to ~1e5–1e6 px; there float precision breaks the
## polygons («Invalid polygon data, triangulation failed», QA zone1-gate-r5 М9).
static func on_screen(s: Dictionary, size: Vector2, margin: float) -> bool:
	var p: Vector2 = s["pos"]
	return bool(s["visible"]) and p.is_finite() and Rect2(Vector2.ZERO, size).grow(margin).has_point(p)


## Perspective frame of a sprite (figure / item layer) placed by its angular box: centre (yaw, pitch), w × h degrees.
## The corners stay where the flat quad of the old drawing put them (yaw ± w/2, pitch ± h/2 — the painted layers
## and the tap/occlusion checks are fitted to them); inside, the image is mapped by the homography between the unit
## square and those corners on the plane of a pinhole camera aimed at the centre — the camera render_layers.gd /
## render_people.gd took the sprite with — so it keeps its perspective at the edge of the frame. grow_up stretches
## the box up from its bottom edge (the figures' breath).
static func sprite_frame(yaw: float, pitch: float, w: float, h: float, grow_up: float = 1.0) -> Dictionary:
	var h2 := h * grow_up
	var cp := pitch + (h2 - h) * 0.5
	var bas := Basis.looking_at(dir_from(yaw, pitch), Vector3.UP)
	var inv := bas.inverse()
	var q: Array[Vector2] = []
	for c in [Vector2(-0.5, 0.5), Vector2(0.5, 0.5), Vector2(0.5, -0.5), Vector2(-0.5, -0.5)]:   # TL TR BR BL
		var l := inv * dir_from(yaw + c.x * w, cp + c.y * h2)
		var z := maxf(-l.z, 1e-4)
		q.append(Vector2(l.x / z, l.y / z))
	# unit square (u right, v down) → quad q: Heckbert's square-to-quad projective map
	var dx1 := q[1].x - q[2].x
	var dx2 := q[3].x - q[2].x
	var dx3 := q[0].x - q[1].x + q[2].x - q[3].x
	var dy1 := q[1].y - q[2].y
	var dy2 := q[3].y - q[2].y
	var dy3 := q[0].y - q[1].y + q[2].y - q[3].y
	var den := dx1 * dy2 - dx2 * dy1
	var g := 0.0
	var hh := 0.0
	if absf(den) > 1e-12:
		g = (dx3 * dy2 - dx2 * dy3) / den
		hh = (dx1 * dy3 - dx3 * dy1) / den
	var m := PackedFloat64Array([q[1].x - q[0].x + g * q[1].x, q[3].x - q[0].x + hh * q[3].x, q[0].x,
		q[1].y - q[0].y + g * q[1].y, q[3].y - q[0].y + hh * q[3].y, q[0].y, g, hh])
	return {"basis": bas, "m": m}


## Frame of a patch layer by the camera it was rendered with (patch_layers.yaml `cam`, tools/render_patches.sh): a
## pinhole aimed at (yaw, pitch), tangents of its half fov tx / ty, the layer a crop rect [u0, v0, u1, v1] of its
## picture. Exact for any width — the corner quad of sprite_frame drifts up to 3° on wide layers (QA zone 4: the
## dinner table doubled). Same {"basis", "m"} as sprite_frame (an affine m), read by sprite_dir.
static func cam_frame(cam: Dictionary) -> Dictionary:
	var bas := Basis.looking_at(dir_from(float(cam["yaw"]), float(cam["pitch"])), Vector3.UP)
	var r: Array = cam["rect"]
	var tx := float(cam["tx"])
	var ty := float(cam["ty"])
	var u0 := float(r[0])
	var v0 := float(r[1])
	var m := PackedFloat64Array([2.0 * (float(r[2]) - u0) * tx, 0.0, (2.0 * u0 - 1.0) * tx,
		0.0, -2.0 * (float(r[3]) - v0) * ty, (1.0 - 2.0 * v0) * ty, 0.0, 0.0])
	return {"basis": bas, "m": m}


## The image point uv of a direction in a sprite_frame / cam_frame — the inverse of sprite_dir; Vector2(-1, -1) when
## the direction is behind the frame. uv outside 0…1 — outside the image (tap tests of people, explore_screen).
static func sprite_uv(frame: Dictionary, d: Vector3) -> Vector2:
	var l := (frame["basis"] as Basis).inverse() * d
	if -l.z <= 1e-6:
		return Vector2(-1.0, -1.0)
	var px := l.x / -l.z
	var py := l.y / -l.z
	var m: PackedFloat64Array = frame["m"]
	# (x w, y w, w) = M (u, v, 1) with M = [[m0 m1 m2] [m3 m4 m5] [m6 m7 1]] → (u, v, 1) ~ M⁻¹ (px, py, 1)
	var a := m[0]; var b := m[1]; var c := m[2]
	var dd := m[3]; var e := m[4]; var f := m[5]
	var g := m[6]; var h := m[7]; var i := 1.0
	var A := e * i - f * h
	var B := -(dd * i - f * g)
	var C := dd * h - e * g
	var det := a * A + b * B + c * C
	if absf(det) < 1e-12:
		return Vector2(-1.0, -1.0)
	var u := (A * px + (-(b * i - c * h)) * py + (b * f - c * e)) / det
	var v := (B * px + (a * i - c * g) * py + (-(a * f - c * dd))) / det
	var w := (C * px + (-(a * h - b * g)) * py + (a * e - b * dd)) / det
	if absf(w) < 1e-12:
		return Vector2(-1.0, -1.0)
	return Vector2(u / w, v / w)


## Direction of the image point uv ((0, 0) top-left … (1, 1) bottom-right) of a sprite_frame.
static func sprite_dir(frame: Dictionary, uv: Vector2) -> Vector3:
	var m: PackedFloat64Array = frame["m"]
	var wq := m[6] * uv.x + m[7] * uv.y + 1.0
	var x := (m[0] * uv.x + m[1] * uv.y + m[2]) / wq
	var y := (m[3] * uv.x + m[4] * uv.y + m[5]) / wq
	return ((frame["basis"] as Basis) * Vector3(x, y, -1.0)).normalized()
