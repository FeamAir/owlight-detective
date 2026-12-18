class_name Zone7Snaps
extends RefCounted
## The zone-7 notebook snapshots that carry values (QA zone 7 paint r1 С-6): drawn by the engine, so the picture is the
## thing the snapshot is about and its numbers follow the values profile — the painted close-ups (cu_arch_skylight:
## the window, cu_arch_stove: the stove) do not show them.
##   SNAP-ARCH-PATENT  — the patent on the light: its grid, the two pinholes, Tarn's owl mark, the scraped patch, and the
##                       fragment's tracing laid on it where it fits (PZ-ARCH-03 target) — what ARCH-03 proved.
##   SNAP-ARCH-INVOICE — the two invoices side by side: the burnt copy (sum_true) and the folder's (sum_altered); the
##                       sums and the signatures differ (PZ-ARCH-04). The folder's copy carries Felix's stamp
##                       «Рег. № {felix_reg_no}» (decision 71 п. 6, PZ-SEC-02.all.felix_reg_no); the burnt copy's corner
##                       there (bottom right) is burned off — the stamp is not a field of the comparison, the answer stays [sum, signature].
##   SNAP-BLUEPRINT    — (zone 6, kept in zone 7 when the fragment goes to Ida) the two tracings of WORK-05 laid one on
##                       the other where they fit (PZ-WORK-05 sheets.target): the owl, the pendulum and the wheel whole —
##                       the painted light table (cu_work_lighttable) is empty.
## The tower photographs (SNAP-ARCH-TOWER-OLD / -LATE) are pictures: assets/snap/arch_tower_*.jpg (make_tower_photos.py).

const IDS := ["SNAP-ARCH-PATENT", "SNAP-ARCH-INVOICE", "SNAP-BLUEPRINT"]
const PAPER := Color(0.93, 0.9, 0.8)
const BURNT := Color(0.8, 0.72, 0.56)
const TRACE := Color(0.16, 0.32, 0.62)
const TRACE_A := Color(0.55, 0.2, 0.15)


static func handles(id: String) -> bool:
	return id in IDS


static func draw(ci: CanvasItem, data: GameData, id: String, level: String, r: Rect2) -> void:
	match id:
		"SNAP-ARCH-PATENT":
			_patent(ci, data.values("PZ-ARCH-03", level), r)
		"SNAP-ARCH-INVOICE":
			_invoices(ci, data.values("PZ-ARCH-04", level), r, Zone7.felix_reg_no(data))
		"SNAP-BLUEPRINT":
			_tracings(ci, data.values("PZ-WORK-05", level), r)


static func _cell(org: Vector2, cs: float, x: int, y: int) -> Rect2:
	return Rect2(org + Vector2(x, y) * cs, Vector2(cs, cs))


static func _patent(ci: CanvasItem, v: Dictionary, r: Rect2) -> void:
	ci.draw_rect(r, Color(0.16, 0.14, 0.12))
	var g: Array = v.get("grid", [7, 7])
	var gx := int(g[0])
	var gy := int(g[1])
	var cs := minf((r.size.x - 40) / gx, (r.size.y - 40) / gy)
	var org := r.get_center() - Vector2(gx, gy) * cs * 0.5
	ci.draw_rect(Rect2(org, Vector2(gx, gy) * cs).grow(cs * 0.25), PAPER)                    # the patent sheet, lit
	for x in gx:
		for y in gy:
			ci.draw_rect(_cell(org, cs, x, y), Color(0.3, 0.28, 0.22, 0.25), false, 1.0)
	var pin_r := maxf(4.0, cs * 0.09)
	for p in Zone7Puzzles.arch03_pins(v):
		var pc := _cell(org, cs, p.x, p.y).get_center()
		ci.draw_circle(pc, pin_r + 2.0, Color(1, 1, 1, 0.8))
		ci.draw_circle(pc, pin_r, UiKit.INK)
	var marks := Zone7Puzzles.arch03_marks(v)
	if marks.has("owl_circle"):
		_sign(ci, _cell(org, cs, marks["owl_circle"].x, marks["owl_circle"].y).get_center(), cs * 0.3, "owl_circle", UiKit.INK, PAPER)
	if marks.has("scraped"):                                                                # the scraped second mark
		var sr := _cell(org, cs, marks["scraped"].x, marks["scraped"].y).grow(-cs * 0.14)
		ci.draw_rect(sr, Color(1, 1, 1, 0.75))
		ci.draw_rect(sr, Color(0.3, 0.28, 0.22, 0.35), false, 1.5)
	var pos := Zone6Puzzles._pos(v.get("target", {}))                                       # the fragment where it fits
	var pts: Array = []
	for p in v.get("fragment", []):
		var t := Zone7Puzzles.transform(p["at"], int(pos["rot"]), bool(pos["flip"]))
		pts.append([_cell(org, cs, t.x + int(pos["cell"][0]), t.y + int(pos["cell"][1])).get_center(), str(p["f"])])
	if pts.is_empty():
		return
	var box := Rect2(pts[0][0], Vector2.ZERO)
	for q in pts:
		box = box.expand(q[0])
	box = box.grow(cs * 0.5)
	ci.draw_rect(box, Color(TRACE, 0.16))
	ci.draw_rect(box, TRACE, false, 2.0)
	for q in pts:
		match str(q[1]):
			"hole":
				ci.draw_arc(q[0], cs * 0.22, 0, TAU, 32, TRACE, 4.0)
			"owl_circle", "pendulum_square":
				_sign(ci, q[0], cs * 0.3, str(q[1]), TRACE, Color(1, 1, 1, 0.35))


## A sign in a circle / square frame (as the zone-5/6/7 screens draw it, Zone5PuzzleScreen._mark_on).
static func _sign(ci: CanvasItem, c: Vector2, rad: float, s: String, ink: Color, bg: Color) -> void:
	var parts := s.split("_")
	if parts.size() < 2:
		SignDraw.draw(ci, parts[0], c, rad, ink, bg)
		return
	var big := rad * 1.22
	if parts[1] == "circle":
		ci.draw_circle(c, big, bg)
		ci.draw_arc(c, big, 0, TAU, 40, ink, 2.0)
	else:
		var sq := Rect2(c - Vector2(big, big), Vector2(big, big) * 2.0)
		ci.draw_rect(sq, bg)
		ci.draw_rect(sq, ink, false, 2.0)
	SignDraw.draw(ci, parts[0], c, rad * 0.72, ink, bg)


static func _invoices(ci: CanvasItem, v: Dictionary, r: Rect2, reg_no: String) -> void:
	var p := {"invoice_no": str(v.get("invoice_no", "")), "sum_true": Zone7.num(v.get("sum_true", 0)),
		"sum_altered": Zone7.num(v.get("sum_altered", 0))}
	var font := ThemeDB.fallback_font
	var w := (r.size.x - 30) * 0.5
	var fs := invoice_font_size(p, w - 32, int(clampf(w / 15.0, 16, 26)))
	for i in 2:
		var pr := Rect2(r.position + Vector2(10 + i * (w + 10), 10), Vector2(w, r.size.y - 20))
		ci.draw_rect(pr, BURNT if i == 0 else PAPER)
		if i == 0:                                                                          # the charred edges of the copy
			ci.draw_rect(pr, Color(0.25, 0.16, 0.1), false, 6.0)
		else:
			ci.draw_rect(pr, UiKit.WALNUT, false, 2.0)
		var txt := Game.t("doc.arch.invoice" if i == 0 else "doc.arch.invoice_folder", p)
		var y := pr.position.y + fs * 2.0
		for ln in txt.split("\n"):
			ci.draw_string(font, Vector2(pr.position.x + 16, y), ln, HORIZONTAL_ALIGNMENT_LEFT, w - 32, fs, UiKit.INK)
			y += fs * 1.5
		var sy := y + fs * 0.5                                                              # the two signatures differ
		var sx := pr.position.x + w * 0.35
		var sig := [Vector2(0, 0), Vector2(30, -20), Vector2(60, 10), Vector2(90, -15)] if i == 0 \
			else [Vector2(0, -10), Vector2(50, 10), Vector2(80, -20)]
		var pl := PackedVector2Array()
		for q in sig:
			pl.append(Vector2(sx, sy) + q * (w / 360.0))
		ci.draw_polyline(pl, UiKit.INK, 2.0)
		if i == 0:
			burnt_corner(ci, pr)
		else:
			invoice_stamp(ci, pr, reg_no, fs)


## The largest size ≤ fs at which every line of both invoices fits the width (QA: release «960 кро» was cut).
static func invoice_font_size(p: Dictionary, width: float, fs: int) -> int:
	var font := ThemeDB.fallback_font
	while fs > 10:
		var fits := true
		for k in ["doc.arch.invoice", "doc.arch.invoice_folder"]:
			for ln in Game.t(k, p).split("\n"):
				if font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > width:
					fits = false
		if fits:
			break
		fs -= 1
	return fs


const STAMP_INK := Color(0.36, 0.2, 0.55, 0.9)    # violet office ink, apart from the black of the text
const STAMP_W := 0.36                             # of the paper's width, in its bottom-right corner


## Felix's registration stamp on the folder's invoice (decision 71 п. 6; also the ARCH-04 screen): a double frame in the
## bottom-right corner — clear of every line of the text (the fields of the comparison) and of the signature. No own
## transform: the snapshot view draws under its rotation transform.
static func invoice_stamp(ci: CanvasItem, pr: Rect2, reg_no: String, fs: int) -> void:
	if reg_no == "":
		return
	var font := ThemeDB.fallback_font
	var txt := Game.t("doc.arch.invoice_stamp", {"felix_reg_no": reg_no})
	var w := maxf(pr.size.x * STAMP_W, font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 24)
	var h := fs * 2.0
	var box := Rect2(Vector2(pr.end.x - w - 14, pr.end.y - h - 14), Vector2(w, h))
	ci.draw_rect(box, STAMP_INK, false, 2.5)
	ci.draw_rect(box.grow(-4), STAMP_INK, false, 1.2)
	ci.draw_string(font, Vector2(box.position.x, box.get_center().y + fs * 0.35), txt, HORIZONTAL_ALIGNMENT_CENTER, w, fs,
		STAMP_INK)


## The burnt copy's bottom-right corner, burned off where the folder's copy has the stamp (no text there).
static func burnt_corner(ci: CanvasItem, pr: Rect2) -> void:
	var w := pr.size.x * (STAMP_W + 0.08)
	var h := pr.size.y * 0.22
	var e := pr.end
	ci.draw_colored_polygon(PackedVector2Array([Vector2(e.x - w, e.y), Vector2(e.x - w * 0.75, e.y - h * 0.35),
		Vector2(e.x - w * 0.45, e.y - h * 0.4), Vector2(e.x - w * 0.2, e.y - h * 0.8), Vector2(e.x, e.y - h), e]),
		Color(0.12, 0.09, 0.07))


## WORK-05's tracings where they fit (as Zone6PuzzleScreen._draw_tracings with the sheet B at the target).
static func _tracings(ci: CanvasItem, v: Dictionary, r: Rect2) -> void:
	var sh: Dictionary = v.get("sheets", {})
	var g: Array = sh.get("grid", [7, 7])
	var cs := minf((r.size.x - 40) / int(g[0]), (r.size.y - 40) / int(g[1]))
	var org := r.get_center() - Vector2(int(g[0]), int(g[1])) * cs * 0.5
	ci.draw_rect(r, Color(0.16, 0.14, 0.12))
	ci.draw_rect(Rect2(org, Vector2(int(g[0]), int(g[1])) * cs).grow(cs * 0.2), Color(0.92, 0.93, 0.88))   # lit glass
	for x in int(g[0]):
		for y in int(g[1]):
			ci.draw_rect(_cell(org, cs, x, y), Color(0.3, 0.3, 0.28, 0.25), false, 1.0)
	for p in sh.get("a", []):
		_half(ci, _cell(org, cs, int(p["at"][0]), int(p["at"][1])), str(p["mark"]), Zone6Puzzles.HALF_VEC[str(p["half"])], TRACE_A)
	var pos := Zone6Puzzles._pos(sh.get("target", {}))
	for p in sh.get("b", []):
		var at := Zone6Puzzles.transform(p["at"], int(pos["rot"]), bool(pos["flip"]))
		var hv: Vector2i = Zone6Puzzles.HALF_VEC[str(p["half"])]
		var t := Zone6Puzzles.transform([hv.x, hv.y], int(pos["rot"]), bool(pos["flip"]))
		_half(ci, _cell(org, cs, at.x + int(pos["cell"][0]), at.y + int(pos["cell"][1])), str(p["mark"]), t, TRACE)


static func _half(ci: CanvasItem, cell: Rect2, mark: String, half: Vector2i, col: Color) -> void:
	var c := cell.get_center()
	var rad := cell.size.x * 0.36
	var away := Vector2(-half.x, -half.y)
	var pts := PackedVector2Array()
	if mark == "pendulum_square":
		var perp := Vector2(-away.y, away.x)
		pts = PackedVector2Array([c + perp * rad, c + perp * rad + away * rad, c - perp * rad + away * rad, c - perp * rad])
	else:
		var a0 := away.angle() - PI * 0.5
		pts.append(c)
		for k in 13:
			pts.append(c + Vector2.from_angle(a0 + PI * k / 12.0) * rad)
	ci.draw_colored_polygon(pts, Color(col, 0.75))
	if mark == "owl_circle":
		ci.draw_string(ThemeDB.fallback_font, c + away * rad * 0.4 + Vector2(-6, 6), "◔", HORIZONTAL_ALIGNMENT_LEFT, -1,
			int(cell.size.x * 0.3), UiKit.INK)
	elif mark == "wheel":
		ci.draw_line(c, c + away * rad, UiKit.INK, 2.0)
