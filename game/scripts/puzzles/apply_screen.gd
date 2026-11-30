class_name ApplyScreen
extends Zone2PuzzleScreen
## PZ-STUDY-01 (T06) «Проба осадка» (slice-02-spec 5.7; Ф-I-1): the cup of Tarn (from above, 40°) or the master's
## teapot — a dark-brown ring of residue on light enamel (contrast ≥ 40 %). Pick the empty jar from the bag tray and
## touch the vessel with it (UI-TUT-17; another thing — FB-GEN-02), then — v2.0 5.7: an honest action, not a puzzle —
## «Собрать осадок со дна» (pz.study01.action), ONE swipe of the spoon: the residue visibly flows into the jar →
## «Взять» (RewardView) → DLG-STUDY-024. Gives IT-SEDIMENT-JAR (its description by the branch) and CL-SEDIMENT.

var target := "cup"                 # cup / teapot (hotspots.yaml puzzle_arg)
var jar_on := false
var strokes := 0
var _sel := ""
var _stroke_from := Vector2(-1, -1)


func _setup_puzzle() -> void:
	set_background("cu_kit_teapot" if target == "teapot" else "cu_study_cup")
	set_title(Game.t("pz.study01.title"))
	var y := 168.0                                     # under the «Сумка» label (QA pass 3 N2)
	var tl := UiKit.label(Game.t("pz.study01.tray"), UiKit.FONT_UI - 4, UiKit.LAMP)
	tl.position = Vector2(24, 100)
	tl.size = Vector2(300, 48)
	tl.autowrap_mode = TextServer.AUTOWRAP_OFF          # QA pass 4: it stood letter by letter
	add_child(tl)
	for it in Game.state.inventory:
		var b := UiKit.button(Game.t(Game.data.item(it).get("name_key", it)), 300)
		b.position = Vector2(24, y)
		b.custom_minimum_size.y = UiKit.BIG_TAP
		b.pressed.connect(use_item.bind(str(it)))
		add_child(b)
		y += UiKit.BIG_TAP + 12


func _ready() -> void:
	super._ready()
	tutorial_once("UI-TUT-17")


func need() -> int:
	return int(_v.get("strokes", 3))


func vessel_rect() -> Rect2:
	return Rect2(board.size * Vector2(0.38, 0.22), board.size * Vector2(0.34, 0.56))


## A thing from the bag touched to the vessel (tests call it directly).
func use_item(it: String) -> void:
	if _done or jar_on:
		return
	if it != str(_v.get("tool", "IT-JAR")):
		wrong("wrong_item")
		return
	jar_on = true
	hide_card()
	set_title(Game.t("pz.study01.action"))
	redraw()


## One pass of the spoon across the bottom.
func stroke() -> void:
	if _done or not jar_on:
		return
	strokes += 1
	Audio.play("pen_mark")
	if strokes >= need():
		Game.state.set_flag("sample." + target)
		# the residue flows into the jar (0.8 s), then the jar is shown to be taken
		var tw := create_tween()
		tw.tween_method(func(k: float) -> void:
			_flow = k
			redraw(), 0.0, 1.0, 0.8)
		tw.tween_callback(finish)
	redraw()


var _flow := 0.0


func _board_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if ev.pressed and vessel_rect().has_point(ev.position):
			_stroke_from = ev.position
			accept_event()
		elif not ev.pressed and _stroke_from.x >= 0.0:
			if ev.position.distance_to(_stroke_from) > 120.0:
				stroke()
			_stroke_from = Vector2(-1, -1)


func _draw_board() -> void:
	var r := vessel_rect()
	var c := r.get_center()
	var rad := minf(r.size.x, r.size.y) * 0.5
	board.draw_circle(c, rad, Color(0.93, 0.92, 0.88))
	board.draw_arc(c, rad, 0, TAU, 48, UiKit.INK, 4.0)
	var left := 1.0 - _flow
	board.draw_arc(c, rad * 0.55, 0, TAU, 48, Color(0.32, 0.2, 0.1, 0.95 * left), rad * 0.18)
	if target == "cup":
		var cup: Array = Game.data.values("PZ-DIN-01", level()).get("tarn_cup", {}).get(level(), [])
		Zone2Draw.cup_border(board, cup, Rect2(c + Vector2(-rad, rad + 14), Vector2(rad * 2, 60)))
	if jar_on:
		var j := Rect2(r.end + Vector2(10, -160), Vector2(90, 120))
		board.draw_rect(j, Color(0.85, 0.92, 0.95, 0.6))
		board.draw_rect(j, UiKit.INK, false, 3.0)
		board.draw_rect(Rect2(j.position + Vector2(0, j.size.y * (1.0 - _flow * 0.6)), Vector2(j.size.x, j.size.y * _flow * 0.6)), Color(0.32, 0.2, 0.1, 0.8))
		if _flow > 0.0 and _flow < 1.0:
			board.draw_line(c, j.get_center(), Color(0.32, 0.2, 0.1, 0.8), 10.0 * (1.0 - _flow) + 2.0)
