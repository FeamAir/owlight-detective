class_name DifferencesScreen
extends Zone2PuzzleScreen
## PZ-LIV-03 (T09, bonus) «Две фотографии мастерской» (slice-02-spec 5.5): the original from the album and the copy in
## its frame («Мастерская»), side by side, 45 % of the width each, sepia. A tap on either photo at a difference rings
## it in ink on both and says its line (DLG-LIV-040 main, 041…046 the others); the counter «Найдено: N из M» is in
## the question row. Solved by the main difference (the second craftsman at the bench, in half-shade); the others are
## optional — the screen stays open (the solve card comes after «Готово»). A miss — FB-LIV03-E1; 3 misses in 10 s —
## a 2 s pause and «Не торопиться». Easy: after the first find Clara's pencil frame round the bench.
## The photos are drawn by the engine from puzzles/layouts.yaml (placeholder for the blockout render). Logic —
## DifferencesLogic.

# texts v2.0 13.1: easy 040–044; normal + 045 the master's shadow, 046 two mugs, 047 the reflection; hard + 048 aprons,
# 049 the floorboard seam, 050 the lamp's shadow, 051 the vice handle
const LINES := {"worker": "DLG-LIV-040", "sign_board": "DLG-LIV-041", "wall_clock": "DLG-LIV-042",
	"crate_year": "DLG-LIV-043", "cat": "DLG-LIV-044", "worker_shadow_left": "DLG-LIV-045", "two_mugs_one_man": "DLG-LIV-046",
	"window_reflection": "DLG-LIV-047", "two_aprons_one_man": "DLG-LIV-048", "floorboard_seam": "DLG-LIV-049",
	"lamp_shadow": "DLG-LIV-050", "vice_handle": "DLG-LIV-051"}

var pr: Dictionary = {}
var _layout_d: Dictionary = {}
var clock := 0.0


func _setup_puzzle() -> void:
	set_background("cu_liv_album")
	_layout_d = Game.data.layout(pz)
	pr = progress(DifferencesLogic.new_progress())
	pr["paused_until"] = -1.0
	_update_title()
	if DifferencesLogic.is_solved(_v, pr, _layout_d):
		_solved_main.call_deferred()


func _process(delta: float) -> void:
	clock += delta
	if float(pr["paused_until"]) > 0.0 and clock >= float(pr["paused_until"]):
		pr["paused_until"] = -1.0
		_update_title()


func _update_title() -> void:
	# the counter is allowed here (a search: each find proves itself); hard — «найдено N» without the total (5.5 v2)
	var t := Game.t("pz.liv03.question") + "   "
	if bool(_v.get("counter_total", true)):
		t += Game.t("pz.liv03.counter", {"n": pr["found"].size(), "m": DifferencesLogic.diffs(_v).size()})
	else:
		t += Game.t("pz.liv03.found", {"n": pr["found"].size()})
	if clock < float(pr["paused_until"]):
		t += "   " + Game.t("pz.liv03.slow")
	set_title(t)


func photo_rect(copy: bool) -> Rect2:
	# the renders are 4:3 (1600×1200): keep the aspect so the zones of layouts.yaml sit on what is drawn
	var w := minf(board.size.x * 0.47, (board.size.y - 210.0) / 0.75)
	var h := w * 0.75
	var gap := (board.size.x - 2.0 * w) / 3.0
	var x := gap * 2.0 + w if copy else gap
	return Rect2(Vector2(x, 120), Vector2(w, h))


## A tap at a share of the photo (tests call it with the layout position).
func rects() -> Dictionary:
	return Game.data.raw.get("liv03_rects", {}).get(level(), {})


func tap_photo(p: Vector2) -> void:
	if _done or locked():
		return
	# owner notes v3 21: the difference's own rectangle; a miss costs a growing pause (3 → 6 → 10 s)
	var r := DifferencesLogic.tap_rects(_v, rects(), pr, p) if not rects().is_empty() else DifferencesLogic.tap(_v, _layout_d, pr, p, clock)
	if str(r["kind"]) == "found":
		right_action()
	elif str(r["kind"]) == "miss" and not rects().is_empty():
		Game.state.record_attempt(pz, false)
		lock_pause()
		_update_title()
		redraw()
		return
	match str(r["kind"]):
		"found":
			var ln: String = LINES.get(str(r["id"]), "")
			if ln != "":
				Game.state.note_line(ln)
				show_card("", Game.line(ln), UiKit.LAMP)
			Audio.play("pen_mark")
			if r["solved"]:
				_solved_main()
		"miss":
			Game.state.record_attempt(pz, false)
			var ml := str(node().get("miss_line", "FB-LIV03-E1"))
			Game.state.note_line(ml)
			show_card(Game.t("pz.liv03.slow") if r["slow"] else "", Game.line(ml), UiKit.LAMP)
	_update_title()
	redraw()


## The main difference found (spec 5.5, decision 4): the puzzle is solved, the screen stays open — the other
## differences can still be found; «Готово» (or Back) brings the solve card.
func _solved_main() -> void:
	if _ready_btn != null:
		return
	_ready_btn = add_action_button(Game.t("pz.kit02.done"), 280)
	_ready_btn.pressed.connect(func() -> void: finish())


var _ready_btn: Button


func on_back() -> bool:
	if not _done and DifferencesLogic.is_solved(_v, pr, _layout_d):
		finish()
		return true
	return super.on_back()


func _board_input(ev: InputEvent) -> void:
	if not TapCatcher.is_tap(ev):
		return
	var r := photo_rect(true)                  # only the copy counts (owner notes v3 21)
	if r.has_point(ev.position):
		accept_event()
		tap_photo((ev.position - r.position) / r.size)


func _draw_board() -> void:
	var font := ThemeDB.fallback_font
	for copy in [false, true]:
		var r := photo_rect(copy)
		_draw_photo(r, copy)
		board.draw_string(font, r.position + Vector2(0, r.size.y + 34), Game.t("pz.liv03.copy" if copy else "pz.liv03.original")
			+ ("  · " + Game.t("frame.workshop") if copy else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, UiKit.LAMP)
		for id in pr["found"]:
			var rc: Array = rects().get(str(id), [])
			if rc.size() == 4:
				board.draw_rect(Rect2(r.position + Vector2(float(rc[0]), float(rc[1])) * r.size, Vector2(float(rc[2]), float(rc[3])) * r.size), Color("#1d3a7a"), false, 4.0)
				continue
			var z := DifferencesLogic.zone(_layout_d, str(id))
			if not z.is_empty():
				board.draw_arc(r.position + Vector2(float(z["x"]), float(z["y"])) * r.size, float(z["r"]) * r.size.x, 0, TAU, 32, Color("#1d3a7a"), 4.0)
		if level() == "easy" and pr["found"].size() >= int(_v.get("pencil_frame_after_found", 1)) and not pr["found"].has("worker"):
			var z := DifferencesLogic.zone(_layout_d, "worker")
			if not z.is_empty():
				var c: Vector2 = r.position + Vector2(float(z["x"]), float(z["y"])) * r.size
				board.draw_rect(Rect2(c - r.size * 0.22, r.size * 0.44), Color(0.3, 0.3, 0.3, 0.7), false, 2.0)


## QA pass 3 K2: A's renders of the workshop (assets/cu/photo_workshop_orig.jpg, photo_workshop_copy_<level>.jpg),
## the zones of the differences from layouts.yaml (generated from the same render's ID pass) — what is tapped is
## what is seen. TextureRects (not draw_texture_rect, see RewardView).
var _pics := {}


func _draw_photo(r: Rect2, copy: bool) -> void:
	var key := "copy" if copy else "orig"
	if not _pics.has(key):
		var tr := TextureRect.new()
		tr.texture = Game.data.texture("cu", "photo_workshop_copy_" + level() if copy else "photo_workshop_orig")
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.show_behind_parent = true
		board.add_child(tr)
		_pics[key] = tr
	var t: TextureRect = _pics[key]
	t.position = r.position
	t.size = r.size
	board.draw_rect(r.grow(3), Color(0.3, 0.22, 0.14), false, 6.0)


func _person(foot_top: Vector2, h: float, col: Color) -> void:
	board.draw_circle(foot_top + Vector2(0, h * 0.1), h * 0.1, col)
	board.draw_rect(Rect2(foot_top + Vector2(-h * 0.14, h * 0.2), Vector2(h * 0.28, h * 0.5)), col)
