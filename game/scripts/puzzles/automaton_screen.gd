class_name AutomatonScreen
extends Zone2PuzzleScreen
## PZ-STUDY-02 (T11) «Пробуждение «Полночи»» (slice-02-spec 5.8): the owl in the centre (60 % of the height); on the
## left, under the glass of the same desk, Tarn's sketch — numbers (some hidden by the ring of a cup), cut-away
## drawings with captions, a line on the margin (sketch.cap.*, sketch.margin — engine text, class B). Zones ≥ 64 dp:
## the winding key, ear tufts, eyelids, wings, tail, (hard) claws, the beak. A right step stays and the sketch gets a
## pencil tick; a wrong one — the spring runs down, the parts roll back, the ticks are erased. Solved: amber eyes, the
## note DOC-PATH-000 slides out of the beak. Logic — AutomatonLogic.

const ZONES := {"wind": Vector2(0.0, 0.28), "ears": Vector2(0.0, -0.42), "eyes": Vector2(0.0, -0.26),
	"wings": Vector2(-0.3, 0.02), "tail": Vector2(0.0, 0.42), "claws": Vector2(0.18, 0.46), "beak": Vector2(0.0, -0.12)}

var steps: Array = []


func _setup_puzzle() -> void:
	set_background("cu_study_midnight")
	set_title(Game.t("pz.study02.title"))
	var pr := progress({"steps": []})
	steps = pr["steps"]


func owl_centre() -> Vector2:
	return Vector2(board.size.x * 0.62, board.size.y * 0.52)


func owl_h() -> float:
	return board.size.y * 0.6


func zone_pos(part: String) -> Vector2:
	return owl_centre() + ZONES[part] * owl_h()


## A tap on a part of the owl (tests call it directly).
func tap_part(part: String) -> void:
	if _done:
		return
	var r := AutomatonLogic.tap(_v, steps, part)
	Game.state.puzzle_progress[pz] = {"steps": steps}
	if r["done"]:
		Audio.play("lock_open")
		finish()
	elif not r["ok"]:
		Audio.play("lock_wrong")
		wrong_with("step", {"step": r["step"]})
	else:
		Audio.play("clock_step")
		hide_card()
	redraw()


func _board_input(ev: InputEvent) -> void:
	if not TapCatcher.is_tap(ev):
		return
	var best := ""
	var bd := 1e9
	for part in AutomatonLogic.parts(_v):
		var d: float = ev.position.distance_to(zone_pos(part))
		if d < maxf(UiKit.BIG_TAP * 0.6, owl_h() * 0.09) and d < bd:
			best = part
			bd = d
	if best != "":
		accept_event()
		tap_part(best)


func _draw_board() -> void:
	var font := ThemeDB.fallback_font
	var c := owl_centre()
	var h := owl_h()
	# the owl: body, head, wings — parts in their new position once their step is done
	var brass := Color(0.55, 0.42, 0.22)
	board.draw_circle(c + Vector2(0, h * 0.12), h * 0.3, brass)
	board.draw_circle(c + Vector2(0, -h * 0.24), h * 0.2, brass)
	var open_w := steps.has("wings")
	for sx in [-1.0, 1.0]:
		var w0 := c + Vector2(sx * h * 0.28, 0)
		var w1 := c + Vector2(sx * h * (0.5 if open_w else 0.3), h * (-0.05 if open_w else 0.3))
		board.draw_line(w0, w1, brass.darkened(0.3), h * 0.06)
		var ear := c + Vector2(sx * h * 0.12, -h * (0.46 if steps.has("ears") else 0.4))
		board.draw_colored_polygon(PackedVector2Array([ear, ear + Vector2(sx * h * 0.06, h * 0.08), ear + Vector2(-sx * h * 0.04, h * 0.08)]), brass.darkened(0.2))
		var eye := c + Vector2(sx * h * 0.08, -h * 0.26)
		board.draw_circle(eye, h * 0.05, Color(1.0, 0.7, 0.2) if _done else (UiKit.IVORY if steps.has("eyes") else brass.darkened(0.4)))
	board.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -h * 0.17), c + Vector2(h * 0.04, -h * 0.1), c + Vector2(-h * 0.04, -h * 0.1)]),
		UiKit.LAMP if steps.has("beak") or _done else brass.darkened(0.3))
	if _done:
		board.draw_rect(Rect2(c + Vector2(-h * 0.02, -h * 0.1), Vector2(h * 0.12, h * 0.04)), UiKit.IVORY)
	for part in AutomatonLogic.parts(_v):
		var p := zone_pos(part)
		board.draw_arc(p, maxf(UiKit.BIG_TAP * 0.5, h * 0.07), 0, TAU, 24, Color(UiKit.LAMP, 0.35), 2.0)
	# the sketch under the glass, on the left
	var sk := Rect2(Vector2(40, 120), Vector2(board.size.x * 0.34, board.size.y * 0.74))
	board.draw_rect(sk, Color(0.9, 0.86, 0.76))
	board.draw_rect(sk, UiKit.INK, false, 2.0)
	var seq: Array = _v.get("sequence", [])
	var visible: Array = []
	for vv in _v.get("visible", []):
		visible.append(int(vv))
	var y := sk.position.y + 40
	for i in seq.size():
		var shown := visible.has(i + 1)
		var label := ("%d  " % (i + 1)) + (Game.t("sketch.part." + str(seq[i])) if shown else "●")
		board.draw_string(font, Vector2(sk.position.x + 20, y), label if shown else "%d  ◯" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, UiKit.INK)
		if i < steps.size():
			board.draw_string(font, Vector2(sk.end.x - 50, y), "✓", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.2, 0.2, 0.2))
		y += 40
	var caps: Array = []
	match level():
		"easy":
			caps = ["sketch.cap.wind", "sketch.cap.beak"]
		"normal":
			caps = ["sketch.cap.wind", "sketch.cap.ears", "sketch.cap.tail", "sketch.margin", "sketch.cap.beak"]
		"hard":
			caps = ["sketch.cap.wind", "sketch.cap.ears", "sketch.cap.tail", "sketch.margin", "sketch.cap.claws",
				"sketch.cap.crossed", "sketch.cap.beak"]
	y += 10
	for k in caps:
		var txt := Game.t(k)
		board.draw_string(font, Vector2(sk.position.x + 20, y), txt, HORIZONTAL_ALIGNMENT_LEFT, sk.size.x - 40, 22, UiKit.WALNUT)
		if k == "sketch.cap.crossed":
			board.draw_line(Vector2(sk.position.x + 18, y - 8), Vector2(sk.position.x + 20 + font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x, y - 8), UiKit.INK, 2.0)
		y += 32
