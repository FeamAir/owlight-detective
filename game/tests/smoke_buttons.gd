extends SceneTree
## Decision 92: every visible button on every puzzle screen of every zone is at least 96 × 96 px (48 dp), lies inside
## the screen (in a scroll column: whole across it), and no button lies over another. Opens each puzzle node that has
## a screen (game_data progression), on every level, from a fresh game, at 1600 × 720 — the screen as it first comes
## up, plus the inner stages listed in STAGES. Scroll columns whose content is taller than the column are listed (a
## note, not a failure: decision 92 says «без прокрутки, где можно»).
## Run: godot --headless --path game -s res://tests/smoke_buttons.gd [-- --levels=normal --only=PZ-A,PZ-B]
## Shots: xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 1600x720 -s res://tests/smoke_buttons.gd -- --shots=/abs/dir
## (no class names of the game here: this script compiles before the Game autoload exists)

const MIN := 95.5                 # 96 px, float layout tolerance

## Inner stages of screens that change in place: input keys set, then the screen refreshed.
const STAGES := {
	"PZ-LIB-04": [{"case": "first", "shelf": 0}, {"case": "first", "shelf": 1}],
	# the weather log on its sheet (decision 92); then an entry of the 12th picked and the sheet closed: its day on the tape
	"PZ-GATE-02": [{"call": "open_journal"}, {"toggle": "j12_rain", "call": "_close_journal"}],
}
## Clara's line strip over a puzzle screen: its top while a line plays (explore_screen: -24 - BIG_TAP - 8, ≤ 64 tall).
const STRIP_TOP_FROM_BOTTOM := 24.0 + 112.0 + 8.0 + 64.0

var main: Node
var _g: Node
var _fail: Array = []
var shots_dir := ""
var levels: Array = ["easy", "normal", "hard"]
var only: Array = []
var _opened := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--levels="):
			levels = Array(a.substr(9).split(",", false))
		elif a.begins_with("--only="):
			only = Array(a.substr(7).split(",", false))
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _expect(cond: bool, msg: String) -> void:
	if not cond:
		_fail.append(msg)
		printerr("SMOKE FAIL: %s" % msg)


func _screens() -> Array:
	var out: Array = []
	for n in _g.data.raw.get("progression", {}).get("nodes", []):
		if str(n.get("screen", "")) != "" and (only.is_empty() or str(n["id"]) in only):
			out.append(str(n["id"]))
	return out


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(1600, 720)
		await process_frame
	_g = root.get_node_or_null("Game")
	if _g == null:
		printerr("SMOKE FAIL: autoload Game")
		quit(1)
		return
	_g.settings["lang"] = "ru"
	_g.settings["text_speed"] = "instant"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	var ids := _screens()
	for lvl in levels:
		_g.delete_save()
		_g.new_game_at(str(lvl), {"id": "after_intro"})
		var ex: Node = main._explore(false)
		await _frames(5)
		for pz in ids:
			await _check(ex, str(lvl), pz)
	_g.delete_save()
	_expect(_opened >= ids.size() * levels.size() * 0.9, "screens opened: %d of %d" % [_opened, ids.size() * levels.size()])
	print("SMOKE BUTTONS: %s (%d screens, %d problems)" % ["OK" if _fail.is_empty() else "FAILED", _opened, _fail.size()])
	quit(0 if _fail.is_empty() else 1)


func _close_all(ex: Node) -> void:
	for c in ex._overlays.get_children():
		if c.has_method("close") and not c.is_queued_for_deletion():
			c.close()
	await _frames(2)


func _check(ex: Node, lvl: String, pz: String) -> void:
	await _close_all(ex)
	ex.open_puzzle(pz)
	await _frames(4)
	var scr: Node = null
	for c in ex._overlays.get_children():
		if "pz" in c and c.has_method("lock_pause") and not c.is_queued_for_deletion():
			scr = c
	if scr == null:
		print("note: %s %s — no puzzle screen came up from a fresh game" % [lvl, pz])
		return
	_opened += 1
	await _measure(scr, lvl, pz, "")
	var st: Array = STAGES.get(pz, [])
	for i in st.size():
		for k in st[i]:
			var v: Variant = st[i][k]
			if k == "call":
				scr.call(str(v))
				continue
			if k == "toggle":
				scr.toggle(str(v))
				continue
			if str(v) == "first" and scr.has_method("lib_cases"):
				v = int(scr.lib_cases()[0])
			scr.input[k] = v
		if not st[i].has("call"):
			scr._refresh()
		await _frames(4)
		_check_sheet(scr, "%s %s_s%d" % [lvl, pz, i + 1])
		await _measure(scr, lvl, pz, "_s%d" % (i + 1))


func _measure(scr: Node, lvl: String, pz: String, tag: String) -> void:
	var where := "%s %s%s" % [lvl, pz, tag]
	var vr := Rect2(Vector2.ZERO, Vector2(root.size))
	var seen: Array = []
	var top: Node = scr
	if "_sheet" in scr and scr._sheet != null:
		top = scr._sheet                       # a sheet over the screen: only its buttons can be touched
	for b in top.find_children("*", "BaseButton", true, false):
		var c := b as Control
		if not c.is_visible_in_tree():
			continue
		var name := (b as Button).text.left(40) if b is Button else str(b.name)
		_expect(c.size.x >= MIN and c.size.y >= MIN,
			"%s: «%s» is %d × %d (< 96 × 96, decision 92)" % [where, name, c.size.x, c.size.y])
		var gr := c.get_global_rect()
		var clip := _clip_rect(c, scr)
		if clip.has_area():
			# in a scroll column: across it must be whole (the column scrolls only up and down)
			_expect(gr.position.x >= clip.position.x - 1.0 and gr.end.x <= clip.end.x + 1.0,
				"%s: «%s» cut at the side of its column %s in %s" % [where, name, gr, clip])
			gr = gr.intersection(clip)          # only the part the column shows can cover anything
			if not gr.has_area():
				continue
		else:
			_expect(vr.grow(1.0).encloses(gr), "%s: «%s» outside the screen %s" % [where, name, gr])
		for o in seen:
			var og: Rect2 = o[1]
			if gr.grow(-1.0).intersects(og.grow(-1.0)) and not (o[0] as Node).is_ancestor_of(c) and not c.is_ancestor_of(o[0]):
				_expect(false, "%s: «%s» lies over «%s»" % [where, name, o[2]])
		seen.append([c, gr, name])
	for sc in scr.find_children("*", "ScrollContainer", true, false):
		var s := sc as ScrollContainer
		if s.is_visible_in_tree() and s.get_child_count() > 0 and s.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			var ch := (s.get_child(0) as Control).get_combined_minimum_size().y
			if ch > s.size.y + 1.0:
				print("note: %s — the column scrolls (%d > %d)" % [where, ch, s.size.y])
	if shots_dir != "" and DisplayServer.get_name() != "headless":   # headless never draws a frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/btn_%s_%s%s.png" % [shots_dir, lvl, pz, tag])


## A sheet over the screen (GATE-02's weather log): every entry whole — its text not taller than its button — no
## scroll, and the sheet ends above Clara's line strip.
func _check_sheet(scr: Node, where: String) -> void:
	var sh: Control = scr.find_child("JournalSheet", true, false)
	if sh == null:
		return
	_expect(sh.find_children("*", "ScrollContainer", true, false).is_empty(), "%s: the sheet scrolls" % where)
	_expect(sh.get_global_rect().end.y <= root.size.y - STRIP_TOP_FROM_BOTTOM + 1.0,
		"%s: the sheet %s runs under the line strip (from y %d)" % [where, sh.get_global_rect(), root.size.y - STRIP_TOP_FROM_BOTTOM])
	var n := 0
	for b in sh.find_children("*", "Button", true, false):
		var c := b as Button
		if c.autowrap_mode != TextServer.AUTOWRAP_OFF:
			n += 1
			var f := c.get_theme_font("font")
			var fs := c.get_theme_font_size("font_size")
			var sb := c.get_theme_stylebox("normal")
			var w := c.size.x - (sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT) if sb else 0.0)
			var th := f.get_multiline_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y
			_expect(th <= c.size.y + 1.0, "%s: «%s» cut — text %d > %d" % [where, c.text.left(40), th, c.size.y])
	_expect(n > 0, "%s: the sheet shows its entries" % where)


## The rect of the nearest scroll column around c (placed by the scroll, it may lie below the visible part); none — empty.
func _clip_rect(c: Control, top: Node) -> Rect2:
	var p := c.get_parent()
	while p != null and p != top:
		if p is ScrollContainer:
			return (p as Control).get_global_rect()
		p = p.get_parent()
	return Rect2()
