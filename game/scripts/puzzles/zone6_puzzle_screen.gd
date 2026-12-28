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
	begin_review()                                 # before set_answer: the letters' last magnet calls check()
	set_answer(Zone6Puzzles.solution(Game.data, pz, level(), Zone4.owned_fn(Game.state)))
	_refresh()


func _refresh() -> void:
	super._refresh()
	if mode == "catalogue":
		_build_table()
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
			return Zone6.num(val) if int(val) != 0 else "—"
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


## QA r1 Б-1, Б-2, М-2, М-3: the table is on the left (the board) with its column heads, every column of fixed width
## (a long mechanism is cut with «…», never pushes the drawer off the screen), the row names wrap instead of being cut
## to «The»; on the right (scrolled) — the strips of the chosen cell, Clara's line, then the entries read so far with
## the drawer pictograms large enough to read (М-4).
const CAT_W := {"automaton": 216.0, "year": 168.0, "mech": 360.0, "drawer": 168.0}
const CAT_ROW := 84.0
const CAT_HEAD := 28.0
const CAT_GAP := 4
const DRAWER_CELL := 44.0            # ≥ 4 mm on a 6.5″ phone (2340 × 1080: 1 logical px ≈ 1.46 px, 62 px ≈ 4 mm)
var table: GridContainer = null      # tests: the real layout (every cell inside the screen, the row names whole)


func _build_table() -> void:
	if table != null:
		board.remove_child(table)
		table.queue_free()
	table = GridContainer.new()
	table.columns = 4
	table.add_theme_constant_override("h_separation", CAT_GAP)
	table.add_theme_constant_override("v_separation", CAT_GAP)
	board.add_child(table)
	for k in ["automaton", "year", "mech", "drawer"]:
		var h := UiKit.label(Game.t("pz.ida01.col." + str(k)), TXT - 8, UiKit.FOG)
		h.custom_minimum_size = Vector2(float(CAT_W[k]), CAT_HEAD)
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if k == "automaton" else HORIZONTAL_ALIGNMENT_CENTER
		h.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		table.add_child(h)
	var sel: Array = input.get("sel", [])
	for r in Zone6Puzzles.ida01_rows(_v):
		var row := str(r)
		var preset := Zone6Puzzles.ida01_preset(_v).has(row)
		var l := UiKit.label(Game.t("pz.ida01.row." + row), TXT - 6,
			UiKit.MAPLE if str(input.get("bad_row", "")) == row else UiKit.LAMP)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(float(CAT_W["automaton"]), CAT_ROW)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.name = "row_" + row
		table.add_child(l)
		for col in ["year", "mech", "drawer"]:
			var c := str(col)
			var on := sel.size() == 2 and str(sel[0]) == row and str(sel[1]) == c
			var b := _btn(_col_text(c, input["table"][row][c]), on, func() -> void:
				if preset:
					return
				input["sel"] = [] if on else [row, c]
				input["bad_row"] = ""
				_save_progress())
			b.custom_minimum_size = Vector2(float(CAT_W[c]), CAT_ROW)
			b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			b.clip_text = true
			b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			b.disabled = preset
			b.name = "%s_%s" % [row, c]
			table.add_child(b)
	_fit_table()


## Decision 92: rows of 96 px — the hard table (5 rows) is taller than the board. Then it starts higher, in the title
## band, and the title moves right, over the side column (the line strip under the table stays free).
func _fit_table() -> void:
	var room := get_viewport_rect().size.y - board.offset_top + board.offset_bottom   # not board.size: not laid out yet
	var over := table.get_combined_minimum_size().y - room
	table.position.y = -minf(maxf(over, 0.0), board.offset_top - 24.0)
	if over > 0.0:
		title_label.anchor_left = 0.62; title_label.offset_left = 0
		title_label.anchor_right = 1.0; title_label.offset_right = -24


func _side_catalogue() -> void:
	var sel: Array = input.get("sel", [])
	if sel.size() == 2:
		var row := str(sel[0])
		var col := str(sel[1])
		side.add_child(_row_label("%s · %s" % [Game.t("pz.ida01.row." + row), Game.t("pz.ida01.col." + col)], TXT - 4))
		var used := _used(col, row)
		var cs: Array = []
		var per := 3 if col != "mech" else 2
		for ch in Zone6Puzzles.ida01_chips(_v, col):
			var val: Variant = ch
			if used.has(val) and input["table"][row][col] != val:
				continue
			var b := _btn(_col_text(col, val), input["table"][row][col] == val, func() -> void:
				var empty: Variant = 0 if col == "year" else ([] if col == "drawer" else "")
				input["table"][row][col] = empty if input["table"][row][col] == val else val
				input["sel"] = []
				_save_progress(), 150 if col != "mech" else 240)
			b.clip_text = true
			b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			cs.append(b)
			if cs.size() == per:
				side.add_child(_row(cs))
				cs = []
		if not cs.is_empty():
			side.add_child(_row(cs))
	side.add_child(info_label)
	var facts := Zone6.facts_visible(Game.state)
	side.add_child(_row_label(Game.t("pz.ida01.facts") + " · " + Game.t("pz.ida01.facts_count", {"n": facts.size()}), TXT - 4))
	for f in facts:
		var p := Zone6.fact_params(Game.data, level(), f)
		var icon: Array = []
		if p.has("drawer_icon"):
			icon = Array(Game.data.values("PZ-IDA-01", level()).get("answer", {}).get(str(f.get("row", "")), {}).get("drawer", []))
			p["drawer_icon"] = "▦"
		var l := UiKit.label("— " + Game.t(str(f["id"]), p).strip_edges(), TXT - 4, UiKit.IVORY)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		side.add_child(l)
		if icon.size() == 2:
			var grid: Array = Game.data.values("PZ-IDA-01", level()).get("grid", [4, 6])
			var pic := Control.new()
			pic.custom_minimum_size = Vector2(int(grid[1]), int(grid[0])) * DRAWER_CELL + Vector2(24, 8)
			pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pic.name = "drawer_icon_" + str(f.get("row", ""))
			pic.draw.connect(func() -> void:
				_drawer_grid(Rect2(Vector2(24, 4), Vector2(int(grid[1]), int(grid[0])) * DRAWER_CELL), icon, pic))
			side.add_child(pic)


## The board of IDA-01 is the table (Controls, _build_table); behind it — the sheet of the notebook.
func _draw_catalogue() -> void:
	if table != null:
		board.draw_rect(Rect2(table.position + Vector2(-8, -4), table.get_combined_minimum_size() + Vector2(16, 8)), Color(0.12, 0.1, 0.08, 0.85))


## The cabinet front 6 × 4 as a pictogram: the drawer [row, place] (1-based) filled.
func _drawer_grid(r: Rect2, at: Array, ci: CanvasItem = null) -> void:
	var c: CanvasItem = ci if ci != null else board
	var grid: Array = Game.data.values("PZ-IDA-01", level()).get("grid", [4, 6])
	var rows := int(grid[0])
	var cols := int(grid[1])
	var w := r.size.x / cols
	var h := r.size.y / rows
	c.draw_rect(r.grow(3), UiKit.INK)
	for i in rows:
		for j in cols:
			var cell := Rect2(r.position + Vector2(j * w, i * h), Vector2(w, h)).grow(-3)
			var on := at.size() == 2 and int(at[0]) == i + 1 and int(at[1]) == j + 1
			c.draw_rect(cell, UiKit.LAMP if on else Color(0.42, 0.34, 0.24))
			if on:
				c.draw_rect(cell, UiKit.MAPLE, false, 4.0)


# ============================================================ IDA-02 «Письма из каталога» (6.2)

func _half() -> int:
	return int(_v.get("pieces", 6)) / 2


func _place(p: String, frame: String, slot: int) -> bool:
	if Zone6Puzzles.ida02_fits(p, frame, slot, int(input["rot"].get(p, 0)), input["placed"]):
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


## QA r1 М-6: the pieces lie in the right column (scrolled, two in a row, each in a square of its own — never over one
## another or under «Назад»), large enough to read; a tap on a piece takes it in hand. With a piece in hand: turn it,
## then lay it into a place of frame I or II (the magnet decides).
const PIECE := Vector2(240, 150)
const PIECE_BOX := 252.0
var tray_pieces: Array = []          # tests: the piece Controls of the right column


func _side_letters() -> void:
	var sel := str(input.get("sel", ""))
	if sel != "":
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
	side.add_child(info_label)
	tray_pieces = []
	var tray := _tray()
	var cs: Array = []
	for i in tray.size():
		var p := str(tray[i])
		var n := i + 1
		var c := Control.new()
		c.custom_minimum_size = Vector2(PIECE_BOX, PIECE_BOX)
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		c.name = "piece_" + p
		c.draw.connect(func() -> void:
			var ctr := Vector2(PIECE_BOX, PIECE_BOX) / 2.0
			_draw_piece(c, ctr, p)
			c.draw_string(_font, Vector2(4, 26), "№%d" % n, HORIZONTAL_ALIGNMENT_LEFT, -1, TXT - 6, UiKit.LAMP))
		c.gui_input.connect(func(ev: InputEvent) -> void:
			var tap: bool = (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) \
				or (ev is InputEventScreenTouch and ev.pressed)
			if not tap or locked() or _done:
				return
			input["sel"] = "" if str(input["sel"]) == p else p
			_refresh())
		cs.append(c)
		tray_pieces.append(c)
		if cs.size() == 2:
			side.add_child(_row(cs))
			cs = []
	if not cs.is_empty():
		side.add_child(_row(cs))


## A piece as it lies (turned): the paper of a letter (ruled cream) or of Ida's draft (squared), its words.
func _draw_piece(ci: CanvasItem, c: Vector2, p: String) -> void:
	ci.draw_set_transform(c, deg_to_rad(float(input["rot"].get(p, 0))))
	var r := Rect2(-PIECE / 2.0, PIECE)
	ci.draw_rect(r, PAPER_CHECK if p.begins_with("d") else PAPER)
	if p.begins_with("d"):
		ci.draw_string(_font, r.position + Vector2(8, 34), Game.t("doc.ida.draft").get_slice("\n", int(p.substr(1)) % 3),
			HORIZONTAL_ALIGNMENT_LEFT, PIECE.x - 16, TXT - 6, Color(0.35, 0.35, 0.4))
	else:
		var chunks := _letter_chunks(p.substr(0, 1))
		ci.draw_multiline_string(_font, r.position + Vector2(8, 28), str(chunks[int(p.substr(1))]), HORIZONTAL_ALIGNMENT_LEFT,
			PIECE.x - 16, TXT - 10, 4, UiKit.INK)       # 4 lines of 22 px fit the 150 px paper
	var on := p == str(input.get("sel", ""))
	ci.draw_rect(r, UiKit.LAMP if on else UiKit.INK, false, 4.0 if on else 1.0)
	ci.draw_set_transform(Vector2.ZERO)


func _letter_chunks(frame: String) -> Array:
	var txt := Game.t("doc.ida.letter1" if frame == "a" else "doc.ida.letter2")
	var words := txt.replace("\n", " ").split(" ", false)
	var n := _half()
	var out: Array = []
	var per := int(ceil(float(words.size()) / n))
	for i in n:
		out.append(" ".join(words.slice(i * per, mini((i + 1) * per, words.size()))))
	return out


## Left: the two frames side by side (I and II, the outline of each sheet, its places top-down) over the whole board.
func _draw_letters() -> void:
	var n := _half()
	var fw := minf((board.size.x - 40.0) / 2.0, 440.0)
	var top := 40.0
	var sh := minf((board.size.y - top - 6.0) / n, 96.0)
	var sel := str(input.get("sel", ""))
	for k in 2:
		var frame := "a" if k == 0 else "b"
		var org := Vector2(k * (fw + 30), top)
		var letter := Zone6Puzzles.ida02_letter_of(input["placed"], frame)
		var chunks := _letter_chunks(letter) if letter != "" else []
		var glow: bool = bool(_v.get("frame_glow", false)) and sel != "" and not sel.begins_with("d") \
			and Zone6Puzzles.ida02_fits(sel, frame, int(sel.substr(1)), 0, input["placed"])
		_txt(org + Vector2(0, -8), "I" if frame == "a" else "II", TXT, UiKit.LAMP)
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
				board.draw_multiline_string(_font, r.position + Vector2(8, 26), str(chunks[s]), HORIZONTAL_ALIGNMENT_LEFT,
					r.size.x - 16, TXT - 8, int(maxf(1.0, floorf((sh - 10.0) / 28.0))), UiKit.INK)
			else:
				_txt(r.position + Vector2(8, minf(sh * 0.6, 40.0)), str(s + 1), TXT - 4, UiKit.FOG)


# ============================================================ WORK-05 «Шкаф чертежей» (6.3)

const FRONT_ORG := Vector2(20, 44)     # WORK-05: the cabinet front on the board, its drawers as taps
const FRONT_CELL := 100.0
var _front_grid: GridContainer = null


func _side_cabinet() -> void:
	match stage():
		"front":
			var grid: Array = Game.data.values("PZ-IDA-01", level()).get("grid", [4, 6])
			var locked_front := not Game.state.clues.has("CL-CABINET-DRAWER")
			# EN pass r1: six drawers of 96 px do not fit the side column — the taps lie on the cabinet front itself
			# (the board), one per drawer of the drawing under them
			if _front_grid != null:
				_front_grid.queue_free()
			var g := GridContainer.new()
			g.name = "CabinetFront"
			g.columns = int(grid[1])
			g.add_theme_constant_override("h_separation", int(FRONT_CELL - UiKit.TAP))
			g.add_theme_constant_override("v_separation", int(FRONT_CELL - UiKit.TAP))
			g.position = FRONT_ORG
			for i in int(grid[0]):
				for j in int(grid[1]):
					var cell := [i + 1, j + 1]
					var on := Array(input["drawer"]) == cell
					var b := _btn("", on, func() -> void:
						input["drawer"] = [] if on else cell
						_save_progress(), UiKit.TAP)
					b.custom_minimum_size = Vector2(UiKit.TAP, UiKit.TAP)
					b.disabled = locked_front
					for sty in ["normal", "hover", "pressed", "disabled"]:
						var sb := StyleBoxFlat.new()
						sb.bg_color = Color(0, 0, 0, 0)
						sb.border_color = Color(UiKit.LAMP, 0.9 if on else (0.0 if sty == "disabled" else 0.35))
						sb.set_border_width_all(4 if on else 2)
						b.add_theme_stylebox_override(sty, sb)
					g.add_child(b)
			board.add_child(g)
			_front_grid = g
			if not locked_front:
				_side_turners("rings")
		"take":
			pass                                       # «Взять» is the action button (QA r1 Н-1: not twice)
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
			_lines(Vector2(10, 30), Game.t("pz.ida01.col.drawer"), TXT, UiKit.LAMP)
			_drawer_grid(Rect2(FRONT_ORG, Vector2(int(grid[1]), int(grid[0])) * FRONT_CELL - Vector2(FRONT_CELL - UiKit.TAP, FRONT_CELL - UiKit.TAP)),
				Array(input["drawer"]))
			var rings: Array = input["rings"]
			for i in rings.size():                     # the rings beside the front (under it there is no room left)
				var c := Vector2(FRONT_ORG.x + int(grid[1]) * FRONT_CELL + 60, FRONT_ORG.y + 46 + i * 96)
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


func _feature(r: Rect2, f: String, col: Color, w: float = 4.0) -> void:
	TracingDraw.feature(board, r, f, col, w)


## Left: Ida's sheet on the window — paper with its lines in ink — and the fragment over it (its lines and marks where
## it lies now, only inside the window's grid). No sheet in hand yet (normal / hard): all of them side by side, numbered
## as the buttons (QA r1 М-8: the sheets are seen before a choice; thick lines, marks of a cell's size).
func _draw_tracing() -> void:
	var g := _grid()
	var sheet := str(input["sheet"])
	var sheets: Array = _v.get("sheets", [])
	var markup: Dictionary = _v.get("sheets_markup", {})
	if sheet == "":
		var n := maxi(sheets.size(), 1)
		var side_px := minf((board.size.x - 20.0 * (n + 1)) / n, board.size.y - 70.0)
		for i in sheets.size():
			var r := Rect2(Vector2(20 + i * (side_px + 20), 50), Vector2(side_px, side_px))
			_txt(r.position + Vector2(0, -12), "№%d" % (i + 1), TXT, UiKit.LAMP)
			TracingDraw.sheet(board, r, markup.get(str(sheets[i]), []), g, UiKit.INK, TracingDraw.PAPER, 3.0)
		return
	var cs := minf((board.size.x - 40) / int(g[0]), (board.size.y - 40) / int(g[1]))
	var org := Vector2(20, 20)
	var paper := Rect2(org, Vector2(int(g[0]), int(g[1])) * cs)
	TracingDraw.sheet(board, paper, markup.get(sheet, []), g, UiKit.INK, TracingDraw.PAPER, 5.0)
	for x in int(g[0]):
		for y in int(g[1]):
			board.draw_rect(_cell_rect(org, cs, x, y), Color(0.3, 0.28, 0.22, 0.25), false, 1.0)
	if sheets.size() > 1:
		_txt(org + Vector2(paper.size.x + 16, 34), "№%d" % (sheets.find(sheet) + 1), TXT, UiKit.LAMP)
	var pos: Dictionary = input["pos"]
	for p in _v.get("fragment", []):
		var at := Zone6Puzzles.transform(p["at"], int(pos["rot"]), bool(pos["flip"]))
		var cx := at.x + int(pos["cell"][0])
		var cy := at.y + int(pos["cell"][1])
		if cx < 0 or cy < 0 or cx >= int(g[0]) or cy >= int(g[1]):
			continue                               # off the window: not drawn over the title (QA r1 М-8)
		_feature(_cell_rect(org, cs, cx, cy), str(p["f"]), TRACE_B, 4.0)
	board.draw_rect(_cell_rect(org, cs, int(pos["cell"][0]), int(pos["cell"][1])), TRACE_B, false, 4.0)


func _clear_side() -> void:
	super._clear_side()
	if _front_grid != null:          # WORK-05's drawer taps on the board go with the side they belong to
		_front_grid.queue_free()
		_front_grid = null
