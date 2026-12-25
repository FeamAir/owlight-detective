class_name AudioManager
extends Node
## Autoload "Audio": buses, ambience per viewpoint with crossfade, footsteps, one-shot sounds by game events,
## voice of lines, volumes from the settings. What sounds where is data (data/audio/sound_map.yaml → SoundMap).
## A missing file is skipped silently (debug build: one warning per file in the log).
##
## Buses: Master ← Music, Ambience, SFX ← UI, Voice. The settings sliders are Music / Ambience / SFX / Voice.
## Events come from: buttons (any BaseButton → ui_tap, deferred so that a panel opening in the same frame wins),
## overlay classes entering/leaving the tree (notebook, bag, map), Game.game_event (GameState: given / attempt /
## solved), Game.hint_ready, new goals (diff of active goals on Game.state_changed), explicit calls from screens.

const VOLUME_KEYS := {"vol_music": "Music", "vol_ambience": "Ambience", "vol_sfx": "SFX", "vol_voice": "Voice"}
const SFX_POOL := 8
const HISTORY_MAX := 40

var map := SoundMap.new()
var history: Array = []            # [{event, file, bus, ok}] — what was asked to play (tests, debug)
var missing: Dictionary = {}       # rel path / event → true (warned once)
var rng := RandomNumberGenerator.new()
var events_muted := false          # e.g. while a debug start fills the state

var _streams := {}                 # path → AudioStream
var _pool: Array = []              # AudioStreamPlayer
var _pool_i := 0
var _voice: AudioStreamPlayer
var _voice_queue: Array = []
var _layers := {}                  # path → {player, base_db, g, target}
var _spots: Array = []             # [{spec, t}]
var _steps: Array = []             # [{t, path, pitch, db}]
var _later: Array = []             # [{t, event}] — delayed events (puzzle outcome sequences)
var _last_pick := {}               # event → last file
var _last_time := {}               # event → msec
var _tap_pending := false
var _panel_sound_frame := -1
var _duck := 0.0                   # current duck dB (smoothed)
var _scene := ""                   # "vp:VP-…" or "screen:menu"
var _goal_state_id := 0
var _goals_seen := {}
var _tracks := {}                  # v1.4 music: slot ("music", "bed") → {player, rel, base_db, tween}
var music_log: Array = []          # [{slot, rel, from}] — what music was started (tests, debug)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rng.randomize()
	ensure_buses()
	for i in SFX_POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_voice = AudioStreamPlayer.new()
	_voice.bus = "Voice"
	_voice.finished.connect(_on_voice_finished)
	add_child(_voice)
	var game := _game()
	if game and game.get("data") != null:   # Game without its data (it failed to load): silent, no errors of our own
		map = SoundMap.new(game.data.raw.get("audio", {}))
		game.game_event.connect(on_game_event)
		game.hint_ready.connect(func() -> void: play("thought_ready"))
		game.state_changed.connect(_check_goals)
	apply_volumes()
	get_tree().node_added.connect(_on_node_added)


## Creates the buses if the project has no layout for them (idempotent).
static func ensure_buses() -> void:
	for b in SoundMap.BUSES:
		if AudioServer.get_bus_index(b) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	for b in SoundMap.BUSES:
		AudioServer.set_bus_send(AudioServer.get_bus_index(b), "SFX" if b == "UI" else "Master")


# ------------------------------------------------------------ volumes

static func _game() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null("Game") if tree else null


func _settings() -> Dictionary:
	var game := _game()
	return game.settings if game else {}


## Bus volumes from the settings sliders (0…1) + bus_db from the data + voice ducking.
func apply_volumes() -> void:
	var st := _settings()
	for key in VOLUME_KEYS:
		var bus: String = VOLUME_KEYS[key]
		var db := SoundMap.slider_to_db(float(st.get(key, 1.0))) + map.bus_db(bus)
		if bus == "Ambience" or bus == "Music":
			db += _duck
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), db)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("UI"), map.bus_db("UI"))
	if not bool(st.get("voice_on", true)):
		stop_voice()


## Slider moved: store in Game.settings (saved by the caller with Game.save_settings) and apply.
func set_volume(key: String, v: float) -> void:
	var game := _game()
	if game and VOLUME_KEYS.has(key):
		game.settings[key] = clampf(v, 0.0, 1.0)
	apply_volumes()


func bus_volume_db(bus: String) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))


# ------------------------------------------------------------ one-shots

## Plays a sound event from the data. Returns the history entry ({event, file, bus, ok}).
func play(ev: String) -> Dictionary:
	var entry := {"event": ev, "file": "", "bus": "", "ok": false}
	var spec := map.event(ev)
	if spec.is_empty():
		_note_missing("event:" + ev, "no sound for event '%s' in data/audio/sound_map.yaml" % ev)
		return _log(entry)
	var now := Time.get_ticks_msec()
	if _last_time.has(ev) and now - int(_last_time[ev]) < int(float(spec.get("cooldown_s", 0.0)) * 1000.0):
		entry["skipped"] = "cooldown"
		return _log(entry)
	_last_time[ev] = now
	var rel := SoundMap.pick(spec.get("files", []), str(_last_pick.get(ev, "")), rng)
	_last_pick[ev] = rel
	entry["bus"] = str(spec.get("bus", "SFX"))
	entry["file"] = rel
	var stream := _stream(rel)
	if stream == null:
		return _log(entry)
	var pv := float(spec.get("pitch_var", 0.0))
	_play_stream(stream, entry["bus"], float(spec.get("volume_db", 0.0)), 1.0 + rng.randf_range(-pv, pv))
	entry["ok"] = true
	if ev == "notebook_open" or ev == "bag_open" or ev == "map_open" or ev.ends_with("_close"):
		_panel_sound_frame = Engine.get_process_frames()
	return _log(entry)


func _play_stream(stream: AudioStream, bus: String, db: float, pitch: float) -> AudioStreamPlayer:
	if not is_inside_tree() or _pool.is_empty():
		return null
	var p: AudioStreamPlayer = null
	for k in _pool.size():               # a free player first, else the oldest one
		var c: AudioStreamPlayer = _pool[(_pool_i + k) % _pool.size()]
		if not c.playing:
			p = c
			break
	if p == null:
		p = _pool[_pool_i % _pool.size()]
	_pool_i = (_pool.find(p) + 1) % _pool.size()
	p.stream = stream
	p.bus = bus
	p.volume_db = db
	p.pitch_scale = pitch
	p.play()
	return p


func _log(entry: Dictionary) -> Dictionary:
	history.append(entry)
	if history.size() > HISTORY_MAX:
		history.pop_front()
	return entry


func _note_missing(key: String, msg: String) -> void:
	if missing.has(key):
		return
	missing[key] = true
	if OS.is_debug_build():
		push_warning("audio: " + msg)


## Loads (and caches) a stream by its data path; null + one warning if there is no file.
func _stream(rel: String, loop: bool = false) -> AudioStream:
	if rel == "":
		return null
	var path := map.resolve(rel)
	if path == "":
		_note_missing(rel, "sound file not found: %s (game/assets/audio/%s.ogg)" % [rel, rel])
		return null
	var key := path + ("#loop" if loop else "")
	if _streams.has(key):
		return _streams[key]
	var s: AudioStream = null
	if path.begins_with("res://"):
		s = load(path) as AudioStream
	elif path.ends_with(".wav"):
		s = AudioStreamWAV.load_from_file(path)
	elif path.ends_with(".ogg"):
		s = AudioStreamOggVorbis.load_from_file(path)
	elif path.ends_with(".mp3"):
		s = AudioStreamMP3.load_from_file(path)
	if s == null:
		_note_missing(rel, "cannot load sound %s" % path)
		return null
	if loop:
		s = s.duplicate()
		if s is AudioStreamOggVorbis or s is AudioStreamMP3:
			s.loop = true
		elif s is AudioStreamWAV:
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
			s.loop_begin = 0
			s.loop_end = int(s.get_length() * s.mix_rate)
	_streams[key] = s
	return s


# ------------------------------------------------------------ ambience

var _last_vp_layers: Array = []

func set_viewpoint(vp_id: String) -> void:
	stop_track("music", 1.5)
	stop_track("bed", 1.5)
	var game := _game()
	var st: GameState = game.state if game else null
	_last_vp_layers = map.ambience("vp", vp_id, st)
	_set_scene("vp:" + vp_id, _last_vp_layers, map.spots("vp", vp_id))


## Re-evaluate the current viewpoint's layers after a state change (e.g. the hall clock starts after PZ-HALL-01)
## without touching music/bed; shared layers keep playing, only changed ones crossfade.
func refresh_viewpoint(vp_id: String) -> void:
	if _scene != "vp:" + vp_id:
		return
	var game := _game()
	var st: GameState = game.state if game else null
	var layers: Array = map.ambience("vp", vp_id, st)
	if str(layers) == str(_last_vp_layers):
		return
	_last_vp_layers = layers
	_set_scene("vp:" + vp_id, layers, map.spots("vp", vp_id))


## Screen without a panorama ("menu", "end", "intro:F3" → falls back to "intro"); on_enter events play once.
## v1.4: a screen block with `music: {file, volume_db}` plays it looped on the Music bus (menu_loop in the main menu);
## other screens fade the music out, except the intro, whose player runs its own theme (play_track).
func set_screen(screen: String) -> void:
	var mus: Variant = map.screen_block(screen).get("music")
	if typeof(mus) == TYPE_DICTIONARY:
		if track_rel("music") != str(mus.get("file", "")):
			play_track("music", str(mus.get("file", "")), 0.0, "Music", float(mus.get("volume_db", 0.0)), true, 1.0)
	elif not screen.begins_with("intro"):
		stop_track("music", 1.0)
	_set_scene("screen:" + screen, map.ambience("screen", screen), [])
	for ev in map.screen_block(screen).get("on_enter", []):
		play(str(ev))


## New set of looping layers: shared files keep playing (volume follows), others crossfade in/out.
func _set_scene(scene: String, layers: Array, spot_specs: Array) -> void:
	_scene = scene
	var wanted := {}
	for ly in layers:
		var path := map.resolve(str(ly["file"]))
		if path == "":
			_note_missing(str(ly["file"]), "ambience file not found: %s" % ly["file"])
			continue
		wanted[path] = ly
	for path in _layers:
		if not wanted.has(path):
			_layers[path]["target"] = 0.0
	for path in wanted:
		var ly: Dictionary = wanted[path]
		if _layers.has(path):
			_layers[path]["target"] = 1.0
			_layers[path]["base_db"] = float(ly["volume_db"])
			continue
		var s := _stream(str(ly["file"]), true)
		if s == null or not is_inside_tree():
			continue
		var p := AudioStreamPlayer.new()
		p.stream = s
		p.bus = "Ambience"
		p.volume_db = -80.0
		add_child(p)
		# start somewhere inside the loop: two points sharing a file never sound like a restart
		p.play(rng.randf() * maxf(s.get_length() - 0.1, 0.0))
		_layers[path] = {"player": p, "base_db": float(ly["volume_db"]), "g": 0.0, "target": 1.0}
	_spots.clear()
	for sp in spot_specs:
		var ev: Array = sp.get("every_s", [20, 40])
		_spots.append({"spec": sp, "t": rng.randf_range(float(ev[0]) * 0.3, float(ev[1]))})


## Current layers: {path: target gain} (tests, debug).
func ambience_state() -> Dictionary:
	var out := {}
	for path in _layers:
		out[path] = {"target": _layers[path]["target"], "g": _layers[path]["g"]}
	return out


func stop_all() -> void:
	for slot in _tracks.keys():
		stop_track(slot, 0.0)
	for path in _layers:
		_layers[path]["player"].queue_free()
	_layers.clear()
	_spots.clear()
	_steps.clear()
	_later.clear()
	stop_voice()


# ------------------------------------------------------------ music tracks (v1.4)

## Starts a long track in a slot (one per slot: "music" — Music bus, "bed" — the intro's slide sounds) at `from_s`,
## fading in over fade_s. rel — path under assets/audio without extension (music/intro_theme).
func play_track(slot: String, rel: String, from_s: float = 0.0, bus: String = "Music", db: float = 0.0,
		loop: bool = false, fade_s: float = 0.0) -> void:
	stop_track(slot, 0.0)
	music_log.append({"slot": slot, "rel": rel, "from": from_s})
	var s := _stream(rel, loop)
	if s == null or not is_inside_tree():
		_tracks[slot] = {"player": null, "rel": rel, "base_db": db}
		return
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.bus = bus
	add_child(p)
	p.volume_db = db if fade_s <= 0.0 else -60.0
	p.play(from_s)
	_tracks[slot] = {"player": p, "rel": rel, "base_db": db}
	if fade_s > 0.0:
		create_tween().tween_property(p, "volume_db", db, fade_s)


func track_rel(slot: String) -> String:
	return str(_tracks.get(slot, {}).get("rel", ""))


func track_playing(slot: String) -> bool:
	var p: Variant = _tracks.get(slot, {}).get("player")
	return p != null and is_instance_valid(p) and (p as AudioStreamPlayer).playing


## Fades a slot out over fade_s (0 — at once) and frees its player.
func stop_track(slot: String, fade_s: float = 0.8) -> void:
	if not _tracks.has(slot):
		return
	var t: Dictionary = _tracks[slot]
	_tracks.erase(slot)
	var p: Variant = t.get("player")
	if p == null or not is_instance_valid(p):
		return
	var pl: AudioStreamPlayer = p
	if fade_s <= 0.0:
		pl.queue_free()
		return
	var tw := create_tween()
	tw.tween_property(pl, "volume_db", -60.0, fade_s)
	tw.tween_callback(pl.queue_free)


## Jumps a slot to `t` with a short dip (the intro: a tap moves to the next slide, crossfade 0.15 s).
func seek_track(slot: String, t: float, dip_s: float = 0.15) -> void:
	var p: Variant = _tracks.get(slot, {}).get("player")
	if p == null or not is_instance_valid(p):
		return
	var pl: AudioStreamPlayer = p
	var db := float(_tracks[slot]["base_db"])
	var tw := create_tween()
	tw.tween_property(pl, "volume_db", -40.0, dip_s * 0.5)
	tw.tween_callback(func() -> void:
		if is_instance_valid(pl):
			pl.play(t))
	tw.tween_property(pl, "volume_db", db, dip_s * 0.5)


## Fades a slot to `db` over fade_s, keeps it playing (the intro: the slide sounds bed hushes while a slide waits for
## its voice; seek_track brings it back to its level).
func fade_track(slot: String, db: float, fade_s: float = 0.4) -> void:
	var p: Variant = _tracks.get(slot, {}).get("player")
	if p == null or not is_instance_valid(p):
		return
	create_tween().tween_property(p as AudioStreamPlayer, "volume_db", db, maxf(fade_s, 0.01))


# ------------------------------------------------------------ footsteps

## Steps while the screen fades between two viewpoints (surface: exit → target viewpoint → default).
func footsteps(from_vp: String, to_vp: String) -> String:
	var game := _game()
	var surf := map.surface_for(game.data if game else null, from_vp, to_vp)
	var spec := map.surface(surf)
	_log({"event": "steps:" + surf, "file": "", "bus": "SFX", "ok": not spec.is_empty()})
	if spec.is_empty():
		_note_missing("surface:" + surf, "no footsteps for surface '%s'" % surf)
		return surf
	var n := int(spec.get("steps", 3))
	var dt := float(spec.get("interval_s", 0.3))
	var pv := float(spec.get("pitch_var", 0.0))
	var last := ""
	for i in n:
		var rel := SoundMap.pick(spec.get("files", []), last, rng)
		last = rel
		# the last step is a little softer: the player stops
		_steps.append({"t": i * dt * rng.randf_range(0.92, 1.08), "file": rel, "pitch": 1.0 + rng.randf_range(-pv, pv),
			"db": float(spec.get("volume_db", 0.0)) - (3.0 if i == n - 1 else 0.0)})
	play("move")
	return surf


# ------------------------------------------------------------ voice

func voice_enabled() -> bool:
	return bool(_settings().get("voice_on", true))


## Voice of a line shown now (subtitle, dialogue). Stops the previous one. Returns its length (0 = no voice).
func play_line(line_id: String) -> float:
	_voice_queue.clear()
	return _start_line(line_id)


## Several lines one after another (thought card).
func play_lines(ids: Array) -> void:
	_voice_queue = ids.duplicate()
	if not _voice_queue.is_empty():
		_start_line(str(_voice_queue.pop_front()))


## Seconds of the voice of a line in the current language, nothing plays (0 — voice off, no file). The intro holds
## a line and its slide until the voice is said (owner 04.12: the slides ran ahead of the voice).
func line_length(line_id: String) -> float:
	if not voice_enabled():
		return 0.0
	var game := _game()
	if game == null:
		return 0.0
	var path := map.voice_path(game.data.line(line_id), line_id, game.lang())
	var s := _stream(path) if path != "" else null
	return s.get_length() if s != null else 0.0


func _start_line(line_id: String) -> float:
	stop_voice_only()
	if not voice_enabled():
		return 0.0
	var game := _game()
	if game == null:
		return 0.0
	var ln: Dictionary = game.data.line(line_id)
	var lang: String = game.lang()
	var path := map.voice_path(ln, line_id, lang)
	if path == "":
		if map.voice_explicit(ln, lang):
			_note_missing("voice:" + line_id, "voice file of %s not found: %s" % [line_id, ln.get("audio_" + lang)])
		_log({"event": "voice:" + line_id, "file": "", "bus": "Voice", "ok": false})
		return 0.0
	var s := _stream(path)
	if s == null or not is_inside_tree():
		return 0.0
	_voice.stream = s
	_voice.play()
	_log({"event": "voice:" + line_id, "file": path, "bus": "Voice", "ok": true})
	return s.get_length()


func stop_voice_only() -> void:
	if _voice and _voice.playing:
		_voice.stop()


func stop_voice() -> void:
	_voice_queue.clear()
	stop_voice_only()


func voice_playing() -> bool:
	return _voice != null and _voice.playing


func _on_voice_finished() -> void:
	if not _voice_queue.is_empty():
		_start_line(str(_voice_queue.pop_front()))


# ------------------------------------------------------------ hooks

func on_game_event(kind: String, id: String) -> void:
	if events_muted:
		return
	var ev := SoundMap.game_event_sound(kind, id)
	if ev == "":
		return
	if kind == "attempt_wrong" or kind == "solved":
		play_sequence(map.puzzle_outcome(id, "wrong" if kind == "attempt_wrong" else "solved"))
		if kind == "solved":
			_last_time["puzzle_solved"] = Time.get_ticks_msec()
		return
	# what a solved puzzle unlocks is part of its sting — no extra «new clue» right on top of it
	if ev in ["clue_new", "item_new"] and _last_time.has("puzzle_solved") and Time.get_ticks_msec() - int(_last_time["puzzle_solved"]) < 800:
		return
	play(ev)


## [[event, delay_s], …]: the first ones right away, the rest from _process.
func play_sequence(seq: Array) -> void:
	for it in seq:
		if float(it[1]) <= 0.0:
			play(str(it[0]))
		else:
			_later.append({"t": float(it[1]), "event": str(it[0])})


func _check_goals() -> void:
	var game := _game()
	if game == null or game.state == null:
		return
	var st: GameState = game.state
	var fresh := st.get_instance_id() != _goal_state_id
	var now := {}
	for g in st.active_goals():
		now[g] = true
	if not fresh and not events_muted:
		for g in now:
			if not _goals_seen.has(g):
				play("goal_new")
				break
	_goal_state_id = st.get_instance_id()
	_goals_seen = now


func _on_node_added(n: Node) -> void:
	if n is BaseButton:
		if not n.has_meta("_sfx_hooked"):
			n.set_meta("_sfx_hooked", true)
			n.pressed.connect(_on_button.bind(n))
		return
	var scr: Script = n.get_script()
	if scr == null:
		return
	var ov := map.overlay_events(scr.get_global_name())
	if ov.is_empty():
		return
	if ov.get("open") != null:
		play(str(ov["open"]))
	if ov.get("close") != null:
		n.tree_exiting.connect(func() -> void: play(str(ov["close"])))


func _on_button(b: BaseButton) -> void:
	var ev := str(b.get_meta("sfx", "ui_tap"))
	if ev == "" or _tap_pending:
		return
	_tap_pending = true
	_flush_tap.call_deferred(ev, Engine.get_process_frames())


## The tap sound is deferred: when the same press opened/closed a panel with its own sound, only that one plays.
func _flush_tap(ev: String, frame: int) -> void:
	_tap_pending = false
	if _panel_sound_frame >= frame:
		return
	play(ev)


# ------------------------------------------------------------ per frame

func _process(delta: float) -> void:
	var cf := maxf(map.crossfade(), 0.05)
	var dead: Array = []
	for path in _layers:
		var l: Dictionary = _layers[path]
		l["g"] = move_toward(float(l["g"]), float(l["target"]), delta / cf)
		var p: AudioStreamPlayer = l["player"]
		# equal-power fade
		p.volume_db = float(l["base_db"]) + linear_to_db(maxf(sin(float(l["g"]) * PI * 0.5), 0.0001))
		if float(l["g"]) <= 0.0 and float(l["target"]) <= 0.0:
			dead.append(path)
	for path in dead:
		_layers[path]["player"].queue_free()
		_layers.erase(path)
	for sp in _spots:
		sp["t"] -= delta
		if sp["t"] <= 0.0:
			var spec: Dictionary = sp["spec"]
			var ev: Array = spec.get("every_s", [20, 40])
			sp["t"] = rng.randf_range(float(ev[0]), float(ev[1]))
			var s := _stream(SoundMap.pick(spec.get("files", []), "", rng))
			if s:
				_play_stream(s, "Ambience", float(spec.get("volume_db", 0.0)) + rng.randf_range(-3.0, 0.0), rng.randf_range(0.95, 1.05))
	var i := 0
	while i < _steps.size():
		_steps[i]["t"] -= delta
		if _steps[i]["t"] <= 0.0:
			var st: Dictionary = _steps[i]
			_steps.remove_at(i)
			var s2 := _stream(str(st["file"]))
			if s2:
				_play_stream(s2, "SFX", float(st["db"]), float(st["pitch"]))
		else:
			i += 1
	var j := 0
	while j < _later.size():
		_later[j]["t"] -= delta
		if _later[j]["t"] <= 0.0:
			var ev2: String = _later[j]["event"]
			_later.remove_at(j)
			play(ev2)
		else:
			j += 1
	var want_duck := map.duck_db() if voice_playing() else 0.0
	if absf(want_duck - _duck) > 0.01:
		_duck = move_toward(_duck, want_duck, delta * 24.0)
		apply_volumes()
