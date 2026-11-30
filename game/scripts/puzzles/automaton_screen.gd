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
	set_sources(Array(_v.get("sources", ["SNAP-MIDNIGHT-SKETCH"])))
	# QA pass 3 N8: the title sits left, the owl's upper zones stay clear
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_label.offset_left = 40


func _ready() -> void:
	super._ready()
	add_reset_button()
	_sync_tray()


## v2.0-C.4: the sketch is drawn on the left only once it lies in the tray (found in the desk drawer); until then the
## tray's empty cell (easy, normal) or nothing (hard).
func _sync_tray() -> void:
	if _tray_box:
		_tray_box.visible = tray_visible() and not source_ready()
	redraw()


func _on_source_attached(_id: String) -> void:
	_sync_tray()


func _stage_dirty() -> bool:
	return not steps.is_empty()


func _reset_snapshot() -> Variant:
	return steps.duplicate()


func _reset_restore(snap: Variant) -> void:
	steps.clear()
	steps.append_array(Array(snap))
	Game.state.puzzle_progress[pz] = {"steps": steps}
	redraw()


func _reset_stage() -> void:
	steps.clear()
	Game.state.puzzle_progress[pz] = {"steps": steps}
	refresh_reset()
	redraw()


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


## A tap on a part of the owl (tests call it directly). Easy — every step checked (as v1); normal / hard — the owl
## takes every action, the beak checks; wrong → a grind, everything rolls back + a pause (v2.0 5.8).
func tap_part(part: String) -> void:
	if _done or locked():
		return
	if not AutomatonLogic.check_each(_v, level()):
		if part != "beak":
			AutomatonLogic.place(steps, part)
			Game.state.puzzle_progress[pz] = {"steps": steps}
			Audio.play("clock_step")
			hide_card()
			refresh_reset()
			redraw()
			return
		if not source_ready():
			show_card("", Game.t("pz.tray.missing"), UiKit.LAMP)
			return
		var rb := AutomatonLogic.press_beak(_v, steps)
		Game.state.puzzle_progress[pz] = {"steps": steps}
		if rb["ok"]:
			right_action()
			Audio.play("lock_open")
			finish()
		else:
			Audio.play("lock_wrong")
			wrong(rb["rule"])
			lock_pause()
		refresh_reset()
		redraw()
		return
	var r := AutomatonLogic.tap(_v, steps, part)
	Game.state.puzzle_progress[pz] = {"steps": steps}
	refresh_reset()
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
	# a right step leaves its part in the new position (spec 5.8, QA N5): drawn over the rendered owl
	for part in steps:
		_draw_moved(str(part))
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
	# the sketch, on the left: clear of «Назад» (bottom-left) and of the owl (QA M5); v2.0 — only once found
	if not source_ready():
		return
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


## The part of the owl in its new position after its step: the key turned, the ear tufts up, the eyes open, the wings
## spread, the tail fanned, the claws out, the beak open.
func _draw_moved(part: String) -> void:
	var r := _owl_rect()
	var c := owl_centre()
	var w := r.size.x
	var h := owl_h()
	var brass := Color(0.78, 0.6, 0.28)
	var ink := UiKit.INK
	match part:
		"wind":
			var k := zone_pos("wind") + Vector2(w * 0.42, 0)
			board.draw_line(k + Vector2(0, -h * 0.05), k + Vector2(0, h * 0.05), brass, 8.0)
			board.draw_arc(k + Vector2(0, -h * 0.06), h * 0.025, 0, TAU, 16, brass, 5.0)
			board.draw_arc(k, h * 0.07, -PI * 0.8, PI * 0.3, 16, Color(UiKit.LAMP, 0.9), 3.0)
		"ears":
			for sx in [-1.0, 1.0]:
				var b := c + Vector2(sx * w * 0.2, -h * 0.44)
				b.y = maxf(b.y, 96.0 + h * 0.1)  # the tuft tip stays below the question row
				var tri := PackedVector2Array([b + Vector2(-w * 0.06, 0), b + Vector2(w * 0.06, 0), b + Vector2(sx * w * 0.04, -h * 0.1)])
				board.draw_colored_polygon(tri, brass)
				board.draw_polyline(PackedVector2Array([tri[0], tri[2], tri[1]]), ink, 3.0)
		"eyes":
			for sx in [-1.0, 1.0]:
				var e := zone_pos("eyes") + Vector2(sx * w * 0.15, 0)
				board.draw_circle(e, w * 0.07, UiKit.IVORY)
				board.draw_arc(e, w * 0.07, 0, TAU, 20, ink, 3.0)
				board.draw_circle(e, w * 0.03, Color(1.0, 0.7, 0.2) if _done else ink)
		"wings":
			for sx in [-1.0, 1.0]:
				var root := c + Vector2(sx * w * 0.38, -h * 0.02)
				var wing := PackedVector2Array([root + Vector2(0, -h * 0.08), root + Vector2(sx * w * 0.55, -h * 0.2),
					root + Vector2(sx * w * 0.5, h * 0.02), root + Vector2(sx * w * 0.3, h * 0.12), root + Vector2(0, h * 0.1)])
				board.draw_colored_polygon(wing, brass)
				wing.append(wing[0])
				board.draw_polyline(wing, ink, 3.0)
		"tail":
			var t := zone_pos("tail")
			for i in 5:
				var a := PI * 0.5 + (i - 2) * 0.28
				board.draw_line(t, t + Vector2(cos(a), sin(a)) * h * 0.12, brass, 10.0)
				board.draw_line(t, t + Vector2(cos(a), sin(a)) * h * 0.12, ink, 2.0)
		"claws":
			for sx in [-1.0, 1.0]:
				var f := zone_pos("claws") + Vector2(sx * w * 0.12 - w * 0.12, 0)
				for i in 3:
					board.draw_line(f, f + Vector2((i - 1) * w * 0.04, h * 0.04), ink, 4.0)
		"beak":
			var bk := zone_pos("beak")
			board.draw_colored_polygon(PackedVector2Array([bk + Vector2(-w * 0.05, 0), bk + Vector2(w * 0.05, 0), bk + Vector2(0, -h * 0.04)]), brass)
			board.draw_colored_polygon(PackedVector2Array([bk + Vector2(-w * 0.04, h * 0.015), bk + Vector2(w * 0.04, h * 0.015), bk + Vector2(0, h * 0.06)]), brass)
			if _done:
				board.draw_rect(Rect2(bk + Vector2(-w * 0.02, h * 0.01), Vector2(w * 0.25, h * 0.03)), UiKit.IVORY)
