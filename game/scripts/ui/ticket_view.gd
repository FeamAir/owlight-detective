class_name TicketView
extends Control
## The 1930s railway ticket drawn by code (spec 5.5 п. 8, 14.6; designer.md п. 5; prototype slice01-fixes.html п. 2):
## aged cardboard (a picture, assets/items/ticket_paper) with guilloche, double frame, a stub with perforation, the header band with a fictional emblem (a wheel,
## no real marks), the route in big letters, fields «label + value» (labels — print, values — the cashier's stamp),
## two punch holes and a violet cancel stamp «15.X». Every word is an engine string (RU/EN), nothing is baked into
## a picture. Fields by level: values PZ-GATE-03.ticket.<level> (route, punch, class, fields[] — value | from | raw);
## `from` reads departure / duration_min / legs_min of the same level, so the release values change without
## touching this drawing. There is no «arrival» field on any level (the answer is computed).
## Used on the GATE-03 screen (left of the dial), when examining IT-TICKET and as the document DOC-TICKET.

signal tapped

const BASE := Vector2(1200, 540)
const PAPER := Color("#E4DDB8")
const GREEN := Color("#3E4E3A")
const GUIL := Color("#7d8f6a")
const STAMP := Color("#5B3F86")
const NUM_RED := Color("#A4472F")
const INK := Color("#24313F")
const TILT := -1.2

var level := "normal"
var _v: Dictionary = {}


func setup(lvl: String) -> TicketView:
	level = lvl
	return self


func _ready() -> void:
	_v = Game.data.values("PZ-GATE-03", level)
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)


func _gui_input(ev: InputEvent) -> void:
	if TapCatcher.is_tap(ev):
		accept_event()
		tapped.emit()


## Ticket block of the level from the values.
static func spec_of(v: Dictionary, lvl: String) -> Dictionary:
	return v.get("ticket", {}).get(lvl, {})


## «2 ч 45 мин» from minutes (ticket.fmt.duration {h} {m}); whole hours — ticket.fmt.duration_h «2 ч»,
## under an hour — ticket.fmt.duration_m «6 мин».
static func fmt_duration(minutes: int, lang: String = "") -> String:
	var l := lang if lang != "" else Game.lang()
	var h := minutes / 60
	var m := minutes % 60
	var key := "ticket.fmt.duration"
	if m == 0:
		key = "ticket.fmt.duration_h"
	elif h == 0:
		key = "ticket.fmt.duration_m"
	return Game.data.ui(key, l, {"h": h, "m": m})


## Text of a string key, or a fallback while the writer has not added it yet.
static func tr_or(key: String, fallback: String) -> String:
	var s := Game.t(key)
	return fallback if s.begins_with("[") else s


## Fields as shown: [{id, label, value, style, size, legs: [[label, value]…], corner}] (also used by tests).
static func fields(v: Dictionary, lvl: String) -> Array:
	var out: Array = []
	for f in spec_of(v, lvl).get("fields", []):
		var e := {"id": str(f.get("id", "")), "label": Game.t(str(f.get("label", ""))), "style": str(f.get("style", "print")),
			"size": str(f.get("size", "")), "corner": bool(f.get("corner", false)), "value": "", "legs": []}
		if f.has("value"):
			e["value"] = Game.t(str(f["value"]))
		elif f.has("raw"):
			e["value"] = str(f["raw"])
		elif f.has("from"):
			var src := str(f["from"])
			var val: Variant = v.get(src)
			if src == "legs_min" and typeof(val) == TYPE_ARRAY:
				var labels: Array = f.get("legs_labels", [])
				for i in val.size():
					e["legs"].append([Game.t(str(labels[i])) if i < labels.size() else "", fmt_duration(int(val[i]))])
			elif src.ends_with("_min"):
				e["value"] = fmt_duration(int(val))
			else:
				e["value"] = str(val)
		out.append(e)
	return out


func _font() -> Font:
	return ThemeDB.fallback_font


func _text(p: Vector2, s: String, fs: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, bold := false) -> void:
	var f := _font()
	if bold:
		draw_string_outline(f, p, s, align, w, fs, 2, col)
	draw_string(f, p, s, align, w, fs, col)


func _draw() -> void:
	var k := minf(size.x / BASE.x, size.y / BASE.y)
	var off := (size - BASE * k) * 0.5
	# shadow, then the ticket turned by −1.2°
	draw_set_transform(off + Vector2(10, 12) * k + BASE * k * 0.5, deg_to_rad(TILT), Vector2(k, k))
	draw_rect(Rect2(-BASE * 0.5, BASE), Color(0, 0, 0, 0.35))
	draw_set_transform(off + BASE * k * 0.5, deg_to_rad(TILT), Vector2(k, k))
	var o := -BASE * 0.5
	var paper := _paper()
	if paper:
		# round 4: aged cardboard with grain and foxing (assets/items/ticket_paper) instead of a flat colour
		draw_texture_rect(paper, Rect2(o, BASE), false)
	else:
		draw_rect(Rect2(o, BASE), PAPER)
	_guilloche(o)
	draw_rect(Rect2(o + Vector2(14, 14), BASE - Vector2(28, 28)), GREEN, false, 3.0)
	draw_rect(Rect2(o + Vector2(22, 22), BASE - Vector2(44, 44)), GREEN, false, 1.0)
	var sp := spec_of(_v, level)
	var fl := fields(_v, level)
	var by_id := {}
	for f in fl:
		by_id[f["id"]] = f
	# --- the stub with perforation
	var stub_w := 230.0
	var px := o.x + stub_w
	var y := o.y + 18.0
	while y < o.y + BASE.y - 18.0:
		draw_circle(Vector2(px, y), 3.0, GREEN)
		y += 11.0
	var sc := o.x + stub_w * 0.5 + 6.0
	var row := o.y + 90.0
	if by_id.has("ticket_no"):
		_text(Vector2(sc - 110, row), "№ " + str(by_id["ticket_no"]["value"]), 34, NUM_RED, HORIZONTAL_ALIGNMENT_CENTER, 220, true)
		row += 60.0
	if by_id.has("carriage") and by_id.has("seat"):
		_text(Vector2(sc - 110, row), "%s · %s" % [by_id["carriage"]["value"], by_id["seat"]["value"]], 30, INK, HORIZONTAL_ALIGNMENT_CENTER, 220, true)
		row += 54.0
	var punch: Dictionary = sp.get("punch", {})
	var punch_txt := "%d %s" % [int(punch.get("day", 0)), str(punch.get("month_roman", ""))]
	_text(Vector2(sc - 110, row), punch_txt, 32, INK, HORIZONTAL_ALIGNMENT_CENTER, 220, true)
	var rc := Vector2(sc, o.y + BASE.y - 120.0)
	draw_arc(rc, 62, 0, TAU, 48, GREEN, 4.0)
	draw_arc(rc, 52, 0, TAU, 48, GREEN, 1.5)
	if sp.has("class"):
		_text(rc + Vector2(-60, 12), Game.t(str(sp["class"])), 30, GREEN, HORIZONTAL_ALIGNMENT_CENTER, 120, true)
	else:
		_wheel(rc, 34.0, GREEN)
	# --- header band: emblem + railway name + «passenger ticket»
	var hx := o.x + stub_w + 26.0
	var hw := BASE.x - stub_w - 26.0 - 40.0
	draw_rect(Rect2(Vector2(hx, o.y + 34), Vector2(hw, 66)), GREEN)
	_wheel(Vector2(hx + 40, o.y + 67), 24.0, PAPER)
	var head := tr_or("ticket.railway", "Железная дорога" if Game.lang() == "ru" else "Railway").to_upper() + "  ·  " + \
		tr_or("ticket.header", "Билет пассажирский" if Game.lang() == "ru" else "Passenger ticket").to_upper()
	var hfs := UiKit.fit_font_size(head, hw - 100, 40, 30, 18, _font())
	_text(Vector2(hx + 80, o.y + 67 + hfs * 0.35), head, hfs, PAPER, HORIZONTAL_ALIGNMENT_LEFT, hw - 100)
	# --- route in big letters
	var route := Game.t(str(sp.get("route", "ticket.val.route_direct")))
	var rw := hw - 20.0 - (300.0 if by_id.has("ticket_no") else 0.0)
	var rfs := UiKit.fit_font_size(route.to_upper(), rw, 60, 44, 22, _font())
	_text(Vector2(hx + 10, o.y + 160), route.to_upper(), rfs, INK, HORIZONTAL_ALIGNMENT_LEFT, rw, true)
	# --- fields: label (print) over value (stamp); large fields bigger; the legs table across; corner number red
	var col_w := (hw - 20.0) / 3.0
	var cx := 0
	var cy := o.y + 200.0
	var side := Vector2(-1, -1)           # after the legs table the remaining fields stack to its right
	for f in fl:
		if f["corner"] or f["id"] in ["ticket_no", "carriage", "seat"] and by_id.has("ticket_no"):
			continue
		if not f["legs"].is_empty():
			if cx > 0:
				cy += 112.0
				cx = 0
			var tb := Rect2(Vector2(hx + 10, cy), Vector2(col_w * 2.2, 40.0 * f["legs"].size() + 40.0))
			draw_rect(tb, GREEN, false, 1.5)
			_text(tb.position + Vector2(12, 28), str(f["label"]).to_upper(), 22, GREEN)
			draw_line(tb.position + Vector2(0, 38), tb.position + Vector2(tb.size.x, 38), GREEN, 1.0)
			var ly := tb.position.y + 38.0
			for lg in f["legs"]:
				ly += 40.0
				_text(Vector2(tb.position.x + 12, ly - 9), str(lg[0]), 26, INK, HORIZONTAL_ALIGNMENT_LEFT, col_w * 1.4)
				_text(Vector2(tb.position.x + col_w * 1.45, ly - 9), str(lg[1]), 28, INK, HORIZONTAL_ALIGNMENT_LEFT, col_w * 0.75, true)
			side = Vector2(tb.end.x + 24.0, tb.position.y)
			continue
		var large: bool = f["size"] == "large"
		var x := hx + 10 + cx * col_w
		var y0 := cy
		var w := col_w - 10
		if side.x > 0.0:
			x = side.x
			y0 = side.y
			w = o.x + BASE.x - 40.0 - side.x
			side.y += 84.0
		_text(Vector2(x, y0 + 28), str(f["label"]).to_upper(), 28, GREEN, HORIZONTAL_ALIGNMENT_LEFT, w)
		var vfs := 58 if large else 42
		vfs = UiKit.fit_font_size(str(f["value"]), w - 2, vfs + 10, vfs, 26, _font())
		_text(Vector2(x, y0 + 32 + vfs), str(f["value"]), vfs, INK if f["style"] == "stamp" else GREEN.darkened(0.3), HORIZONTAL_ALIGNMENT_LEFT, w, f["style"] == "stamp")
		if side.x > 0.0:
			continue
		cx += 1
		if cx >= 3:
			cx = 0
			cy += 112.0
	if by_id.has("ticket_no"):
		# hard: the red typographic number top right, in the route row (and on the stub) — a decoy «09:15»
		var tn: Dictionary = by_id["ticket_no"]
		_text(Vector2(o.x + BASE.x - 360, o.y + 128), str(tn["label"]).to_upper(), 22, GREEN, HORIZONTAL_ALIGNMENT_RIGHT, 320)
		_text(Vector2(o.x + BASE.x - 360, o.y + 172), "№ " + str(tn["value"]), 44, NUM_RED, HORIZONTAL_ALIGNMENT_RIGHT, 320, true)
	# --- conductor's punch: two holes and the violet cancel stamp
	var ph := Vector2(o.x + stub_w * 0.5 - 13.0, o.y + BASE.y - 214)     # punched through the stub
	for dx in [0.0, 38.0]:
		draw_circle(ph + Vector2(dx, 0), 14, UiKit.WALNUT)
		draw_arc(ph + Vector2(dx, 0), 14, 0, TAU, 20, Color(0, 0, 0, 0.5), 2.0)
	draw_set_transform(off + BASE * k * 0.5 + (Vector2(o.x + BASE.x - 120, o.y + BASE.y - 90)).rotated(deg_to_rad(TILT)) * k, deg_to_rad(TILT - 14.0), Vector2(k, k))
	var stamp := Color(STAMP, 0.75)
	draw_arc(Vector2.ZERO, 62, 0, TAU, 48, stamp, 5.0)
	draw_arc(Vector2.ZERO, 48, 0, TAU, 48, stamp, 2.0)
	_text(Vector2(-60, 12), "%d.%s" % [int(punch.get("day", 0)), str(punch.get("month_roman", ""))], 30, stamp, HORIZONTAL_ALIGNMENT_CENTER, 120, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static var _paper_tex: Texture2D
static var _paper_done := false


static func _paper() -> Texture2D:
	if not _paper_done:
		_paper_done = true
		const P := "res://assets/items/ticket_paper.webp"
		_paper_tex = load(P) as Texture2D if ResourceLoader.exists(P) else null
	return _paper_tex


func _guilloche(o: Vector2) -> void:
	for fam in 2:
		var amp := 7.0 if fam == 0 else 5.0
		var per := 48.0
		var a := 0.28 if fam == 0 else 0.16
		var y := o.y + 8.0 + fam * 4.0
		while y < o.y + BASE.y - 4.0:
			var pts := PackedVector2Array()
			var x := o.x
			while x <= o.x + BASE.x:
				pts.append(Vector2(x, y + sin((x - o.x) / per * TAU + fam * 1.3) * amp))
				x += 8.0
			draw_polyline(pts, Color(GUIL, a), 1.2)
			y += 16.0


func _wheel(c: Vector2, r: float, col: Color) -> void:
	draw_arc(c, r, 0, TAU, 32, col, 3.0)
	draw_circle(c, r * 0.18, col)
	for kk in 4:
		var ang := PI * kk / 4.0
		draw_line(c + Vector2.from_angle(ang) * r, c - Vector2.from_angle(ang) * r, col, 2.0)


## The ticket on the whole screen (tap on the ticket on the GATE-03 screen; spec 5.5 п. 8: ≥ 80 % of the width).
static func full_view(lvl: String) -> Overlay:
	var ov := Overlay.new()
	ov.add_child(UiKit.dim_layer(0.85))
	var t := TicketView.new().setup(lvl)
	t.anchor_left = 0.06; t.anchor_right = 0.94; t.anchor_top = 0.04; t.anchor_bottom = 0.82
	t.tapped.connect(ov.close)
	ov.add_child(t)
	ov.add_back_button()
	return ov
