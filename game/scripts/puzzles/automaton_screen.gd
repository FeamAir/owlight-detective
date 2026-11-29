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


## One owl (QA M6): the rendered «Полночь» of the close-up; the touch zones sit on it (world/cu_zones.yaml midnight).
func _owl_rect() -> Rect2:
	var z: Dictionary = Game.data.raw.get("cu_zones", {}).get("cu_study_midnight", {}).get("zones", {}).get("midnight", {})
	if z.is_empty():
		return Rect2(board.size * Vector2(0.45, 0.05), board.size * Vector2(0.22, 0.9))
	return Rect2(Vector2(float(z["x"]), float(z["y"])) * board.size, Vector2(float(z["w"]), float(z["h"])) * board.size)


func owl_centre() -> Vector2:
	var r := _owl_rect()
	return r.position + r.size * Vector2(0.5, 0.52)


func owl_h() -> float:
	return _owl_rect().size.y * 0.92


func zone_pos(part: String) -> Vector2:
	var z: Vector2 = ZONES[part]
	var r := _owl_rect()
	return owl_centre() + Vector2(z.x * r.size.x * 1.4, z.y * owl_h())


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
	var h := owl_h()
	# marks on the rendered owl: a ring per part, lit when its step is done; amber eyes when awake
	for part in AutomatonLogic.parts(_v):
		var p := zone_pos(part)
		var done: bool = steps.has(part) or _done
		var rr := maxf(UiKit.BIG_TAP * 0.5, h * 0.06)
		if done:
			board.draw_circle(p, rr, Color(UiKit.LAMP, 0.25))
		board.draw_arc(p, rr, 0, TAU, 28, Color(UiKit.LAMP, 0.9 if done else 0.45), 3.0)
	if _done:
		for sx in [-1.0, 1.0]:
			board.draw_circle(zone_pos("eyes") + Vector2(sx * h * 0.05, 0), h * 0.02, Color(1.0, 0.7, 0.2))
	# the sketch under the glass, on the left: clear of «Назад» (bottom-left) and of the owl (QA M5)
	var sk := Rect2(Vector2(24, 104), Vector2(minf(_owl_rect().position.x - 48.0, board.size.x * 0.4), board.size.y - 104 - 150))
	board.draw_rect(sk, Color(0.9, 0.86, 0.76))
	board.draw_rect(sk, UiKit.INK, false, 2.0)
	var seq: Array = _v.get("sequence", [])
	var visible: Array = []
	for vv in _v.get("visible", []):
		visible.append(int(vv))
	var fs := 22
	var colw := (sk.size.x - 24) * 0.5
	var rows := int(ceil(seq.size() / 2.0))
	for i in seq.size():
		var shown := visible.has(i + 1)
		var x := sk.position.x + 12 + (i / rows) * colw
		var y := sk.position.y + 30 + (i % rows) * 30
		var label := ("%d  %s" % [i + 1, Game.t("sketch.part." + str(seq[i]))]) if shown else "%d  ◯" % (i + 1)
		if i < steps.size():
			label += "  ✓"
		board.draw_string(font, Vector2(x, y), label, HORIZONTAL_ALIGNMENT_LEFT, colw - 8, fs, UiKit.INK)
	var caps: Array = []
	match level():
		"easy":
			caps = ["sketch.cap.wind", "sketch.cap.beak"]
		"normal":
			caps = ["sketch.cap.wind", "sketch.cap.ears", "sketch.cap.tail", "sketch.margin", "sketch.cap.beak"]
		"hard":
			caps = ["sketch.cap.wind", "sketch.cap.ears", "sketch.cap.tail", "sketch.margin", "sketch.cap.claws",
				"sketch.cap.crossed", "sketch.cap.beak"]
	var cy := sk.position.y + 30 + rows * 30 + 8
	var cw := sk.size.x - 24
	var cfs := 20 if caps.size() > 5 else 22
	for k in caps:
		var txt := "— " + Game.t(k)
		var hh := UiKit.text_height(txt, cw, cfs)
		board.draw_multiline_string(font, Vector2(sk.position.x + 12, cy + cfs), txt, HORIZONTAL_ALIGNMENT_LEFT, cw, cfs, -1, UiKit.WALNUT)
		if k == "sketch.cap.crossed":
			var lw := minf(font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, cfs).x, cw)
			board.draw_line(Vector2(sk.position.x + 12, cy + cfs * 0.65), Vector2(sk.position.x + 12 + lw, cy + cfs * 0.65), UiKit.INK, 2.0)
		cy += hh + 4
