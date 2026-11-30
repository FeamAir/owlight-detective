class_name BoxScreen
extends Zone2PuzzleScreen
## PZ-LIV-02 (T21) «Шкатулка» (slice-02-spec v2.0 5.4), three stages marked by brass dots (saved between visits):
##   1 — slide the panels in the order of their dots, each the way its inlaid arrow points (UI-TUT-15). Easy: every
##       slide is checked; normal / hard: after the last one. Wrong → the panels snap back + a pause (lock_delay_s);
##   2 — wheels 0–9; the arrows are engraved on the lid and look at the walls (two may look at one wall); the digit
##       comes from the «Знаки» page in the tray (CL-SIGNS-1, found in the world). «Открыть» checks; wrong → the
##       wheels back to 0 (normal / hard) + a pause. Without the signs: DLG-LIV-017;
##   3 — «Перевернуть», the flowers of the base (3×3 / 4×4) as the fingers on the album photo (tray,
##       SNAP-LIV-BOXPHOTO). A pair is pressed at once (the second while the first is held). Wrong → the base locks,
##       the box turns lid up (flip again) + a pause; DLG-LIV-016 after the 2nd wrong pair (easy, normal).
##       Without the photo the flowers do not press: DLG-LIV-009 / -H.
## «Сбросить» — the current stage. Logic — BoxLogic; the reward (the pendulum bob) — RewardView (C.1).

const WALLS := ["front", "right", "back", "left", "lid"]
const DIR_ARROW := {"left": "←", "right": "→", "up": "↑", "down": "↓"}
const WALL_ARROW := {"left": "←", "right": "→", "front": "↓", "back": "↑", "lid": "●"}

var pr: Dictionary = {}
var _flip_btn: Button
var _try_btn: Button
var _drag_wall := ""
var _drag_from := Vector2.ZERO
var _held: Dictionary = {}          # touch index → flower cell held now
var _flash := ""                    # a flower that just pressed (for the eye)


func _setup_puzzle() -> void:
	set_background("cu_liv_box")
	set_title(Game.t("pz.liv02.title"))
	pr = progress(BoxLogic.new_progress(_v))
	if not pr.has("flipped"):                  # an old save (v1.0): start the stage over
		pr = BoxLogic.new_progress(_v)
		Game.state.puzzle_progress[pz] = pr


func _ready() -> void:
	multi_stage = true
	super._ready()
	add_reset_button()
	_update_stage_ui()
	if int(pr["stage"]) == 1:
		tutorial_once("UI-TUT-15")


func stage() -> int:
	return int(pr["stage"])


func _update_stage_ui() -> void:
	match stage():
		1:
			set_sources([])
			set_title(Game.t("pz.liv02.title") + " · " + Game.t("pz.liv02.stage1"))
		2:
			set_sources(Array(_v.get("sources", ["CL-SIGNS-1"])).slice(0, 1))
			set_title(Game.t("pz.liv02.title") + " · " + Game.t("pz.liv02.stage2"))
			if _try_btn == null:
				_try_btn = add_action_button(Game.t("pz.liv02.try"), 300)
				_try_btn.pressed.connect(try_code)
		_:
			set_sources(["SNAP-LIV-BOXPHOTO"])
			set_title(Game.t("pz.liv02.title") + " · " + Game.t("pz.liv02.stage3"))
			if _try_btn:
				_try_btn.visible = false
			if _flip_btn == null:
				_flip_btn = add_action_button(Game.t("pz.liv02.flip"), 320)
				_flip_btn.pressed.connect(flip)
			_flip_btn.visible = not bool(pr.get("flipped", false)) and not _done
	refresh_reset()
	redraw()


func walls() -> Array:
	var out: Array = []
	for w in WALLS:
		if Dictionary(_v.get("s1_dots", {})).has(w):
			out.append(w)
	return out


# ------------------------------------------------------------ actions (tests call them directly)

## Stage 1: a panel slid in a direction (left / right / up / down).
func slide(wall: String, dir: String = "") -> void:
	if _done or stage() != 1 or locked():
		return
	if dir == "":
		dir = str(_v.get("s1_dirs", {}).get(wall, "right"))
	var r := BoxLogic.slide(_v, pr, wall, dir)
	if not r["ok"]:
		Audio.play("lock_wrong")
		wrong(r["rule"])
		lock_pause()
	elif r["done"]:
		right_action()
		Audio.play("lock_open")
		stage_done(str(node()["stages"][0].get("logic_line", "")), PuzzleRules.logic_params(pz, level(), Game.lang(), Game.data))
		_update_stage_ui()
	else:
		if r["checked"]:
			right_action()
		Audio.play("lock_drum")
		hide_card()
	refresh_reset()
	redraw()


func turn_wheel(i: int, step: int) -> void:
	if _done or stage() != 2 or locked():
		return
	BoxLogic.turn_wheel(pr, i, step)
	Audio.play("lock_drum")
	refresh_reset()
	redraw()


## «Открыть»: the lid catch checks the code. Without the «Знаки» page the wheels mean nothing yet (DLG-LIV-017).
func try_code() -> void:
	if _done or stage() != 2 or locked():
		return
	if not source_ready():
		Game.state.note_line("DLG-LIV-017")
		show_card("", Game.line("DLG-LIV-017"), UiKit.LAMP)
		return
	var r := BoxLogic.try_code(_v, pr, Game.data)
	if r["ok"]:
		right_action()
		Audio.play("lock_open")
		stage_done(str(node()["stages"][1].get("logic_line", "")))
		_update_stage_ui()
		return
	Audio.play("lock_wrong")
	wrong(r["rule"])
	if AntiBrute.wrong_resets_input(Game.data, level()):
		BoxLogic.zero_wheels(pr)
	lock_pause()
	refresh_reset()
	redraw()


func flip() -> void:
	if stage() < 3 or bool(pr.get("flipped", false)) or locked():
		return
	BoxLogic.flip(pr)
	if _flip_btn:
		_flip_btn.visible = false
	if source_ready() and not Game.state.has("seen.liv02_base_photo"):
		Game.state.set_flag("seen.liv02_base_photo")
		var ln := "DLG-LIV-005-H" if level() == "hard" else "DLG-LIV-005"
		Game.state.note_line(ln)
		show_card("", Game.line(ln), UiKit.LAMP)
	elif level() != "hard" and BoxLogic.needs_pair(_v):
		tutorial_once("UI-TUT-21")
	redraw()


func _on_source_attached(id: String) -> void:
	if id == "SNAP-LIV-BOXPHOTO" and bool(pr.get("flipped", false)) and not Game.state.has("seen.liv02_base_photo"):
		Game.state.set_flag("seen.liv02_base_photo")
		var ln := "DLG-LIV-005-H" if level() == "hard" else "DLG-LIV-005"
		Game.state.note_line(ln)
		show_card("", Game.line(ln), UiKit.LAMP)


## Stage 3: flowers pressed at once (a pair on normal / hard, one on easy).
func press_cells(cells: Array) -> void:
	if _done or stage() != 3 or locked():
		return
	if not bool(pr.get("flipped", false)):
		flip()
		return
	if not source_ready():
		var ln := "DLG-LIV-009-H" if level() == "hard" else "DLG-LIV-009"
		Game.state.note_line(ln)
		show_card("", Game.line(ln), UiKit.LAMP)
		return
	var r := BoxLogic.press(_v, pr, cells)
	if r["ok"]:
		right_action()
		var st3: Dictionary = node()["stages"][2]
		var ln := str(st3.get("logic_line_by_level", {}).get(level(), ""))
		if ln != "":
			Game.state.note_line(ln)
		Audio.play("lock_open")
		finish()
		redraw()
		return
	Audio.play("lock_wrong")
	wrong(r["rule"])
	if r["hint"] and level() != "hard":
		Game.state.note_line("DLG-LIV-016")
		show_card("", Game.line("DLG-LIV-016"), UiKit.LAMP)
	lock_pause()
	_update_stage_ui()


## The old one-flower call (easy, tests).
func press(cell: String) -> void:
	press_cells([cell])


# ------------------------------------------------------------ «Сбросить» (v2.0-C.5): the current stage only

func _stage_dirty() -> bool:
	match stage():
		1:
			return not Array(pr["s1"]).is_empty()
		2:
			return BoxLogic.wheels_code(pr).replace("0", "") != ""
	return false


func _reset_snapshot() -> Variant:
	return {"s1": Array(pr["s1"]).duplicate(true), "wheels": Array(pr["wheels"]).duplicate()}


func _reset_restore(snap: Variant) -> void:
	if stage() == 1:
		pr["s1"] = Array(snap["s1"])
	elif stage() == 2:
		pr["wheels"] = Array(snap["wheels"])
	redraw()


func _reset_stage() -> void:
	match stage():
		1:
			pr["s1"] = []
		2:
			BoxLogic.zero_wheels(pr)
		3:
			pr["flipped"] = false
	_update_stage_ui()


# ------------------------------------------------------------ input and drawing

func _box_rect() -> Rect2:
	return Rect2(board.size * Vector2(0.36, 0.2), board.size * Vector2(0.4, 0.52))


func wall_rect(w: String) -> Rect2:
	var b := _box_rect()
	match w:
		"front": return Rect2(b.position + Vector2(b.size.x * 0.2, b.size.y * 0.82), Vector2(b.size.x * 0.6, b.size.y * 0.18))
		"back": return Rect2(b.position + Vector2(b.size.x * 0.2, 0), Vector2(b.size.x * 0.6, b.size.y * 0.18))
		"left": return Rect2(b.position + Vector2(0, b.size.y * 0.2), Vector2(b.size.x * 0.18, b.size.y * 0.6))
		"right": return Rect2(b.position + Vector2(b.size.x * 0.82, b.size.y * 0.2), Vector2(b.size.x * 0.18, b.size.y * 0.6))
	return Rect2(b.position + b.size * Vector2(0.3, 0.32), b.size * Vector2(0.4, 0.36))


func wheel_rect(i: int) -> Rect2:
	var n: int = pr["wheels"].size()
	var w := 104.0
	var x0 := board.size.x * 0.56 - (n * (w + 16)) * 0.5
	return Rect2(Vector2(x0 + i * (w + 16), board.size.y * 0.76), Vector2(w, 140))


func flower_rect(cell: String) -> Rect2:
	var b := _box_rect()
	var g := BoxLogic.grid(_v)
	var p := BoxLogic.parse_cell(cell)
	var cw := b.size.x / g.y
	var ch := b.size.y / g.x
	return Rect2(b.position + Vector2((p.y - 1) * cw, (p.x - 1) * ch), Vector2(cw, ch)).grow(-8)


func flower_cells() -> Array:
	var out: Array = []
	var g := BoxLogic.grid(_v)
	for r in g.x:
		for c in g.y:
			out.append(BoxLogic.cell(r + 1, c + 1))
	return out


func _cell_at(p: Vector2) -> String:
	for c in flower_cells():
		if flower_rect(str(c)).has_point(p):
			return str(c)
	return ""


func _board_input(ev: InputEvent) -> void:
	if locked():
		return
	match stage():
		1:
			if ev is InputEventScreenTouch:
				if ev.pressed:
					_drag_wall = ""
					for w in walls():
						if wall_rect(w).grow(10).has_point(ev.position):
							_drag_wall = w
							_drag_from = ev.position
				elif _drag_wall != "":
					var d: Vector2 = ev.position - _drag_from
					if d.length() > 24.0:
						var dir := ("right" if d.x > 0 else "left") if absf(d.x) >= absf(d.y) else ("down" if d.y > 0 else "up")
						accept_event()
						slide(_drag_wall, dir)
					_drag_wall = ""
		2:
			if TapCatcher.is_tap(ev):
				for i in pr["wheels"].size():
					var r := wheel_rect(i)
					if r.has_point(ev.position):
						accept_event()
						turn_wheel(i, 1 if ev.position.y < r.get_center().y else -1)
						return
		3:
			if not (ev is InputEventScreenTouch):
				return
			var t := ev as InputEventScreenTouch
			if t.pressed:
				var c := _cell_at(t.position)
				if c == "":
					return
				accept_event()
				_held[t.index] = c
				if not BoxLogic.needs_pair(_v):
					_held.clear()
					press_cells([c])
				elif _held.size() >= 2:
					var cells: Array = []
					for k in _held:
						if not cells.has(_held[k]):
							cells.append(_held[k])
					_held.clear()
					if cells.size() == 2:
						press_cells(cells)
				redraw()
			else:
				_held.erase(t.index)
				redraw()


func _draw_board() -> void:
	var font := ThemeDB.fallback_font
	var b := _box_rect()
	var st := stage()
	board.draw_rect(b, Color(0.32, 0.2, 0.12))
	board.draw_rect(b, UiKit.INK, false, 4.0)
	draw_stage_dots(board, b.position + Vector2(10, -28), mini(st - 1, 3), 3)
	if st <= 2:
		var dots: Dictionary = _v.get("s1_dots", {})
		var dirs: Dictionary = _v.get("s1_dirs", {})
		var signs: Dictionary = _v.get("s2_signs", {})
		for w in walls():
			var r := wall_rect(w)
			var slid := st >= 2 or BoxLogic.slid(pr, w)
			board.draw_rect(r, Color(0.55, 0.4, 0.25) if not slid else Color(0.18, 0.12, 0.08))
			board.draw_rect(r, UiKit.INK, false, 2.0)
			if slid and signs.has(w):
				SignDraw.draw(board, str(signs[w]), r.get_center(), minf(r.size.x, r.size.y) * 0.3, UiKit.IVORY, Color(0.18, 0.12, 0.08))
			else:
				var n := int(dots.get(w, 0))
				for k in n:
					board.draw_circle(r.get_center() + Vector2((k - n * 0.5 + 0.5) * 18.0, -14), 6.0, Color(0.95, 0.92, 0.85))
				# the inlaid mother-of-pearl arrow: which way the panel goes
				board.draw_string(font, r.get_center() + Vector2(-20, 26), str(DIR_ARROW.get(str(dirs.get(w, "")), "")),
					HORIZONTAL_ALIGNMENT_CENTER, 40, 30, Color(0.95, 0.92, 0.85))
	if st == 2:
		var arrows: Array = _v.get("s2_arrows", [])
		# the arrows are engraved on the lid, each over its wheel, looking at a wall
		for i in pr["wheels"].size():
			var r := wheel_rect(i)
			board.draw_rect(r, UiKit.IVORY)
			board.draw_rect(r, UiKit.INK, false, 3.0)
			board.draw_string(font, r.position + Vector2(0, -10), str(WALL_ARROW.get(str(arrows[i]), "?")), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 40, UiKit.LAMP)
			board.draw_string(font, r.position + Vector2(0, r.size.y * 0.66), str(int(pr["wheels"][i])), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 60, UiKit.INK)
	if st >= 3:
		var flipped := bool(pr.get("flipped", false)) or _done
		if not flipped:
			board.draw_string(font, b.get_center() + Vector2(-160, 0), "⟳ " + Game.t("pz.liv02.flip"), HORIZONTAL_ALIGNMENT_CENTER, 320, 30, UiKit.LAMP)
			return
		var held: Array = _held.values()
		for c in flower_cells():
			var r := flower_rect(str(c))
			var lit: bool = held.has(c) or (_done and BoxLogic.s3_target(_v).has(c))
			Zone2Draw.rosette(board, Zone2Draw.flower_form(str(c)), r.get_center(), minf(r.size.x, r.size.y) * 0.3,
				UiKit.LAMP if lit else Color(0.75, 0.6, 0.4))
		var stamp := b.position + Vector2(b.size.x * 0.05, b.size.y * 0.1)     # values stamp: left edge, near the top
		SignDraw.draw(board, "owl", stamp, 14, Color(0.75, 0.6, 0.4), Color(0.32, 0.2, 0.12))
