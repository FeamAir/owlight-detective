class_name TilesScreen
extends Zone2PuzzleScreen
## PZ-LIV-01 (T07) «Изразцы камина» (slice-02-spec 5.3): the 3×3 tile panel over the hearth round the compass rose
## (north — a ray with an owl, no letters). The edges of each socket continue the ornament of its neighbours (arc,
## ray, rhomb, plain); a tile goes where all four edges continue it. Drag a tile into a socket (UI-TUT-13; tile 120 px,
## socket 140 px); a tap on the log rolls it away — a tile under it; on hard every tile lies turned, a tap turns it
## (UI-TUT-14). Wrong socket — the tile bounces back with a dull knock (FB-LIV01-E1 on easy and normal); the shard of
## another stove fits nowhere (FB-LIV01-H1 on hard). Every property of a sign tile has a form: sign, dots, the letter
## of its side; colour only adds. Logic — TilesLogic.

const SOCKET := 124.0              # the frame 3×124 leaves room for the newspaper and the hearth row (QA m5)
const TILE := 112.0

var st: Dictionary = {}
var log_rolled := false
var _drag := ""
var _drag_pos := Vector2.ZERO
var _press_pos := Vector2.ZERO


func _setup_puzzle() -> void:
	set_background("cu_liv_fireplace")
	set_title(Game.t("pz.liv01.title"))
	var pr := progress({"placed": {}, "rot": TilesLogic.new_state(_v)["rot"], "log": false})
	st = {"placed": pr["placed"], "rot": pr["rot"]}
	log_rolled = bool(pr.get("log", false))


func _ready() -> void:
	super._ready()
	tutorial_once("UI-TUT-14" if TilesLogic.rotatable(_v) else "UI-TUT-13")
	add_reset_button()


func _stage_dirty() -> bool:
	return not Dictionary(st["placed"]).is_empty()


func _reset_snapshot() -> Variant:
	return Dictionary(st["placed"]).duplicate()


func _reset_restore(snap: Variant) -> void:
	st["placed"] = Dictionary(snap)
	_store()
	redraw()


func _reset_stage() -> void:
	st["placed"] = {}
	_store()
	refresh_reset()
	redraw()


func _store() -> void:
	Game.state.puzzle_progress[pz] = {"placed": st["placed"], "rot": st["rot"], "log": log_rolled}


func socket_rect(sock: String) -> Rect2:
	var i := TilesLogic.PANEL.find(sock)
	var org := Vector2(board.size.x * 0.5 - SOCKET * 1.5, 104)
	return Rect2(org + Vector2((i % 3) * SOCKET, (i / 3) * SOCKET), Vector2(SOCKET, SOCKET))


## Loose tiles lie on the hearth stone and in the log basket (a row at the bottom); the tile of SE under the log.
func tile_home(id: String) -> Vector2:
	var loose := TilesLogic.loose(_v, st)
	var i := loose.find(id)
	return Vector2(board.size.x * 0.5 - (loose.size() * (TILE + 16)) * 0.5 + i * (TILE + 16) + TILE * 0.5, board.size.y - 92)


func under_log(id: String) -> bool:
	return not log_rolled and str(_v.get("where", {}).get(id, "")) == "basket_under_log"


func roll_log() -> void:
	log_rolled = true
	_store()
	redraw()


## Drop a tile into a socket (tests call it directly).
func drop_tile(id: String, sock: String) -> void:
	if _done or under_log(id) or locked():
		return
	if not TilesLogic.check_each(_v, level()):
		# v2.0 5.3: normal / hard — any gap; checked when all are full (the lamp / the tiles fall) + a pause
		if TilesLogic.drop_free(_v, st, id, sock):
			Audio.play("lock_drum")
			hide_card()
			_store()
			refresh_reset()
			if TilesLogic.solved(_v, st):
				var c := TilesLogic.check_all(_v, st)
				if c["ok"]:
					right_action()
					finish()
				else:
					Audio.play("lock_wrong")
					wrong(c["rule"])
					st["placed"] = {}
					_store()
					lock_pause()
		redraw()
		return
	var r := TilesLogic.drop(_v, st, id, sock)
	if r["ok"]:
		Audio.play("lock_drum")
		hide_card()
		_store()
		if TilesLogic.solved(_v, st):
			finish()
	elif r["rule"] != "":
		Audio.play("lock_wrong")
		wrong(r["rule"])
	redraw()


func turn_tile(id: String) -> void:
	if _done or under_log(id):
		return
	TilesLogic.turn(_v, st, id)
	_store()
	redraw()


func _board_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if ev.pressed:
			_press_pos = ev.position
			if not log_rolled and _log_rect().has_point(ev.position):
				accept_event()
				roll_log()
				return
			for id in TilesLogic.loose(_v, st):
				if ev.position.distance_to(tile_home(id)) < TILE * 0.5 and not under_log(id):
					_drag = id
					_drag_pos = ev.position
					accept_event()
					return
		elif _drag != "":
			var id := _drag
			_drag = ""
			if ev.position.distance_to(_press_pos) < 20.0:
				turn_tile(id)
				return
			for sock in _v.get("gaps", []):
				if socket_rect(str(sock)).has_point(ev.position):
					drop_tile(id, str(sock))
					return
			redraw()
	elif ev is InputEventScreenDrag and _drag != "":
		_drag_pos = ev.position
		redraw()


## The log lies on its own tile (the SE tile «под поленом»), never over the others (QA m5).
func _log_rect() -> Rect2:
	var home := Vector2(board.size.x * 0.5 + 420, board.size.y - 92)
	for id in TilesLogic.loose(_v, st):
		if str(_v.get("where", {}).get(id, "")) == "basket_under_log":
			home = tile_home(id)
	return Rect2(home - Vector2(TILE * 0.5, 34), Vector2(TILE, 68))


func _draw_board() -> void:
	var font := ThemeDB.fallback_font
	var frame := socket_rect("NW").merge(socket_rect("SE")).grow(16)
	board.draw_rect(frame, Color(0.45, 0.38, 0.3))
	for sock in TilesLogic.PANEL:
		if sock == "":
			continue
		var r := socket_rect(sock)
		if sock in Array(_v.get("gaps", [])):
			board.draw_rect(r.grow(-4), Color(0.2, 0.18, 0.16))
			_draw_edges(r, Array(_v.get("edges", {}).get(sock, [])), Color(0.75, 0.7, 0.6))
			if bool(_v.get("pencil_outlines", false)) and _v.get("layout", {}).has(sock):
				SignDraw.draw(board, str(_v["layout"][sock]), r.get_center(), 36, Color(0.6, 0.6, 0.6, 0.6), Color(0, 0, 0, 0))
			var placed: Variant = st["placed"].get(sock)
			if placed != null:
				_draw_tile(str(placed), r.get_center(), TILE)
		else:
			board.draw_rect(r.grow(-4), Color(0.7, 0.62, 0.5))      # a fixed tile of the frame
	# the compass rose in the centre: north — a ray with an owl
	var c := frame.get_center()
	board.draw_circle(c, 52, Color(0.7, 0.62, 0.5))
	for k in 8:
		var a := -PI / 2 + TAU * k / 8.0
		board.draw_line(c, c + Vector2(cos(a), sin(a)) * (50.0 if k % 2 == 0 else 30.0), UiKit.INK, 4.0 if k == 0 else 2.0)
	SignDraw.draw(board, "owl", c + Vector2(0, -36), 12, UiKit.INK, Color(0.7, 0.62, 0.5))
	# the hearth and the basket: loose tiles, the log
	for id in TilesLogic.loose(_v, st):
		if id == _drag:
			continue
		if under_log(id):
			continue
		_draw_tile(id, tile_home(id), TILE)
	if not log_rolled:
		var lr := _log_rect()
		board.draw_rect(lr, Color(0.42, 0.28, 0.16))
		board.draw_circle(lr.position + Vector2(18, lr.size.y * 0.5), lr.size.y * 0.5, Color(0.55, 0.38, 0.22))
	if _drag != "":
		_draw_tile(_drag, _drag_pos, TILE * 1.05)
	# the newspaper the tiles were wrapped in (decision 4: «их сняли» — the date is the reason in the world)
	var paper := Rect2(Vector2(28, 110), Vector2(440, 74))
	board.draw_rect(paper, Color(0.86, 0.83, 0.74))
	board.draw_rect(paper, UiKit.INK, false, 2.0)
	board.draw_string(font, paper.position + Vector2(14, 44), Game.t("paper.masthead"), HORIZONTAL_ALIGNMENT_LEFT, paper.size.x - 28, 22, UiKit.INK)


func _draw_tile(id: String, c: Vector2, sz: float) -> void:
	var t := TilesLogic.tile(_v, id)
	var r := Rect2(c - Vector2(sz, sz) * 0.5, Vector2(sz, sz))
	var glaze := Color(0.82, 0.78, 0.68)
	if t.get("shard", false):
		board.draw_colored_polygon(PackedVector2Array([r.position, r.position + Vector2(sz, sz * 0.2), r.end, r.position + Vector2(sz * 0.1, sz)]), Color(0.4, 0.55, 0.45))
	else:
		board.draw_rect(r, glaze)
	board.draw_rect(r, UiKit.INK, false, 2.0)
	_draw_edges(r, TilesLogic.rot_edges(Array(t.get("edges", [])), int(st["rot"].get(id, 0))), UiKit.INK)
	var sign := str(t.get("sign", ""))
	if sign != "":
		var sd := Game.data.sign_def(sign)
		SignDraw.draw(board, sign, c, sz * 0.24, Color(str(sd.get("color", "#ffffff"))), UiKit.INK)
		for k in int(sd.get("number", 0)):
			board.draw_circle(c + Vector2(-sz * 0.3 + k * sz * 0.14, sz * 0.32), sz * 0.045, UiKit.INK)


## Edge ornaments [top, right, bottom, left]: A arc, R ray, D rhomb, P plain, V wave — forms, not colours.
func _draw_edges(r: Rect2, edges: Array, col: Color) -> void:
	var mids := [Vector2(r.get_center().x, r.position.y + 10), Vector2(r.end.x - 10, r.get_center().y),
		Vector2(r.get_center().x, r.end.y - 10), Vector2(r.position.x + 10, r.get_center().y)]
	for i in mini(4, edges.size()):
		var m: Vector2 = mids[i]
		match str(edges[i]):
			"A":
				board.draw_arc(m, 14, 0, TAU, 16, col, 3.0)
			"R":
				var d := (m - r.get_center()).normalized()
				board.draw_line(m - d * 14, m + d * 6, col, 4.0)
			"D":
				board.draw_polyline(PackedVector2Array([m + Vector2(0, -10), m + Vector2(10, 0), m + Vector2(0, 10), m + Vector2(-10, 0), m + Vector2(0, -10)]), col, 3.0)
			"V":
				board.draw_polyline(PackedVector2Array([m + Vector2(-14, 0), m + Vector2(-7, -6), m + Vector2(0, 0), m + Vector2(7, 6), m + Vector2(14, 0)]), col, 3.0)
			_:
				pass
