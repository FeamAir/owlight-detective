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
var langs: Array = ["ru", "en"]
var _lang := "ru"
var _cyr := RegEx.create_from_string("[А-Яа-яЁё]")
var only: Array = []
var _opened := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--langs="):
			langs = Array(a.substr(8).split(",", false))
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
	for lg in langs:
		_lang = str(lg)
		_g.settings["lang"] = _lang
		for lvl in levels:
			_g.delete_save()
			_g.new_game_at(str(lvl), {"id": "after_intro"})
			var ex: Node = main._explore(false)
			await _frames(5)
			for pz in ids:
				await _check(ex, str(lvl), pz)
			await _close_all(ex)           # the last screen must not live on into the next level
			if _lang == str(langs[0]):
				for pz in ids:
					await _check_solved(ex, str(lvl), pz)
				await _close_all(ex)
	_g.delete_save()
	_g.settings["lang"] = "ru"
	var want := ids.size() * levels.size() * langs.size()
	_expect(_opened >= want * 0.9, "screens opened: %d of %d" % [_opened, want])
	_expect(_reviewed >= ids.size() * levels.size() * 0.9, "solved screens reopened: %d of %d" % [_reviewed, ids.size() * levels.size()])
	print("SMOKE BUTTONS: %s (%d screens, %d problems)" % ["OK" if _fail.is_empty() else "FAILED", _opened, _fail.size()])
	quit(0 if _fail.is_empty() else 1)


var _reviewed := 0


## QA full-run r2 С-6 (every puzzle with a reward, every zone): a solved puzzle opened again comes up as a review —
## its own solved board (zones 5–13) or «Решено» behind a shield that takes every touch (zones 1–4) — and nothing on
## it gives anything again: every button of a self-reviewing screen pressed, the bag, the cards, the documents, the
## snapshots, the codes and the gates stay as they were.
func _check_solved(ex: Node, lvl: String, pz: String) -> void:
	await _close_all(ex)
	var st: Object = _g.state
	var had := bool(st.is_solved(pz))
	st.set_flag("solved." + pz)
	var before := _owned(st)
	ex.open_puzzle(pz)
	await _frames(4)
	var scr: Node = null
	for c in ex._overlays.get_children():
		if "pz" in c and c.has_method("lock_pause") and not c.is_queued_for_deletion():
			scr = c
	if scr != null:
		_reviewed += 1
		var where := "%s %s (solved, opened again)" % [lvl, pz]
		_expect(bool(scr.reviewing), "%s: comes up as a review" % where)
		_expect(scr._action == null or not scr._action.visible, "%s: no check button" % where)
		var shield: Node = scr.get_node_or_null("ReviewShield")
		if shield != null:
			_expect(scr.card_visible() and shield.get_index() < scr._card.get_index(), "%s: «Решено» over the shield" % where)
			_expect((shield as Control).get_global_rect().encloses(Rect2(Vector2.ZERO, Vector2(root.size))), "%s: the shield covers the screen" % where)
		else:
			for b in scr.find_children("*", "BaseButton", true, false):
				if is_instance_valid(b) and (b as Control).is_visible_in_tree() and b != scr._back and not (b as BaseButton).disabled:
					(b as BaseButton).pressed.emit()
					await _frames(1)
		await _frames(3)
		_expect(_owned(st) == before, "%s: nothing given again (%s → %s)" % [where, before, _owned(st)])
	await _close_all(ex)
	if not had:
		st.flags.erase("solved." + pz)


func _owned(st: Object) -> Dictionary:
	var gates: Array = []
	for f in st.flags.keys():
		if str(f).begins_with("gate.") or str(f).begins_with("taken."):
			gates.append(str(f))
	gates.sort()
	return {"bag": Array(st.inventory).duplicate(), "clues": Array(st.clues).duplicate(), "docs": Array(st.documents).duplicate(),
		"snaps": Array(st.snapshots).duplicate(), "codes": Array(st.codes).duplicate(), "flags": gates}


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
	var where := "%s %s %s%s" % [_lang, lvl, pz, tag]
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
	_texts(top, where, vr)
	for sc in scr.find_children("*", "ScrollContainer", true, false):
		var s := sc as ScrollContainer
		if s.is_visible_in_tree() and s.get_child_count() > 0 and s.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			var ch := (s.get_child(0) as Control).get_combined_minimum_size().y
			if ch > s.size.y + 1.0:
				print("note: %s — the column scrolls (%d > %d)" % [where, ch, s.size.y])
	if shots_dir != "" and DisplayServer.get_name() != "headless":   # headless never draws a frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/btn_%s_%s_%s%s.png" % [shots_dir, _lang, lvl, pz, tag])


## The EN pass r1 (EN-2…EN-9): every text of the screen read whole, on RU and EN —
##  • a scroll column whole inside the screen (its rows scroll, the column itself does not leave the screen);
##  • the text of a button or a label not cut — no «…», no clipped line, not taller than its box;
##  • text not under a scroll bar;  • no Cyrillic in the EN screen.
func _texts(top: Node, where: String, vr: Rect2) -> void:
	for sc in top.find_children("*", "ScrollContainer", true, false):
		var s := sc as ScrollContainer
		if s.is_visible_in_tree() and not vr.grow(1.0).encloses(s.get_global_rect()):
			_expect(false, "%s: a column out of the screen %s — widest: %s" % [where, s.get_global_rect(), _widest(s, vr.end.x - s.get_global_rect().position.x)])
	for n in top.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree() or c.get_global_rect().size.x < 2.0 or c.get_global_rect().size.y < 2.0 or _alpha(c) < 0.05:
			continue
		if c.get_viewport() != root:
			continue                       # drawn into a texture (STUDY-03's mirror), not laid out on the screen
		var gt := c.get_global_transform()
		if not gt.x.is_equal_approx(Vector2.RIGHT) or not gt.y.is_equal_approx(Vector2.DOWN):
			continue                       # a mirrored or turned text (STUDY-03's note in the mirror) is drawn so on purpose
		var txt := ""
		if c is Button:
			txt = (c as Button).text
		elif c is Label:
			txt = (c as Label).text
		elif c is RichTextLabel:
			txt = (c as RichTextLabel).get_parsed_text()
		elif c is LineEdit:
			txt = (c as LineEdit).text
		if txt.strip_edges() == "":
			continue
		var name := txt.left(40).replace("\n", " ")
		if _lang == "en":
			_expect(_cyr.search(txt) == null, "%s: Cyrillic in EN «%s»" % [where, name])
		var clip := _clip_any(c, top)
		var gr := c.get_global_rect()
		if clip.has_area():
			if not gr.intersects(clip):
				continue                   # scrolled out of sight, or outside a clipping frame (STUDY-03's lens)
		elif not vr.grow(1.0).encloses(gr):
			_expect(false, "%s: «%s» out of the screen %s" % [where, name, gr])
		var cut := _cut(c, txt)
		if cut != "":
			_expect(false, "%s: «%s» cut — %s" % [where, name, cut])
		var bar := _bar_rect(c, top)
		if bar.has_area() and c is Label or (bar.has_area() and c is Button):
			_expect(gr.end.x <= bar.position.x + 1.0, "%s: «%s» runs under the scroll bar (%d > %d)" % [where, name, gr.end.x, bar.position.x])


## The deepest controls inside n wider than room — what pushes a column out of the screen.
func _widest(n: Node, room: float) -> String:
	var out: Array = []
	for c in n.find_children("*", "Control", true, false):
		var cc := c as Control
		if cc.is_visible_in_tree() and cc.get_combined_minimum_size().x > room + 1.0:
			var deeper := false
			for k in cc.get_children():
				if k is Control and (k as Control).get_combined_minimum_size().x > room + 1.0:
					deeper = true
			if not deeper:
				out.append("%s %s «%s» min %d" % [cc.get_class(), cc.name, (cc.text.left(30) if "text" in cc else ""), cc.get_combined_minimum_size().x])
	if out.is_empty():
		for c in n.get_children():
			if c is Control and not (c is ScrollBar):
				var row: Array = []
				for k in c.get_children():
					if k is Control:
						row.append("%s %d" % [k.get_class(), (k as Control).get_combined_minimum_size().x])
				out.append("rows: " + ", ".join(row.slice(0, 6)))
	return "; ".join(out.slice(0, 4))


func _alpha(c: Control) -> float:
	var a := 1.0
	var n: Node = c
	while n is CanvasItem:
		a *= (n as CanvasItem).modulate.a * ((n as CanvasItem).self_modulate.a if n == c else 1.0)
		n = n.get_parent()
	return a


## Why the text of c does not show whole ("" — it does).
func _cut(c: Control, txt: String) -> String:
	var f: Font = c.get_theme_font("normal_font" if c is RichTextLabel else "font")
	var fs: int = c.get_theme_font_size("normal_font_size" if c is RichTextLabel else "font_size")
	if f == null:
		return ""
	if c is Label:
		var l := c as Label
		if l.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var w := 0.0
			for line in txt.split("\n"):
				w = maxf(w, f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			if (l.clip_text or l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING) and w > l.size.x + 2.0:
				return "one line of %d px in %d" % [w, l.size.x]
		elif l.get_visible_line_count() < l.get_line_count():
			return "%d of %d lines shown" % [l.get_visible_line_count(), l.get_line_count()]
		return ""
	if c is Button:
		var b := c as Button
		var sb := b.get_theme_stylebox("normal")
		var mx := (sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)) if sb else 0.0
		var my := (sb.get_margin(SIDE_TOP) + sb.get_margin(SIDE_BOTTOM)) if sb else 0.0
		var iw := 0.0
		if b.icon != null:
			iw = b.icon.get_width() + float(b.get_theme_constant("h_separation"))
		var w := b.size.x - mx - iw
		if b.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var tw := 0.0
			for line in txt.split("\n"):
				tw = maxf(tw, f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			if tw > w + 2.0:
				return "one line of %d px in %d" % [tw, w]
		else:
			var th := f.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y
			if th > b.size.y - my + 2.0:
				return "%d px of text in %d" % [th, b.size.y - my]
	return ""


## The rect of the nearest scroll column or clipping frame around c; none — empty.
func _clip_any(c: Control, top: Node) -> Rect2:
	var p := c.get_parent()
	while p != null and p != top:
		if p is ScrollContainer or (p is Control and (p as Control).clip_contents):
			return (p as Control).get_global_rect()
		p = p.get_parent()
	return Rect2()


## The rect of the vertical scroll bar of the nearest scroll column around c, when it shows; none — empty.
func _bar_rect(c: Control, top: Node) -> Rect2:
	var p := c.get_parent()
	while p != null and p != top:
		if p is ScrollContainer:
			var bar := (p as ScrollContainer).get_v_scroll_bar()
			return bar.get_global_rect() if bar.visible else Rect2()
		p = p.get_parent()
	return Rect2()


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
