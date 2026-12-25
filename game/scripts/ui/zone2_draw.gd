class_name Zone2Draw
extends RefCounted
## Engine-drawn details of zone 2 (brief №18: puzzle details are a layer of the game, the art only a background):
## border motifs of the cups (DIN-01, the cup snapshot), the album photo with the box (LIV-02 stage 3), the sign table
## (LIV-01, the tile sketch), the bus timetable, the painting, the clock dial windows. Shapes differ by FORM, never
## only by colour (slice-02-spec 5.6, designer 1.5). Static helpers over a CanvasItem.

## Motif → [shape, count]. Close relatives differ by form: oak leaves / acorns, open / closed owl eyes, small / large /
## plain gear teeth (the hard border of Veronica's cup differs in one motif — spec 5.6).
const MOTIFS := {
	"vine": ["curl", 3], "wave": ["wave", 3], "oak_leaves": ["leaf", 3], "oak_acorns": ["acorn", 3], "dots": ["dot", 5],
	"rhombs": ["rhomb", 4], "wheat": ["ear", 4], "ivy": ["heart", 3], "plain": ["line", 1], "lace": ["scallop", 5],
	"owl_eyes": ["eye", 2], "owl_eyes_closed": ["eye_shut", 2], "check": ["square", 4], "beads": ["bead", 6],
	"shells": ["shell", 3], "herringbone": ["chevron", 4], "rings": ["ring", 4], "ribbon": ["ribbon", 2],
	"checker": ["checker", 6], "zigzag": ["zigzag", 4], "braid": ["braid", 3], "bricks": ["brick", 4],
	"gear_teeth": ["teeth", 6], "gear_small": ["teeth", 9], "gear_large": ["teeth", 4], "scales": ["scale", 4],
	"lattice": ["lattice", 3], "fringe": ["fringe", 8],
}


## One motif band in `r` (a strip of a cup border or a ring segment).
static func motif(ci: CanvasItem, name: String, r: Rect2, col: Color = UiKit.INK) -> void:
	var m: Array = MOTIFS.get(name, ["dot", 3])
	var shape: String = m[0]
	var n: int = m[1]
	var w := r.size.x / n
	var h := r.size.y
	var lw := maxf(2.0, h * 0.06)
	for i in n:
		var c := Vector2(r.position.x + w * (i + 0.5), r.position.y + h * 0.5)
		var s := minf(w, h) * 0.38
		match shape:
			"curl":
				ci.draw_arc(c, s, PI * 0.2, PI * 1.8, 16, col, lw)
				ci.draw_circle(c + Vector2(s * 0.8, -s * 0.5), lw, col)
			"wave":
				var pts := PackedVector2Array()
				for k in 9:
					var t := k / 8.0
					pts.append(Vector2(c.x - w * 0.5 + w * t, c.y + sin(t * TAU) * s * 0.6))
				ci.draw_polyline(pts, col, lw)
			"leaf":
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s * 0.6, 0), c + Vector2(0, s),
					c + Vector2(-s * 0.6, 0)]), col)
				ci.draw_line(c + Vector2(0, -s), c + Vector2(0, s), UiKit.IVORY, maxf(1.0, lw * 0.5))
			"acorn":
				ci.draw_circle(c + Vector2(0, s * 0.25), s * 0.5, col)
				ci.draw_rect(Rect2(c + Vector2(-s * 0.55, -s * 0.6), Vector2(s * 1.1, s * 0.45)), col)
			"dot":
				ci.draw_circle(c, s * 0.35, col)
			"rhomb":
				ci.draw_polyline(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s * 0.7, 0), c + Vector2(0, s),
					c + Vector2(-s * 0.7, 0), c + Vector2(0, -s)]), col, lw)
			"ear":
				ci.draw_line(c + Vector2(0, s), c + Vector2(0, -s), col, lw)
				for k in 3:
					ci.draw_line(c + Vector2(0, -s * 0.6 + k * s * 0.5), c + Vector2(s * 0.5, -s + k * s * 0.5), col, lw)
			"heart":
				ci.draw_circle(c + Vector2(-s * 0.3, -s * 0.2), s * 0.35, col)
				ci.draw_circle(c + Vector2(s * 0.3, -s * 0.2), s * 0.35, col)
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.62, -s * 0.05), c + Vector2(s * 0.62, -s * 0.05),
					c + Vector2(0, s * 0.8)]), col)
			"line":
				ci.draw_line(Vector2(r.position.x + 6, c.y), Vector2(r.end.x - 6, c.y), col, lw)
			"scallop":
				ci.draw_arc(c + Vector2(0, -s * 0.3), s * 0.6, 0, PI, 12, col, lw)
			"eye":
				ci.draw_arc(c, s * 0.75, 0, TAU, 20, col, lw)
				ci.draw_circle(c, s * 0.3, col)
			"eye_shut":
				ci.draw_arc(c, s * 0.75, 0, TAU, 20, col, lw)
				ci.draw_line(c + Vector2(-s * 0.6, 0), c + Vector2(s * 0.6, 0), col, lw)
			"square":
				ci.draw_rect(Rect2(c - Vector2(s, s) * 0.6, Vector2(s, s) * 1.2), col, false, lw)
			"bead":
				ci.draw_circle(c, s * 0.45, col)
				ci.draw_circle(c, s * 0.18, UiKit.IVORY)
			"shell":
				for k in 3:
					ci.draw_arc(c + Vector2(0, s * 0.5), s * (0.4 + k * 0.25), PI, TAU, 12, col, lw)
			"chevron":
				ci.draw_polyline(PackedVector2Array([c + Vector2(-s * 0.6, -s * 0.5), c + Vector2(0, s * 0.4), c + Vector2(s * 0.6, -s * 0.5)]), col, lw)
			"ring":
				ci.draw_arc(c, s * 0.6, 0, TAU, 20, col, lw)
			"ribbon":
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s, -s * 0.6), c + Vector2(0, 0), c + Vector2(-s, s * 0.6)]), col)
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(s, -s * 0.6), c + Vector2(0, 0), c + Vector2(s, s * 0.6)]), col)
			"checker":
				var q := s * 0.6
				ci.draw_rect(Rect2(c - Vector2(q, q), Vector2(q, q)), col)
				ci.draw_rect(Rect2(c, Vector2(q, q)), col)
			"zigzag":
				ci.draw_polyline(PackedVector2Array([c + Vector2(-w * 0.5, s * 0.5), c + Vector2(-w * 0.25, -s * 0.5),
					c + Vector2(0, s * 0.5), c + Vector2(w * 0.25, -s * 0.5), c + Vector2(w * 0.5, s * 0.5)]), col, lw)
			"braid":
				ci.draw_arc(c + Vector2(-s * 0.3, 0), s * 0.5, -PI * 0.5, PI * 0.5, 10, col, lw)
				ci.draw_arc(c + Vector2(s * 0.3, 0), s * 0.5, PI * 0.5, PI * 1.5, 10, col, lw)
			"brick":
				ci.draw_rect(Rect2(c - Vector2(w * 0.42, s * 0.5), Vector2(w * 0.84, s)), col, false, lw)
			"teeth":
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-w * 0.35, s * 0.6), c + Vector2(-w * 0.2, -s * 0.6),
					c + Vector2(w * 0.2, -s * 0.6), c + Vector2(w * 0.35, s * 0.6)]), col)
			"scale":
				ci.draw_arc(c + Vector2(0, -s * 0.4), s * 0.7, 0, PI, 12, col, lw)
			"lattice":
				ci.draw_line(c + Vector2(-s, -s), c + Vector2(s, s), col, lw)
				ci.draw_line(c + Vector2(-s, s), c + Vector2(s, -s), col, lw)
			"fringe":
				ci.draw_line(c + Vector2(0, -s), c + Vector2(0, s), col, lw)
			_:
				ci.draw_circle(c, s * 0.3, col)


## A cup border: three bands (top, middle, bottom) on ivory.
static func cup_border(ci: CanvasItem, motifs: Array, r: Rect2) -> void:
	ci.draw_rect(r, UiKit.IVORY)
	ci.draw_rect(r, UiKit.INK, false, 3.0)
	var bh := r.size.y / 3.0
	for i in mini(3, motifs.size()):
		motif(ci, str(motifs[i]), Rect2(r.position + Vector2(8, bh * i + 4), Vector2(r.size.x - 16, bh - 8)))


## The album photo of Tarn with the box base towards the camera (LIV-02 stage 3): rosettes of different FORM, the
## owl stamp near one edge, the thumb (big ring) and the index finger (small ring). rows×cols 2×3, or 3×2 (hard).
## On the album photo every rosette is the same plain boss (director, QA M2): the photo gives only PLACES — the player
## turns it by the stamp to find them on the base, whose rosettes differ by form.
const PHOTO_ROSETTE := "boss"


static func photo_rosette(_cell: String) -> String:
	return PHOTO_ROSETTE


const ROSETTES := {"t_left": "circle", "t_mid": "rhomb", "t_right": "star", "b_left": "square", "b_mid": "drop",
	"b_right": "flower"}
const FLOWER_FORMS := ["circle", "rhomb", "star", "square", "drop", "flower"]


## The flower of a base cell rRcC (v2.0: 3×3 / 4×4): the forms differ so the player can name a cell.
static func flower_form(cell: String) -> String:
	var p := BoxLogic.parse_cell(cell)
	return FLOWER_FORMS[posmod((p.x - 1) * 5 + (p.y - 1) * 2, FLOWER_FORMS.size())]


## The album photo of the box (SNAP-LIV-BOXPHOTO, v2.0 5.4): the base n×n of plain bosses, Tarn's fingers on the
## cells of s3_photo (thumb — a thick ring), the owl stamp turned with the box (s3_rotation).
static func box_photo(ci: CanvasItem, v: Dictionary, r: Rect2, sepia: bool = true) -> void:
	ci.draw_rect(r, Color(0.78, 0.68, 0.52) if sepia else UiKit.IVORY)
	ci.draw_rect(r, UiKit.WALNUT, false, 4.0)
	var photo: Dictionary = v.get("s3_photo", {})
	var g := BoxLogic.grid(v)
	var cell := Vector2(r.size.x / (g.y + 1), r.size.y / (g.x + 1))
	var rot := int(v.get("s3_rotation", 0))
	for rr in g.x:
		for cc in g.y:
			var name := BoxLogic.cell(rr + 1, cc + 1)
			var p := r.position + cell * Vector2(cc + 1, rr + 1)
			rosette(ci, photo_rosette(name), p, minf(cell.x, cell.y) * 0.28)
			for finger in photo:
				if str(photo[finger]) == name:
					var big: bool = finger == "thumb"
					ci.draw_arc(p, minf(cell.x, cell.y) * (0.46 if big else 0.38), 0, TAU, 24, UiKit.MAPLE, 6.0 if big else 3.0)
	# the owl stamp marks one edge of the base (stamp.edge left, near the top): turned with the photo
	var st := r.position + Vector2(r.size.x * 0.06, r.size.y * 0.14)
	match posmod(rot / 90, 4):
		1: st = r.position + Vector2(r.size.x * 0.86, r.size.y * 0.06)
		2: st = r.position + Vector2(r.size.x * 0.94, r.size.y * 0.86)
		3: st = r.position + Vector2(r.size.x * 0.14, r.size.y * 0.94)
	SignDraw.draw(ci, "owl", st, minf(cell.x, cell.y) * 0.2, UiKit.WALNUT, Color(0.78, 0.68, 0.52))


static func rosette(ci: CanvasItem, form: String, c: Vector2, s: float, col: Color = UiKit.WALNUT) -> void:
	match form:
		"circle":
			ci.draw_circle(c, s, col)
		"rhomb":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s, 0), c + Vector2(0, s), c + Vector2(-s, 0)]), col)
		"star":
			var pts := PackedVector2Array()
			for k in 10:
				var a := -PI / 2 + TAU * k / 10.0
				pts.append(c + Vector2(cos(a), sin(a)) * (s if k % 2 == 0 else s * 0.45))
			ci.draw_colored_polygon(pts, col)
		"square":
			ci.draw_rect(Rect2(c - Vector2(s, s) * 0.8, Vector2(s, s) * 1.6), col)
		"drop":
			ci.draw_circle(c + Vector2(0, s * 0.25), s * 0.7, col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.6, 0), c + Vector2(0, -s), c + Vector2(s * 0.6, 0)]), col)
		"boss":                      # the plain rosette of the photo: a ring with a dot (all six alike)
			ci.draw_arc(c, s * 0.8, 0, TAU, 24, col, maxf(2.0, s * 0.18))
			ci.draw_circle(c, s * 0.25, col)
		"flower":
			for k in 5:
				var a := TAU * k / 5.0
				ci.draw_circle(c + Vector2(cos(a), sin(a)) * s * 0.5, s * 0.42, col)
		_:
			ci.draw_circle(c, s, col)


## The sign table (LIV-01 result, the tile sketch): sign, its number as dots, its colour sample with the name, side.
static func sign_table(ci: CanvasItem, data: GameData, lang: String, r: Rect2) -> void:
	var font := ThemeDB.fallback_font
	var signs: Array = ["owl", "key", "gear", "moon"]
	var rh := r.size.y / signs.size()
	for i in signs.size():
		var sd := data.sign_def(signs[i])
		var y := r.position.y + rh * (i + 0.5)
		SignDraw.draw(ci, signs[i], Vector2(r.position.x + rh * 0.5, y), rh * 0.36, Color(str(sd.get("color", "#ffffff"))), UiKit.INK)
		for k in int(sd.get("number", 0)):
			ci.draw_circle(Vector2(r.position.x + rh * 1.2 + k * rh * 0.28, y), rh * 0.09, UiKit.INK)
		ci.draw_string(font, Vector2(r.position.x + rh * 2.6, y + rh * 0.15), data.ui("sign." + signs[i], lang) + " · " + str(sd.get("side", "")),
			HORIZONTAL_ALIGNMENT_LEFT, -1, int(rh * 0.36), UiKit.INK)


## Text lines of a snapshot that has no own picture yet (timetable, painting, dial): drawn by the engine (class A).
static func snapshot_text(data: GameData, id: String, level: String, lang: String) -> String:
	match id:
		"SNAP-BUS-SCHEDULE":
			var v := data.values("SNAP-BUS-SCHEDULE", level)
			return "%s\n%s\n%s: %s\n%s: %s" % [data.ui("bus.title", lang), data.ui("bus.stop", lang),
				data.ui("bus.col.out", lang), "  ".join(Array(v.get("to_town", []))),
				data.ui("bus.col.in", lang), "  ".join(Array(v.get("to_gate", [])))]
		"SNAP-HALL-PAINTING":
			var p := data.values("SNAP-HALL-PAINTING", level)
			return "★".repeat(int(p.get("stars", 0))) + "   ☾"
		"SNAP-HALL-DIAL":
			return "10 ○   11 ◠◡   12 —"
		"SNAP-GATE-TAPE":
			var g := data.values("SNAP-GATE-TAPE", level)
			return "%s: %s\n%s: %s" % [data.ui("cu.tape_day", lang).replace("{d}", "14"), "  ".join(Array(g.get("marks_14", []))),
				data.ui("cu.tape_day", lang).replace("{d}", "15"), "  ".join(Array(g.get("marks_15", [])))]
	return ""


static func snapshot_draw(ci: CanvasItem, data: GameData, id: String, level: String, lang: String, r: Rect2) -> void:
	match id:
		"SNAP-LIV-BOXPHOTO":
			box_photo(ci, data.values("PZ-LIV-02", level), r)
		"SNAP-STUDY-CUP":
			var cup: Array = data.values("PZ-DIN-01", level).get("tarn_cup", {}).get(level, [])
			cup_border(ci, cup, Rect2(r.position + r.size * Vector2(0.1, 0.25), r.size * Vector2(0.8, 0.5)))
		"SNAP-TILES-SKETCH":
			ci.draw_rect(r, UiKit.IVORY)
			sign_table(ci, data, lang, r.grow(-16))
		"SNAP-GATE-TAPE":
			gate_tape(ci, data, level, lang, r)
		_:
			ci.draw_rect(r, Color(0.84, 0.78, 0.66))
			ci.draw_rect(r, UiKit.WALNUT, false, 3.0)
			fit_text(ci, snapshot_text(data, id, level, lang), r.grow(-14), 26, UiKit.INK)


## Lines of text in r: at `max_size` one line each as before (36 px apart) when all fit; otherwise wrapped to r's
## width and the size lowered until the whole text fits (QA zone 11 r1 К-2: the timetable cut to «07:2»). Returns the
## size used.
static func fit_text(ci: CanvasItem, txt: String, r: Rect2, max_size: int, col: Color) -> int:
	var font := ThemeDB.fallback_font
	var lines := txt.split("\n")
	var one_line := lines.size() * 36 + 4 <= r.size.y
	for ln in lines:
		one_line = one_line and font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, max_size).x <= r.size.x - 12
	if one_line:
		var y := r.position.y + 26
		for ln in lines:
			ci.draw_string(font, Vector2(r.position.x + 6, y), ln, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 12, max_size, col)
			y += 36
		return max_size
	var size := max_size
	while size > 12 and text_height(txt, r.size.x - 12, size) > r.size.y:
		size -= 1
	var y := r.position.y + font.get_ascent(size)
	for ln in lines:
		ci.draw_multiline_string(font, Vector2(r.position.x + 6, y), ln, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 12, size, -1, col)
		y += font.get_multiline_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 12, size).y + 2
	return size


static func text_height(txt: String, w: float, size: int) -> float:
	var font := ThemeDB.fallback_font
	var h := 0.0
	for ln in txt.split("\n"):
		h += font.get_multiline_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, w, size).y + 2
	return h


## The gate recorder's tape (SNAP-GATE-TAPE, zone 11 GATE-04 К-2; as the close-up of the recorder): paper, the two days
## 14 and 15 October side by side, light rules every 3 hours, a violet pen stroke per opening with its time beside it.
static func gate_tape(ci: CanvasItem, data: GameData, level: String, lang: String, r: Rect2) -> void:
	var p := data.values("SNAP-GATE-TAPE", level)
	var font := ThemeDB.fallback_font
	var ink := Color(0.16, 0.13, 0.11)
	var rule := Color(0.72, 0.36, 0.3, 0.55)
	var pen := Color(0.3, 0.2, 0.55)
	ci.draw_rect(r, Color(0.93, 0.9, 0.82))
	ci.draw_rect(r, UiKit.WALNUT, false, 3.0)
	var fs := int(clampf(r.size.y * 0.13, 14.0, 24.0))
	var y_top := r.position.y + fs + 14.0
	var y_bot := r.end.y - fs - 12.0
	ci.draw_line(Vector2(r.position.x, y_top), Vector2(r.end.x, y_top), rule, 1.0)
	ci.draw_line(Vector2(r.position.x, y_bot), Vector2(r.end.x, y_bot), rule, 1.0)
	var days := [["14", p.get("marks_14", [])], ["15", p.get("marks_15", [])]]
	var half := r.size.x * 0.5
	for di in 2:
		var x0 := r.position.x + half * di
		if di > 0:
			ci.draw_line(Vector2(x0, r.position.y + 3), Vector2(x0, r.end.y - 3), Color(ink, 0.7), 2.0)
		ci.draw_string(font, Vector2(x0 + 8, r.position.y + fs + 6), data.ui("cu.tape_day", lang).replace("{d}", str(days[di][0])),
			HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
		for h in range(3, 24, 3):
			var xh := x0 + half * h / 24.0
			ci.draw_line(Vector2(xh, y_top), Vector2(xh, y_bot), rule, 1.0)
		var marks: Array = days[di][1]
		for i in marks.size():
			var t := str(marks[i])
			var hm := t.split(":")
			var mins := int(hm[0]) * 60 + (int(hm[1]) if hm.size() > 1 else 0)
			var xm := x0 + half * mins / 1440.0
			ci.draw_line(Vector2(xm, y_top + 4), Vector2(xm, y_bot - 4), pen, 4.0)
			var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var tx := xm + 6.0 if xm + 6.0 + tw <= x0 + half - 4.0 else xm - 6.0 - tw     # beside the stroke, inside its day
			var ty := y_bot - 8 - (i % 2) * (fs + 4)
			ci.draw_rect(Rect2(Vector2(tx - 2, ty - fs * 0.8), Vector2(tw + 4, fs)), Color(0.93, 0.9, 0.82))   # no stroke through it
			ci.draw_string(font, Vector2(tx, ty), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, pen)
