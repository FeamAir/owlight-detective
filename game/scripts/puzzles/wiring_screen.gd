class_name WiringScreen
extends Zone2PuzzleScreen
## PZ-KIT-01 (T17) «Звонок без звонившего» (slice-02-spec 5.1): the back of the bell board — a copper grid of brass
## jumpers. A tap turns a jumper a quarter; a jumper on a screw does not turn (FB-KIT01-E1, a property of the world, on
## every level). «Проверка» rings only when the copper runs from the battery to the bell «Гостиная»: easy — the current
## glows up to the break; normal — FB-KIT01-N1; hard — silence. The lines differ by TEXTURE (stripes), not only colour.
## Solved: the bell rings, the flag rises, the same spark runs down the spare wire with fresh solder towards the cellar.

var rots: Dictionary = {}
var _origin := Vector2.ZERO
var _cell := 112.0
var _spark := -1.0


func _setup_puzzle() -> void:
	set_background("cu_kit_bellboard")
	set_title(Game.t("pz.kit01.title"))
	var pr := progress({"rots": {}})
	rots = WiringLogic.start_rotations(_v)
	for k in pr["rots"]:
		rots[WiringLogic.cell(str(k))] = int(pr["rots"][k])
	add_action_button(Game.t("pz.kit01.check"), 320).pressed.connect(check)


func _ready() -> void:
	super._ready()
	tutorial_once("UI-TUT-12")
	add_reset_button()


# v2.0-C.5: «Сбросить» — the jumpers back to how they were found
func _stage_dirty() -> bool:
	return rots != WiringLogic.start_rotations(_v)


func _reset_snapshot() -> Variant:
	return rots.duplicate()


func _reset_restore(snap: Variant) -> void:
	rots = Dictionary(snap)
	_store()
	redraw()


func _reset_stage() -> void:
	rots = WiringLogic.start_rotations(_v)
	_store()
	refresh_reset()
	redraw()


func _store() -> void:
	var out := {}
	for c in rots:
		out[WiringLogic.key_of(c)] = rots[c]
	Game.state.puzzle_progress[pz] = {"rots": out}


func _layout() -> void:
	var g := WiringLogic.grid(_v)
	var avail := board.size - Vector2(TRAY_W + 200, 150)
	_cell = clampf(minf(avail.x / g.y, avail.y / g.x), 80.0, 112.0)
	_origin = Vector2(board.size.x * 0.5 - _cell * g.y * 0.5 + 80, 110)


func cell_rect(c: Vector2i) -> Rect2:
	return Rect2(_origin + Vector2((c.y - 1) * _cell, (c.x - 1) * _cell), Vector2(_cell, _cell))


## A tap on a jumper (tests call it directly).
func tap_cell(c: Vector2i) -> void:
	if _done:
		return
	var r := WiringLogic.tap(_v, rots, c)
	if r["rule"] == "fixed_tile":
		var ln := PuzzleRules.rule_line("fixed_tile", level(), node())
		if ln != "":
			Game.state.note_line(ln)
			show_card("", Game.line(ln), UiKit.LAMP)
	elif r["turned"]:
		hide_card()
		refresh_reset()
		Audio.play("lock_drum")
	_store()
	redraw()


## «Проверка».
func check() -> void:
	if _done:
		return
	if WiringLogic.is_closed(_v, rots):
		_spark = 0.0
		Audio.play("bell_ring")
		finish()
		return
	wrong("open_circuit")
	redraw()


func _process(delta: float) -> void:
	if _spark >= 0.0:
		_spark += delta
		redraw()


func _board_input(ev: InputEvent) -> void:
	if not TapCatcher.is_tap(ev):
		return
	_layout()
	var g := WiringLogic.grid(_v)
	for r in range(1, g.x + 1):
		for c in range(1, g.y + 1):
			if cell_rect(Vector2i(r, c)).has_point(ev.position):
				accept_event()
				tap_cell(Vector2i(r, c))
				return


func _draw_board() -> void:
	_layout()
	var g := WiringLogic.grid(_v)
	var font := ThemeDB.fallback_font
	var frame := Rect2(_origin - Vector2(70, 40), Vector2(_cell * g.y + 140, _cell * g.x + 80))
	board.draw_rect(frame, Color(0.36, 0.26, 0.18))
	board.draw_rect(frame, UiKit.INK, false, 4.0)
	board.draw_string(font, frame.position + Vector2(20, 30), Game.t("pz.kit01.note"), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.85, 0.8, 0.7))
	var tr := WiringLogic.trace(_v, rots)
	var lit: Array = tr["cells"] if (bool(_v.get("glow", false)) or _done) else []
	var t := WiringLogic.tiles(_v)
	for r in range(1, g.x + 1):
		for c in range(1, g.y + 1):
			var cc := Vector2i(r, c)
			var rect := cell_rect(cc)
			board.draw_rect(rect.grow(-3), Color(0.72, 0.5, 0.3, 0.25))
			board.draw_rect(rect.grow(-3), Color(0.2, 0.14, 0.1), false, 2.0)
			if not t.has(cc):
				continue
			var tile: Dictionary = t[cc]
			var on := lit.has(cc)
			_draw_tile(rect, str(tile["kind"]), int(rots.get(cc, tile["rot0"])), on, bool(tile["fixed"]))
	# battery (source) and the bell «Гостиная» (sink)
	var src := WiringLogic.source(_v)
	var snk := WiringLogic.sink(_v)
	var sr := cell_rect(src["cell"])
	var kr := cell_rect(snk["cell"])
	board.draw_rect(Rect2(sr.position + Vector2(-60, _cell * 0.3), Vector2(50, _cell * 0.4)), UiKit.BRASS)
	board.draw_line(Vector2(sr.position.x - 10, sr.get_center().y), Vector2(sr.position.x, sr.get_center().y), UiKit.BRASS, 6.0)
	var bell := Vector2(kr.end.x + 40, kr.get_center().y)
	board.draw_circle(bell, 22, UiKit.BRASS if not _done else UiKit.LAMP)
	board.draw_arc(bell, 22, 0, TAU, 20, UiKit.INK, 3.0)
	board.draw_string(font, bell + Vector2(-40, -32), Game.t("bell.drawing"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UiKit.IVORY)
	board.draw_line(Vector2(kr.end.x, kr.get_center().y), bell - Vector2(22, 0), UiKit.BRASS, 6.0)
	# the spare clean wire with fresh solder at the right edge: it goes down into the floor, its shadow points down
	var sw := Vector2(kr.end.x + 12, kr.get_center().y)
	board.draw_circle(sw, 7, Color(0.95, 0.95, 0.9))
	board.draw_line(sw, sw + Vector2(0, frame.end.y - sw.y + 30), Color(0.85, 0.55, 0.3), 5.0)
	board.draw_line(sw + Vector2(8, 10), sw + Vector2(8, frame.end.y - sw.y + 30), Color(0, 0, 0, 0.35), 4.0)
	# the old torn twist at the left edge
	board.draw_line(frame.position + Vector2(10, frame.size.y * 0.7), frame.position + Vector2(40, frame.size.y * 0.75), Color(0.6, 0.35, 0.2), 3.0)
	if _spark >= 0.0:
		var k := clampf(_spark / 1.6, 0.0, 1.0)
		board.draw_circle(sw + Vector2(0, (frame.end.y - sw.y + 30) * k), 10, UiKit.LAMP)
	if not bool(_v.get("glow", false)) or _done:
		return
	if not tr["closed"] and tr["break_at"] != Vector2i(-1, -1):
		board.draw_rect(cell_rect(tr["break_at"]).grow(-6), Color(UiKit.MAPLE, 0.8), false, 5.0)


func _draw_tile(rect: Rect2, kind: String, rot: int, on: bool, fixed: bool) -> void:
	var c := rect.get_center()
	var col := UiKit.LAMP if on else Color(0.78, 0.48, 0.24)
	var w := maxf(8.0, rect.size.x * 0.12)
	for s in WiringLogic.sides(kind, rot):
		var d: Vector2 = Vector2(WiringLogic.DELTA[s].y, WiringLogic.DELTA[s].x)
		var e: Vector2 = c + d * rect.size.x * 0.5
		board.draw_line(c, e, col, w)
		# texture: stripes across the copper (lines differ by texture, not only colour — spec 5.1)
		for k in range(1, 4):
			var p := c.lerp(e, k / 4.0)
			var n := Vector2(-d.y, d.x) * w * 0.5
			board.draw_line(p - n, p + n, Color(0.3, 0.18, 0.08), 2.0)
	board.draw_circle(c, w * 0.75, UiKit.BRASS)
	if fixed:
		board.draw_circle(c, w * 0.45, Color(0.25, 0.25, 0.25))
		board.draw_line(c - Vector2(w * 0.35, 0), c + Vector2(w * 0.35, 0), Color(0.85, 0.85, 0.8), 2.0)
