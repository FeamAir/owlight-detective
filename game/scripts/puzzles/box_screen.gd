class_name BoxScreen
extends Zone2PuzzleScreen
## PZ-LIV-02 (T21) «Шкатулка с секретным дном» (slice-02-spec 5.4), three stages marked by brass dots on the edge of
## the box (saved between visits):
##   1 — slide the sides along the seam in the order of the mother-of-pearl dots (UI-TUT-15); wrong → they return;
##   2 — wheels 0–9 under the arrows; beside — the «Знаки» page / the tile sketch («источник рядом»);
##   3 — turn the box over (pz.liv02.flip: DLG-LIV-005 / -H), press the rosettes as on the album photo, which lies on
##       the left and turns (snaps.rotate) — a tool, not a hint.
## Logic — BoxLogic.

const WALLS := ["front", "right", "back", "left", "lid"]
const ARROW := {"left": "←", "right": "→", "front": "↓", "back": "↑", "lid": "●"}

var pr: Dictionary = {}
var flipped := false


func _setup_puzzle() -> void:
	set_background("cu_liv_box")
	set_title(Game.t("pz.liv02.title"))
	pr = progress(BoxLogic.new_progress(_v))
	_update_stage_ui()


func _ready() -> void:
	super._ready()
	if int(pr["stage"]) == 1:
		tutorial_once("UI-TUT-15")


func _update_stage_ui() -> void:
	var stage := int(pr["stage"])
	match stage:
		1:
			set_tray([])
			set_title(Game.t("pz.liv02.title") + " · " + Game.t("pz.liv02.stage1"))
		2:
			set_tray(["CL-SIGNS-1", "SNAP-TILES-SKETCH"])
			set_title(Game.t("pz.liv02.title") + " · " + Game.t("pz.liv02.stage2"))
		_:
			set_tray(Array(_v.get("photo_tray", ["SNAP-LIV-BOXPHOTO"])))
			set_title(Game.t("pz.liv02.title") + " · " + Game.t("pz.liv02.stage3"))
			if _flip_btn == null:
				_flip_btn = add_action_button(Game.t("pz.liv02.flip"), 320)
				_flip_btn.pressed.connect(flip)
	redraw()


var _flip_btn: Button


func walls() -> Array:
	var out: Array = []
	for w in WALLS:
		if Dictionary(_v.get("s1_dots", {})).has(w):
			out.append(w)
	return out


# ------------------------------------------------------------ actions (tests call them directly)

func slide(wall: String) -> void:
	if _done or int(pr["stage"]) != 1:
		return
	var r := BoxLogic.slide(_v, pr, wall)
	if not r["ok"]:
		Audio.play("lock_wrong")
		wrong(r["rule"])
	elif r["done"]:
		Audio.play("lock_open")
		stage_done(str(node()["stages"][0].get("logic_line", "")), PuzzleRules.logic_params(pz, level(), Game.lang(), Game.data))
		_update_stage_ui()
	else:
		hide_card()
	redraw()


func turn_wheel(i: int, step: int) -> void:
	if _done or int(pr["stage"]) != 2:
		return
	var r := BoxLogic.turn_wheel(_v, pr, i, step, Game.data)
	Audio.play("lock_drum")
	if r["checked"]:
		if r["ok"]:
			Audio.play("lock_open")
			stage_done(str(node()["stages"][1].get("logic_line", "")))
			_update_stage_ui()
		else:
			wrong(r["rule"])
	redraw()


func flip() -> void:
	if int(pr["stage"]) < 3 or flipped:
		return
	flipped = true
	var ln := "DLG-LIV-005-H" if level() == "hard" else "DLG-LIV-005"
	Game.state.note_line(ln)
	show_card("", Game.line(ln), UiKit.LAMP)
	redraw()


func press(rosette: String) -> void:
	if _done or int(pr["stage"]) != 3:
		return
	if not flipped:
		flip()
	var r := BoxLogic.press(_v, pr, rosette)
	if not r["done"]:
		redraw()
		return
	if r["ok"]:
		var st3: Dictionary = node()["stages"][2]
		var ln := str(st3.get("logic_line_by_level", {}).get(level(), ""))
		if ln != "":
			Game.state.note_line(ln)
		Audio.play("lock_open")
		finish()
	else:
		wrong(r["rule"])
	redraw()


# ------------------------------------------------------------ input and drawing

func _box_rect() -> Rect2:
	return Rect2(board.size * Vector2(0.36, 0.22), board.size * Vector2(0.4, 0.5))


func wall_rect(w: String) -> Rect2:
	var b := _box_rect()
	match w:
		"front": return Rect2(b.position + Vector2(b.size.x * 0.2, b.size.y * 0.82), Vector2(b.size.x * 0.6, b.size.y * 0.18))
		"back": return Rect2(b.position + Vector2(b.size.x * 0.2, 0), Vector2(b.size.x * 0.6, b.size.y * 0.18))
		"left": return Rect2(b.position + Vector2(0, b.size.y * 0.2), Vector2(b.size.x * 0.18, b.size.y * 0.6))
		"right": return Rect2(b.position + Vector2(b.size.x * 0.82, b.size.y * 0.2), Vector2(b.size.x * 0.18, b.size.y * 0.6))
	return Rect2(b.position + b.size * 0.3, b.size * 0.4)


func wheel_rect(i: int) -> Rect2:
	var n: int = pr["wheels"].size()
	var w := 120.0
	var x0 := board.size.x * 0.56 - (n * (w + 20)) * 0.5
	return Rect2(Vector2(x0 + i * (w + 20), board.size.y * 0.76), Vector2(w, 150))


func rosette_rect(name: String) -> Rect2:
	var b := _box_rect()
	for r in 2:
		var c: int = BoxLogic.GRID23[r].find(name)
		if c >= 0:
			var cw := b.size.x / 3.0
			var ch := b.size.y / 2.0
			return Rect2(b.position + Vector2(c * cw, r * ch), Vector2(cw, ch)).grow(-12)
	return Rect2()


func _board_input(ev: InputEvent) -> void:
	if not TapCatcher.is_tap(ev):
		return
	var p: Vector2 = ev.position
	match int(pr["stage"]):
		1:
			for w in walls():
				if wall_rect(w).grow(10).has_point(p):
					accept_event()
					slide(w)
					return
		2:
			for i in pr["wheels"].size():
				var r := wheel_rect(i)
				if r.has_point(p):
					accept_event()
					turn_wheel(i, 1 if p.y < r.get_center().y else -1)
					return
		3:
			for row in BoxLogic.GRID23:
				for name in row:
					if rosette_rect(name).has_point(p):
						accept_event()
						press(name)
						return


func _draw_board() -> void:
	var font := ThemeDB.fallback_font
	var b := _box_rect()
	var stage := int(pr["stage"])
	board.draw_rect(b, Color(0.32, 0.2, 0.12))
	board.draw_rect(b, UiKit.INK, false, 4.0)
	draw_stage_dots(board, b.position + Vector2(10, -28), mini(stage - 1, 3), 3)
	if stage <= 2:
		var dots: Dictionary = _v.get("s1_dots", {})
		var signs: Dictionary = _v.get("s2_signs", {})
		for w in walls():
			var r := wall_rect(w)
			var slid: bool = stage >= 2 or pr["s1"].has(w)
			board.draw_rect(r, Color(0.55, 0.4, 0.25) if not slid else Color(0.18, 0.12, 0.08))
			board.draw_rect(r, UiKit.INK, false, 2.0)
			if slid and signs.has(w):
				SignDraw.draw(board, str(signs[w]), r.get_center(), minf(r.size.x, r.size.y) * 0.32, UiKit.IVORY, Color(0.18, 0.12, 0.08))
			else:
				for k in int(dots.get(w, 0)):
					board.draw_circle(r.get_center() + Vector2((k - int(dots.get(w, 0)) * 0.5 + 0.5) * 18.0, 0), 6.0, Color(0.95, 0.92, 0.85))
		board.draw_string(font, b.get_center() + Vector2(-110, 8), Game.t("pz.liv02.plate"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.9, 0.85, 0.7))
	if stage == 2:
		var arrows: Array = _v.get("s2_arrows", [])
		for i in pr["wheels"].size():
			var r := wheel_rect(i)
			board.draw_rect(r, UiKit.IVORY)
			board.draw_rect(r, UiKit.INK, false, 3.0)
			board.draw_string(font, r.position + Vector2(0, -12), str(ARROW.get(str(arrows[i]), "?")), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 40, UiKit.LAMP)
			board.draw_string(font, r.position + Vector2(0, r.size.y * 0.66), str(int(pr["wheels"][i])), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 64, UiKit.INK)
	if stage >= 3:
		for row in BoxLogic.GRID23:
			for name in row:
				var r := rosette_rect(name)
				var pressed: bool = pr["s3"].has(name) or (_done and BoxLogic.s3_target(_v).has(name))
				Zone2Draw.rosette(board, str(Zone2Draw.ROSETTES.get(name, "circle")), r.get_center(), minf(r.size.x, r.size.y) * 0.3,
					UiKit.LAMP if pressed else Color(0.75, 0.6, 0.4))
		var stamp := b.position + Vector2(b.size.x * 0.05, b.size.y * 0.12)     # values stamp: left edge, near the top
		SignDraw.draw(board, "owl", stamp, 14, Color(0.75, 0.6, 0.4), Color(0.32, 0.2, 0.12))
