class_name Zone6PuzzleScreen
extends Zone5PuzzleScreen
## Blockout screens of the zone-6 puzzles (slice-06-spec v0.3, 6.1–6.4, 14.3 B1–B5; playable without art). The widgets of
## the zone-5 screen (buttons, rows of rings, signs and masters' marks), a mode per node.screen: catalogue (IDA-01, the
## summary table), letters (IDA-02, the torn letters on two frames), cabinet (WORK-05: the cabinet front with the drawer
## and the rings, then — the drawer open — the light table with the two tracings), tracing (IDA-03, the fragment on
## Ida's sheets). CASE-03 is the board of zone 4 (Zone4PuzzleScreen board). Rules and answers: Zone6Puzzles (the same
## as the solvers of tools/zone6_data.py). Tests drive it with set_answer(Zone6Puzzles.solution(...)) + check().

const PAPER := Color(0.93, 0.89, 0.78)
const PAPER_CHECK := Color(0.85, 0.88, 0.92)
const TRACE_A := Color(0.35, 0.55, 0.85)
const TRACE_B := Color(0.75, 0.45, 0.2)

var arg := ""                       # explore_screen: S3 — the light table (the hotspot HS-WORK-LIGHTTABLE)


func _fresh() -> Dictionary:
	match mode:
		"catalogue":
			return {"table": Zone6Puzzles.ida01_start(_v), "sel": [], "bad_row": ""}
		"letters":
			return {"rot": Zone6Puzzles.ida02_start_rot(_v), "placed": {}, "sel": ""}
		"cabinet":
			return {"drawer": [], "rings": Zone6Puzzles.work05_start(_v),
				"sheets": Zone6Puzzles._pos(_v.get("sheets_start", {}))}
		"tracing":
			var sheets: Array = _v.get("sheets", [])
			return {"sheet": str(sheets[0]) if sheets.size() == 1 else "", "pos": Zone6Puzzles._pos(_v.get("start", {}))}
	return {}


func _on_open() -> void:
	var act_key := ""
	match mode:
		"catalogue":
			act_key = "pz.ida01.fix"
			_say_once("DLG-IDAR-011")
		"cabinet":
			if not Game.state.clues.has("CL-CABINET-DRAWER"):
				_say("DLG-WORK-051")                 # «сначала — какой ящик» (as in zone 5)
			elif not Game.state.has(Zone6.CABINET_SAID):
				Game.state.set_flag(Zone6.CABINET_SAID)
				_say("DLG-WORK-100")
			act_key = "pz.work05.open"
		"tracing":
			act_key = "pz.ida03.check"
	if act_key != "":
		var act := add_action_button(Game.t(act_key), 340)
		act.pressed.connect(check)
	_stage_ui()


## The cabinet's stage on the screen: the front (stages 1–2), the take of F3, the light table (stage 3).
func stage() -> String:
	if mode != "cabinet":
		return ""
	if not Game.state.has(Zone6.STAGE2):
		return "front"
	if not Game.state.inventory.has("IT-FEATHER-3"):
		return "take"
	return "table"


func _stage_ui() -> void:
	if mode == "cabinet":
		var st := stage()
		title_label.text = Game.t("pz.title.PZ-WORK-05-S3" if st == "table" else "pz.title.PZ-WORK-05")
		if _action:
			_action.text = Game.t("pz.work05.clip" if st == "table" else ("ui.take" if st == "take" else "pz.work05.open"))
			_action.visible = not _done and not (st == "table" and str(_v.get("sheets_check", "button")) == "snap_auto")
	elif mode == "tracing" and _action:
		_action.visible = not _done and str(_v.get("check", "button")) != "snap_auto"


func _review() -> void:
	set_answer(Zone6Puzzles.solution(Game.data, pz, level(), Zone4.owned_fn(Game.state)))
	_done = true
	if _action:
		_action.visible = false
	_refresh()


func _refresh() -> void:
	super._refresh()
	_stage_ui()


# ------------------------------------------------------------ check (all modes)

func check() -> void:
	if _done or locked():
		return
	var res: Dictionary
	match mode:
		"catalogue":
			if not Zone6Puzzles.ida01_full(_v, input["table"]):
				return
			res = Zone6Puzzles.ida01_check(_v, input["table"])
		"letters":
			if Zone6Puzzles.ida02_done(_v, input["placed"]):
				finish("pz.solved_generic")
			return
		"cabinet":
			match stage():
				"front":
					if not Game.state.clues.has("CL-CABINET-DRAWER"):
						_say("DLG-WORK-051")
						return
					res = Zone6Puzzles.work05_check(Game.data, level(), input["drawer"], input["rings"])
					if res["ok"]:
						_drawer_open()
						return
				"take":
					take_feather()
					return
				"table":
					if str(_v.get("sheets_check", "button")) == "snap_auto":
						_auto_check()                  # easy: the latch only, no «Скрепить» — nothing to judge
						return
					res = Zone6Puzzles.work05_sheets_check(_v.get("sheets", {}), input["sheets"])
		"tracing":
			if str(input["sheet"]) == "":
				return
			if str(_v.get("check", "button")) == "snap_auto":
				_auto_check()                          # easy: the latch only, no «Сверить» — nothing to judge
				return
			res = Zone6Puzzles.ida03_check(_v, str(input["sheet"]), input["pos"])
		_:
			return
	if res["ok"]:
		finish("pz.solved_generic")
		return
	_wrong(res)


## The easy latch (snap_auto): the tracing clicks into place by itself at the target.
func _auto_check() -> void:
	if _done:
		return
	if mode == "cabinet" and stage() == "table" and str(_v.get("sheets_check", "button")) == "snap_auto":
		if Zone6Puzzles.work05_sheets_check(_v.get("sheets", {}), input["sheets"])["ok"]:
			finish("pz.solved_generic")
	elif mode == "tracing" and str(_v.get("check", "button")) == "snap_auto" and str(input["sheet"]) != "":
		if Zone6Puzzles.ida03_check(_v, str(input["sheet"]), input["pos"])["ok"]:
			finish("pz.solved_generic")


func _wrong(res: Dictionary) -> void:
	fb_params = res.get("params", {})
	wrong(str(res["rule"]))
	match mode:
		"catalogue":
			input["bad_row"] = str(res["params"].get("row", ""))
		"cabinet":
			lock_pause()                               # the mechanism settles back: 3 → 6 → 10 s
		"tracing":
			input["pos"] = Zone6Puzzles._pos(_v.get("start", {}))
	_save_progress()
	_refresh()


## Stages 1–2 done: the drawer slides out (layer cabinet_drawer_open) — the two tracings and the third feather.
func _drawer_open() -> void:
	Game.state.set_flag(Zone6.STAGE2)
	hide_card()
	_say("DLG-WORK-110")
	_save_progress()
	_refresh()
	Game.autosave()


## «Взять»: the third feather with its note (F3, DOC-PATH-003); the tracings go onto the light table.
func take_feather() -> void:
	if stage() != "take":
		return
	var rw: Dictionary = _v.get("reward", {})
	for it in [str(rw.get("feather", "IT-FEATHER-3")), str(rw.get("note", "DOC-PATH-003"))]:
		Game.state.give(it)
	Game.state.note_line("DLG-WORK-111")
	_say("DLG-WORK-112")
	_save_progress()
	_refresh()
	Game.autosave()


## Tests / smoke: the whole input in the form of Zone6Puzzles.solution() (or mistake()).
func set_answer(ans: Variant) -> void:
	match mode:
		"catalogue":
			input["table"] = Dictionary(ans).duplicate(true)
		"letters":
			var avail := Zone6Puzzles.ida02_available(_v, Game.state.has("seen.hs.HS-IDA-SEWING"))
			for p in Dictionary(ans).get("placed", {}):
				if not avail.has(p):
					continue
				var at: Array = ans["placed"][p]
				input["rot"][p] = 0
				_place(str(p), str(at[0]), int(at[1]))
		"cabinet":
			var a: Dictionary = ans
			if stage() == "front":
				input["drawer"] = Array(a.get("drawer", [])).duplicate()
				input["rings"] = Array(a.get("rings", [])).duplicate()
			else:
				input["sheets"] = Dictionary(a.get("sheets", {})).duplicate(true)
		"tracing":
			input["sheet"] = str(ans["sheet"])
			input["pos"] = Dictionary(ans["pos"]).duplicate(true)
	_refresh()


func _on_confidence_reset() -> void:
	var keep: Dictionary = input.duplicate(true)
	input = _fresh()
	if mode == "cabinet":
		input["drawer"] = keep.get("drawer", [])
	_refresh()


# ============================================================ IDA-01 «Рабочий каталог» (6.1)

func _col_text(col: String, val: Variant) -> String:
	match col:
		"year":
			return str(val) if int(val) != 0 else "—"
		"mech":
			return Game.t("mech." + str(val)) if str(val) != "" else "—"
		"drawer":
			var c := Array(val)
			return "%d · %d" % [int(c[0]), int(c[1])] if c.size() == 2 else "—"
	return ""


## Strips used in other rows (each strip goes to one row).
func _used(col: String, except_row: String) -> Array:
	var out: Array = []
	for r in input["table"]:
		if r != except_row and not Zone6Puzzles.ida01_preset(_v).has(r):
			out.append(input["table"][r][col])
	return out


func _side_catalogue() -> void:
	var sel: Array = input.get("sel", [])
	for r in Zone6Puzzles.ida01_rows(_v):
		var row := str(r)
		var preset := Zone6Puzzles.ida01_preset(_v).has(row)
		var items: Array = [_row_label(Game.t("auto." + row), TXT - 2,
			UiKit.MAPLE if str(input.get("bad_row", "")) == row else UiKit.LAMP)]
		for col in ["year", "mech", "drawer"]:
			var c := str(col)
			var on := sel.size() == 2 and str(sel[0]) == row and str(sel[1]) == c
			var b := _btn(_col_text(c, input["table"][row][c]), on, func() -> void:
				if preset:
					return
				input["sel"] = [] if on else [row, c]
				input["bad_row"] = ""
				_save_progress(), 150 if c != "mech" else 210)
			b.disabled = preset
			items.append(b)
		side.add_child(_row(items))
	if sel.size() == 2:
		var row := str(sel[0])
		var col := str(sel[1])
		var used := _used(col, row)
		var cs: Array = []
		for ch in Zone6Puzzles.ida01_chips(_v, col):
			var val: Variant = ch
			if used.has(val) and input["table"][row][col] != val:
				continue
			cs.append(_btn(_col_text(col, val), input["table"][row][col] == val, func() -> void:
				var empty: Variant = 0 if col == "year" else ([] if col == "drawer" else "")
				input["table"][row][col] = empty if input["table"][row][col] == val else val
				input["sel"] = []
				_save_progress(), 150 if col != "mech" else 210))
			if cs.size() == 3:
				side.add_child(_row(cs))
				cs = []
		if not cs.is_empty():
			side.add_child(_row(cs))


## Left: the entries read so far (the cards on the desk, the tag, the notebook — values facts by where), with the
## drawer pictograms drawn as the cabinet front.
func _draw_catalogue() -> void:
	var facts := Zone6.facts_visible(Game.state)
	var y := _lines(Vector2(10, 34), Game.t("pz.ida01.facts") + "   " + Game.t("pz.ida01.facts_count", {"n": facts.size()}), TXT, UiKit.LAMP)
	for f in facts:
		var p := Zone6.fact_params(Game.data, level(), f)
		var icon: Array = []
		if p.has("drawer_icon"):
			icon = Array(Game.data.values("PZ-IDA-01", level()).get("answer", {}).get(str(f.get("row", "")), {}).get("drawer", []))
			p["drawer_icon"] = "▦"
		y = _lines(Vector2(10, y + 4), "— " + Game.t(str(f["id"]), p), TXT - 2, UiKit.IVORY)
		if icon.size() == 2:
			_drawer_grid(Rect2(Vector2(40, y), Vector2(150, 100)), icon)
			y += 110


## The cabinet front 6 × 4 as a pictogram: the drawer [row, place] (1-based) filled.
func _drawer_grid(r: Rect2, at: Array, ci: CanvasItem = null) -> void:
	var c: CanvasItem = ci if ci != null else board
	var grid: Array = Game.data.values("PZ-IDA-01", level()).get("grid", [4, 6])
	var rows := int(grid[0])
	var cols := int(grid[1])
	var w := r.size.x / cols
	var h := r.size.y / rows
	for i in rows:
		for j in cols:
			var cell := Rect2(r.position + Vector2(j * w, i * h), Vector2(w, h)).grow(-2)
			var on := at.size() == 2 and int(at[0]) == i + 1 and int(at[1]) == j + 1
			c.draw_rect(cell, UiKit.LAMP if on else Color(0.3, 0.25, 0.18))
			c.draw_rect(cell, UiKit.INK, false, 1.0)


# ============================================================ IDA-02 «Письма из каталога» (6.2)

func _half() -> int:
	return int(_v.get("pieces", 6)) / 2


func _place(p: String, frame: String, slot: int) -> bool:
	if Zone6Puzzles.ida02_fits(p, frame, slot, int(input["rot"].get(p, 0))):
		input["placed"][p] = [frame, slot]
		input["sel"] = ""
		_save_progress()
		if Zone6Puzzles.ida02_done(_v, input["placed"]):
			check()
		return true
	return false                                    # the magnet does not take it: the piece stays in hand


func _tray() -> Array:
	var avail := Zone6Puzzles.ida02_available(_v, Game.state.has("seen.hs.HS-IDA-SEWING"))
	return avail.filter(func(p: String) -> bool: return not input["placed"].has(p))


func _side_letters() -> void:
	var tray := _tray()
	var cs: Array = []
	for i in tray.size():
		var p := str(tray[i])
		var lbl := "№%d  %d°" % [i + 1, int(input["rot"].get(p, 0))]
		cs.append(_btn(lbl, str(input["sel"]) == p, func() -> void:
			input["sel"] = "" if str(input["sel"]) == p else p, 180))
		if cs.size() == 3:
			side.add_child(_row(cs))
			cs = []
	if not cs.is_empty():
		side.add_child(_row(cs))
	var sel := str(input.get("sel", ""))
	if sel == "":
		return
	if bool(_v.get("rotation", false)):
		side.add_child(_btn("↻ " + Game.t("pz.common.rotate"), false, func() -> void:
			input["rot"][sel] = posmod(int(input["rot"].get(sel, 0)) + 90, 360)
			_save_progress(), 300))
	for fr in ["a", "b"]:
		var frame := str(fr)
		var row: Array = [_row_label(("I" if frame == "a" else "II"))]
		for s in _half():
			var slot := int(s)
			if input["placed"].values().any(func(x: Variant) -> bool: return str(x[0]) == frame and int(x[1]) == slot):
				continue
			row.append(_btn(str(slot + 1), false, func() -> void: _place(sel, frame, slot), 72))
		side.add_child(_row(row))


func _letter_chunks(frame: String) -> Array:
	var txt := Game.t("doc.ida.letter1" if frame == "a" else "doc.ida.letter2")
	var words := txt.replace("\n", " ").split(" ", false)
	var n := _half()
	var out: Array = []
	var per := int(ceil(float(words.size()) / n))
	for i in n:
		out.append(" ".join(words.slice(i * per, mini((i + 1) * per, words.size()))))
	return out


## Left: the two frames (the outline of each sheet, its places top-down) and the tray of pieces as they lie, turned.
func _draw_letters() -> void:
	var n := _half()
	var fw := 300.0
	var sh := 58.0
	var sel := str(input.get("sel", ""))
	for k in 2:
		var frame := "a" if k == 0 else "b"
		var org := Vector2(20 + k * (fw + 30), 30)
		var chunks := _letter_chunks(frame)
		var glow: bool = bool(_v.get("frame_glow", false)) and sel != "" and sel.substr(0, 1) == frame
		board.draw_rect(Rect2(org, Vector2(fw, n * sh)), Color(0.2, 0.18, 0.14))
		board.draw_rect(Rect2(org, Vector2(fw, n * sh)), UiKit.LAMP if glow else UiKit.FOG, false, 3.0 if glow else 1.0)
		for s in n:
			var r := Rect2(org + Vector2(0, s * sh), Vector2(fw, sh)).grow(-3)
			var placed := ""
			for p in input["placed"]:
				if str(input["placed"][p][0]) == frame and int(input["placed"][p][1]) == s:
					placed = str(p)
			if placed != "":
				board.draw_rect(r, PAPER)
				board.draw_multiline_string(_font, r.position + Vector2(6, 18), str(chunks[s]), HORIZONTAL_ALIGNMENT_LEFT,
					r.size.x - 12, TXT - 8, 2, UiKit.INK)
			else:
				_txt(r.position + Vector2(6, 34), str(s + 1), TXT - 4, UiKit.FOG)
	# the tray
	var tray := _tray()
	var y0 := 50.0 + n * sh
	for i in tray.size():
		var p := str(tray[i])
		var c := Vector2(90 + (i % 4) * 150, y0 + 60 + int(i / 4) * 110)
		board.draw_set_transform(c, deg_to_rad(float(input["rot"].get(p, 0))))
		var r := Rect2(Vector2(-65, -38), Vector2(130, 76))
		board.draw_rect(r, PAPER_CHECK if p.begins_with("d") else PAPER)
		if p.begins_with("d"):
			board.draw_string(_font, Vector2(-58, -8), Game.t("doc.ida.draft").get_slice("\n", int(p.substr(1)) % 3),
				HORIZONTAL_ALIGNMENT_LEFT, 116, TXT - 10, Color(0.35, 0.35, 0.4))
		else:
			var chunks := _letter_chunks(p.substr(0, 1))
			board.draw_multiline_string(_font, Vector2(-58, -16), str(chunks[int(p.substr(1))]), HORIZONTAL_ALIGNMENT_LEFT,
				116, TXT - 12, 3, UiKit.INK)
		board.draw_rect(r, UiKit.LAMP if p == str(input.get("sel", "")) else UiKit.INK, false, 3.0 if p == str(input.get("sel", "")) else 1.0)
		board.draw_set_transform(Vector2.ZERO)
		_txt(c + Vector2(-66, -44), "№%d" % (i + 1), TXT - 6, UiKit.LAMP)


# ============================================================ WORK-05 «Шкаф чертежей» (6.3)

func _side_cabinet() -> void:
	match stage():
		"front":
			var grid: Array = Game.data.values("PZ-IDA-01", level()).get("grid", [4, 6])
			var locked_front := not Game.state.clues.has("CL-CABINET-DRAWER")
			var g := GridContainer.new()
			g.columns = int(grid[1])
			g.add_theme_constant_override("h_separation", 4)
			g.add_theme_constant_override("v_separation", 4)
			for i in int(grid[0]):
				for j in int(grid[1]):
					var cell := [i + 1, j + 1]
					var on := Array(input["drawer"]) == cell
					var b := _btn("", on, func() -> void:
						input["drawer"] = [] if on else cell
						_save_progress(), 64)
					b.custom_minimum_size = Vector2(64, 52)
					b.disabled = locked_front
					g.add_child(b)
			side.add_child(g)
			if not locked_front:
				_side_turners("rings")
		"take":
			side.add_child(_btn(Game.t("ui.take"), true, take_feather, 300))
		"table":
			_side_mover("sheets", bool(true))


## Moves of a sheet on the 7 × 7 grid: ← → ↑ ↓, rotate 90°, flip (the light table, the window).
func _side_mover(key: String, can_flip: bool) -> void:
	var mv := func(dx: int, dy: int) -> void:
		var g: Array = _grid()
		var c: Array = input[key]["cell"]
		input[key]["cell"] = [clampi(int(c[0]) + dx, 0, int(g[0]) - 1), clampi(int(c[1]) + dy, 0, int(g[1]) - 1)]
		_save_progress()
		_auto_check.call_deferred()
	side.add_child(_row([_btn("←", false, func() -> void: mv.call(-1, 0), 96), _btn("→", false, func() -> void: mv.call(1, 0), 96),
		_btn("↑", false, func() -> void: mv.call(0, -1), 96), _btn("↓", false, func() -> void: mv.call(0, 1), 96)]))
	var row: Array = [_btn("↻ " + Game.t("pz.common.rotate"), false, func() -> void:
		input[key]["rot"] = posmod(int(input[key]["rot"]) + 90, 360)
		_save_progress()
		_auto_check.call_deferred(), 250)]
	if can_flip:
		row.append(_btn("⇋ " + Game.t("pz.common.flip"), false, func() -> void:
			input[key]["flip"] = not bool(input[key]["flip"])
			_save_progress()
			_auto_check.call_deferred(), 250))
	side.add_child(_row(row))


func _grid() -> Array:
	if mode == "cabinet":
		return _v.get("sheets", {}).get("grid", [7, 7])
	return _v.get("grid", [7, 7])


func _cell_rect(org: Vector2, cs: float, x: int, y: int) -> Rect2:
	return Rect2(org + Vector2(x * cs, y * cs), Vector2(cs, cs))


func _draw_cabinet() -> void:
	match stage():
		"front":
			var grid: Array = Game.data.values("PZ-IDA-01", level()).get("grid", [4, 6])
			_lines(Vector2(10, 34), Game.t("pz.ida01.col.drawer"), TXT, UiKit.LAMP)
			_drawer_grid(Rect2(Vector2(20, 60), Vector2(6 * 70, int(grid[0]) * 60)), Array(input["drawer"]))
			var y := 80.0 + int(grid[0]) * 60
			var rings: Array = input["rings"]
			for i in rings.size():
				var c := Vector2(60 + i * 90, y + 50)
				board.draw_circle(c, 38, BRASS)
				_mark(c, 22, str(rings[i]), UiKit.INK, BRASS)
		"take":
			_drawer_grid(Rect2(Vector2(20, 60), Vector2(6 * 70, 4 * 60)), work05_drawer())
			board.draw_rect(Rect2(Vector2(40, 340), Vector2(380, 120)), Color(0.85, 0.88, 0.9, 0.5))   # the two tracings
			board.draw_rect(Rect2(Vector2(460, 360), Vector2(70, 18)), BRASS)                        # the third feather
		"table":
			_draw_tracings()


func work05_drawer() -> Array:
	return Zone6Puzzles.work05_drawer(Game.data, level())


## Half of a mark in a cell: the cut on side `half` (E / S / W / N) — the half on the opposite side is drawn.
func _half_mark(r: Rect2, mark: String, half: Vector2i, col: Color) -> void:
	var c := r.get_center()
	var rad := r.size.x * 0.36
	var away := Vector2(-half.x, -half.y)             # the drawn half lies away from the cut
	var pts := PackedVector2Array()
	var a0 := away.angle() - PI * 0.5
	if mark == "pendulum_square":
		var perp := Vector2(-away.y, away.x)
		pts = PackedVector2Array([c + perp * rad, c + perp * rad + away * rad, c - perp * rad + away * rad, c - perp * rad])
	else:
		pts.append(c)
		for k in 13:
			pts.append(c + Vector2.from_angle(a0 + PI * k / 12.0) * rad)
	board.draw_colored_polygon(pts, Color(col, 0.75))
	if mark == "owl_circle":
		_txt(c + away * rad * 0.4 + Vector2(-6, 6), "◔", TXT - 6, UiKit.INK)
	elif mark == "wheel":
		board.draw_line(c, c + away * rad, UiKit.INK, 2.0)


func _draw_tracings() -> void:
	var sh: Dictionary = _v.get("sheets", {})
	var g := _grid()
	var cs := minf((board.size.x - 40) / int(g[0]), (board.size.y - 40) / int(g[1]))
	var org := Vector2(20, 20)
	for x in int(g[0]):
		for y in int(g[1]):
			board.draw_rect(_cell_rect(org, cs, x, y), Color(0.95, 0.95, 0.85, 0.15))
			board.draw_rect(_cell_rect(org, cs, x, y), Color(1, 1, 1, 0.2), false, 1.0)
	for p in sh.get("a", []):
		_half_mark(_cell_rect(org, cs, int(p["at"][0]), int(p["at"][1])), str(p["mark"]), HALF_VEC[str(p["half"])], TRACE_A)
	var pos: Dictionary = input["sheets"]
	for p in sh.get("b", []):
		var at := Zone6Puzzles.transform(p["at"], int(pos["rot"]), bool(pos["flip"]))
		var hv: Vector2i = HALF_VEC[str(p["half"])]
		var t := Zone6Puzzles.transform([hv.x, hv.y], int(pos["rot"]), bool(pos["flip"]))
		var cx := at.x + int(pos["cell"][0])
		var cy := at.y + int(pos["cell"][1])
		if cx >= -1 and cy >= -1 and cx <= int(g[0]) and cy <= int(g[1]):
			_half_mark(_cell_rect(org, cs, cx, cy), str(p["mark"]), t, TRACE_B)
	board.draw_rect(_cell_rect(org, cs, int(pos["cell"][0]), int(pos["cell"][1])), TRACE_B, false, 3.0)


const HALF_VEC := Zone6Puzzles.HALF_VEC


# ============================================================ IDA-03 «Калька на окне» (6.4)

func _side_tracing() -> void:
	var sheets: Array = _v.get("sheets", [])
	if sheets.size() > 1:
		var cs: Array = []
		for i in sheets.size():
			var s := str(sheets[i])
			cs.append(_btn("№%d" % (i + 1), str(input["sheet"]) == s, func() -> void:
				input["sheet"] = s
				_save_progress(), 120))
		side.add_child(_row(cs))
	if str(input["sheet"]) != "":
		_side_mover("pos", true)


func _feature(r: Rect2, f: String, col: Color, w: float = 3.0) -> void:
	var c := r.get_center()
	var rad := r.size.x * 0.4
	match f:
		"wheel_big":
			board.draw_arc(c, rad, 0, TAU, 32, col, w)
			for k in 6:
				board.draw_line(c, c + Vector2.from_angle(TAU * k / 6.0) * rad, col, 1.0)
		"wheel_small":
			board.draw_arc(c, rad * 0.55, 0, TAU, 24, col, w)
		"lever":
			board.draw_line(c - Vector2(rad, -rad), c + Vector2(rad, -rad), col, w)
		"wing":
			board.draw_arc(c, rad, PI, TAU, 16, col, w)
		"pendulum_square", "owl_circle":
			_mark_on(board, c, rad * 0.6, f, col, Color(0, 0, 0, 0))


## Left: Ida's sheet on the window (its lines), the fragment over it (its lines and marks where it lies now).
func _draw_tracing() -> void:
	var g := _grid()
	var cs := minf((board.size.x - 40) / int(g[0]), (board.size.y - 40) / int(g[1]))
	var org := Vector2(20, 20)
	for x in int(g[0]):
		for y in int(g[1]):
			board.draw_rect(_cell_rect(org, cs, x, y), Color(0.95, 0.93, 0.8, 0.22))
			board.draw_rect(_cell_rect(org, cs, x, y), Color(1, 1, 1, 0.15), false, 1.0)
	var sheet := str(input["sheet"])
	if sheet == "":
		return
	for p in _v.get("sheets_markup", {}).get(sheet, []):
		_feature(_cell_rect(org, cs, int(p["at"][0]), int(p["at"][1])), str(p["f"]), UiKit.INK, 4.0)
	var pos: Dictionary = input["pos"]
	for p in _v.get("fragment", []):
		var at := Zone6Puzzles.transform(p["at"], int(pos["rot"]), bool(pos["flip"]))
		var cx := at.x + int(pos["cell"][0])
		var cy := at.y + int(pos["cell"][1])
		_feature(_cell_rect(org, cs, cx, cy), str(p["f"]), TRACE_B, 2.0)
	board.draw_rect(_cell_rect(org, cs, int(pos["cell"][0]), int(pos["cell"][1])), TRACE_B, false, 3.0)
