class_name Zone10PuzzleScreen
extends Zone9PuzzleScreen
## Blockout screens of the zone-10 puzzles (slice-10-spec v0.3, 6.1–6.11; playable without art). The widgets of the
## zone-5 / zone-8 screens, a mode per node.screen:
##   night_search  (CEL-02) — the floor by the cellar stairs: find the night visitor's traces (the PIER-03 engine);
##   gauges        (CEL-04) — three cylinders A, B (by the door), C (spare), six cocks; the safety counter (N, H);
##   valve_key     (CEL-05) — automatic at the door (Zone10.boiler_door); the screen only turns the key;
##   tracings      (BOIL-03) — Tarn's tracings onto the scheme: both crosses on the scheme's crosses → it snaps;
##   steam_pipes   (BOIL-02) — the grid of turning sections; «Пустить пар» (N, H), the steam seen at once (E);
##   gear_panel    (BOIL-01) — the wheels of the tray into the sockets between E and O, the lever «дом / башня»;
##   burnt_plans   (BOIL-04) — the scraps from the firebox (the ARCH-04 engine, stage 1 only), then the sheet;
##   flour         (CEL-01) — a handful of flour before a rack: at the door it streams under (no wrong answer);
##   rack_handles  (CEL-03) — the bottle handles of the middle rack, turned in order (N, H — and their way); «Потянуть»;
##   julian_slots  (BIL-03) — Clara's two sentences to Julian with a gap each: the card that proves it;
##   bookcase_hooks (STUDY-06) — three hooks on slots behind the books; drags with links, the nose (N, H); «Нажать».
## Rules and answers: Zone10Puzzles (the same as the solvers of tools/zone10_data.py). Tests drive it with
## set_answer(Zone10Puzzles.solution(...)) + check().

const ACT10 := {"gauges": "", "steam_pipes": "pz.boil02.steam", "gear_panel": "pz.boil01.run",
	"rack_handles": "pz.cel03.pull", "julian_slots": "pz.bil03.say", "bookcase_hooks": "pz.study06.press"}
## Rule 29 / C.4: the sources beside a puzzle — the snapshot of the doll's cellar by the rack; the route by the pipes;
## the laundry list by the hooks.
const SOURCES10 := {
	"PZ-CEL-03": [["SNAP-DOLL-CELLAR"]],
	"PZ-BOIL-02": [["CL-STEAM-ROUTE", "SNAP-BOIL-ROUTE"]],
	"PZ-STUDY-06": [["DOC-KITCHEN-LAUNDRY", "CL-LAUNDRY"]],
}
const IRON := Color(0.3, 0.3, 0.33)
const COPPER := Color(0.72, 0.42, 0.22)
const STEAM := Color(0.92, 0.9, 0.85)
const FLOUR := Color(0.95, 0.93, 0.86)
const BLACK_GREASE := Color(0.05, 0.05, 0.07)
const BROWN_OIL := Color(0.66, 0.42, 0.18)
const SHAPES := {"circle": "○", "square": "□", "triangle": "△"}

var _sel := ""                        # tracings: the tracing in hand; gear_panel: the wheel in hand; julian_slots: the slot
var _floor_tex: Texture2D             # night_search: held (a texture only drawn is freed before it shows)


func sources_table() -> Dictionary:
	return SOURCES10


func _bg_name() -> String:
	return ""                         # cu_cel_* / cu_boil_* come with the blockout render (programmer 2)


# ------------------------------------------------------------ open / fresh / review

func _fresh() -> Dictionary:
	match mode:
		"night_search":
			return {"found": [], "guess": {"run": 0, "step": 0}}
		"gauges":
			return {"st": Zone10Puzzles.cel04_start(_v), "n": 0}
		"valve_key":
			return {}
		"tracings":
			return {"placed": {}, "rot": Zone10Puzzles.boil03_start_rot(_v, level())}
		"steam_pipes":
			return {"rots": {}}
		"gear_panel":
			return {"fill": {}, "lever": "house", "stage": 1}
		"burnt_plans":
			var rot := {}
			for s in Zone7Puzzles.arch04_scraps(_v):
				rot[str(s["id"])] = int(s["rot"])
			return {"rot": rot, "aside": []}
		"flour":
			return {"poured": [], "used": 0}
		"rack_handles":
			return {"seq": [], "turns": []}
		"julian_slots":
			return {"put": {}}
		"bookcase_hooks":
			var st := Zone10Puzzles.study06_start(_v)
			return {"pos": st["pos"], "side": st["side"]}
	return {}


func _on_open() -> void:
	_cut_object_line()
	match mode:
		"gear_panel":
			if level() != "easy":
				_say_once("DLG-BOIL-012")                 # «колёс в лотке больше, чем гнёзд» (6.6, v0.2)
		"bookcase_hooks":
			if level() != "easy":
				_say_once("DLG-STUDY-Z10-003")            # the nose turns over at a touch (6.11, v0.2)
	if mode in ["night_search", "tracings", "steam_pipes"]:
		board.mouse_filter = Control.MOUSE_FILTER_STOP
		board.gui_input.connect(_on_board_input)
	var key := str(ACT10.get(mode, ""))
	if key != "" and not (mode == "steam_pipes" and level() == "easy"):
		var act := add_action_button(Game.t(key), 320)
		act.pressed.connect(check)
	_stage_ui()


## QA r1 М-6: a thought of another object (the boiler door's «Не поддаётся…») still on the subtitle strip when the
## screen opens is cut — the screen starts clean. Story lines (src "") are never cut (explore_screen.say).
func _cut_object_line() -> void:
	var n: Node = get_parent()
	while n != null and not n.has_method("cut_object_lines"):
		n = n.get_parent()
	if n != null:
		n.call("cut_object_lines")


func _stage_ui() -> void:
	if _action == null or _done:
		return
	if mode == "gear_panel":
		_action.text = Game.t("pz.boil01.wipe" if int(input.get("stage", 1)) == 2 else "pz.boil01.run")
	if mode == "rack_handles":
		_action.visible = level() != "easy"


func _review() -> void:
	begin_review()
	set_answer(Zone10Puzzles.solution(Game.data, pz, level()))
	_refresh()


func _on_lock_end() -> void:
	if mode == "rack_handles" or mode == "gauges":
		_refresh()


# ------------------------------------------------------------ check (all modes)

func check() -> void:
	if _done or locked():
		return
	var res: Dictionary
	match mode:
		"night_search":
			if Zone7Puzzles.pier03_done(_v, input["found"]):
				_save_progress()
				finish("pz.solved_generic")
			return
		"gauges":
			if Zone10Puzzles.cel04_done(_v, input["st"]):
				_save_progress()
				finish("pz.solved_generic")
			return
		"valve_key":
			finish("pz.solved_generic")
			return
		"tracings":
			if Zone10Puzzles.boil03_done(_v, level(), input["placed"], input["rot"]):
				_save_progress()
				finish("pz.solved_generic")
			return
		"steam_pipes":
			res = Zone10Puzzles.boil02_check(_v, Zone10Puzzles.outlets(Game.data, level()), input["rots"])
			if not res["ok"] and level() == "easy":
				return                                     # easy: the steam is seen at once; no «Неверно»
		"gear_panel":
			if int(input.get("stage", 1)) == 2:
				_say("DLG-BOIL-015")                       # hard: the feather's sign wiped of the grease (6.6)
				_save_progress()
				finish("pz.solved_generic")
				return
			res = Zone10Puzzles.boil01_check(_v, input["fill"], str(input.get("lever", "")))
			if res["ok"] and level() == "hard":
				input["stage"] = 2                         # the cover clicks open — the feather under black grease
				_save_progress()
				_refresh()
				return
		"burnt_plans":
			if Zone7Puzzles.arch04_assembled(_v, input["rot"], input["aside"]):
				_save_progress()
				finish("pz.solved_generic")
			return
		"flour":
			if input["poured"].has(Zone10Puzzles.cel01_door(_v)):
				_save_progress()
				finish("pz.solved_generic")
			return
		"rack_handles":
			res = Zone10Puzzles.cel03_check(_v, input["seq"], input["turns"])
		"julian_slots":
			res = Zone10Puzzles.bil03_check(_v, input["put"])
		"bookcase_hooks":
			res = Zone10Puzzles.study06_check(_v, input["pos"], input["side"])
		_:
			return
	if res["ok"]:
		_save_progress()
		finish("pz.solved_generic")
		return
	_wrong(res)


## Decision 83 (as rule 70): on easy no puzzle of zone 10 pauses after a mistake; on normal / hard 3 → 6 → 10 s.
func _wrong(res: Dictionary) -> void:
	fb_params = res.get("params", {})
	var easy := level() == "easy"
	match mode:
		"steam_pipes":
			wrong("leak")                                  # N, H: a short hiss; the sections stay as they lie
		"gear_panel":
			wrong(str(res["rule"]))
		"rack_handles":
			wrong("wrong")                                 # every handle clicks back
			input = _fresh()
		"julian_slots":
			wrong("wrong")
			if easy:
				for s in res.get("params", {}).get("wrong", []):
					input["put"].erase(str(s))             # the slot lit, the card back to the tray (Julian shrugs)
		"bookcase_hooks":
			wrong("wrong")
	if not easy:
		lock_pause()
	_save_progress()
	_refresh()


## Tests / smoke: the whole input in the form of Zone10Puzzles.solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"night_search":
			input["found"] = Array(ans).duplicate()
		"gauges":
			input = _fresh()
			for c in ans:
				pour(int(c[0]), int(c[1]))
				if _done:
					return
		"tracings":
			var d: Dictionary = ans
			input["placed"] = Dictionary(d.get("placed", {})).duplicate(true)
			input["rot"] = Dictionary(d.get("rot", {})).duplicate(true)
		"steam_pipes":
			input["rots"] = Dictionary(ans).duplicate()
		"gear_panel":
			var g: Dictionary = ans
			input["fill"] = Dictionary(g.get("fill", {})).duplicate()
			input["lever"] = str(g.get("lever", "house"))
		"burnt_plans":
			for s in Zone7Puzzles.arch04_scraps(_v):
				input["rot"][str(s["id"])] = 0
				if bool(s["foreign"]) and not input["aside"].has(str(s["id"])):
					input["aside"].append(str(s["id"]))
		"flour":
			pour_flour(str(ans))
			return
		"rack_handles":
			var r: Dictionary = ans
			input["seq"] = Array(r.get("seq", [])).duplicate()
			input["turns"] = Array(r.get("turns", [])).duplicate()
		"julian_slots":
			input["put"] = Dictionary(ans).duplicate()
		"bookcase_hooks":
			var b: Dictionary = ans
			input["pos"] = Array(b.get("pos", [])).duplicate()
			input["side"] = Array(b.get("side", [])).duplicate()
	_refresh()


func _on_board_input(ev: InputEvent) -> void:
	if _done or locked():
		return
	var pos := Vector2.ZERO
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		pos = ev.position
	elif ev is InputEventScreenTouch and ev.pressed:
		pos = ev.position
	else:
		return
	tap_board(pos)


## A tap on the left picture (tests call it with a board position).
func tap_board(pos: Vector2) -> void:
	match mode:
		"night_search":
			_search_tap(pos)
		"tracings":
			_tracing_tap(pos)
		"steam_pipes":
			_pipe_tap(pos)


# ============================================================ CEL-02 «Ночные визиты» (6.1)

func _floor_rect() -> Rect2:
	return Rect2(Vector2(10, 10), board.size - Vector2(20, 20))


func spot_pos(key: String) -> Vector2:
	var at: Array = _v.get("spots", {}).get(key, {}).get("at", [0, 0])
	var r := _floor_rect()
	return r.position + Vector2(float(at[0]) * r.size.x, float(at[1]) * r.size.y)


func _search_tap(pos: Vector2) -> void:
	var r := _floor_rect()
	var f := Vector2((pos.x - r.position.x) / maxf(r.size.x, 1.0), (pos.y - r.position.y) / maxf(r.size.y, 1.0))
	var s := Zone7Puzzles.pier03_spot_near(_v, f, r.size, UiKit.TAP * 0.5)
	if typeof(input.get("guess")) != TYPE_DICTIONARY:
		input["guess"] = {"run": 0, "step": 0}
	if s == "" or input["found"].has(s):
		if s != "":
			return
		# decision 70a: N / H — empty taps in a row → a growing pause and Clara's thought (no mistake counted)
		var pause := Zone7Puzzles.pier03_guess(_v, input["guess"])
		_save_progress()
		if pause > 0.0:
			lock_pause(pause)
			show_feedback({"line": "FB-CEL02-GUESS"})
			Audio.play_line("FB-CEL02-GUESS")
		return
	Zone7Puzzles.pier03_guess(_v, input["guess"], true)
	input["found"].append(s)
	_say(str(_v.get("spots", {}).get(s, {}).get("line", "")))
	_save_progress()
	_refresh()
	check()


func _side_night_search() -> void:
	if bool(_v.get("counter", false)):
		side.add_child(_row_label(Game.t("pz.shed.found", {"n": input["found"].size(),
			"m": Zone7Puzzles.pier03_targets(_v).size()}), TXT - 2, UiKit.LAMP))
	side.add_child(TraceSigns.new().setup(Zone7Puzzles.pier03_targets(_v), input["found"]))


func _draw_night_search() -> void:
	var r := _floor_rect()
	if _floor_tex == null:
		_floor_tex = Game.data.texture("cu", "cu_cel_floor")
	if _floor_tex != null:
		board.draw_texture_rect(_floor_tex, r, false)
	else:
		# the blockout before the render: the brick floor, the bottom steps and the rail on the right, three racks left
		board.draw_rect(r, Color(0.3, 0.27, 0.24))
		for k in 3:
			board.draw_rect(Rect2(r.position + Vector2(r.size.x * (0.66 + 0.06 * k), r.size.y * (0.52 + 0.12 * k)),
				Vector2(r.size.x * (0.34 - 0.06 * k), r.size.y * 0.1)), Color(0.42, 0.36, 0.3))
		board.draw_line(r.position + Vector2(r.size.x * 0.66, r.size.y * 0.5), r.position + Vector2(r.size.x * 0.98, r.size.y * 0.2),
			Color(0.45, 0.32, 0.2), 6.0)
		for k in 3:
			board.draw_rect(Rect2(r.position + Vector2(4, r.size.y * (0.05 + 0.3 * k)), Vector2(r.size.x * 0.06, r.size.y * 0.27)),
				Color(0.4, 0.3, 0.2))
		# what lies there (every target of the profile and the decoys look like things — the eye decides)
		var spots: Dictionary = _v.get("spots", {})
		for k2 in spots:
			_trace_mark(k2, spot_pos(str(k2)), minf(r.size.x, r.size.y) * 0.03)
		for d in _v.get("decoys", []):
			var c := r.position + Vector2(float(d[0]) * r.size.x, float(d[1]) * r.size.y)
			board.draw_circle(c, minf(r.size.x, r.size.y) * 0.03, Color(0.36, 0.33, 0.3))
	for k3 in input["found"]:
		board.draw_arc(spot_pos(str(k3)), maxf(26.0, UiKit.TAP * 0.4), 0, TAU, 40, UiKit.LAMP, 4.0)


func _trace_mark(k: String, c: Vector2, s: float) -> void:
	match k:
		"crumbs":
			for j in 5:
				board.draw_circle(c + Vector2(cos(j * 1.7), sin(j * 2.3)) * s, 2.5, Color(0.8, 0.65, 0.4))
		"wax":
			for j in 3:
				board.draw_circle(c + Vector2(j * s * 0.8 - s, 0), 3.5, Color(0.95, 0.9, 0.7))
		"path":
			board.draw_rect(Rect2(c - Vector2(s * 3, s * 0.5), Vector2(s * 6, s)), Color(0.4, 0.37, 0.34))
		"smear":
			board.draw_arc(c, s * 0.6, -PI * 0.5, PI * 0.5, 12, BLACK_GREASE, 4.0)
		"match":
			board.draw_line(c - Vector2(s, 0), c + Vector2(s, 0), Color(0.2, 0.15, 0.1), 3.0)


## The list of what to find (class A — no words): a drawn sign per trace, dim until found.
class TraceSigns extends Control:
	const CELL := 76.0
	const PER_ROW := 3
	var targets: Array = []
	var found: Array = []

	func setup(t: Array, f: Array) -> TraceSigns:
		targets = t
		found = f
		custom_minimum_size = Vector2(PER_ROW * CELL, int(ceil(t.size() / float(PER_ROW))) * CELL)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		return self

	func _draw() -> void:
		for i in targets.size():
			var k := str(targets[i])
			var c := Vector2((i % PER_ROW + 0.5) * CELL, (i / PER_ROW + 0.5) * CELL)
			var on := found.has(k)
			var col := UiKit.LAMP if on else Color(0.62, 0.58, 0.5)
			draw_rect(Rect2(c - Vector2(CELL, CELL) * 0.45, Vector2(CELL, CELL) * 0.9), Color(0.1, 0.09, 0.08, 0.8))
			draw_rect(Rect2(c - Vector2(CELL, CELL) * 0.45, Vector2(CELL, CELL) * 0.9), col, false, 2.0)
			match k:
				"crumbs":
					for j in 5:
						draw_circle(c + Vector2(cos(j * 1.7), sin(j * 2.3)) * 12, 3, col)
				"wax":
					draw_line(c + Vector2(0, 4), c + Vector2(0, 20), col, 6.0)
					draw_colored_polygon(PackedVector2Array([c + Vector2(0, -18), c + Vector2(6, 0), c + Vector2(-6, 0)]), col)
				"path":
					draw_line(c + Vector2(-24, 10), c + Vector2(24, -10), col, 8.0)
				"smear":
					draw_arc(c, 14, -PI * 0.5, PI * 0.5, 16, col, 5.0)
				"match":
					draw_line(c + Vector2(-18, 10), c + Vector2(14, -8), col, 3.0)
					draw_circle(c + Vector2(16, -9), 4, col)
				_:
					draw_circle(c, 10, col)


# ============================================================ CEL-04 «Манометры у двери» (6.2)

## A cock a → b opened: one transfer on the counter (N, H); the goal → the bolt goes by itself; the limit reached
## first → the safety valve resets everything, a pause and FB-CEL04-RESET.
func pour(a: int, b: int) -> void:
	if _done or locked():
		return
	var st: Array = input["st"]
	var t := Zone10Puzzles.cel04_pour(_v, st, a, b)
	if t == st:
		return                                             # nothing flows: the source empty or the receiver full
	input["st"] = t
	input["n"] = int(input["n"]) + 1
	if Zone10Puzzles.cel04_done(_v, t):
		_refresh()
		check()
		return
	var lim := Zone10Puzzles.cel04_limit(_v)
	if lim > 0 and int(input["n"]) >= lim:
		input = _fresh()
		wrong("reset")
		lock_pause()
	_save_progress()
	_refresh()


## «Сбросить»: the start again — no transfer spent, no pause.
func reset_gauges() -> void:
	if _done or locked():
		return
	input = _fresh()
	_save_progress()
	_refresh()


func _side_gauges() -> void:
	var lim := Zone10Puzzles.cel04_limit(_v)
	if lim > 0:
		# spec 6.2 / decision 83: the transfer counter in view — «Перепуски  n / limit» (the numbers are the engine's)
		side.add_child(_row_label("%s  %d / %d" % [Game.t("pz.cel04.counter"), int(input["n"]), lim], TXT - 2, UiKit.LAMP))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 6)
	var hint := bool(_v.get("hint_cocks", false))
	for c in Zone10Puzzles.cel04_cocks():
		var a := int(c[0])
		var b := int(c[1])
		var flows := Zone10Puzzles.cel04_pour(_v, input["st"], a, b) != Array(input["st"])
		g.add_child(_btn(Zone10Puzzles.cel04_cock_name(c), hint and flows, func() -> void: pour(a, b), 180))
	side.add_child(g)
	side.add_child(_btn(Game.t("pz.cel04.reset"), false, reset_gauges, 300))


func _draw_gauges() -> void:
	var caps := Zone10Puzzles._ints(_v.get("caps", []))
	var st: Array = input["st"]
	var w := minf(180.0, (board.size.x - 80) / 3.0)
	var font_y := 40.0
	# Tarn's plate: the rule (and the safety valve on N, H) — words of the texts, numbers of the values
	var y := _lines(Vector2(10, font_y), Game.t("pz.cel04.plate"), TXT - 6, UiKit.LAMP)
	var lim := Zone10Puzzles.cel04_limit(_v)
	if lim > 0:
		y = _lines(Vector2(10, y + 4), Game.t("pz.cel04.limit", {"limit": lim}), TXT - 6, UiKit.LAMP)
	for i in 3:
		var c := Vector2(30 + w * 0.5 + i * (w + 10), y + w * 0.6 + 20)
		var rad := w * 0.42
		board.draw_circle(c, rad, Color(0.9, 0.88, 0.8))
		board.draw_arc(c, rad, 0, TAU, 48, BRASS_DARK, 5.0)
		var cap := int(caps[i])
		for k in cap + 1:                                  # the scale: 0 … capacity
			var ang := PI * 0.75 + PI * 1.5 * k / maxf(cap, 1)
			var p1 := c + Vector2(cos(ang), sin(ang)) * rad * 0.82
			board.draw_line(p1, c + Vector2(cos(ang), sin(ang)) * rad * 0.95, UiKit.INK, 2.0)
			_txt(c + Vector2(cos(ang), sin(ang)) * rad * 0.64 - Vector2(7, -7), str(k), TXT - 14, UiKit.INK)
		var a2 := PI * 0.75 + PI * 1.5 * int(st[i]) / maxf(cap, 1)
		board.draw_line(c, c + Vector2(cos(a2), sin(a2)) * rad * 0.8, Color(0.7, 0.1, 0.1), 5.0)
		board.draw_circle(c, 6, UiKit.INK)
		_txt(c + Vector2(-10, rad + 36), Zone10Puzzles.NAMES[i], TXT, UiKit.LAMP)
	# the counter on the safety valve (N, H; spec 6.2): a division per transfer, filled as the cocks are opened
	# (QA r1 М-10: the unclear «A ⟷ B ▮» by «Назад» is gone)
	if lim > 0:
		var cy := y + w * 1.2 + 70
		var pw := minf(28.0, (board.size.x - 80) / float(lim) - 6)
		for k in lim:
			var pr := Rect2(Vector2(30 + k * (pw + 6), cy), Vector2(pw, 22))
			if k < int(input["n"]):
				board.draw_rect(pr, UiKit.LAMP)
			board.draw_rect(pr, BRASS_DARK if k < lim - 1 else Color(0.7, 0.1, 0.1), false, 3.0)


# ============================================================ CEL-01 «Мука на полу» (6.8)

## A handful of flour before rack `rk`: at the door rack it streams under (the draught) — solved; at the others it lies.
## The handful is spent after `handfuls` racks (normal, hard — one: a new one from the pantry sack).
func pour_flour(rk: String) -> void:
	if _done or locked() or input["poured"].has(rk):
		return
	if not Game.state.inventory.has("IT-FLOUR"):
		return
	input["poured"].append(rk)
	if rk == Zone10Puzzles.cel01_door(_v):
		_refresh()
		check()
		return
	input["used"] = int(input["used"]) + 1
	if int(input["used"]) >= int(_v.get("handfuls", 1)):
		Game.state.remove_item("IT-FLOUR")                  # the handful is gone; the sack in the pantry stays (3.3)
		input["used"] = 0
	_save_progress()
	_refresh()


func _side_flour() -> void:
	var has_flour := Game.state.inventory.has("IT-FLOUR")
	for rk in _v.get("racks", ["R1", "R2", "R3"]):
		var k := str(rk)
		side.add_child(_btn(Game.t("pz.cel01.pour") + " · " + k, input["poured"].has(k),
			func() -> void: pour_flour(k), 380))
	if not has_flour:
		side.add_child(_row_label(_item_name("IT-FLOUR") + ": 0", TXT - 4, UiKit.FOG))


func _draw_flour() -> void:
	var racks: Array = _v.get("racks", ["R1", "R2", "R3"])
	var w := (board.size.x - 60) / 3.0
	var h := board.size.y * 0.6
	for i in racks.size():
		var k := str(racks[i])
		var r := Rect2(Vector2(20 + i * (w + 10), 40), Vector2(w, h))
		board.draw_rect(r, Color(0.42, 0.3, 0.18))
		for row in 4:
			board.draw_line(r.position + Vector2(0, h * (row + 1) / 5.0), r.position + Vector2(w, h * (row + 1) / 5.0), WOOD9, 4.0)
			for b in 5:
				board.draw_circle(r.position + Vector2(w * (b + 0.5) / 5.0, h * (row + 1) / 5.0 - 12), 9, Color(0.15, 0.25, 0.15))
		_txt(r.position + Vector2(w * 0.5 - 14, h + 36), k, TXT - 4, UiKit.LAMP)
		var floor_y := r.end.y + 50
		if input["poured"].has(k):
			if k == Zone10Puzzles.cel01_door(_v):
				# the flour streams under the rack — a strip toward the gap
				board.draw_colored_polygon(PackedVector2Array([Vector2(r.position.x + w * 0.3, floor_y + 30),
					Vector2(r.position.x + w * 0.7, floor_y + 30), Vector2(r.position.x + w * 0.55, r.end.y + 4),
					Vector2(r.position.x + w * 0.45, r.end.y + 4)]), FLOUR)
			else:
				board.draw_circle(Vector2(r.get_center().x, floor_y + 30), 26, FLOUR)
	# Clara's lantern: the flame leans toward the door rack (easy — clearly, normal — leans, hard — barely)
	var lc := Vector2(board.size.x * 0.5, board.size.y - 40)
	var lean := deg_to_rad(float(_v.get("lean", 0)))
	var door_i := racks.find(Zone10Puzzles.cel01_door(_v))
	var dirx := signf(door_i - 1.0) if door_i != 1 else 0.0
	board.draw_rect(Rect2(lc - Vector2(16, 0), Vector2(32, 30)), BRASS)
	var tip := lc + Vector2(sin(lean) * 30 * (dirx if dirx != 0.0 else 0.0), -cos(lean) * 30)
	if door_i == 1:
		tip = lc + Vector2(0, -30) + Vector2(0, -sin(lean) * 10)     # toward the middle rack: up the board, into it
	board.draw_colored_polygon(PackedVector2Array([lc + Vector2(-7, 0), tip, lc + Vector2(7, 0)]), Color(1.0, 0.75, 0.3))


# ============================================================ CEL-03 «Рукояти стеллажа» (6.9)

## Easy: a tap turns a handle — the next of the order clicks, a wrong one sends them all back (DLG-CEL-051).
## Normal / hard: the handle turned left (ccw) or right (cw), kept in order; «Потянуть» checks it all.
func turn_handle(p: int, dir: String = "") -> void:
	if _done or locked():
		return
	if level() == "easy":
		if Zone10Puzzles.cel03_step_ok(_v, input["seq"], p):
			input["seq"].append(p)
			_save_progress()
			if Array(input["seq"]).size() == Zone10Puzzles.cel03_n(_v):
				_refresh()
				finish("pz.solved_generic")
				return
		else:
			input = _fresh()
			wrong("wrong")
			_save_progress()
		_refresh()
		return
	if Array(input["seq"]).has(p):
		return
	input["seq"].append(p)
	input["turns"].append(dir)
	_save_progress()
	_refresh()


func _side_rack_handles() -> void:
	var n := Zone10Puzzles.cel03_n(_v)
	var attach := src_attach_offered()
	# QA r2 (мелочь) + the director: every button ≥ 96 px (48 dp). The column is wider here and the handles stand in two
	# columns, so on hard (five handles) all rows are in view once the snapshot is attached; before that «Приложить» is
	# on top and the rows may scroll a little. «Сбросить» is top right (designer 5).
	_rack_layout()
	side.add_theme_constant_override("separation", 8)
	if attach:
		side.add_child(_rack_h(_btn(Game.t("pz.attach"), false, _src_picker), UiKit.TAP))
	var g := GridContainer.new()
	g.columns = 2 if n > 1 else 1
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 8)
	for i in n:
		var p := i + 1
		if level() == "easy":
			g.add_child(_rack_h(_btn(Game.t("pz.cel03.turn") + " · %d" % p, Array(input["seq"]).has(p),
				func() -> void: turn_handle(p), 300), UiKit.TAP))
		else:
			var cell := _row([_row_label("%d" % p, TXT - 6),
				_rack_h(_btn(Game.t("pz.cel03.turn_left"), false, func() -> void: turn_handle(p, "ccw"), 140), UiKit.TAP),
				_rack_h(_btn(Game.t("pz.cel03.turn_right"), false, func() -> void: turn_handle(p, "cw"), 140), UiKit.TAP)])
			cell.add_theme_constant_override("separation", 4)
			g.add_child(cell)
	side.add_child(g)
	if level() != "easy" and _reset_btn == null:
		add_reset_button(8.0, UiKit.TAP)
	refresh_reset()


## The rack's and the gear panel's screens: the board narrower, the column wider (once); top — where it starts.
func _rack_layout(top: float = 8.0 + UiKit.TAP + 8.0) -> void:     # default: under «Сбросить»
	var sc: Node = side.get_parent()
	while sc != null and not (sc is ScrollContainer):
		sc = sc.get_parent()
	if sc == null or bool(get_meta("rack_layout", false)):
		return
	set_meta("rack_layout", true)
	board.anchor_right = 0.49
	(sc as Control).anchor_left = 0.5
	(sc as Control).offset_top = top


func _rack_h(b: Button, h: float) -> Button:
	b.custom_minimum_size.y = h
	return b


## «Сбросить» top right (rack_handles): the turns made so far go, «Вернуть» brings them back.
func _reset_snapshot() -> Variant:
	return input.duplicate(true) if mode == "rack_handles" else super()


func _reset_restore(snap: Variant) -> void:
	if mode != "rack_handles":
		super(snap)
		return
	input = (snap as Dictionary).duplicate(true)
	_refresh()


func _reset_stage() -> void:
	if mode != "rack_handles":
		super()
		return
	input = _fresh()
	_refresh()


func _stage_dirty() -> bool:
	if mode != "rack_handles":
		return super()
	return not Array(input.get("seq", [])).is_empty()


func _draw_rack_handles() -> void:
	var n := Zone10Puzzles.cel03_n(_v)
	var top := 30.0
	var w := minf(110.0, (board.size.x - 160) / maxf(n, 1))
	# the rack from the cellar: the barrels at the left edge (south), the stairs at the right (north)
	board.draw_rect(Rect2(Vector2(10, top), Vector2(60, 220)), Color(0.4, 0.3, 0.2))
	board.draw_circle(Vector2(40, top + 180), 26, Color(0.5, 0.36, 0.22))
	# the stairs to the north, right of the last handle (QA r1 М-8: they stood over the fifth handle on hard)
	var sx := 90 + w * n + 24
	for k in 5:
		board.draw_line(Vector2(sx + k * 10, top + 220 - k * 40), Vector2(sx + 40 + k * 10, top + 220 - k * 40),
			Color(0.55, 0.5, 0.45), 4.0)
	var seq: Array = input["seq"]
	var turns: Array = input["turns"]
	for i in n:
		var p := i + 1
		var c := Vector2(90 + w * (i + 0.5), top + 110)
		board.draw_circle(c, w * 0.32, Color(0.15, 0.25, 0.15))
		var k := seq.find(p)
		var ang := 0.0
		if k >= 0:
			ang = (-0.5 if k < turns.size() and str(turns[k]) == "ccw" else 0.5) * (PI if level() != "easy" else 1.0)
		board.draw_line(c, c + Vector2(sin(ang), -cos(ang)) * w * 0.3, BRASS, 6.0)
		_txt(c + Vector2(-8, w * 0.5 + 24), str(p), TXT - 6, UiKit.LAMP)
		if k >= 0:
			_txt(c + Vector2(-8, -w * 0.4 - 6), "%d" % (k + 1), TXT - 10, UiKit.FOG)
	# the snapshot of the doll's cellar beside it (rule 29)
	var sr := Rect2(Vector2(10, top + 280), Vector2(board.size.x * 0.6, board.size.y - top - 300))
	if src_shown("SNAP-DOLL-CELLAR") and sr.size.y > 80:
		_doll_cellar_snap(sr)
	elif level() == "normal" and sr.size.y > 80:
		_dashed(sr)


## The snapshot of the doll's cellar beside the handles (rule 29). Small here, so the rose (easy, normal) gets its own
## strip at the right of the frame instead of the corner over the last bottle's turn arrow (QA r1 В-4); in «Снимки»
## (full size) Zone9Snaps draws it as before. The same picture: the frame, the ladder, the bottles, the arrows, the rose.
func _doll_cellar_snap(sr: Rect2) -> void:
	var v: Dictionary = Game.data.values("PZ-CEL-03", level())
	var rose := level() != "hard"
	if not rose:
		Zone9Snaps.draw(board, Game.data, "SNAP-DOLL-CELLAR", level(), sr)
		return
	var strip := 124.0
	board.draw_rect(sr, Color(0.3, 0.22, 0.15))
	Zone9Snaps._cellar(board, v, Rect2(sr.position, sr.size - Vector2(strip, 0)), false, "")
	var paper := Zone9Snaps.PAPER
	var red := Color(0.7, 0.1, 0.1)
	var rc := Vector2(sr.end.x - 46, sr.position.y + sr.size.y * 0.5)
	board.draw_circle(rc, 26, Color(paper, 0.9))
	board.draw_line(rc + Vector2(16, 0), rc - Vector2(16, 0), red, 4.0)
	board.draw_colored_polygon(PackedVector2Array([rc - Vector2(22, 0), rc + Vector2(-10, -8), rc + Vector2(-10, 8)]), red)
	var north := Game.t("compass.N").substr(0, 1).to_upper()
	board.draw_string(_font, rc + Vector2(-26 - 22, 8), north, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, paper)


# ============================================================ BOIL-03 «Кальки Тарна» (6.4)

const SCHEME_COLS := 11
const SCHEME_ROWS := 7


func _scheme_cell() -> float:
	return minf((board.size.x - 40) / SCHEME_COLS, (board.size.y - 60) / SCHEME_ROWS)


func _scheme_pos(at: Vector2i) -> Vector2:
	var cs := _scheme_cell()
	return Vector2(20 + (at.x + 0.5) * cs, 40 + (at.y + 0.5) * cs)


## The board position of a scheme cross (tests tap there).
func cross_pos(at: Array) -> Vector2:
	return _scheme_pos(Vector2i(int(at[0]), int(at[1])))


func select_tracing(t: String) -> void:
	_sel = t
	_refresh()


func turn_tracing(t: String) -> void:
	if _done or locked() or level() == "easy":
		return
	input["rot"][t] = posmod(int(input["rot"].get(t, 0)) + 90, 360)
	_save_progress()
	_refresh()
	check()


## The tracing in hand laid with its first cross on the scheme cell `at` (it stays there, snapped or not).
func lay_tracing(t: String, at: Vector2i) -> void:
	if _done or locked():
		return
	input["placed"][t] = [at.x, at.y]
	_save_progress()
	_refresh()
	check()


func _tracing_tap(pos: Vector2) -> void:
	if _sel == "":
		return
	var cs := _scheme_cell()
	var at := Vector2i(int(floor((pos.x - 20) / cs)), int(floor((pos.y - 40) / cs)))
	if at.x < 0 or at.y < 0 or at.x >= SCHEME_COLS or at.y >= SCHEME_ROWS:
		return
	lay_tracing(_sel, at)


func _snapped(t: String) -> bool:
	var at: Variant = input["placed"].get(t)
	return at != null and Zone10Puzzles.boil03_snaps(_v, level(), t, Vector2i(int(at[0]), int(at[1])), int(input["rot"].get(t, 0)))


## QA r1 В-2: no angle on the button (the answer was «turn until 0°») — the tracing itself, drawn as it lies now
## (its double and single cross, the line between, on the scheme's grid), and a plain «↻».
func _side_tracings() -> void:
	var ext := 1
	for t in Zone10Puzzles.boil03_tracings(_v, level()):
		var d := Zone10Puzzles.boil03_vec(_v, str(t))
		ext = maxi(ext, maxi(absi(d.x), absi(d.y)))
	for t in Zone10Puzzles.boil03_tracings(_v, level()):
		var k := str(t)
		var b := _btn("", _sel == k, func() -> void: select_tracing(k), 260)
		b.custom_minimum_size = Vector2(260, 100)
		var pic := Control.new()
		pic.set_anchors_preset(Control.PRESET_FULL_RECT)
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.draw.connect(func() -> void: _tracing_pic(pic, k, ext))
		b.add_child(pic)
		var items: Array = [b]
		if level() != "easy":
			var rb := _btn("↻", false, func() -> void: turn_tracing(k), 96)
			rb.custom_minimum_size.y = 100
			items.append(rb)
		side.add_child(_row(items))


## The picture of a tracing on its button: the icon, the tracing paper, the grid, the double cross, the line, the single
## cross — turned as it is now (hard: the shape of its crosses); a tick when it has snapped.
func _tracing_pic(ci: Control, k: String, ext: int) -> void:
	var col := UiKit.LAMP if _snapped(k) else UiKit.IVORY
	ci.draw_string(_font, Vector2(14, ci.size.y * 0.5 + 12), _tracing_icon(k), HORIZONTAL_ALIGNMENT_LEFT, -1, TXT - 4, col)
	var area := Rect2(Vector2(56, 8), Vector2(ci.size.x - 66, ci.size.y - 16))
	ci.draw_rect(area, Color(PAPER, 0.85))
	if _snapped(k):
		ci.draw_string(_font, Vector2(area.end.x - 26, area.position.y + 24), "✓", HORIZONTAL_ALIGNMENT_LEFT, -1, TXT - 6,
			Color(0.15, 0.45, 0.2))
	var cs := minf((area.size.x - 16) / float(ext), (area.size.y - 16) / float(ext))
	var d := Zone10Puzzles._rot_vec(Zone10Puzzles.boil03_vec(_v, k), int(input["rot"].get(k, 0)))
	var mid := area.get_center()
	var p0 := mid - Vector2(d) * cs * 0.5
	var p1 := mid + Vector2(d) * cs * 0.5
	var grid := Color(0.75, 0.7, 0.6)
	var gx := fposmod(p0.x - area.position.x, cs)
	while gx < area.size.x:
		ci.draw_line(Vector2(area.position.x + gx, area.position.y), Vector2(area.position.x + gx, area.end.y), grid, 1.0)
		gx += cs
	var gy := fposmod(p0.y - area.position.y, cs)
	while gy < area.size.y:
		ci.draw_line(Vector2(area.position.x, area.position.y + gy), Vector2(area.end.x, area.position.y + gy), grid, 1.0)
		gy += cs
	var ink := Color(0.2, 0.3, 0.6)
	ci.draw_line(p0, p1, ink, 2.0)
	var s := clampf(cs * 0.5, 6.0, 9.0)
	for i in 2:
		var c := p0 if i == 0 else p1
		var offs: Array = [Vector2(-s * 0.35, 0), Vector2(s * 0.35, 0)] if i == 0 else [Vector2.ZERO]
		for o: Vector2 in offs:
			ci.draw_line(c + o - Vector2(s, s) * 0.7, c + o + Vector2(s, s) * 0.7, ink, 2.0)
			ci.draw_line(c + o - Vector2(s, -s) * 0.7, c + o + Vector2(s, -s) * 0.7, ink, 2.0)
		if level() == "hard":
			var shp := str(Zone10Puzzles._cross(_v, k).get("shape", ""))
			ci.draw_string(_font, c + Vector2(s, -s), str(SHAPES.get(shp, "")), HORIZONTAL_ALIGNMENT_LEFT, -1, TXT - 14, ink)


## The inner end of an outlet's stub of line: a laid tracing's line goes on from there.
func _stub_end(srect: Rect2, num: int) -> Vector2:
	return Zone10Snaps.outlet_pos(srect, num) + Vector2(0, _scheme_cell() * 0.75) * (1.0 if num <= 3 else -1.0)


## A cross of BOIL-03: single «×», or double «××» (the first of each pair — on the tracing and on the scheme alike).
func _cross_mark(c: Vector2, s: float, double: bool, col: Color) -> void:
	var offs: Array = [Vector2(-s * 0.35, 0), Vector2(s * 0.35, 0)] if double else [Vector2.ZERO]
	for o: Vector2 in offs:
		board.draw_line(c + o - Vector2(s, s) * 0.7, c + o + Vector2(s, s) * 0.7, col, 2.0)
		board.draw_line(c + o - Vector2(s, -s) * 0.7, c + o + Vector2(s, -s) * 0.7, col, 2.0)


## The tracings are signed by little pictures (class A): the house, the ladder (the passages), the tower, the pipe.
static func _tracing_icon(t: String) -> String:
	return {"house": "⌂", "passages": "☰", "tower": "♜", "foreign": "≈"}.get(t, "?")


func _draw_tracings() -> void:
	var cs := _scheme_cell()
	var org := Vector2(20, 40)
	board.draw_rect(Rect2(org, Vector2(SCHEME_COLS, SCHEME_ROWS) * cs), PAPER)
	for x in SCHEME_COLS + 1:
		board.draw_line(org + Vector2(x * cs, 0), org + Vector2(x * cs, SCHEME_ROWS * cs), Color(0.8, 0.76, 0.66), 1.0)
	for y in SCHEME_ROWS + 1:
		board.draw_line(org + Vector2(0, y * cs), org + Vector2(SCHEME_COLS * cs, y * cs), Color(0.8, 0.76, 0.66), 1.0)
	# the outlets 1–6 round the edge: the number and a stub of line into the sheet (6.4; QA r1 В-2)
	var srect := Rect2(org, Vector2(SCHEME_COLS, SCHEME_ROWS) * cs)
	var font := ThemeDB.fallback_font
	for num in range(1, 7):
		var p := Zone10Snaps.outlet_pos(srect, num)
		var inward := 1.0 if num <= 3 else -1.0
		board.draw_string(font, p + Vector2(8, 6), str(num), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UiKit.INK)
		board.draw_line(p - Vector2(0, 14) * inward, _stub_end(srect, num), PLAN_INK, 3.0)
	# easy: the house tracing is already on the scheme (6.4: «линии дома нарисованы на самой схеме») — drawn as a laid
	# tracing: its pair of crosses joined, the line on to the house outlets, the house sign (QA r1 М-9)
	if level() == "easy":
		var o: Dictionary = _v.get("outlets", {})
		var hc: Dictionary = Zone10Puzzles._cross(_v, "house")
		if hc.has("at"):
			var ha := _scheme_pos(Vector2i(int(hc["at"][0][0]), int(hc["at"][0][1])))
			var hb := _scheme_pos(Vector2i(int(hc["at"][1][0]), int(hc["at"][1][1])))
			board.draw_line(ha, hb, PLAN_INK, 2.0)
			for h in Zone10Puzzles._ints(o.get("house", [])):
				board.draw_line(hb, _stub_end(srect, h), PLAN_INK, 2.0)
			_txt(ha + Vector2(-8, -cs * 0.3), _tracing_icon("house"), TXT - 8, PLAN_INK)
	# the crosses: the first of a pair double, the second single (every level, v0.4 6.4); hard — the shape of the pair
	for c in Zone10Puzzles.boil03_scheme(_v, level()):
		var p2 := _scheme_pos(c["at"])
		var s := cs * 0.22
		_cross_mark(p2, s, bool(c["first"]), UiKit.INK)
		if level() == "hard":
			_txt(p2 + Vector2(s, -s), str(SHAPES.get(str(c["shape"]), "")), TXT - 12, UiKit.INK)
	# the tracings laid: their two crosses and the line to their outlet once snapped
	var o2: Dictionary = _v.get("outlets", {})
	for t in Zone10Puzzles.boil03_tracings(_v, level()):
		var k := str(t)
		var at: Variant = input["placed"].get(k)
		if at == null:
			continue
		var a := Vector2i(int(at[0]), int(at[1]))
		var b := a + Zone10Puzzles._rot_vec(Zone10Puzzles.boil03_vec(_v, k), int(input["rot"].get(k, 0)))
		var col := Color(0.2, 0.35, 0.7, 0.8) if _snapped(k) else Color(0.5, 0.5, 0.6, 0.6)
		board.draw_line(_scheme_pos(a), _scheme_pos(b), col, 3.0)
		_cross_mark(_scheme_pos(a), cs * 0.3, true, col)            # the tracing's own crosses: double, then single
		_cross_mark(_scheme_pos(b), cs * 0.3, false, col)
		_txt(_scheme_pos(a) + Vector2(-8, -cs * 0.3), _tracing_icon(k), TXT - 8, col)
		if _snapped(k):
			var outs: Array = []
			if k == "passages":
				outs = [int(o2.get("valve", 0))]
			elif k == "tower":
				outs = [int(o2.get("tower", 0))]
			elif k == "house":
				outs = Zone10Puzzles._ints(o2.get("house", []))
			for num in outs:
				board.draw_line(_scheme_pos(b), _stub_end(srect, int(num)), col, 3.0)


# ============================================================ BOIL-02 «Паропроводы» (6.5)

func _pipe_cell() -> float:
	var n := Zone10Puzzles.boil02_size(_v)
	return minf((board.size.x - 120) / maxf(n, 1), (board.size.y - 80) / maxf(n, 1))


func _pipe_org() -> Vector2:
	return Vector2(70, 40)


## The board position of a section (tests tap there).
func cell_pos(x: int, y: int) -> Vector2:
	var cs := _pipe_cell()
	return _pipe_org() + Vector2((x + 0.5) * cs, (y + 0.5) * cs)


## A section turned a quarter clockwise (a fixed one does not move). Easy: the steam is seen at once — the goal
## solves it.
func turn_pipe(x: int, y: int) -> void:
	if _done or locked():
		return
	var g: Array = Zone10Puzzles.boil02_grid(_v)
	if bool(g[y][x]["fixed"]):
		return
	var k := "%d,%d" % [x, y]
	input["rots"][k] = posmod(Zone10Puzzles.boil02_rot(_v, input["rots"], x, y) + 1, 4)
	_save_progress()
	_refresh()
	if level() == "easy":
		check()


func _pipe_tap(pos: Vector2) -> void:
	var cs := _pipe_cell()
	var p := (pos - _pipe_org()) / cs
	var n := Zone10Puzzles.boil02_size(_v)
	if p.x < 0 or p.y < 0 or p.x >= n or p.y >= n:
		return
	turn_pipe(int(p.x), int(p.y))


func _side_steam_pipes() -> void:
	_attach_button()
	_lines_label(Game.t("pz.boil02.plate"))
	if src_shown("CL-STEAM-ROUTE"):
		var o := Zone10Puzzles.outlets(Game.data, level())
		side.add_child(_row_label("☰ %s   ♜ %s" % [Zone10.num(o.get("valve", 0)), Zone10.num(o.get("tower", 0))], TXT, UiKit.LAMP))


func _lines_label(text: String) -> void:
	var l := UiKit.label(text, TXT - 6, UiKit.FOG)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	side.add_child(l)


func _draw_steam_pipes() -> void:
	var n := Zone10Puzzles.boil02_size(_v)
	var cs := _pipe_cell()
	var org := _pipe_org()
	var flow := Zone10Puzzles.boil02_flow(_v, Zone10Puzzles.outlets(Game.data, level()), input["rots"])
	var live := level() == "easy" or _done
	var steam: Array = flow["steam"]
	board.draw_rect(Rect2(org, Vector2(n, n) * cs), Color(0.2, 0.19, 0.18))
	for y in n:
		for x in n:
			var c := org + Vector2((x + 0.5) * cs, (y + 0.5) * cs)
			var g: Dictionary = Zone10Puzzles.boil02_grid(_v)[y][x]
			board.draw_rect(Rect2(org + Vector2(x, y) * cs + Vector2(2, 2), Vector2(cs - 4, cs - 4)),
				Color(0.32, 0.3, 0.28) if not bool(g["fixed"]) else Color(0.26, 0.24, 0.22))
			var m := Zone10Puzzles.boil02_mask(_v, input["rots"], x, y)
			var col := STEAM if live and steam.has("%d,%d" % [x, y]) else COPPER
			for d in [1, 2, 4, 8]:
				if m & d:
					var dv: Vector2i = Zone10Puzzles.DIRS[d]
					board.draw_line(c, c + Vector2(dv) * cs * 0.5, col, cs * 0.18)
			board.draw_circle(c, cs * 0.12, col)
			if bool(g["fixed"]):                               # the rivets
				for k in 4:
					board.draw_circle(c + Vector2(cos(k * PI / 2 + PI / 4), sin(k * PI / 2 + PI / 4)) * cs * 0.36, 3, IRON)
	# the inlet from the boiler (left) and the outlets with their brass numbers
	var inlet := int(_v.get("inlet", 0))
	board.draw_rect(Rect2(org + Vector2(-50, (inlet + 0.25) * cs), Vector2(50, cs * 0.5)), Color(0.6, 0.2, 0.1))
	var font := ThemeDB.fallback_font
	for num in _v.get("ports", {}):
		var p: Array = _v["ports"][num]
		var c2 := org + Vector2((int(p[0]) + 0.5) * cs, (int(p[1]) + 0.5) * cs)
		var dv2: Vector2i = Zone10Puzzles.DIRS[int(Zone10Puzzles.SIDE[str(p[2])])]
		var at := c2 + Vector2(dv2) * cs * 0.78
		board.draw_circle(at, 16, BRASS)
		board.draw_string(font, at + Vector2(-6, 7), str(num), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UiKit.INK)


# ============================================================ BOIL-01 «Щит передач» (6.6)

func pick_wheel(t: int) -> void:
	_sel = "" if _sel == str(t) else str(t)
	_refresh()


## The wheel in hand into `slot` (or the slot's wheel back to the tray).
func put_wheel(slot: String) -> void:
	if _done or locked():
		return
	if input["fill"].has(slot):
		input["fill"].erase(slot)
	elif _sel != "":
		input["fill"][slot] = int(_sel)
		_sel = ""
	_save_progress()
	_refresh()


func set_lever(to: String) -> void:
	if _done or locked():
		return
	input["lever"] = to
	_save_progress()
	_refresh()


func _side_gear_panel() -> void:
	# QA r1 В-1: the lever «⌂ / ♜» in view without scrolling on 1600×720 — the lever first, the sockets in one row
	# QA r2 + the director: the column wider (the wheels in one row, the note under the lever whole), buttons ≥ 96 px
	_rack_layout(140.0)
	if not Zone10Puzzles.boil01_easy(_v):
		side.add_child(_row([_rack_h(_btn("⌂", str(input["lever"]) == "house", func() -> void: set_lever("house"), 120), UiKit.TAP),
			_rack_h(_btn("♜", str(input["lever"]) == "tower", func() -> void: set_lever("tower"), 120), UiKit.TAP)]))
	var used: Array = input["fill"].values().map(func(x: Variant) -> int: return int(x))
	var tray := Zone10Puzzles._ints(_v.get("tray", []))
	# QA r2 (мелочь): the wheels in one row (≤ 7 × 96 px in the wider column), so the note under the lever fits
	var g := GridContainer.new()
	g.columns = maxi(tray.size(), 1)
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	var left := used.duplicate()
	for t in tray:
		if left.has(t):
			left.erase(t)
			continue                                          # this wheel sits in a socket
		var tt: int = t
		g.add_child(_rack_h(_btn("%d" % tt, _sel == str(tt), func() -> void: pick_wheel(tt), UiKit.TAP), UiKit.TAP))
	side.add_child(g)
	var slots: Array = []
	for s in Zone10Puzzles.boil01_slots(_v):
		var k := str(s)
		var at := "%d" % int(input["fill"][k]) if input["fill"].has(k) else "—"
		slots.append(_rack_h(_btn("%s: %s" % [k, at], input["fill"].has(k), func() -> void: put_wheel(k), 150), UiKit.TAP))
	side.add_child(_row(slots))


func _draw_gear_panel() -> void:
	var e: Dictionary = _v.get("engine", {})
	var o: Dictionary = _v.get("tower", {})
	var br: Dictionary = _v.get("bridges", {})
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.55, 0.45, 0.25))
	_lines(Vector2(20, 44), Game.t("pz.boil01.plate"), TXT - 8, UiKit.INK)
	var ec := Vector2(90, board.size.y * 0.55)
	var oc := Vector2(board.size.x - 90, board.size.y * 0.55)
	var up := Zone10Puzzles._ints(br.get("up", []))
	var low := Zone10Puzzles._ints(br.get("low", []))
	var fill: Dictionary = input["fill"]
	var u1 := Vector2(ec.x + (oc.x - ec.x) / 3.0, ec.y - 110)
	var u2 := Vector2(ec.x + (oc.x - ec.x) * 2.0 / 3.0, ec.y - 110)
	var l1 := Vector2((ec.x + oc.x) * 0.5, ec.y + 100)
	# QA r1 В-1: the bridges first, the wheels over them — the teeth of E and O are never crossed by a bridge line
	if not up.is_empty():
		_bridge(ec, u1, up[0], 40.0, 32.0)
		_bridge(u1, u2, up[1], 32.0, 32.0)
		_bridge(u2, oc, up[2], 32.0, 40.0)
	if not low.is_empty():
		_bridge(ec, l1, low[0], 40.0, 32.0)
		_bridge(l1, oc, low[1], 32.0, 40.0)
	_wheel(ec, 40, _teeth(e.get("teeth", 0)))
	_wheel(oc, 40, _teeth(o.get("teeth", 0)))
	_arrow(ec, 56, str(e.get("dir", "cw")))
	_arrow(oc, 56, str(o.get("dir", "cw")))
	_txt(ec + Vector2(-10, 80), "E", TXT - 4, UiKit.INK)
	_txt(oc + Vector2(-10, 80), "♜", TXT - 4, UiKit.INK)
	if not up.is_empty():
		_wheel(u1, 32, _teeth(fill.get("U1", 0)), fill.has("U1"))
		_wheel(u2, 32, _teeth(fill.get("U2", 0)), fill.has("U2"))
		_txt(u1 + Vector2(-14, -46), "U1", TXT - 10, UiKit.INK)
		_txt(u2 + Vector2(-14, -46), "U2", TXT - 10, UiKit.INK)
	if not low.is_empty():
		_wheel(l1, 32, _teeth(fill.get("L1", 0)), fill.has("L1"))
		_txt(l1 + Vector2(-14, 60), "L1", TXT - 10, UiKit.INK)
	if int(input.get("stage", 1)) == 2 or _done:
		# the side cover open: the feather (hard — under black grease until wiped)
		var fc := Vector2(board.size.x - 60, 60)
		board.draw_rect(Rect2(fc - Vector2(26, 30), Vector2(52, 60)), IRON)
		board.draw_line(fc + Vector2(0, 22), fc + Vector2(0, -22), BRASS, 5.0)
		if int(input.get("stage", 1)) == 2 and not _done:
			board.draw_circle(fc, 14, BLACK_GREASE)


## The teeth of a wheel as the panel shows them: a whole number («24», never «24.0» of the JSON); none — empty.
static func _teeth(t: Variant) -> String:
	return "%d" % int(t) if t != null and int(t) > 0 else ""


func _wheel(c: Vector2, r: float, label: String, on: bool = true) -> void:
	board.draw_circle(c, r, BRASS if on else Color(0.3, 0.26, 0.18))
	for k in 12:
		var a := k * TAU / 12.0
		board.draw_line(c + Vector2(cos(a), sin(a)) * r, c + Vector2(cos(a), sin(a)) * (r + 6), BRASS_DARK, 4.0)
	if label != "":
		var fs := TXT - 6
		var sz := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		_txt(c + Vector2(-sz.x * 0.5, _font.get_ascent(fs) * 0.5 - 2), label, fs, UiKit.INK)


## The way a wheel turns: an arc over it with an arrowhead at its leading end (QA r1 В-1: a dot was not an arrow).
func _arrow(c: Vector2, r: float, dir: String) -> void:
	var cw := dir == "cw"
	var col := Color(0.6, 0.1, 0.1)
	var a0 := -PI * 0.8
	var a1 := -PI * 0.2
	board.draw_arc(c, r, a0, a1, 20, col, 4.0)
	var tip_a := a1 if cw else a0
	var tip := c + Vector2(cos(tip_a), sin(tip_a)) * r
	var along := Vector2(-sin(tip_a), cos(tip_a)) * (1.0 if cw else -1.0)    # the way of travel at the tip
	var nrm := along.orthogonal()
	board.draw_colored_polygon(PackedVector2Array([tip + along * 16, tip - along * 4 + nrm * 10,
		tip - along * 4 - nrm * 10]), col)


## A bridge between two wheels: the bar from rim to rim and its number on a plate in the middle, clear of both wheels.
func _bridge(a: Vector2, b: Vector2, n: int, ra: float, rb: float) -> void:
	var d := (b - a).normalized()
	board.draw_line(a + d * ra, b - d * rb, BRASS_DARK, 8.0)
	var label := "%d" % n
	var fs := TXT - 8
	var sz := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	var m := (a + d * ra + b - d * rb) * 0.5
	var plate := Rect2(m - Vector2(sz.x * 0.5 + 8, _font.get_height(fs) * 0.5 + 2), Vector2(sz.x + 16, _font.get_height(fs) + 4))
	board.draw_rect(plate, BRASS_DARK)
	_txt(Vector2(m.x - sz.x * 0.5, plate.position.y + _font.get_ascent(fs) + 2), label, fs, UiKit.IVORY)


# ============================================================ BOIL-04 «Обгоревшие планы» (6.7)

func turn_scrap(k: String) -> void:
	if _done or locked() or not bool(_v.get("rotate", false)):
		return
	input["rot"][k] = posmod(int(input["rot"][k]) + 90, 360)
	_save_progress()
	_refresh()
	check()


func aside_scrap(k: String) -> void:
	if _done or locked():
		return
	if input["aside"].has(k):
		input["aside"].erase(k)
	else:
		input["aside"].append(k)
	_save_progress()
	_refresh()
	check()


func _side_burnt_plans() -> void:
	for s in Zone7Puzzles.arch04_scraps(_v):
		var k := str(s["id"])
		var items: Array = [_row_label("№%d" % (int(s["id"]) + 1))]
		if bool(_v.get("rotate", false)):
			items.append(_btn("↻", false, func() -> void: turn_scrap(k), 84))
		items.append(_btn("✕" if not input["aside"].has(k) else "↩", input["aside"].has(k), func() -> void: aside_scrap(k), 84))
		side.add_child(_row(items))


func _draw_burnt_plans() -> void:
	if _done:
		Zone10Snaps.plans(board, Game.data, level(), Rect2(Vector2(10, 20), board.size - Vector2(20, 40)))
		return
	var i := 0
	for s in Zone7Puzzles.arch04_scraps(_v):
		var k := str(s["id"])
		if input["aside"].has(k):
			i += 1
			continue
		var r := Rect2(Vector2(20 + (i % 4) * 150, 30 + (i / 4) * 120), Vector2(120, 100))
		board.draw_rect(r, Color(0.82, 0.76, 0.62) if not bool(s["foreign"]) else Color(0.72, 0.74, 0.76))
		board.draw_rect(r, Color(0.2, 0.12, 0.06), false, 3.0)                       # burnt edges
		var a := deg_to_rad(float(input["rot"][k]))
		var c := r.get_center()
		board.draw_line(c, c + Vector2(sin(a), -cos(a)) * 34, UiKit.INK, 4.0)
		_txt(r.position + Vector2(6, 22), "№%d" % (int(s["id"]) + 1), TXT - 8, UiKit.INK)
		i += 1


# ============================================================ BIL-03 «Разговор с Юлианом» (6.10)

func select_slot(s: String) -> void:
	_sel = s
	_refresh()


## The card `card` into the slot in hand. Easy checks the slot at once (Julian shrugs; the card goes back).
func put_card(card: String) -> void:
	if _done or locked() or _sel == "":
		return
	input["put"][_sel] = card
	var slot := _sel
	_save_progress()
	if level() == "easy":
		if not Zone10Puzzles.bil03_slot_ok(_v, slot, card):
			_wrong(Zone10Puzzles._bad("wrong", {"wrong": [slot]}))
			return
		_sel = ""
		if Zone10Puzzles.bil03_check(_v, input["put"])["ok"]:
			_refresh()
			check()
			return
	_refresh()


## The cards offered: easy — the two right ones in the tray «Рядом»; normal / hard — every card of the notebook.
func bil03_pool() -> Array:
	if str(_v.get("pool", "notebook")) == "slots":
		var out: Array = Zone10Puzzles.bil03_slots(_v).values().map(func(x: Variant) -> String: return str(x))
		out.sort()
		return out
	var all: Array = Game.state.clues.duplicate()
	all.sort()
	if level() == "hard":
		# v0.4 6.10: on hard «из всего найденного вперемешку» — mixed, but the same order every time it opens
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(",".join(all))
		for i in range(all.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var t: Variant = all[i]
			all[i] = all[j]
			all[j] = t
	return all


func _side_julian_slots() -> void:
	for s in Zone10Puzzles.bil03_slots(_v):
		var k := str(s)
		side.add_child(_wrap_btn(k.to_upper() + ": " + (Zone2PuzzleScreen.source_name(str(input["put"][k])) if input["put"].has(k) else "…"),
			_sel == k, func() -> void: select_slot(k)))
	if _sel == "":
		return
	for c in bil03_pool():
		var id := str(c)
		side.add_child(_wrap_btn(Zone2PuzzleScreen.source_name(id), false, func() -> void: put_card(id)))


## A button as wide as the column whose long text wraps (QA r1 М-4: «S1: Ночью ворота открыв…» ran off the screen).
func _wrap_btn(text: String, on: bool, cb: Callable) -> Button:
	var b := _btn(text, on, cb, 0.0)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.x = 0
	return b


func _draw_julian_slots() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.18, 0.2, 0.17))
	var y := 50.0
	for s in Zone10Puzzles.bil03_slots(_v):
		var k := str(s)
		var gap := Zone2PuzzleScreen.source_name(str(input["put"][k])) if input["put"].has(k) else "…"
		y = _lines(Vector2(24, y), Game.t("pz.bil03." + k, {"gap": gap}), TXT - 4, UiKit.IVORY if _sel != k else UiKit.LAMP) + 24


# ============================================================ STUDY-06 «Шкаф-дверь» (6.11)

func move_hook(h: int, step: int) -> void:
	if _done or locked():
		return
	var p := Zone10Puzzles.study06_move(_v, input["pos"], h, step)
	if p.is_empty():
		return                                              # the led hook at the edge: the leading one does not move
	input["pos"] = p
	_save_progress()
	_refresh()
	if level() == "easy" and Zone10Puzzles.study06_check(_v, input["pos"], input["side"])["ok"]:
		check()


func flip_hook(h: int) -> void:
	if _done or locked() or not Zone10Puzzles.study06_sided(_v):
		return
	input["side"][h] = "R" if str(input["side"][h]) == "L" else "L"
	_save_progress()
	_refresh()


func _side_bookcase_hooks() -> void:
	_attach_button()
	for h in 3:
		var hh: int = h
		var items: Array = [_row_label(Zone10Puzzles.HOOKS[h]),
			_btn("▲", false, func() -> void: move_hook(hh, -1), 90),
			_btn("▼", false, func() -> void: move_hook(hh, 1), 90)]
		if Zone10Puzzles.study06_sided(_v):
			items.append(_btn("⇄", false, func() -> void: flip_hook(hh), 90))
		side.add_child(_row(items))


func _draw_bookcase_hooks() -> void:
	var slots := int(_v.get("slots", 3))
	var w := (board.size.x - 80) / 3.0
	var top := 50.0
	var h := (board.size.y - 140) / maxf(slots, 1)
	var tg := Zone10Puzzles._ints(_v.get("target", []))
	var ts := Zone10Puzzles._strs(_v.get("target_side", []))
	var right := Zone10Puzzles.study06_right(_v, input["pos"], input["side"])
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.3, 0.2, 0.12))
	for i in 3:
		var x := 40 + i * (w + 10) + w * 0.5
		board.draw_rect(Rect2(Vector2(x - 6, top), Vector2(12, h * slots)), Color(0.1, 0.08, 0.06))
		_txt(Vector2(x - 10, top - 12), Zone10Puzzles.HOOKS[i], TXT - 6, UiKit.LAMP)
		for s in slots:
			var sc := Vector2(x, top + h * (s + 0.5))
			# the old brown oil (matte, no side): a dull smudge across the socket, both sides alike (QA r1 В-6: an 8 px dot
			# of the board's own tone was not seen)
			for dct in _v.get("decoys", []):
				var dd: Dictionary = dct
				if int(dd.get(Zone10Puzzles.HOOKS[i], -1)) == s + 1:
					_oil_smudge(sc)
			board.draw_line(sc - Vector2(20, 0), sc + Vector2(20, 0), Color(0.5, 0.4, 0.3), 2.0)
			# the fresh black grease at the hook's nightly socket (N, H — a crescent on one side), glossy
			if s + 1 == int(tg[i]):
				if Zone10Puzzles.study06_sided(_v):
					_grease_crescent(sc, -1.0 if str(ts[i]) == "L" else 1.0)
				else:
					_grease_blot(sc + Vector2(24, 0))
		var hc := Vector2(x, top + h * (int(input["pos"][i]) - 0.5))
		board.draw_rect(Rect2(hc - Vector2(14, 14), Vector2(28, 28)), BRASS)
		if Zone10Puzzles.study06_sided(_v):
			var sg := -1.0 if str(input["side"][i]) == "L" else 1.0
			board.draw_line(hc, hc + Vector2(sg * 24, -6), BRASS, 5.0)
		if level() == "easy" and right.has(i):
			_txt(hc + Vector2(20, -16), "✓", TXT, UiKit.LAMP)


## Brown oil: a wide matte smear over the socket — lighter than the board, soft edge, no shine, no side.
func _oil_smudge(sc: Vector2) -> void:
	var pts := PackedVector2Array()
	for k in 20:
		var a := k * TAU / 20.0
		pts.append(sc + Vector2(cos(a) * (30.0 + 3.0 * sin(a * 3.0)), sin(a) * (11.0 + 2.0 * cos(a * 2.0))))
	board.draw_colored_polygon(pts, BROWN_OIL.darkened(0.25))
	var inner := PackedVector2Array()
	for p in pts:
		inner.append(sc + (p - sc) * 0.8)
	board.draw_colored_polygon(inner, BROWN_OIL)


## Black graphite grease, on one side of the socket: a thick crescent with a bright streak of shine along it.
func _grease_crescent(sc: Vector2, sgn: float) -> void:
	var c := sc + Vector2(sgn * 22, 0)
	var a0 := PI * 0.5 if sgn < 0 else -PI * 0.5
	var a1 := PI * 1.5 if sgn < 0 else PI * 0.5
	board.draw_arc(c, 12, a0, a1, 16, BLACK_GREASE, 8.0)
	board.draw_arc(c, 13, a0 + 0.5, a0 + 1.5, 8, Color(0.92, 0.94, 1.0, 0.95), 2.0)    # the shine
	board.draw_circle(c + Vector2(sgn * 13, -3), 2.0, Color(1, 1, 1))


## Black grease (easy, no side): a blot with a highlight.
func _grease_blot(c: Vector2) -> void:
	board.draw_circle(c, 10, BLACK_GREASE)
	board.draw_arc(c + Vector2(-2, -2), 6, PI * 1.05, PI * 1.6, 6, Color(0.92, 0.94, 1.0, 0.95), 2.0)
	board.draw_circle(c + Vector2(-4, -4), 1.8, Color(1, 1, 1))


# ============================================================ CEL-05 (6.3) — automatic at the door

func _side_valve_key() -> void:
	side.add_child(_btn(Game.t("pz.title.PZ-CEL-05"), false, check, 300))


func _draw_valve_key() -> void:
	var c := board.size * 0.5
	board.draw_circle(c, 60, IRON)
	board.draw_rect(Rect2(c - Vector2(10, 90), Vector2(20, 180)), BRASS_DARK)
