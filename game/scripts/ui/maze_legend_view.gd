class_name MazeLegendView
extends VBoxContainer
## Tarn's key to the garden signs (CL-MAZE-LEGEND, DOC-MAZE-LEGEND; slice-04-spec 6.5, 6.7; texts v1.2 doc.maze.legend.*;
## QA zone 4 r1 К1). The picture is drawn by the engine (class A, the same in RU / EN): a row of hedge posts 1 → 2 → 3
## → … and an arrow into the centre of the maze; on easy the posts of values PZ-MAZE-01.easy.legend_rows carry their
## signs; on hard an upside-down sign, crossed out. Under it the text layer: the rule (every level), the rows
## «{n} — {sign}» (easy only, the director: normal / hard take the numbers from the «Знаки» page), «.more» (easy),
## «.upside» (hard).

var level := "hard"
var ink := UiKit.INK
var with_text := true                  # false — the picture only (the document viewer prints the text itself)
var _pic: Control


func setup(lvl: String, ink_color: Color = UiKit.INK, text: bool = true) -> MazeLegendView:
	level = lvl
	ink = ink_color
	with_text = text
	return self


## The text layer of a level: [line…] (tests read it).
static func text_lines(data: GameData, lvl: String, tr: Callable) -> Array:
	var v := data.values("PZ-MAZE-01", lvl)
	var out: Array = [tr.call("doc.maze.legend.rule", {})]
	var rows: Array = v.get("legend_rows", [])
	for s in rows:
		out.append(tr.call("doc.maze.legend.row", {"n": str(int(data.sign_def(str(s)).get("number", 0))),
			"sign": tr.call("sign." + str(s), {})}))
	if lvl == "easy" and not rows.is_empty():
		out.append(tr.call("doc.maze.legend.more", {}))
	if lvl == "hard":
		out.append(tr.call("doc.maze.legend.upside", {}))
	return out


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pic = Control.new()
	_pic.custom_minimum_size = Vector2(0, 230 if level == "hard" else 150)
	_pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pic.draw.connect(_draw_pic)
	add_child(_pic)
	if not with_text:
		return
	for ln in text_lines(Game.data, level, func(k: String, p: Dictionary) -> String: return Game.t(k, p)):
		var l := UiKit.label(str(ln), UiKit.FONT_SUB, ink)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(l)


func _draw_pic() -> void:
	var v := Game.data.values("PZ-MAZE-01", level)
	var rows: Array = v.get("legend_rows", [])
	var n := 3                                  # the posts drawn: 1 → 2 → 3 → … (the rule, not the whole way)
	var font := ThemeDB.fallback_font
	var r := 34.0
	var y := 70.0
	var x := 50.0
	for i in n:
		var c := Vector2(x, y)
		_pic.draw_circle(c, r, ink)
		if i < rows.size():                     # easy: the post carries its sign, the number under it
			SignDraw.draw(_pic, str(rows[i]), c, r * 0.9, UiKit.IVORY, ink)
			_pic.draw_string(font, c + Vector2(-10, r + 34), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, ink)
		else:
			_pic.draw_string(font, c + Vector2(-10, 12), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 36, UiKit.IVORY)
		_arrow(c + Vector2(r + 8, 0), c + Vector2(r + 58, 0))
		x += r * 2 + 74
	_pic.draw_string(font, Vector2(x - 20, y + 12), "…", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, ink)
	_arrow(Vector2(x + 24, y), Vector2(x + 74, y))
	var cc := Vector2(x + 120, y)                # the centre of the maze: rings of hedge
	for k in 3:
		_pic.draw_arc(cc, 12 + k * 12, 0, TAU, 32, ink, 4.0)
	_pic.draw_circle(cc, 6, ink)
	if level == "hard":                         # an upside-down sign, crossed out
		var hc := Vector2(50, y + 120)
		_pic.draw_circle(hc, r, ink)
		_pic.draw_set_transform(hc, PI, Vector2.ONE)
		SignDraw.draw(_pic, "owl", Vector2.ZERO, r * 0.9, UiKit.IVORY, ink)
		_pic.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var red := Color(0.7, 0.15, 0.1)
		_pic.draw_line(hc + Vector2(-r - 6, -r - 6), hc + Vector2(r + 6, r + 6), red, 6.0)
		_pic.draw_line(hc + Vector2(-r - 6, r + 6), hc + Vector2(r + 6, -r - 6), red, 6.0)


func _arrow(a: Vector2, b: Vector2) -> void:
	_pic.draw_line(a, b, ink, 4.0)
	var d := (b - a).normalized()
	_pic.draw_colored_polygon(PackedVector2Array([b + d * 6, b - d * 12 + d.orthogonal() * 9, b - d * 12 - d.orthogonal() * 9]), ink)
