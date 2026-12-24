class_name ValueLayers9
extends RefCounted
## Zone 9 value layers (slice-09-spec 10, «Роспись одна для обеих сборок»): what changes with values is not on the
## painted close-ups — the engine puts it on top, so test and release differ on one painting (ValueLayers.draw calls
## draw() here for the assets below):
##   cu_nurs_drawing      — the crayon wagons in the colours of the answer's signs (Zone9.drawing_signs), car_1…n;
##   cu_nurs_chest        — the signs on the cubes' top faces (PZ-NURS-01 cubes, the player's turns), cube_1…n;
##                          off once the chest is open (patch chest_open);
##   cu_boud_secretaire   — the inlay flowers over the drawers with their petals (PZ-BOUD-01 petals), the 8-petal
##                          decoy on the side (hard, side_decoy);
##   cu_boud_secretaire_board — the grams on the pens' caps and on the counterweight (pens, counterweight; hard —
##                          the unmarked pen has a blank cap);
##   cu_boud_ballerina    — the drawings of the poses round the lid from the key (Zone9Puzzles.boud02_lid; hard — the
##                          crossed one; easy — numbered);
## Not a layer: the handles' scheme of the doll cellar (PZ-CEL-03) — the painted cu_nurs_dollhouse_cellar has no place
## for it in sight (artist 2, 24.12); the snapshot SNAP-DOLL-CELLAR draws it (Zone9Snaps).
## Sprites (artist 2, docs/art/zone9-paint-log.md «Спрайты значений»): res://assets/values_z9/<name>.png, drawn centred
## on the place, square box of the place's size (the sprite keeps its aspect). Where a sprite is not there the engine
## draws a plain stand-in of its own. Names:
##   drawing_wagon_<sign>  a crayon wagon in the sign's colour (8 signs of signs.yaml) — painted;
##   cube_face             a cube's top face, blank (the engine burns the sign on it: the cubes turn) — painted;
##   inlay_flower_<n>      an inlay flower of n petals (1…8) — painted;
##   pen_cap, counterweight — a pen's blank cap, the tray's weight (the grams are engine text) — not painted;
##   ballerina_<face>_<arms>, pose_cross — the dancer drawings and the child's cross (hard) — not painted (12 poses).
## The decoy 8-petal flower of hard is on the secretaire's south end — out of this close-up's sight (artist 2): only
## the BOUD-01 screen shows it.
## Places: fractions of the 1600 × 720 picture, x right, y down, and the place's radius of the picture's height —
## the blockout value anchors projected through the close-up cameras (tools: art_src/value_places.gd), 2026-12-24.
## When the artist repaints a close-up, measure again and change them here.

const SPRITES := "res://assets/values_z9/"

const ASSETS := ["cu_nurs_drawing", "cu_nurs_chest", "cu_boud_secretaire", "cu_boud_secretaire_board",
	"cu_boud_ballerina"]

## cu_nurs_drawing: the six wagon places right of the engine, left to right (the level uses the first n).
const CARS := [Vector3(0.3916, 0.5688, 0.0573), Vector3(0.4515, 0.5688, 0.0573), Vector3(0.5114, 0.5688, 0.0573), Vector3(0.5712, 0.5688, 0.0573), Vector3(0.6311, 0.5688, 0.0573), Vector3(0.691, 0.5688, 0.0573)]
## cu_nurs_chest: the six cube places on the axle, left to right (the level uses the first n).
const CUBES := [Vector3(0.3216, 0.3804, 0.0529), Vector3(0.3929, 0.3804, 0.0529), Vector3(0.4643, 0.3804, 0.0529), Vector3(0.5357, 0.3804, 0.0529), Vector3(0.6071, 0.3804, 0.0529), Vector3(0.6784, 0.3804, 0.0529)]
## cu_boud_secretaire: the flowers over the seven drawers, left to right (the decoy's place — hidden by the side).
const FLOWERS := [Vector3(0.3521, 0.2129, 0.0391), Vector3(0.4014, 0.2129, 0.0391), Vector3(0.4507, 0.2129, 0.0391), Vector3(0.5, 0.2129, 0.0391), Vector3(0.5493, 0.2129, 0.0391), Vector3(0.5986, 0.2129, 0.0391), Vector3(0.6479, 0.2129, 0.0391)]
const DECOY_FLOWER := Vector3(0.6603, 0.2292, 0.0353)
## cu_boud_secretaire_board: the six pens on the board, the counterweight of the tray.
const PENS := [Vector3(0.258, 0.7575, 0.0566), Vector3(0.3535, 0.7575, 0.0566), Vector3(0.4491, 0.7575, 0.0566), Vector3(0.5446, 0.7575, 0.0566), Vector3(0.6401, 0.7575, 0.0566), Vector3(0.7356, 0.7575, 0.0566)]
const WEIGHT := Vector3(0.384, 0.4219, 0.0469)
## cu_boud_ballerina: the five drawing places round the lid, from the key mark (top) on.
const POSES := [Vector3(0.5, 0.2025, 0.0508), Vector3(0.5638, 0.3063, 0.0497), Vector3(0.5381, 0.4649, 0.048), Vector3(0.4619, 0.4649, 0.048), Vector3(0.4362, 0.3063, 0.0497)]
const WOOD := Color(0.8, 0.7, 0.5)
const INK := Color(0.16, 0.11, 0.07)
const BURNT := Color("#3A2414")
const PETAL := Color(0.9, 0.78, 0.55)
const HEART := Color(0.7, 0.45, 0.2)
const LID := Color(0.3, 0.08, 0.12)


static func has_layer(asset: String) -> bool:
	return asset in ASSETS


static func draw(ci: CanvasItem, asset: String, pic: Rect2, font: Font, data: GameData, st: GameState) -> void:
	var lvl := st.difficulty
	match asset:
		"cu_nurs_drawing":
			var cars := Zone9.drawing_signs(data, lvl)
			for i in mini(cars.size(), CARS.size()):
				car(ci, pic, CARS[i], str(cars[i]), data)
		"cu_nurs_chest":
			if st.is_solved("PZ-NURS-01"):
				return                                   # the lid is up (patch chest_open): no cubes on the axle
			var v := data.values("PZ-NURS-01", lvl)
			var tops: Array = Dictionary(st.puzzle_progress.get("PZ-NURS-01", {})).get("tops", [])
			var signs := Zone9Puzzles.nurs01_signs(v, tops)
			for i in mini(signs.size(), CUBES.size()):
				cube(ci, pic, CUBES[i], str(signs[i]))
		"cu_boud_secretaire":
			var v := data.values("PZ-BOUD-01", lvl)
			var petals := Zone9Puzzles._ints(v.get("petals", []))
			for i in mini(petals.size(), FLOWERS.size()):
				flower(ci, pic, FLOWERS[i], petals[i])
		"cu_boud_secretaire_board":
			var v := data.values("PZ-BOUD-01", lvl)
			var pens := Zone9Puzzles._ints(v.get("pens", []))
			var unmarked := int(v.get("unmarked", -1))
			for i in mini(pens.size(), PENS.size()):
				grams(ci, pic, PENS[i], "" if pens[i] == unmarked else "%d" % pens[i], "pen_cap", font)
			grams(ci, pic, WEIGHT, "%d" % int(v.get("counterweight", 0)), "counterweight", font)
		"cu_boud_ballerina":
			lid(ci, pic, Zone9Puzzles.boud02_lid(data.values("PZ-BOUD-02", lvl)),
				bool(data.values("PZ-BOUD-02", lvl).get("numbered", false)), font)


# ------------------------------------------------------------ places and sprites

static func _at(pic: Rect2, p: Vector3) -> Vector2:
	return pic.position + Vector2(p.x * pic.size.x, p.y * pic.size.y)


static func _r(pic: Rect2, p: Vector3) -> float:
	return maxf(3.0, p.z * pic.size.y)


static func sprite_path(name: String) -> String:
	return SPRITES + name + ".png"


## Draws the artist's sprite centred at c in a square of side 2r (aspect kept). false — no sprite yet.
## Loaded sprites stay referenced here: a draw command keeps only the texture's RID, and a texture freed when the
## draw callback returns renders as a white box.
static var _tex: Dictionary = {}


static func sprite(ci: CanvasItem, name: String, c: Vector2, r: float) -> bool:
	if not _tex.has(name):
		var p := sprite_path(name)
		_tex[name] = load(p) if ResourceLoader.exists(p) else null
	var tex: Texture2D = _tex[name]
	if tex == null:
		return false
	var ts := tex.get_size()
	var k := 2.0 * r / maxf(ts.x, ts.y)
	ci.draw_texture_rect(tex, Rect2(c - ts * k * 0.5, ts * k), false)
	return true


# ------------------------------------------------------------ the layers (sprite, or the engine's stand-in)

static func car(ci: CanvasItem, pic: Rect2, p: Vector3, sign: String, data: GameData) -> void:
	var c := _at(pic, p)
	var r := _r(pic, p)
	if sprite(ci, "drawing_wagon_" + sign, c, r):
		return
	var col := Color(str(data.sign_def(sign).get("color", "#888888")))
	var box := Rect2(c - Vector2(r * 0.95, r * 0.7), Vector2(r * 1.9, r * 1.4))
	ci.draw_rect(box, Color(col, 0.85))                                   # crayon fill, the paper shows through
	for k in 4:                                                          # a few crayon strokes on top
		var y := box.position.y + box.size.y * (k + 0.5) / 4.0
		ci.draw_line(Vector2(box.position.x + 2, y), Vector2(box.end.x - 2, y + r * 0.08), col.darkened(0.2), maxf(1.0, r * 0.06))


static func cube(ci: CanvasItem, pic: Rect2, p: Vector3, sign: String) -> void:
	var c := _at(pic, p)
	var r := _r(pic, p)
	if not sprite(ci, "cube_face", c, r):
		ci.draw_rect(Rect2(c - Vector2(r, r) * 0.8, Vector2(r, r) * 1.6), WOOD)
		ci.draw_rect(Rect2(c - Vector2(r, r) * 0.8, Vector2(r, r) * 1.6), INK.lightened(0.2), false, maxf(1.0, r * 0.06))
	SignDraw.draw(ci, sign, c, r * 0.55, BURNT, WOOD)                     # burnt into the face (#3A2414, artist 2)


static func flower(ci: CanvasItem, pic: Rect2, p: Vector3, petals: int) -> void:
	var c := _at(pic, p)
	var r := _r(pic, p)
	if sprite(ci, "inlay_flower_%d" % petals, c, r):
		return
	for k in petals:
		var a := TAU * k / maxf(petals, 1) - PI / 2
		ci.draw_circle(c + Vector2(cos(a), sin(a)) * r * 0.55, r * 0.26, PETAL)
	ci.draw_circle(c, r * 0.24, HEART)


static func grams(ci: CanvasItem, pic: Rect2, p: Vector3, txt: String, cap: String, font: Font) -> void:
	var c := _at(pic, p)
	var r := _r(pic, p)
	sprite(ci, cap, c, r)
	if txt == "":
		return
	var fs := maxi(10, int(r * 1.1))
	var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	ci.draw_string(font, c + Vector2(-w * 0.5 + 1, fs * 0.36 + 1), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.5))
	ci.draw_string(font, c + Vector2(-w * 0.5, fs * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.96, 0.92, 0.82))


## The drawings round the lid: the five places give the circle (centre, radius, which way round); the level's drawings
## (5 or 6 with the crossed one) go round it from the key at the top.
static func lid(ci: CanvasItem, pic: Rect2, items: Array, numbered: bool, font: Font) -> void:
	if items.is_empty() or POSES.size() < 3:
		return
	var pts: Array = POSES.map(func(q: Vector3) -> Vector2: return _at(pic, q))
	var c := Vector2.ZERO
	for q in pts:
		c += q
	c /= pts.size()
	var rad := 0.0
	for q in pts:
		rad += (q as Vector2).distance_to(c)
	rad /= pts.size()
	var a0 := ((pts[0] as Vector2) - c).angle()
	var dir := signf(wrapf(((pts[1] as Vector2) - c).angle() - a0, -PI, PI))
	var fig := minf(rad * TAU / items.size() * 0.42, _r(pic, POSES[0]) * 2.2)
	for i in items.size():
		var p: Vector2 = c + Vector2.from_angle(a0 + dir * TAU * i / items.size()) * rad
		var pose: Array = items[i]["pose"]
		if not sprite(ci, "ballerina_%s_%s" % [pose[0], pose[1]], p, fig * 0.62):
			ci.draw_circle(p, fig * 0.62, LID)
			dancer(ci, p, fig, str(pose[0]), str(pose[1]), Color(0.95, 0.9, 0.86))
		if bool(items[i]["crossed"]) and not sprite(ci, "pose_cross", p, fig * 0.62):
			var blue := Color(0.15, 0.15, 0.6)
			ci.draw_line(p - Vector2(fig, fig) * 0.5, p + Vector2(fig, fig) * 0.5, blue, maxf(2.0, fig * 0.07))
			ci.draw_line(p + Vector2(-fig, fig) * 0.5, p + Vector2(fig, -fig) * 0.5, blue, maxf(2.0, fig * 0.07))
		if numbered:
			var fs := maxi(10, int(fig * 0.4))
			ci.draw_string(font, p + Vector2(fig * 0.5, -fig * 0.4), "%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.98, 0.9, 0.6))


## A dancer stand-in (as on the BOUD-02 screen): the body leans to her side, the hair shows where she faces, the arms
## down / out / up.
static func dancer(ci: CanvasItem, c: Vector2, h: float, face: String, arms: String, col: Color) -> void:
	var lean := {"left": -0.22, "right": 0.22}.get(face, 0.0) as float
	var up := Vector2(sin(lean), -cos(lean))
	var side := up.orthogonal() * -1.0
	var hip := c + Vector2(0, h * 0.12)
	var neck := hip + up * h * 0.38
	var hr := h * 0.15
	var head := neck + up * hr * 1.1
	var ink := Color(0.12, 0.08, 0.06)
	var lw := maxf(h * 0.065, 1.5)
	ci.draw_colored_polygon(PackedVector2Array([hip - side * h * 0.32 + up * h * 0.02, hip + side * h * 0.32 + up * h * 0.02,
		hip + up * h * 0.16]), col)
	ci.draw_line(hip, hip - up * h * 0.38 - side * h * 0.08, col, lw)
	ci.draw_line(hip, hip - up * h * 0.38 + side * h * 0.08, col, lw)
	ci.draw_line(hip, neck, col, lw * 1.4)
	ci.draw_circle(head, hr, col)
	match face:
		"front":
			ci.draw_arc(head, hr * 0.85, PI * 1.1, PI * 1.9, 12, ink, hr * 0.45)
		"back":
			ci.draw_circle(head, hr, ink)
			ci.draw_circle(head + up * hr * 0.95, hr * 0.5, ink)
		"left", "right":
			var back_dir := 1.0 if face == "left" else -1.0
			var pts := PackedVector2Array()
			for k in 13:
				var a := -PI / 2 + PI * k / 12.0
				pts.append(head + Vector2(cos(a) * back_dir, sin(a)) * hr)
			ci.draw_colored_polygon(pts, ink)
	var sh := neck - up * h * 0.03
	var dirs := {"down": [Vector2(-0.45, 0.9), Vector2(0.45, 0.9)], "side": [Vector2(-1, -0.05), Vector2(1, -0.05)],
		"up": [Vector2(-0.4, -1), Vector2(0.4, -1)]}.get(arms, [Vector2(-0.45, 0.9), Vector2(0.45, 0.9)]) as Array
	for dv in dirs:
		var hand := sh + (dv as Vector2).normalized() * h * 0.36
		ci.draw_line(sh, hand, col, lw)
		ci.draw_circle(hand, lw * 0.9, col)
