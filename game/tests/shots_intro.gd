extends SceneTree
## The intro slides S1–S7 (owner notes art-v3 п. 5): every phrase at the start of its appearance and fully shown, in
## RU and EN, on 1600×720, 1920×1080 and 2400×1080. Time is frozen for each frame (Engine.time_scale = 0).
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 \
##       -s res://tests/shots_intro.gd -- --shots=/abs/dir [--quick]      (--quick: RU 1600×720 only)

var shots_dir := ""
var quick := false
var _g: Node
var _n := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a == "--quick":
			quick = true
	_run.call_deferred()


func _frames(n: int = 3) -> void:
	for i in n:
		await process_frame


func _shot(name: String) -> void:
	if shots_dir == "":
		return
	await _frames(3)
	await RenderingServer.frame_post_draw
	_n += 1
	root.get_texture().get_image().save_png("%s/%03d_%s.png" % [shots_dir, _n, name])


## [time on the slide, tag] of each phrase: titles at 0 and 1.5 s, lines spread like IntroPlayer._update_texts.
static func phrases(sl: Dictionary) -> Array:
	var out: Array = []
	var titles: Array = sl.get("titles", [])
	if titles.size() > 0:
		out.append([0.0, "title"])
	if titles.size() > 1:
		out.append([1.5, "sub"])
	var lines: Array = sl.get("lines", [])
	var secs := float(sl.get("seconds", 4.0))
	for k in lines.size():
		out.append([0.4 + k * (secs - 0.6) / lines.size(), "line%d" % (k + 1)])
	return out


func _at(ip: Node, i: int, st: float) -> void:
	Engine.time_scale = 0.0
	ip.elapsed = float(ip._starts[i]) + st
	ip._update_texts(ip.slides[i], st)
	if ip._cur:
		ip._cur.t = st
	await _frames(3)


func _run() -> void:
	_g = root.get_node("Game")
	_g.delete_save()
	_g.settings["text_speed"] = "instant"
	_g.settings["debug_overlay"] = false
	var theme := UiKit.make_theme()
	var sizes := [Vector2i(1600, 720)] if quick else [Vector2i(1600, 720), Vector2i(1920, 1080), Vector2i(2400, 1080)]
	var langs := ["ru"] if quick else ["ru", "en"]
	for sz in sizes:
		DisplayServer.window_set_size(sz)
		root.size = sz
		await _frames(3)
		for lang in langs:
			_g.settings["lang"] = lang
			_g.new_game("normal")
			var host := Control.new()
			host.theme = theme
			UiKit.full_rect(host)
			root.add_child(host)
			var ip: Node = load("res://scripts/ui/intro_player.gd").new()
			host.add_child(ip)
			await _frames(3)
			for i in ip.slides.size():
				var sl: Dictionary = ip.slides[i]
				Engine.time_scale = 1.0
				ip._go(i, 0.01)
				await _frames(6)
				var ph := phrases(sl)
				var secs := float(sl.get("seconds", 4.0))
				for k in ph.size():
					var t0: float = ph[k][0]
					var t_next: float = ph[k + 1][0] if k + 1 < ph.size() else secs
					var tag := "%s_%dx%d_%s_%s" % [lang, sz.x, sz.y, sl["id"], ph[k][1]]
					await _at(ip, i, t0 + 0.15)
					await _shot(tag + "_a_appearing")
					await _at(ip, i, maxf(t0 + 0.9, t_next - 0.1))
					await _shot(tag + "_b_shown")
			Engine.time_scale = 1.0
			ip.done = true
			host.queue_free()
			await _frames(3)
	Engine.time_scale = 1.0
	_g.settings["lang"] = "ru"
	_g.delete_save()
	print("INTRO SHOTS: %d" % _n)
	quit(0)
