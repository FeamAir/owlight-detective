extends TestCase
## Sound: SoundMap lookups (events, surfaces, ambience, voice paths) and AudioManager routing, missing files,
## crossfade targets, voice, volumes saved in the settings. Sounds are tiny WAV stubs synthesized here into
## user://test_audio/ — nothing from game/assets/audio is needed.

const STUB_ROOT := "user://test_audio/"


static func _stub(rel: String, seconds: float = 0.2) -> void:
	var path := STUB_ROOT + rel + ".wav"
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 8000
	var n := int(8000 * seconds)
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in n:
		bytes.encode_s16(i * 2, int(sin(i * 0.3) * 3000.0))    # quiet tone
	w.data = bytes
	w.save_to_wav(path)


static func stub_map() -> Dictionary:
	for f in ["ui/tap", "ui/page", "sfx/ok", "sfx/wrong", "steps/wood_1", "steps/wood_2", "amb/wind", "amb/water", "amb/room", "voice/ru/DLG-X"]:
		_stub(f, 1.0 if f.begins_with("amb") or f.begins_with("voice") else 0.2)
	return {
		"defaults": {"crossfade_s": 1.0, "bus_db": {"UI": -2}},
		"events": {
			"ui_tap": {"files": ["ui/tap"], "bus": "UI", "cooldown_s": 0.0},
			"notebook_open": {"files": ["ui/page"], "bus": "UI"},
			"puzzle_solved": {"files": ["sfx/ok"], "bus": "SFX"},
			"puzzle_wrong": {"files": ["sfx/wrong"], "bus": "SFX", "cooldown_s": 10.0},
			"clue_new": {"files": ["ui/no_such_file"], "bus": "UI"},
		},
		"overlays": {"NotebookPanel": {"open": "notebook_open"}},
		"default_surface": "gravel",
		"surfaces": {"wood": {"files": ["steps/wood_1", "steps/wood_2"], "steps": 3, "interval_s": 0.1},
			"gravel": {"files": ["steps/none"], "steps": 2}},
		"viewpoints": {
			"VP-A": {"surface": "wood", "ambience": [{"file": "amb/wind"}, {"file": "amb/water", "volume_db": -3}]},
			"VP-B": {"ambience": [{"file": "amb/wind"}, {"file": "amb/room"}, {"file": "amb/missing"},
				{"file": "amb/water", "only_if": "difficulty.hard"}]},
		},
		"voice": {"auto_path": "voice/{lang}/{id}", "duck_db": -6},
	}


func _manager() -> AudioManager:
	var am: AudioManager = load("res://scripts/audio/audio_manager.gd").new()
	(Engine.get_main_loop() as SceneTree).root.add_child(am)
	am.map = SoundMap.new(stub_map())
	am.map.root = STUB_ROOT
	am.history.clear()
	am.missing.clear()
	return am


func _free(am: AudioManager) -> void:
	am.stop_all()
	am.get_parent().remove_child(am)
	am.free()


# ------------------------------------------------------------ SoundMap (pure)

func test_game_events_route_to_sounds() -> void:
	eq(SoundMap.game_event_sound("given", "IT-OWL"), "item_new", "item → bag sound")
	eq(SoundMap.game_event_sound("given", "CL-GATE-1"), "clue_new", "clue → notebook sound")
	eq(SoundMap.game_event_sound("given", "DOC-LETTER"), "clue_new", "document → notebook sound")
	eq(SoundMap.game_event_sound("given", "GT-P03"), "", "opened gate: no «new clue»")
	eq(SoundMap.game_event_sound("attempt_wrong", "PZ-GATE-01"), "puzzle_wrong", "wrong answer")
	eq(SoundMap.game_event_sound("attempt_ok", "PZ-GATE-01"), "", "correct attempt: the solve sting plays")
	eq(SoundMap.game_event_sound("solved", "PZ-GATE-01"), "puzzle_solved", "solved")


func test_surface_priority_exit_then_viewpoint_then_default() -> void:
	var m := SoundMap.new(stub_map())
	var gd := GameData.new()
	gd.raw = {"viewpoints": {"VP-B": {"exits": [{"to": "VP-A", "surface": "gravel"}, {"to": "VP-C"}]},
		"VP-C": {"exits": [{"to": "VP-A"}]}}}
	eq(m.surface_for(gd, "VP-B", "VP-A"), "gravel", "exit surface wins")
	eq(m.surface_for(gd, "VP-C", "VP-A"), "wood", "target viewpoint surface")
	eq(m.surface_for(gd, "VP-A", "VP-C"), "gravel", "default surface")


func test_ambience_conditions_and_voice_paths() -> void:
	var m := SoundMap.new(stub_map())
	m.root = STUB_ROOT
	var st := GameState.new(data, "normal")
	eq(m.ambience("vp", "VP-B", st).size(), 3, "only_if hard: layer skipped on normal")
	st.difficulty = "hard"
	eq(m.ambience("vp", "VP-B", st).size(), 4, "hard: layer on")
	eq(m.voice_path({}, "DLG-X", "ru"), STUB_ROOT + "voice/ru/DLG-X.wav", "auto voice path finds the file")
	eq(m.voice_path({}, "DLG-X", "en"), "", "no EN file → no voice")
	eq(m.voice_path({"audio_en": "voice/ru/DLG-X"}, "DLG-X", "en"), STUB_ROOT + "voice/ru/DLG-X.wav", "explicit audio_en wins")
	eq(m.resolve("ui/tap"), STUB_ROOT + "ui/tap.wav", "extension found")
	eq(m.resolve("ui/nothing"), "", "missing → empty")
	near(SoundMap.slider_to_db(1.0), 0.0, 0.01, "slider 1 = 0 dB")
	near(SoundMap.slider_to_db(0.5), -6.02, 0.05, "slider 0.5 ≈ -6 dB")
	eq(SoundMap.slider_to_db(0.0), -80.0, "slider 0 = silent")


func test_real_sound_map_is_consistent() -> void:
	var m := SoundMap.new(data.raw.get("audio", {}))
	for ev in ["ui_tap", "notebook_open", "notebook_close", "bag_open", "bag_close", "item_new", "clue_new", "goal_new",
			"thought_ready", "puzzle_wrong", "puzzle_solved"]:
		check(not m.event(ev).is_empty(), "sound_map has event " + ev)
	for vp in data.ids("viewpoints"):
		check(m.surface(m.surface_for(data, "", vp)).size() > 0, "%s: footsteps surface defined" % vp)
		check(not m.ambience("vp", vp, GameState.new(data, "hard")).is_empty(), "%s: has ambience" % vp)
	eq(m.overlay_events("NotebookPanel").get("open"), "notebook_open", "notebook overlay sound")


# ------------------------------------------------------------ AudioManager

func test_manager_routes_events_to_buses() -> void:
	var am := _manager()
	var e := am.play("ui_tap")
	check(e["ok"], "ui_tap played")
	eq(e["bus"], "UI", "ui_tap on UI bus")
	e = am.play("puzzle_solved")
	eq(e["bus"], "SFX", "solve sting on SFX bus")
	check(e["ok"], "solve played")
	am.on_game_event("attempt_wrong", "PZ-GATE-01")
	eq(am.history[-1]["event"], "puzzle_wrong", "game event → puzzle_wrong")
	check(am.history[-1]["ok"], "wrong sound played")
	am.on_game_event("attempt_wrong", "PZ-GATE-01")
	eq(am.history[-1].get("skipped", ""), "cooldown", "cooldown: second wrong right away is skipped")
	am.events_muted = true
	var n := am.history.size()
	am.on_game_event("solved", "PZ-GATE-01")
	eq(am.history.size(), n, "muted events: nothing played")
	_free(am)


func test_manager_missing_file_and_event_are_safe() -> void:
	var am := _manager()
	var e := am.play("clue_new")
	check(not e["ok"], "missing file: not played")
	check(am.missing.has("ui/no_such_file"), "missing file noted once")
	e = am.play("no_such_event")
	check(not e["ok"], "unknown event: not played")
	check(am.missing.has("event:no_such_event"), "unknown event noted")
	am.footsteps("VP-X", "VP-Y")          # default surface gravel: its file does not exist
	am._process(1.0)                      # steps fire → missing, no crash
	check(am.missing.has("steps/none"), "missing step file noted")
	am.set_viewpoint("VP-B")              # one missing layer among existing ones
	check(am.missing.has("amb/missing"), "missing ambience layer noted")
	eq(am.ambience_state().size(), 2, "existing layers still play")
	_free(am)


func test_manager_footsteps_by_surface() -> void:
	var am := _manager()
	eq(am.footsteps("VP-B", "VP-A"), "wood", "steps on the target's surface")
	eq(am._steps.size(), 3, "three steps scheduled")
	am._process(0.5)
	eq(am._steps.size(), 0, "all steps fired within 0.5 s")
	_free(am)


func test_manager_ambience_crossfade() -> void:
	var am := _manager()
	am.set_viewpoint("VP-A")
	var a := am.ambience_state()
	eq(a.size(), 2, "two layers at VP-A")
	am._process(0.5)
	var wind := STUB_ROOT + "amb/wind.wav"
	near(float(am.ambience_state()[wind]["g"]), 0.5, 0.01, "fading in over crossfade_s")
	am.set_viewpoint("VP-B")
	var b := am.ambience_state()
	eq(float(b[wind]["target"]), 1.0, "shared layer keeps playing")
	near(float(b[wind]["g"]), 0.5, 0.01, "shared layer is not restarted")
	eq(float(b[STUB_ROOT + "amb/water.wav"]["target"]), 0.0, "old layer fades out")
	eq(float(b[STUB_ROOT + "amb/room.wav"]["target"]), 1.0, "new layer fades in")
	am._process(1.1)
	check(not am.ambience_state().has(STUB_ROOT + "amb/water.wav"), "faded-out layer removed")
	near(float(am.ambience_state()[STUB_ROOT + "amb/room.wav"]["g"]), 1.0, 0.01, "new layer at full volume")
	_free(am)


func test_manager_overlay_sound_wins_over_tap() -> void:
	var am := _manager()
	var frame := Engine.get_process_frames()
	am.play("notebook_open")
	am._flush_tap("ui_tap", frame)
	eq(am.history[-1]["event"], "notebook_open", "tap that opened the notebook: only the notebook sound")
	am._flush_tap("ui_tap", frame + 1)
	eq(am.history[-1]["event"], "ui_tap", "plain tap plays")
	_free(am)


func test_manager_voice_and_volume_settings_saved() -> void:
	var game: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Game")
	check(game != null, "autoload Game")
	if game == null:
		return
	var old_path: String = game.settings_path
	var old := (game.settings as Dictionary).duplicate()
	game.settings_path = "user://test_settings_audio.json"
	var am := _manager()
	# voice: auto path, stops on the next line, off by the setting
	var gd: GameData = game.data
	var keep_lines: Dictionary = gd.raw.get("lines", {})
	gd.raw["lines"] = {"DLG-X": {"text_ru": "x"}, "DLG-Y": {"text_ru": "y"}}
	game.settings["lang"] = "ru"
	game.settings["voice_on"] = true
	check(am.play_line("DLG-X") > 0.5, "voice of DLG-X plays (auto path)")
	check(am.voice_playing(), "voice player busy")
	eq(am.play_line("DLG-Y"), 0.0, "next line without a file")
	check(not am.voice_playing(), "previous voice stopped on the next line")
	game.settings["voice_on"] = false
	eq(am.play_line("DLG-X"), 0.0, "voice off in settings")
	gd.raw["lines"] = keep_lines
	# volumes: slider → bus dB, saved and loaded back
	am.set_volume("vol_music", 0.25)
	am.set_volume("vol_voice", 0.0)
	near(am.bus_volume_db("Music"), linear_to_db(0.25), 0.05, "music bus follows the slider")
	eq(am.bus_volume_db("Voice"), -80.0, "voice slider 0 = silent")
	game.save_settings()
	game.settings["vol_music"] = 1.0
	game.settings["vol_voice"] = 1.0
	game.load_settings()
	near(float(game.settings["vol_music"]), 0.25, 0.001, "music volume saved")
	near(float(game.settings["vol_voice"]), 0.0, 0.001, "voice volume saved")
	check(not bool(game.settings["voice_on"]), "voice switch saved")
	_free(am)
	DirAccess.remove_absolute(game.settings_path)
	game.settings_path = old_path
	game.settings = old
	var real: Node = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Audio")
	if real:
		real.apply_volumes()


func test_puzzle_outcome_sounds_and_screens() -> void:
	var m := SoundMap.new({"puzzle_sounds": {
		"PZ-A": {"wrong": "lock_wrong", "solved": ["lock_open", "door", "puzzle_solved"], "delays_s": [0, 0.35, 1.2]},
		"PZ-B": {"wrong": ""}},
		"exits": {"VP-B>VP-A": "tile"},
		"screens": {"intro": {"ambience": [{"file": "amb/a"}]}, "intro:F1": {"ambience": [{"file": "amb/rain"}]}}})
	eq(m.puzzle_outcome("PZ-A", "wrong"), [["lock_wrong", 0.0]], "lock: mechanical wrong sound")
	eq(m.puzzle_outcome("PZ-A", "solved"), [["lock_open", 0.0], ["door", 0.35], ["puzzle_solved", 1.2]], "solve sequence with delays")
	eq(m.puzzle_outcome("PZ-B", "wrong"), [], "empty = silent on purpose")
	eq(m.puzzle_outcome("PZ-C", "wrong"), [["puzzle_wrong", 0.0]], "no entry → common sound")
	eq(m.surface_for(null, "VP-B", "VP-A"), "tile", "exit surface in the sound map")
	eq(m.ambience("screen", "intro:F1")[0]["file"], "amb/rain", "frame layer")
	eq(m.ambience("screen", "intro:F9")[0]["file"], "amb/a", "unknown frame → common intro")
	var real := SoundMap.new(data.raw.get("audio", {}))
	eq(real.puzzle_outcome("PZ-GATE-01", "wrong")[0][0], "lock_wrong", "director 28.11: GATE-01 wrong is mechanical")
	eq(real.puzzle_outcome("PZ-GATE-03", "wrong")[0][0], "clock_wrong", "GATE-03 wrong is mechanical")
	eq(real.puzzle_outcome("PZ-GATE-02", "wrong")[0][0], "puzzle_wrong", "GATE-02: musical fail")
	eq(real.puzzle_outcome("PZ-ALLEY-01", "wrong")[0][0], "puzzle_wrong", "ALLEY-01: musical fail")
	eq(real.surface_for(data, "VP-GATE-1", "VP-GATE-2"), "tile", "into the gatehouse: tile")
	var hard := real.ambience("vp", "VP-GATE-2", GameState.new(data, "hard")).map(func(l: Dictionary) -> String: return l["file"])
	var easy := real.ambience("vp", "VP-GATE-2", GameState.new(data, "easy")).map(func(l: Dictionary) -> String: return l["file"])
	check(hard.has("amb/amb_wallclock_tick_loop") and not easy.has("amb/amb_wallclock_tick_loop"), "wall clock ticks only on hard")
	check(easy.has("amb/amb_gatehouse_recorders_loop"), "recorders tick on every level")


func test_manager_plays_delayed_sequence() -> void:
	var am := _manager()
	am.map.raw["puzzle_sounds"] = {"PZ-X": {"solved": ["ui_tap", "puzzle_solved"], "delays_s": [0, 0.5]}}
	am.on_game_event("solved", "PZ-X")
	eq(am.history[-1]["event"], "ui_tap", "first sound right away")
	am._process(0.6)
	eq(am.history[-1]["event"], "puzzle_solved", "second after its delay")
	check(am.history[-1]["ok"], "played")
	_free(am)
