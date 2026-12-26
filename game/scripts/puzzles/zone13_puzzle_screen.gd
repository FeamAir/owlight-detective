class_name Zone13PuzzleScreen
extends Zone12PuzzleScreen
## Blockout screens of the zone-13 puzzles — the finale (slice-13-spec v0.3, 6.1–6.6, 15.3; playable without art).
## The widgets of the zone-5 … zone-12 screens, a mode per node.screen:
##   obs_eyepiece (OBS-01) — the empty mount; the bag (item gate: the glasses; a wrong thing — a pause, no mistake);
##   obs_scope    (OBS-02) — the rings: the bearing (signs on the rim; easy also the sides), the altitude (6 marks
##                           from the horizon), the moon's phase; easy — the bearing alone, it clicks; normal / hard —
##                           «Навести» checks the whole;
##   obs_table    (OBS-03) — three rings of pinholes round the owl's eye, the second mirror (easy: on and signed), the
##                           shutter (easy: open, live); hard — the glass of the side's colour; after a wrong «Открыть
##                           шторку» the table stays dark (as the periscope of zone 11, decision 80 п. 3);
##   obs_pins     (OBS-04) — the globe's pins; a tap raises / lowers one; easy — a pin clicks; «Закрепить»;
##   obs_crown    (OBS-05) — the rose of 8 sockets (signed only on easy), the parts from the bag, «Вставить все»; then
##                           the six drums of the meridian, «Открыть»; a tap on a socket turns the feather over (its back);
##   accusation   (CASE-05) — «Кто»: five portraits (a wrong one — the refutation, then again); «Почему»: the report with
##                           gaps, the chips are clue cards only (easy the tray, normal the notebook, hard the notebook
##                           mixed); easy — a gap checks itself (FB-CASE05-E-n), normal / hard «Предъявить» the whole;
##   gift_box     (STUDY-07) — the lid in three stages (the sign, the melody, the dial); «Открою в поезде».
## Rules 29 / C.4 (sources), 89 (no pause on easy; normal / hard 3 → 6 → 10 s), 76 (normal and hard check the whole
## and clear it after a mistake), 88 (the accusation's mistakes are counted on every level). Rules: Zone13Puzzles.

signal later                          # gift_box: «Открою в поезде»

const ACT13 := {"obs_scope": "pz.obs02.aim", "obs_table": "pz.obs03.shutter", "obs_pins": "pz.obs04.fix",
	"obs_crown": "pz.obs05.insert_all", "accusation": "pz.case05.check"}
## Rule 29 / C.4: the painting of the hall beside the telescope, the table, the globe; the legend of the hall clock by
## the drums. Hard OBS-04 also needs the chapel window (sources_table adds it).
const SOURCES13 := {
	"PZ-OBS-02": [["SNAP-HALL-PAINTING"]],
	"PZ-OBS-03": [["SNAP-HALL-PAINTING"]],
	"PZ-OBS-04": [["SNAP-HALL-PAINTING"]],
	"PZ-OBS-05": [["CL-HALL-DIAL", "SNAP-HALL-DIAL"]],
}
const NIGHT_SKY := Color(0.07, 0.09, 0.16)
const TABLE_COL := Color(0.18, 0.15, 0.1)
const PIN_HOLE := Color(0.95, 0.9, 0.74)       # QA r2 К-r2-2: contrast with TABLE_COL ≈ 11.9 : 1 (tests/test_zone13.gd)
const SIGN_COL := {"white": Color(0.93, 0.92, 0.88), "yellow": Color(0.88, 0.75, 0.3), "grey": Color(0.55, 0.56, 0.58),
	"blue": Color(0.25, 0.38, 0.7), "green": Color(0.3, 0.55, 0.3), "red": Color(0.7, 0.22, 0.18),
	"violet": Color(0.5, 0.3, 0.62), "light_blue": Color(0.55, 0.75, 0.88)}
const KEY_COLORS := ["red", "yellow", "green", "blue", "white"]

var _pick := 0                        # obs_table: the ring; obs_crown: the socket / the drum; accusation: the gap
var _peek := ""                      # obs_crown: the side whose feather is turned over
var _dark13 := false                 # obs_table, normal / hard: after a wrong «Открыть шторку» nothing lights up
var _lit := false                    # obs_table: the shutter was opened on the right setting (the light on the map)
var refuting := false                # accusation: the refutation scene of a wrong accused plays


func sources_table() -> Dictionary:
	if pz == "PZ-OBS-04" and level() == "hard":
		var t := SOURCES13.duplicate(true)
		t["PZ-OBS-04"] = [["SNAP-HALL-PAINTING"], ["SNAP-CHAP-GLASS"]]
		return t
	return SOURCES13


func _bg_name() -> String:
	return ""                         # cu_obs_* come with the blockout of the tower top; the screens are drawn by code


# ------------------------------------------------------------ open / fresh / review

func _fresh() -> Dictionary:
	match mode:
		"obs_eyepiece":
			return {}
		"obs_scope":
			return Dictionary(_v.get("start", {})).duplicate(true)
		"obs_table":
			return {"rot": Zone13Puzzles.obs03_start(Game.data, level()),
				"mirror": str(_v.get("second_mirror", "")) == "preset_on", "filter": ""}
		"obs_pins":
			return {"up": []}
		"obs_crown":
			if bool(_v.get("auto_place", false)):
				return {"placed": Zone13Puzzles.obs05_placement(Game.data, level()), "drums": [0, 0, 0, 0, 0, 0], "stage": 2}
			return {"placed": {}, "drums": [0, 0, 0, 0, 0, 0], "stage": 1}
		"accusation":
			var sl := Zone13Puzzles.case05_slots(Game.data, level())
			return {"who": "", "fill": {}, "sel": int(sl[0]["n"]) if not sl.is_empty() else 1, "missed": []}
		"gift_box":
			return {"sign": "", "melody": [], "dial": [], "hand": 12, "stage": 0}
	return {}


func _on_open() -> void:
	match mode:
		"obs_pins", "obs_crown":
			board.mouse_filter = Control.MOUSE_FILTER_STOP
			board.gui_input.connect(_board13_input)
		"obs_table":
			_lit = level() == "easy"
			_rack_layout(96.0)        # QA r2 С-r2-1: the wider, taller column — the rings, the mirror and the glasses in view
		"accusation":
			_pick = int(input.get("sel", 1))
		"gift_box":
			var b := add_action_button(Game.t("pz.study07.later"), 320)
			b.pressed.connect(open_later)
	var key := str(ACT13.get(mode, ""))
	if key != "":
		var act := add_action_button(Game.t(key), 320)
		act.pressed.connect(check)
	_stage_ui()


## QA zone 13 r1 С-1 (48 dp): every button of the column at least 96 × 96 px — the numbers, the arrows, the cells.
func _refresh() -> void:
	super._refresh()
	for b: Node in side.find_children("*", "Button", true, false):
		var bt := b as Button
		bt.custom_minimum_size = Vector2(maxf(bt.custom_minimum_size.x, UiKit.TAP), maxf(bt.custom_minimum_size.y, UiKit.TAP))


func _stage_ui() -> void:
	if _action == null or _done:
		return
	match mode:
		"obs_scope":
			_action.visible = str(_v.get("check", "whole")) != "per_step"
		"obs_table":
			_action.visible = str(_v.get("shutter", "closed")) != "open"
		"obs_pins":
			_action.visible = str(_v.get("check", "whole")) != "per_pin"
		"obs_crown":
			_action.text = Game.t("pz.obs05.insert_all" if int(input.get("stage", 1)) == 1 else "pz.obs05.open")
			_action.visible = str(_v.get("check", "whole")) != "per_step"
		"accusation":
			_action.visible = str(input.get("who", "")) != "" and str(_v.get("check", "whole")) != "per_slot"


func _review() -> void:
	begin_review()
	set_answer(solution(Game.data, pz, level()))
	if mode == "obs_table":
		_lit = true
	_refresh()


static func solution(data: GameData, id: String, lvl: String) -> Variant:
	return Zone13Puzzles.solution(data, id, lvl)


static func mistake(data: GameData, id: String, lvl: String) -> Variant:
	return Zone13Puzzles.mistake(data, id, lvl)


# ------------------------------------------------------------ check (all modes)

func check() -> void:
	if _done or locked() or refuting:
		return
	var res: Dictionary
	match mode:
		"obs_scope":
			res = Zone13Puzzles.obs02_check(Game.data, level(), input)
		"obs_table":
			res = Zone13Puzzles.obs03_check(Game.data, level(), input["rot"], bool(input["mirror"]), str(input["filter"]))
		"obs_pins":
			res = Zone13Puzzles.obs04_check(Game.data, level(), input["up"])
		"obs_crown":
			if int(input.get("stage", 1)) == 1:
				res = Zone13Puzzles.obs05_place_check(Game.data, level(), input["placed"])
				if res["ok"]:
					input["stage"] = 2                              # the feathers sit; the drums of the meridian
					right_action()
					_save_progress()
					_refresh()
					return
			else:
				res = Zone13Puzzles.obs05_code_check(Game.data, level(), input["drums"])
		"accusation":
			if str(input.get("who", "")) == "":
				return
			if str(input.get("who", "")) != Zone13Puzzles.accused(Game.data, level()):
				accuse_who(str(input.get("who", "")))
				return
			res = Zone13Puzzles.case05_check(Game.data, level(), input["fill"])
		"gift_box":
			res = Zone13Puzzles.study07_check(Game.data, level(), str(input["sign"]), input["melody"], input["dial"])
		_:
			return
	if res["ok"]:
		if mode == "obs_table":
			_lit = true
		_save_progress()
		finish("pz.solved_generic")
		return
	_wrong13(res)


func _wrong13(res: Dictionary) -> void:
	var easy := level() == "easy"
	if mode == "accusation" and easy:
		_wrong_gap_easy(res)
		return
	wrong("wrong")
	match mode:
		"obs_scope":
			if not easy:
				input = _fresh()
		"obs_table":
			if not easy:
				input = _fresh()
				_dark13 = true                                   # the shutter shuts; no light shown after a mistake
				_lit = false
		"obs_pins":
			if easy:
				for id in res.get("wrong", []):
					input["up"].erase(id)
			else:
				input = _fresh()
		"obs_crown":
			if int(input.get("stage", 1)) == 1:
				input["placed"] = {}
			else:
				input["drums"] = [0, 0, 0, 0, 0, 0]
		"accusation":
			input["fill"] = {}                                   # N / H, decision 76: the sheet is cleared
		"gift_box":
			var st := int(Zone13Puzzles.study07_check(Game.data, level(), str(input["sign"]), input["melody"], input["dial"])["stage"])
			input["stage"] = st
			if st == 0:
				input["sign"] = ""
			if st <= 1:
				input["melody"] = []
			input["dial"] = []
	if not easy:
		lock_pause()                                       # decision 89: no pause on easy; N, H 3 → 6 → 10 s
	_save_progress()
	_refresh()


## Tests / smoke: the whole input in the form of Zone13Puzzles.solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"obs_eyepiece":
			if not reviewing:
				use_item(str(ans))
			return
		"obs_scope":
			input = Dictionary(ans).duplicate(true)
		"obs_table":
			input["rot"] = Array(ans["rot"]).duplicate()
			input["mirror"] = bool(ans["mirror"])
			input["filter"] = str(ans.get("filter", ""))
		"obs_pins":
			input["up"] = Array(ans).duplicate()
		"obs_crown":
			input["placed"] = Dictionary(ans["placed"]).duplicate()
			input["drums"] = Array(ans["drums"]).duplicate()
			input["stage"] = 2 if Zone13Puzzles.obs05_place_check(Game.data, level(), input["placed"])["ok"] else 1
		"accusation":
			input["who"] = str(ans["who"])
			var f := {}
			for n in Dictionary(ans["fill"]):
				f[str(n)] = str(ans["fill"][n])
			input["fill"] = f
		"gift_box":
			input["sign"] = str(ans["sign"])
			input["melody"] = Array(ans["melody"]).duplicate()
			input["dial"] = Array(ans["dial"]).duplicate()
			input["stage"] = 2
	_refresh()


# ------------------------------------------------------------ board taps (pins, sockets)

func _board13_input(ev: InputEvent) -> void:
	if _done or locked():
		return
	var pos := Vector2.ZERO
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		pos = ev.position
	elif ev is InputEventScreenTouch and ev.pressed:
		pos = ev.position
	else:
		return
	if mode == "obs_pins":
		var best := ""
		var bd := 1e9
		for p in Zone13Puzzles.pins(Game.data, level()):
			var d := pos.distance_to(_pin_pos(p))
			if d < bd:
				bd = d
				best = str(p["id"])
		if best != "" and bd <= 40.0:
			toggle_pin(best)
	elif mode == "obs_crown":
		for sd in Zone13Puzzles.SIDES:
			if pos.distance_to(_socket_pos(str(sd))) <= _rose_r() * 0.2:
				tap_socket(str(sd))
				return


# ============================================================ OBS-01 «Окуляр» (6.1)

func _side_obs_eyepiece() -> void:
	for it in _items_in_bag():
		var item := str(it)
		side.add_child(_btn(_item_name(item), false, func() -> void: use_item(item), 420))


func _draw_obs_eyepiece() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), NIGHT_SKY)
	var c := board.size * 0.5
	var r := minf(board.size.x, board.size.y) * 0.3
	board.draw_rect(Rect2(c - Vector2(r * 1.6, r * 0.35), Vector2(r * 1.6, r * 0.7)), BRASS_DARK)     # the tube
	board.draw_circle(c, r * 0.62, BRASS)
	board.draw_circle(c, r * 0.44, NIGHT_SKY)                                                          # the empty mount
	board.draw_arc(c, r * 0.44, 0, TAU, 40, UiKit.IVORY, 2.0)
	if _done:
		board.draw_circle(c, r * 0.42, Color(0.75, 0.85, 0.95, 0.5))                                    # Clara's lens


# ============================================================ OBS-02 «Азимут и фаза» (6.2)

func rings02() -> Array:
	return Zone13Puzzles._strs(_v.get("rings", []))


func turn02(ring: String, step: int) -> void:
	if _done or locked():
		return
	match ring:
		"azimuth":
			var az := Zone13Puzzles.azimuth_ring(Game.data)
			input["azimuth"] = az[posmod(az.find(str(input.get("azimuth", az[0]))) + step, az.size())]
		"altitude":
			input["altitude"] = clampi(int(input.get("altitude", 0)) + step, 0, int(_v.get("altitude_marks", 6)))
		"phase":
			var ph: Array = _v.get("phases", Zone13Puzzles.PHASES)
			input["phase"] = ph[posmod(ph.find(str(input.get("phase", ph[0]))) + step, ph.size())]
	_save_progress()
	if str(_v.get("check", "whole")) == "per_step" and Zone13Puzzles.obs02_check(Game.data, level(), input)["ok"]:
		check()
		return
	_refresh()


func _ring_value(ring: String) -> String:
	match ring:
		"azimuth":
			var s := str(input.get("azimuth", ""))
			var t := _sign_name(s)
			if bool(_v.get("sides_shown", false)):
				t += " · " + Game.t("compass.short." + Zone13Puzzles.side_of(Game.data, s))
			return t
		"altitude":
			return str(int(input.get("altitude", 0)))
		"phase":
			return Game.t("moon.phase." + str(input.get("phase", "")))
	return ""


func _side_obs_scope() -> void:
	_attach_button()
	for rg in rings02():
		var ring := str(rg)
		var txt := "%s: %s" % [Game.t("pz.obs02.ring." + ring), _ring_value(ring)]
		var arrows := [_btn("◀", false, func() -> void: turn02(ring, -1), 96), _btn("▶", false, func() -> void: turn02(ring, 1), 96)]
		if rings02().size() == 1:
			# QA r2 (easy: the bearing alone, with its side): the value on its own line, whole; the arrows under it
			var lb := UiKit.label(txt, TXT - 4, UiKit.LAMP)
			lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			side.add_child(lb)
			side.add_child(_row(arrows))
		else:
			side.add_child(_row([_row_label(txt)] + arrows))


func _draw_obs_scope() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), NIGHT_SKY)
	var c := Vector2(board.size.x * 0.3, board.size.y * 0.5)
	var r := minf(board.size.x * 0.27, board.size.y * 0.4)
	# the bearing: the signs on the rim, the pointer at the top
	board.draw_arc(c, r, 0, TAU, 48, BRASS, 6.0)
	var az := Zone13Puzzles.azimuth_ring(Game.data)
	var cur := az.find(str(input.get("azimuth", "")))
	for i in az.size():
		var a := (i - cur) * TAU / 8.0
		var p := c + Vector2(sin(a), -cos(a)) * r * 0.82
		_mark(p, r * 0.11, str(az[i]), UiKit.INK, UiKit.LAMP if i == cur else BRASS)
		if bool(_v.get("sides_shown", false)):
			_txt(p + Vector2(-12, r * 0.11 + TXT - 8), Game.t("compass.short." + Zone13Puzzles.SIDES[i]), TXT - 12, UiKit.FOG)   # under the sign (QA r2)
	board.draw_line(c + Vector2(0, -r * 1.02), c + Vector2(0, -r * 1.16), UiKit.LAMP, 5.0)
	# the altitude arc: the horizon, 6 marks; on easy a small moon over each mark, on normal / hard the moon's disc with
	#   its centre dot drawn on the arc — the rule of counting is in the world (6.2 п. 2)
	if rings02().has("altitude"):
		var ax := board.size.x * 0.62
		var base := board.size.y * 0.82
		var step := (board.size.y * 0.6) / float(int(_v.get("altitude_marks", 6)))
		board.draw_line(Vector2(ax - 40, base), Vector2(ax + 120, base), Color(0.2, 0.25, 0.2), 8.0)        # the horizon
		for k in range(1, int(_v.get("altitude_marks", 6)) + 1):
			board.draw_line(Vector2(ax, base - k * step), Vector2(ax + 24, base - k * step), UiKit.IVORY, 2.0)
		var y := base - int(input.get("altitude", 0)) * step
		board.draw_circle(Vector2(ax + 60, y), step * 0.5, Color(0.9, 0.88, 0.75))
		board.draw_circle(Vector2(ax + 60, y), 3.0, UiKit.INK)
		if rings02().has("phase"):
			# QA r1 Н-4: under the horizon, clear of the painting beside
			_txt(Vector2(ax - 40, base + 44), Game.t("moon.phase." + str(input.get("phase", ""))), TXT - 8, UiKit.LAMP)
	_painting(Rect2(Vector2(board.size.x * 0.72, 30), Vector2(board.size.x * 0.26, board.size.y * 0.4)), false)


## The hall painting beside a screen (rule 29), drawn as it is painted in the hall (cu_hall_painting, zone 5; QA zone 13
## r2 К-r2-1): the canvas Zone13Puzzles.PAINT_ASPECT wide to its height, the full moon at the upper left where it is
## painted, the horizon, the owl on her post looking out at the viewer, the seven stars (star_pos, clear of the moon —
## data_build); `signs` — the chapel window's glints by each star (hard OBS-04), kept inside the frame.
func _painting(r0: Rect2, signs: bool) -> void:
	var r := _painted(r0)
	if not src_shown("SNAP-HALL-PAINTING"):
		if level() == "normal":
			_dashed(r)
		return
	var p := Zone13Puzzles.painting(Game.data, level())
	board.draw_rect(r, NIGHT_SKY.lightened(0.05))
	var hz := r.position.y + r.size.y * 0.59
	board.draw_rect(Rect2(Vector2(r.position.x, hz), Vector2(r.size.x, r.end.y - hz)), Color(0.1, 0.14, 0.1))
	var mc := r.position + Zone13Puzzles.PAINT_MOON * r.size
	board.draw_circle(mc, Zone13Puzzles.PAINT_MOON_R * r.size.y, Color(0.86, 0.85, 0.66))
	var eye: Array = p.get("eye", [0.5, 0.5])
	var ec := r.position + Vector2(float(eye[0]), float(eye[1])) * r.size
	board.draw_rect(Rect2(Vector2(ec.x - r.size.x * 0.012, ec.y + r.size.y * 0.12), Vector2(r.size.x * 0.024, hz - ec.y)), Color(0.16, 0.13, 0.1))
	SignDraw.draw(board, "owl", ec + Vector2(0, r.size.y * 0.06), r.size.y * 0.09, BRASS_DARK, Color(0, 0, 0, 0))
	board.draw_circle(ec, 3.0, UiKit.LAMP)
	board.draw_rect(r, BRASS, false, 4.0)
	var glint: Dictionary = Game.data.values("PZ-CHAP-02", level()).get("glint", {}) if signs and src_shown("SNAP-CHAP-GLASS") else {}
	var sp: Dictionary = p.get("star_pos", {})
	for s in sp:
		var at := r.position + Vector2(float(sp[s][0]), float(sp[s][1])) * r.size
		board.draw_circle(at, 4.0, Color(1, 0.97, 0.85))
		if glint.has(s):
			# QA r2: the glint's sign on the side of the star that stays inside the frame
			var off := Vector2(14 if at.x + 26 < r.end.x - 4 else -14, 12 if at.y + 24 < r.end.y - 4 else -12)
			_mark(at + off, 9, str(glint[s]), UiKit.INK, UiKit.IVORY)


## The painting's rect inside `r`: the painted proportions (PAINT_ASPECT), centred across and at the top.
func _painted(r: Rect2) -> Rect2:
	var w := minf(r.size.x, r.size.y * Zone13Puzzles.PAINT_ASPECT)
	return Rect2(r.position + Vector2((r.size.x - w) * 0.5, 0.0), Vector2(w, w / Zone13Puzzles.PAINT_ASPECT))


## The square of a rect's shorter side, centred across and at its top: the painting's fractions keep the proportions
## of the globe (OBS-04) and of the table's map (OBS-03).
func _square(r: Rect2) -> Rect2:     # the globe-space panels (the table's dots beside the globe)
	var side := minf(r.size.x, r.size.y)
	return Rect2(r.position + Vector2((r.size.x - side) * 0.5, 0.0), Vector2(side, side))


# ============================================================ OBS-03 «Проекция на карту» (6.3)

func turn_ring(i: int, step: int) -> void:
	if _done or locked() or (level() == "easy" and i >= Zone13Puzzles.obs03_turning("easy")):
		return
	input["rot"][i] = posmod(int(input["rot"][i]) + step, 8)
	_dark13 = false
	_save_progress()
	if level() == "easy" and Zone13Puzzles.obs03_check(Game.data, level(), input["rot"], bool(input["mirror"]), str(input["filter"]))["ok"]:
		check()
		return
	_refresh()


func set_mirror(on: bool) -> void:
	if _done or locked() or str(_v.get("second_mirror", "")) != "lever":
		return
	input["mirror"] = on
	_save_progress()
	_refresh()


func set_filter(f: String) -> void:
	if _done or locked():
		return
	input["filter"] = f
	_save_progress()
	_refresh()


func ring_clicked(i: int) -> bool:
	return level() == "easy" and Zone13Puzzles.ring_fits(Game.data, level(), i, int(input["rot"][i]), bool(input["mirror"]))


func _side_obs_table() -> void:
	_attach_button()
	var n := 3
	_pick = clampi(_pick, 0, n - 1)
	# QA r2 С-r2-1: one row — the rings, the turns, the second mirror — so the glasses below stay in view on hard
	var row: Array = []
	for i in n:
		var ii: int = i
		row.append(_btn(str(i + 1) + (" ✓" if ring_clicked(i) else ""), i == _pick,
			func() -> void: _pick = ii, 0))
	var si := _pick
	if level() != "easy" or si < Zone13Puzzles.obs03_turning("easy"):
		row.append(_btn("⟲", false, func() -> void: turn_ring(si, -1), 96))
		row.append(_btn("⟳", false, func() -> void: turn_ring(si, 1), 96))
	if str(_v.get("second_mirror", "")) == "lever":
		var on := bool(input["mirror"])
		var mb := _btn(Game.t("pz.obs03.mirror") + (": ●" if on else ": ○"), on, func() -> void: set_mirror(not on), 96)
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mb.add_theme_font_size_override("font_size", TXT - 8)
		row.append(mb)
		side.add_child(_row(row))
	else:
		side.add_child(_row(row))
		side.add_child(_row_label(Game.t("pz.obs03.mirror") + ": ●", TXT - 4, UiKit.FOG))
	if str(_v.get("filter", "")) != "":
		side.add_child(_row_label(Game.t("pz.obs03.rule"), TXT - 6, UiKit.FOG))
		var g := GridContainer.new()
		g.columns = 4
		for sg in Zone13Puzzles.SIGNS:
			var col := str(Zone13Puzzles.COLOR_NAME[sg])
			var b := _btn("", str(input["filter"]) == col, func() -> void: set_filter(col), 88)
			var sw := ColorRect.new()
			sw.color = SIGN_COL.get(col, Color.WHITE)
			sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sw.set_anchors_preset(Control.PRESET_FULL_RECT)
			sw.offset_left = 14; sw.offset_top = 14; sw.offset_right = -14; sw.offset_bottom = -14
			b.add_child(sw)
			g.add_child(b)
		side.add_child(g)


func _draw_obs_table() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), TABLE_COL)
	var c := Vector2(board.size.x * 0.34, board.size.y * 0.52)
	var R := minf(board.size.x * 0.3, board.size.y * 0.45)
	var bounds := [0.0, 0.55, 0.8, 1.0]
	var pol := Zone13Puzzles.star_polar(Game.data, level())
	var rings := Zone13Puzzles.obs03_rings(Game.data, level())
	var light := _lit or (level() == "easy" and not _dark13)
	for i in 3:
		var r0: float = R * float(bounds[i])
		var r1: float = R * float(bounds[i + 1])
		board.draw_arc(c, r1, 0, TAU, 60, BRASS, 3.0)
		var mid := (r0 + r1) * 0.5 if i > 0 else r1 * 0.6
		var rot := int(input["rot"][i])
		for s in rings[i]:
			var a := deg_to_rad(float(pol[s][1]) + 45.0 * rot)
			# a pinhole (QA r2 К-r2-2): a pale hole with a dark rim on the brass — ≥ 3 : 1 against the table on every level
			var hp := c + Vector2(sin(a), -cos(a)) * mid
			board.draw_circle(hp, 8.0, PIN_HOLE)
			board.draw_arc(hp, 8.0, 0, TAU, 16, Color(0.05, 0.04, 0.03), 2.0)
			if light:
				var sa := deg_to_rad(float(pol[s][1]) if bool(input["mirror"]) else 360.0 - float(pol[s][1]))
				board.draw_arc(c + Vector2(sin(sa), -cos(sa)) * mid, 13.0, 0, TAU, 20, Color(1, 0.85, 0.35, 0.9), 3.0)   # the star's light
		# the eye mark (spec 10.3, test only): a second hole of the inner ring, an eye, that turns with it — set by the
		#   painting like a star (values eye_mark: where the owl is from her eye); its own ring has one star only
		var em: Dictionary = _v.get("eye_mark", {})
		if not em.is_empty() and int(em.get("ring", 0)) == i:
			var ea := deg_to_rad(float(em.get("deg", 180.0)) + 45.0 * rot)
			var ep := c + Vector2(sin(ea), -cos(ea)) * r1 * float(em.get("r", 0.55))
			board.draw_arc(ep, 10.0, PI * 1.15, PI * 1.85, 10, PIN_HOLE, 3.0)
			board.draw_arc(ep, 10.0, PI * 0.15, PI * 0.85, 10, PIN_HOLE, 3.0)
			board.draw_circle(ep, 4.5, PIN_HOLE)
		if ring_clicked(i):
			board.draw_arc(c, r1 - 4, 0, TAU, 60, UiKit.LAMP, 3.0)
		# QA zone 13 r1 К-1: no notch on the rings — a mark of the ring's own turn told the answer (all notches up);
		#   the turn is read from the pinholes against the painting only
	SignDraw.draw(board, "owl", c, R * 0.12, BRASS, Color(0, 0, 0, 0))                                   # the owl's eye
	# the mirrors above the table: one on the rod, the second by its lever (14.3 C2)
	var mx := board.size.x * 0.72
	board.draw_line(Vector2(mx, 40), Vector2(mx + 60, 100), UiKit.FOG, 6.0)
	board.draw_line(Vector2(mx + 80, 40), Vector2(mx + 140, 100), UiKit.FOG if bool(input["mirror"]) else Color(UiKit.FOG, 0.25), 6.0)
	_painting(Rect2(Vector2(board.size.x * 0.68, board.size.y * 0.4), Vector2(board.size.x * 0.3, board.size.y * 0.42)), false)


# ============================================================ OBS-04 «Семь звёзд» (6.4)

func _globe() -> Rect2:
	var s := minf(board.size.x * 0.58, board.size.y - 40.0)
	return Rect2(Vector2(20, 20), Vector2(s, s))


func _pin_pos(p: Dictionary) -> Vector2:
	var g := _globe()
	return g.position + Vector2(float(p["at"][0]), float(p["at"][1])) * g.size


func toggle_pin(id: String) -> void:
	if _done or locked():
		return
	var up: Array = input["up"]
	if up.has(id):
		up.erase(id)
	else:
		up.append(id)
	_save_progress()
	if str(_v.get("check", "whole")) == "per_pin" and up.has(id):
		var res := Zone13Puzzles.obs04_check(Game.data, level(), up)
		if res["ok"]:
			check()
			return
		if not Array(res["wrong"]).is_empty():
			_wrong13(res)                                      # easy: the wrong pin drops back (no pause on easy)
			return
	_refresh()


func _side_obs_pins() -> void:
	_attach_button()
	side.add_child(_row_label("%d / 7" % Array(input["up"]).size(), TXT, UiKit.LAMP))


func _draw_obs_pins() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.12, 0.1, 0.08))
	var g := _globe()
	board.draw_circle(g.get_center(), g.size.x * 0.5, Color(0.16, 0.2, 0.3))
	board.draw_arc(g.get_center(), g.size.x * 0.5, 0, TAU, 64, BRASS, 5.0)
	# the owl on the globe: easy as on the painting; normal — the same owl looking the other way (the sky from outside);
	#   hard — rubbed off
	if level() != "hard":
		var oc := g.position + g.size * Vector2(0.5, 0.86)
		SignDraw.draw(board, "owl", oc, g.size.x * 0.06, BRASS, Color(0, 0, 0, 0))
		var dir := -1.0 if bool(_v.get("mirrored", false)) else 1.0
		board.draw_line(oc, oc + Vector2(dir * g.size.x * 0.08, 0), UiKit.LAMP, 3.0)
	var up: Array = input["up"]
	for p in Zone13Puzzles.pins(Game.data, level()):
		var at := _pin_pos(p)
		var on := up.has(str(p["id"]))
		if p.has("sign"):
			# hard (QA r1 С-2): the sign is the pin's head itself — nothing drawn over a neighbour (pins ≥ 0.064 apart)
			# QA r2: the head ≤ 26 px across — two heads ≥ 0.069 of the globe (≈ 28 px) apart never touch
			_mark(at, 10, str(p["sign"]), UiKit.INK, UiKit.LAMP if on else UiKit.IVORY)
			board.draw_arc(at, 11.5, 0, TAU, 24, UiKit.LAMP if on else BRASS, 3.0 if on else 2.0)
			continue
		board.draw_circle(at, 14.0 if on else 10.0, UiKit.LAMP if on else BRASS_DARK)
		board.draw_arc(at, 14.0 if on else 10.0, 0, TAU, 20, BRASS, 2.0)
	# the pale extra dots of the table (after OBS-03): the stars only the telescope sees
	var tr := _square(Rect2(Vector2(g.end.x + 20, 20), Vector2(board.size.x - g.end.x - 40, (board.size.y - 60) * 0.5)))
	if Game.state.clues.has("CL-STARS-MAP"):
		board.draw_rect(tr, TABLE_COL)
		for p in Zone13Puzzles.pins(Game.data, level()):
			if str(p.get("is", "")) == "extra":
				board.draw_circle(tr.position + Vector2(float(p["at"][0]), float(p["at"][1])) * tr.size, 5.0, Color(1, 0.96, 0.8, 0.8))
	_painting(Rect2(Vector2(g.end.x + 20, tr.end.y + 20), Vector2(board.size.x - g.end.x - 40, board.size.y - tr.end.y - 40)), level() == "hard")


# ============================================================ OBS-05 «Крылья Совиного пути» (6.5)

func _rose_r() -> float:
	return minf(board.size.x * 0.28, board.size.y * 0.42)


func _socket_pos(sd: String) -> Vector2:
	var i := Zone13Puzzles.SIDES.find(sd)
	var c := Vector2(board.size.x * 0.32, board.size.y * 0.5)
	var a := i * TAU / 8.0
	return c + Vector2(sin(a), -cos(a)) * _rose_r() * 0.78


## The face a part shows on the crown: its sign; the masters' marks; hard F6 — smeared ("").
func part_face(part: String) -> String:
	if Zone13Puzzles._strs(_v.get("smeared", [])).has(part):
		return ""
	var s := str(Zone13Puzzles.obs05_parts(Game.data, level()).get(part, ""))
	if part == "IT-SIGNET":
		return s + "_circle"
	if part == "IT-WELD-SEAL":
		return s + "_square"
	return s


func put_part(sd: String, part: String) -> void:
	if _done or locked():
		return
	var pl: Dictionary = input["placed"]
	for k in pl.keys():
		if str(pl[k]) == part:
			pl.erase(k)
	pl[sd] = part
	_save_progress()
	if part == "IT-FEATHER-6" and part_face(part) == "":
		var ln := Zone13.smeared_line(Game.data)
		if ln != "":
			_say_once(ln)                                       # hard: the smeared sign (texts 2.5)
	_refresh()


func tap_socket(sd: String) -> void:
	if int(input.get("stage", 1)) == 1:
		_pick = Zone13Puzzles.SIDES.find(sd)
	else:
		_peek = sd if Zone13Puzzles.FEATHERS.has(str(input["placed"].get(sd, ""))) else ""
	_refresh()


func turn_drum(i: int, step: int) -> void:
	if _done or locked():
		return
	input["drums"][i] = posmod(int(input["drums"][i]) + step, 10)
	_save_progress()
	if str(_v.get("check", "whole")) == "per_step":
		var res := Zone13Puzzles.obs05_code_check(Game.data, level(), input["drums"])
		if res["ok"]:
			check()
			return
	_refresh()


func drum_clicked(i: int) -> bool:
	return str(_v.get("check", "whole")) == "per_step" and int(input.get("stage", 1)) == 2 \
		and Zone13Puzzles.obs05_code_check(Game.data, level(), input["drums"])["right"][i]


func _side_obs_crown() -> void:
	_attach_button()
	if int(input.get("stage", 1)) == 1:
		# QA r2 С-r2-1: the socket is chosen by a tap on the rose (it glows); the column keeps the parts in view
		_pick = clampi(_pick, 0, 7)
		var sd: String = Zone13Puzzles.SIDES[_pick]
		side.add_child(_row_label("◎ " + Game.t("compass.short." + sd), TXT, UiKit.LAMP))
		var g := GridContainer.new()
		g.columns = 4
		g.add_theme_constant_override("h_separation", 6)
		g.add_theme_constant_override("v_separation", 6)
		for p in Zone13Puzzles.obs05_parts(Game.data, level()):
			var part := str(p)
			var face := part_face(part)
			var on := str(input["placed"].get(sd, "")) == part
			if face == "":
				g.add_child(_btn("?", on, func() -> void: put_part(sd, part), 88))
			else:
				g.add_child(_sign_btn(face, on, func() -> void: put_part(sd, part)))
		side.add_child(g)
		return
	_pick = clampi(_pick, 0, 5)
	var dt: Array = []
	for i in 6:
		var ii: int = i
		dt.append(_btn(str(int(input["drums"][i])) + ("✓" if drum_clicked(i) else ""), i == _pick, func() -> void: _pick = ii, 0))
	side.add_child(_row(dt.slice(0, 3)))                  # two rows of three: 6 × 96 px do not fit the column
	side.add_child(_row(dt.slice(3, 6)))
	var si := _pick
	side.add_child(_row([_row_label("%d." % (si + 1)),
		_btn("▲", false, func() -> void: turn_drum(si, 1), 90),
		_btn("▼", false, func() -> void: turn_drum(si, -1), 90)]))


func _draw_obs_crown() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.12, 0.1, 0.08))
	var c := Vector2(board.size.x * 0.32, board.size.y * 0.5)
	var R := _rose_r()
	board.draw_circle(c, R, BRASS_DARK)
	board.draw_arc(c, R, 0, TAU, 64, BRASS, 5.0)
	# the engraving on the meridian: «каждый знак — на свою сторону», the sun's arc from the east through the south
	#   and its arrow (QA zone 13 r1 К-2, spec 6.5): the sun at the east, the arrowhead at the west — sunwise, clockwise
	var ar := R * 1.08
	board.draw_arc(c, ar, 0.0, PI * 0.96, 32, UiKit.LAMP, 3.0)
	var tip := c + Vector2(cos(PI), sin(PI)) * ar
	var back := c + Vector2(cos(PI * 0.9), sin(PI * 0.9)) * ar
	var dirv := (tip - back).normalized()
	var nrm := Vector2(-dirv.y, dirv.x)
	board.draw_colored_polygon(PackedVector2Array([tip + dirv * 6.0, tip - dirv * 22.0 + nrm * 12.0, tip - dirv * 22.0 - nrm * 12.0]), UiKit.LAMP)
	var sun := c + Vector2(ar, 0)
	board.draw_circle(sun, 11.0, UiKit.LAMP)
	for k in 8:
		var sa := k * TAU / 8.0
		board.draw_line(sun + Vector2(cos(sa), sin(sa)) * 15.0, sun + Vector2(cos(sa), sin(sa)) * 22.0, UiKit.LAMP, 3.0)
	_txt(Vector2(20, 40), Game.t("pz.obs05.engraving"), TXT - 8, UiKit.LAMP)
	var pl: Dictionary = input["placed"]
	var order := Zone13Puzzles.obs05_order(Game.data, level())
	for i in 8:
		var sd: String = Zone13Puzzles.SIDES[i]
		var at := _socket_pos(sd)
		board.draw_circle(at, R * 0.16, Color(0.08, 0.07, 0.06))
		board.draw_arc(at, R * 0.16, 0, TAU, 24, BRASS if (int(input.get("stage", 1)) == 2 or i != _pick) else UiKit.LAMP, 3.0)
		var part := str(pl.get(sd, ""))
		if part != "":
			var face := part_face(part)
			if face == "":
				board.draw_circle(at, R * 0.12, Color(0.2, 0.2, 0.2))                         # graphite grease
			else:
				_mark(at, R * 0.1, face, UiKit.INK, BRASS)
		if level() == "easy":
			_txt(at + Vector2(-14, -R * 0.2), Game.t("compass.short." + sd), TXT - 12, UiKit.FOG)
			if bool(_v.get("numbered", false)) and order.has(part):
				_txt(at + Vector2(R * 0.14, R * 0.2), str(order.find(part) + 1), TXT - 8, UiKit.LAMP)
	# the legend of the drums: easy on the meridian; normal / hard — CL-HALL-DIAL beside (rule 29)
	var lg := Rect2(Vector2(board.size.x * 0.68, 30), Vector2(board.size.x * 0.3, board.size.y * 0.3))
	if level() == "easy" or src_shown("CL-HALL-DIAL"):
		board.draw_rect(lg, UiKit.IVORY)
		_lines(lg.position + Vector2(10, 34), "10 → 0\n11 → ↺", TXT - 6, UiKit.INK, lg.end.x)
	elif level() == "normal":
		_dashed(lg)
	if _peek != "" and pl.has(_peek):
		var f := str(pl[_peek])
		var br := Rect2(Vector2(board.size.x * 0.68, board.size.y * 0.42), Vector2(board.size.x * 0.3, board.size.y * 0.5))
		board.draw_rect(br, Color(0.3, 0.24, 0.14))
		draw_back_dial(board, br.get_center() + Vector2(0, 16), minf(br.size.x, br.size.y) * 0.34,
			Zone13Puzzles.back_mark(Game.data, level(), f))


## The back of a feather (decision 90): a dial with twelve marks and one hand, drawn by the engine from back_mark.
static func draw_back_dial(ci: CanvasItem, c: Vector2, r: float, mark: int) -> void:
	ci.draw_circle(c, r, Color(0.78, 0.62, 0.32))
	ci.draw_arc(c, r, 0, TAU, 48, Color(0.36, 0.26, 0.12), 3.0)
	for h in 12:
		var a := h * TAU / 12.0
		ci.draw_line(c + Vector2(sin(a), -cos(a)) * r * (0.78 if h % 3 == 0 else 0.86), c + Vector2(sin(a), -cos(a)) * r * 0.95,
			Color(0.3, 0.22, 0.1), 3.0 if h % 3 == 0 else 2.0)
	var ha := mark * TAU / 12.0
	ci.draw_line(c, c + Vector2(sin(ha), -cos(ha)) * r * 0.72, Color(0.15, 0.1, 0.05), 5.0)
	ci.draw_circle(c, r * 0.07, Color(0.15, 0.1, 0.05))


# ============================================================ CASE-05 «Обвинение» (6.6)

## Step 1: a portrait chosen. Felix — step 2; anyone else — the refutation scene, a mistake (decision 88), «Кто же
## тогда?» and the choice again.
func accuse_who(who: String) -> void:
	if _done or locked() or refuting:
		return
	if who == Zone13Puzzles.accused(Game.data, level()):
		input["who"] = who
		_save_progress()
		_refresh()
		_stage_ui()
		return
	Game.state.record_attempt(pz, false)
	input["who"] = ""
	_save_progress()
	var r := Zone13.refutation(Game.state, who)
	refuting = true
	var lines: Array = r["lines"]
	var scene := ScenePlayer.new().setup(lines, true)
	add_child(scene)
	scene.finished.connect(func(_skipped: bool) -> void:
		for ln in lines:
			Game.state.note_line(str(ln))
		refuting = false
		var names: Array = Array(r["cards"]).map(func(c: String) -> String: return "· " + Zone2PuzzleScreen.source_name(c))
		show_card(Game.t("pz.case05.again"), "\n".join(names), UiKit.LAMP)
		lock_pause()                                       # N, H: 3 → 6 → 10 s; easy none (decision 89)
		_refresh())


func _filled(n: int) -> bool:
	return str(input["fill"].get(str(n), "")) != ""


func select_gap(n: int) -> void:
	_pick = n
	input["sel"] = n
	_refresh()


## The chips: clue cards only (v0.3) — easy the tray, normal the notebook, hard the notebook mixed.
## Easy, a wrong chip (spec v0.4 п. 3): the gap's hint, the chip goes back; a mistake is counted once per gap —
## the first wrong chip in a gap, never the later ones (input.missed keeps the gaps already counted).
func _wrong_gap_easy(res: Dictionary) -> void:
	var bad := -1
	for n in res.get("right", {}):
		if not res["right"][n] and _filled(int(n)) and bad < 0:
			bad = int(n)
	if bad < 0:
		return
	var missed: Array = input.get("missed", [])
	if not missed.has(bad):
		missed.append(bad)
		input["missed"] = missed
		Game.state.record_attempt(pz, false)
	var fb := Zone13Puzzles.case05_fb_easy(Game.data, level(), bad)
	show_feedback({"line": fb} if fb != "" else PuzzleRules.feedback("wrong", level(), node()))   # FB-CASE05-E-n
	input["fill"].erase(str(bad))
	_save_progress()
	_refresh()


func chips() -> Array:
	return Zone13Puzzles.case05_pool(Game.state)


func place_chip(n: int, card: String) -> void:
	if _done or locked() or refuting:
		return
	var f: Dictionary = input["fill"]
	for k in f.keys():
		if str(f[k]) == card:
			f.erase(k)
	f[str(n)] = card
	_save_progress()
	if str(_v.get("check", "whole")) == "per_slot":
		var res := Zone13Puzzles.case05_check(Game.data, level(), f)
		if res["ok"]:
			check()
			return
		if not res["right"].get(n, true):
			_wrong13(res)
			return
	_refresh()


func gap_right(n: int) -> bool:
	return str(_v.get("check", "whole")) == "per_slot" and _filled(n) \
		and Zone13Puzzles.case05_check(Game.data, level(), input["fill"])["right"].get(n, false)


func _card_text(id: String) -> String:
	var c := Game.data.clue(id)
	return Game.t(str(c.get("text", id)), c.get("params", {}))


func _side_accusation() -> void:
	if str(input.get("who", "")) == "":
		side.add_child(_row_label(Game.t("pz.case05.who"), TXT - 2, UiKit.LAMP))
		for w in Zone13Puzzles.suspects(Game.data, level()):
			var who := str(w)
			side.add_child(_btn(Game.t("pz.case05.name." + who), false, func() -> void: accuse_who(who), 420))
		return
	var tabs: Array = []
	for s in Zone13Puzzles.case05_slots(Game.data, level()):
		var n := int(s["n"])
		tabs.append(_btn(str(n) + ("✓" if gap_right(n) else ("•" if _filled(n) else "")), n == _pick, func() -> void: select_gap(n), 0))
	side.add_child(_row(tabs.slice(0, 4)))
	if tabs.size() > 4:
		side.add_child(_row(tabs.slice(4)))
	var sel := _pick
	for c in chips():
		var card := str(c)
		var b := _btn(_card_text(card), str(input["fill"].get(str(sel), "")) == card, func() -> void: place_chip(sel, card), 520)
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.tooltip_text = _card_text(card)
		side.add_child(b)


func _draw_accusation() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.86, 0.8, 0.68))
	var w := board.size.x - 20.0
	if str(input.get("who", "")) == "":
		var sus := Zone13Puzzles.suspects(Game.data, level())
		_lines(Vector2(30, 50), Game.t("pz.case05.who"), TXT, UiKit.INK)
		for i in sus.size():
			var fr := Rect2(Vector2(30 + i * (w - 40) / sus.size(), 110), Vector2((w - 40) / sus.size() - 16, board.size.y * 0.55))
			board.draw_rect(fr, Color(0.35, 0.28, 0.2))
			board.draw_rect(fr, BRASS, false, 3.0)
			_lines(Vector2(fr.position.x + 6, fr.end.y + 30), Game.t("pz.case05.name." + str(sus[i])), TXT - 10, UiKit.INK, fr.end.x + 6)
		return
	var y := _lines(Vector2(30, 46), Game.t("pz.case05.lead"), TXT - 4, UiKit.INK)
	y = _lines(Vector2(30, y + 4), Game.t("pz.case05.why"), TXT - 8, UiKit.WALNUT)
	for s in Zone13Puzzles.case05_slots(Game.data, level()):
		var n := int(s["n"])
		var gap := "«%s»" % _card_text(str(input["fill"][str(n)])) if _filled(n) else "________"
		var col := UiKit.MAPLE if n == _pick else UiKit.INK
		y = _lines(Vector2(30, y + 6), "%d. %s" % [n, Game.t(str(s["text"]), {"gap": gap})], TXT - 10, col)


# ============================================================ STUDY-07 «Подарок Тарна» (15.3)

## «Открою в поезде»: the box stays shut (the final case page without the gift).
func open_later() -> void:
	if _done:
		return
	Zone13.gift_later(Game.state)
	later.emit()
	close()


func pick_sign(s: String) -> void:
	if _done or locked() or int(input["stage"]) != 0:
		return
	input["sign"] = s
	if Zone13Puzzles.study07_check(Game.data, level(), s, [], [])["stage"] >= 1:
		input["stage"] = 1
		right_action()
		_save_progress()
		_refresh()
		return
	_wrong13({})


func press_key(col: String) -> void:
	if _done or locked() or int(input["stage"]) != 1:
		return
	input["melody"].append(col)
	if Array(input["melody"]).size() >= 5:
		if Zone13Puzzles.study07_check(Game.data, level(), str(input["sign"]), input["melody"], [])["stage"] >= 2:
			input["stage"] = 2
			right_action()
			_save_progress()
			_refresh()
			return
		_wrong13({})
		return
	_save_progress()
	_refresh()


func move_hand(step: int) -> void:
	if _done or locked():
		return
	input["hand"] = posmod(int(input["hand"]) - 1 + step, 12) + 1
	_refresh()


func mark_hand() -> void:
	if _done or locked() or int(input["stage"]) != 2:
		return
	input["dial"].append(int(input["hand"]))
	_save_progress()
	if Array(input["dial"]).size() >= Array(Zone13Puzzles.study07_answer(Game.data, level())["dial"]).size():
		check()
		return
	_refresh()


func _side_gift_box() -> void:
	match int(input.get("stage", 0)):
		0:
			side.add_child(_row_label(Game.t("pz.study07.lid1"), TXT - 2, UiKit.LAMP))
			side.add_child(_sign_grid(Zone13Puzzles.SIGNS, 4, func(s: String) -> bool: return str(input["sign"]) == s,
				func(s: String) -> void: pick_sign(s)))
		1:
			side.add_child(_row_label(Game.t("pz.study07.lid2"), TXT - 2, UiKit.LAMP))
			var keys: Array = []
			for col in KEY_COLORS:
				var cc := str(col)
				keys.append(_btn(str(SHAPE_SIGN.get(Zone12Puzzles.COLOR_SHAPE[cc], "●")), false, func() -> void: press_key(cc), 88))
			side.add_child(_row(keys))
			var played: Array = []
			for c in input["melody"]:
				played.append(str(SHAPE_SIGN.get(Zone12Puzzles.COLOR_SHAPE.get(str(c), ""), "?")))
			side.add_child(_row_label(" ".join(played), TXT, UiKit.IVORY))
		_:
			side.add_child(_row_label(Game.t("pz.study07.lid3"), TXT - 2, UiKit.LAMP))
			side.add_child(_row([_btn("◀", false, func() -> void: move_hand(-1), 90),
				_row_label(str(int(input["hand"]))), _btn("▶", false, func() -> void: move_hand(1), 90)]))
			side.add_child(_btn(Game.t("pz.obs04.fix"), false, mark_hand, 300))
			side.add_child(_row_label(" ".join(Array(input["dial"]).map(func(x: Variant) -> String: return str(int(x)))), TXT, UiKit.IVORY))


func _draw_gift_box() -> void:
	board.draw_rect(Rect2(Vector2(10, 10), board.size - Vector2(20, 20)), Color(0.3, 0.2, 0.12))
	var lid := Rect2(board.size * Vector2(0.1, 0.15), board.size * Vector2(0.8, 0.7))
	board.draw_rect(lid, Color(0.45, 0.3, 0.16))
	board.draw_rect(lid, BRASS, false, 4.0)
	var st := int(input.get("stage", 0))
	for k in 3:
		var c := lid.position + Vector2(lid.size.x * (0.2 + 0.3 * k), lid.size.y * 0.5)
		board.draw_circle(c, lid.size.y * 0.16, BRASS_DARK if k >= st else UiKit.LAMP)
	if str(input.get("sign", "")) != "":
		_mark(lid.position + Vector2(lid.size.x * 0.2, lid.size.y * 0.5), lid.size.y * 0.1, str(input["sign"]))
	if st >= 2:
		draw_back_dial(board, lid.position + Vector2(lid.size.x * 0.8, lid.size.y * 0.5), lid.size.y * 0.14, int(input["hand"]))
	for i in KEY_COLORS.size():
		var kc := lid.position + Vector2(lid.size.x * (0.35 + i * 0.07), lid.size.y * 0.85)
		board.draw_rect(Rect2(kc - Vector2(12, 12), Vector2(24, 24)), BELL_COL.get(KEY_COLORS[i], Color.WHITE))
