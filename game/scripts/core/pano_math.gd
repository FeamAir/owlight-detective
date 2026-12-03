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


## Screen point → view direction. vfov — vertical field of view in degrees.
static func screen_to_dir(pos: Vector2, size: Vector2, cam_yaw: float, cam_pitch: float, vfov: float) -> Vector3:
	var b := basis_for(cam_yaw, cam_pitch)
	var t := tan(deg_to_rad(vfov) * 0.5)
	var aspect := size.x / maxf(size.y, 1.0)
	var nx := pos.x / size.x * 2.0 - 1.0
	var ny := 1.0 - pos.y / size.y * 2.0
	var d: Vector3 = b[0] + b[1] * (nx * t * aspect) + b[2] * (ny * t)
	return d.normalized()


## Direction → screen point. Returns {visible: bool, pos: Vector2}. "visible" = in front of the camera
## (the point may still be outside the screen rectangle).
static func dir_to_screen(dir: Vector3, size: Vector2, cam_yaw: float, cam_pitch: float, vfov: float) -> Dictionary:
	var b := basis_for(cam_yaw, cam_pitch)
	var z := dir.dot(b[0])
	if z <= 0.01:
		return {"visible": false, "pos": Vector2.ZERO}
	var t := tan(deg_to_rad(vfov) * 0.5)
	var aspect := size.x / maxf(size.y, 1.0)
	var nx := dir.dot(b[1]) / (z * t * aspect)
	var ny := dir.dot(b[2]) / (z * t)
	return {"visible": true, "pos": Vector2((nx + 1.0) * 0.5 * size.x, (1.0 - ny) * 0.5 * size.y)}


static func angular_distance(yaw_a: float, pitch_a: float, yaw_b: float, pitch_b: float) -> float:
	var a := dir_from(yaw_a, pitch_a)
	var b := dir_from(yaw_b, pitch_b)
	return rad_to_deg(acos(clampf(a.dot(b), -1.0, 1.0)))


## Pixels per degree near the screen centre.
static func px_per_degree(size: Vector2, vfov: float) -> float:
	return size.y / vfov


## Exact screen pixels per degree at the screen centre of the perspective view (px_per_degree above is the
## average over the height and is ~15 % smaller at 75°). Used for touch targets: 48 dp must be 48 dp on screen.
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


## Direction of the image point uv ((0, 0) top-left … (1, 1) bottom-right) of a sprite_frame.
static func sprite_dir(frame: Dictionary, uv: Vector2) -> Vector3:
	var m: PackedFloat64Array = frame["m"]
	var wq := m[6] * uv.x + m[7] * uv.y + 1.0
	var x := (m[0] * uv.x + m[1] * uv.y + m[2]) / wq
	var y := (m[3] * uv.x + m[4] * uv.y + m[5]) / wq
	return ((frame["basis"] as Basis) * Vector3(x, y, -1.0)).normalized()
