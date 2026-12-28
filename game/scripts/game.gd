extends Node
## Autoload "Game": content, current game state, settings, autosave, hint timer.

signal state_changed            # bag / notebook / goals / hint state changed — HUD refreshes
signal hint_ready
signal language_changed
signal game_event(kind: String, id: String)   # GameState.event re-emitted (given / attempt_wrong / attempt_ok / solved) — sounds

const SAVE_PATH := "user://save_slot1.json"
const SAVE_CODE_LOG := "user://save_code_log.txt"   # SaveCode: what a loaded code skipped or counted done
const SAVE_TEST := "user://save_test.json"     # «Тест: начать с зоны» — never overwrites the player's own save
var save_path := SAVE_PATH
const SETTINGS_PATH := "user://settings.json"

var data := GameData.new()
var state: GameState = null
var settings := {
	"lang": "ru",
	"text_speed": "fast",          # instant / fast / normal (дизайн 3.9)
	"debug_overlay": false,        # contours of hotspots + yaw/pitch
	"debug_fast_hints": false,     # 5 min → N s
	# sound (settings sliders 0…1) and «живая картинка»
	"vol_music": 0.8,
	"vol_ambience": 0.8,
	"vol_sfx": 0.9,
	"vol_voice": 1.0,
	"voice_on": true,              # «Озвучка»: play the voice of lines when there is a file
	"ambient_fx": true,            # «Анимация окружения»: leaves, fog, water, birds, lamps
	"case_closed": false,          # zone 13 (slice-13-spec 15.2): the game was finished once — «Дело закрыто» in the menu
}
var settings_path := SETTINGS_PATH   # tests use their own file
var debug_build := OS.is_debug_build()
var current_puzzle := ""         # puzzle screen open now ("" if none) — for "ready" hints
var last_save_error := ""
var route_to := ""               # v1.4 map route target (spec 14.7): the mark on the way glows until arrival; not saved


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not data.load_file():
		push_error(data.load_error)
	_load_settings()
	get_tree().set_auto_accept_quit(false)
	get_tree().set_quit_on_go_back(false)


func _process(delta: float) -> void:
	if state == null or not state.intro_done or state.slice_ended:
		return
	state.play_time += delta
	if current_puzzle != "":
		var s := state.stats_for(current_puzzle)
		s["time"] = float(s["time"]) + delta
	var speed := 1.0
	if settings["debug_fast_hints"]:
		speed = 300.0 / float(data.debug_profile().get("hint_wait_seconds_fast", 10))
	if Hints.tick(state, delta * speed):
		hint_ready.emit()
		state_changed.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		autosave()
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()


## Owner build with "hotspot outlines" on (main menu → Debug): service captions, outlines, yaw/pitch.
func debug_overlay_on() -> bool:
	return debug_build and bool(settings["debug_overlay"])


# ------------------------------------------------------------ text helpers

func lang() -> String:
	return settings["lang"]


func t(key: String, params: Dictionary = {}) -> String:
	return data.ui(key, lang(), params)


func line(id: String, params: Dictionary = {}) -> String:
	return data.line_text(id, lang(), params)


## v2.0 (owner note 1): lines heard through a closed door — the speaker is «Голос за дверью» (ui.speaker.voice_door).
var voice_lines := {}


func speaker_name(line_id: String) -> String:
	if voice_lines.has(line_id):
		return t("ui.speaker.voice_door")
	var ln := data.line(line_id)
	var sp := str(ln.get("speaker_id", ""))
	if sp == "CLARA" and ln.get("style") == "thought":
		return t("speaker.CLARA.thought")
	return t("speaker." + sp)


func set_language(l: String) -> void:
	settings["lang"] = l
	save_settings()
	language_changed.emit()


# ------------------------------------------------------------ game lifecycle

func new_game(level: String) -> void:
	_set_state(GameState.new(data, level))
	current_puzzle = ""


func _set_state(st: GameState) -> void:
	state = st
	state.event.connect(func(kind: String, id: String) -> void: game_event.emit(kind, id))


## Debug "start from a point": skip the prologue, mark puzzles solved (owner build only). Except the start point
## «after the intro» (sp.id == after_intro), the gate talk with Martha is taken as done (farewell, EV-MARTA-DRIVE).
func new_game_at(level: String, sp: Dictionary) -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio:
		audio.events_muted = true      # filling the state is not «a new clue» for the ears
	new_game(level)
	grant_intro(state)
	if str(sp.get("id", "")) != "after_intro":
		NpcLogic.open_dialog(state, "GATE")
		NpcLogic.finish_farewell(state, "GATE")
	for pz in sp.get("solved", []):
		state.solve(pz)
	for g in sp.get("give", []):            # zone 2 start points: the study key, the house entered
		state.give(g)
	for f in sp.get("flags", []):
		state.set_flag(f)
	# zone 2 start points (slice_02.yaml debug.start_points): events of the house, items
	for ev in sp.get("events", []):
		if str(ev) == Zone2.ENTER:
			Zone2.grant_entry(state)
		elif str(ev) == "EV-STUDY-OPEN":
			state.give("GT-P18")
			state.remove_item("IT-STUDY-KEY")
			state.set_flag("ev.EV-STUDY-OPEN")
			state.set_flag("met.FELIX_OUT")
		else:
			state.set_flag("ev." + str(ev))
	for it in sp.get("items", []):
		state.give(it)
	# zone 10 (slice_10.yaml z10_enter_study): a start already inside the next zone — its events and solves on top
	for ev in sp.get("then_events", []):
		state.set_flag("ev." + str(ev))
	for pz in sp.get("then_solved", []):
		state.solve(pz)
	Zone2.update(state)
	NpcLogic.refresh(state)
	state.intro_done = true
	state.tutorial["done"] = true
	state.vp = sp.get("vp", "VP-GATE-1")
	state.news = {"bag": 0, "notebook": 0}
	if audio:
		audio.events_muted = false


## Everything the intro slides give (spec 14.2 п. 2: «Пропустить» = play it instantly): the items of the start,
## each slide's items, document, auto-snapshot and lines (line.* flags — S-01 opens by DLG-INTRO-028), then
## ev.EV-INTRO (G-00 opens). Idempotent: the slideshow calls it per slide and once more on skip / at the end.
static func grant_intro(st: GameState, upto: int = -1) -> void:
	var intro := st.data.event("EV-INTRO")
	for it in intro.get("give_at_start", []):
		st.give(it)
	var slides: Array = intro.get("slides", [])
	var n := slides.size() if upto < 0 else mini(upto + 1, slides.size())
	for i in n:
		grant_slide(st, slides[i])
	if upto < 0:
		st.set_flag("ev.EV-INTRO")


static func grant_slide(st: GameState, sl: Dictionary) -> void:
	for it in sl.get("give", []):
		st.give(it)
	if sl.get("give_doc") != null:
		st.give(str(sl["give_doc"]))
	if sl.get("autosnap") != null:
		st.give(str(sl["autosnap"]))
	for ln in sl.get("lines", []):
		if not st.has("line." + str(ln)):
			st.note_line(str(ln))


func finish_intro() -> void:
	grant_intro(state)
	state.intro_done = true
	state.vp = data.slice().get("start", {}).get("then", {}).get("vp", "VP-GATE-1")
	state.yaw = float(data.slice().get("start", {}).get("then", {}).get("yaw", 0))
	autosave()


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func save_summary() -> Dictionary:
	var d := _read_json(save_path)
	return d


func autosave() -> void:
	if state == null or not state.intro_done:
		return
	var f := FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	if f == null:
		last_save_error = "cannot write save: %d" % FileAccess.get_open_error()
		push_warning(last_save_error)
		return
	f.store_string(JSON.stringify(state.to_dict()))
	f.close()
	DirAccess.rename_absolute(save_path + ".tmp", save_path)


func load_game() -> bool:
	var d := _read_json(save_path)
	if d.is_empty():
		return false
	var st := GameState.new(data)
	var err := st.from_dict(d)
	if err != "":
		last_save_error = err
		push_warning("save rejected: " + err)
		return false
	_set_state(st)
	current_puzzle = ""
	return true


## Owner's test run (SaveCode): the state now as a code — saved first, so the code is what «Продолжить» would load.
func save_code() -> String:
	if state == null:
		return ""
	autosave()
	return SaveCode.encode(state, lang())


## A code from another build into the player's own slot: {ok, err (a UI text key), log}. The log of what was skipped
## or counted done goes to user://save_code_log.txt too. On success «Продолжить» goes on from the code's place.
func load_code(code: String) -> Dictionary:
	var dec := SaveCode.decode(code)
	if not bool(dec["ok"]):
		return dec
	var res := SaveCode.apply(dec["payload"], data)
	if not bool(res["ok"]):
		return res
	_set_state(res["state"])
	current_puzzle = ""
	if str(res["lang"]) in ["ru", "en"] and str(res["lang"]) != lang():
		set_language(str(res["lang"]))
	data.text_level = state.difficulty
	save_path = SAVE_PATH
	autosave()
	var f := FileAccess.open(SAVE_CODE_LOG, FileAccess.READ_WRITE if FileAccess.file_exists(SAVE_CODE_LOG) else FileAccess.WRITE)
	if f:
		f.seek_end()
		f.store_string("== %s: code loaded (%d chars), %s\n" % [Time.get_datetime_string_from_system(), code.length(), state.vp])
		for ln in res["log"]:
			f.store_string("  " + str(ln) + "\n")
		f.close()
	for ln in res["log"]:
		print("save code: ", ln)
	return res


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(save_path)


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}


func _load_settings() -> void:  # public for tests: load_settings()
	var d := _read_json(settings_path)
	for k in d.keys():
		if settings.has(k):
			settings[k] = d[k]


func save_settings() -> void:
	var f := FileAccess.open(settings_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings))


## Owner build: protocol of the run (time, attempts, hints per puzzle) — spec 2.5, test-set 0.5.
func protocol_text() -> String:
	if state == null:
		return ""
	var lines: Array = []
	lines.append("Owlight slice 01 — протокол / protocol")
	lines.append("difficulty: %s; time: %s; errors: %d; hints: %d" % [state.difficulty, format_time(state.play_time), state.errors, state.hints_used])
	for pz in state.puzzles():
		var s := state.stats_for(pz)
		lines.append("%s: %s, attempts %d, errors %d, hints %d, time %s" % [
			pz, "solved" if state.is_solved(pz) else "—", int(s["attempts"]), int(s["errors"]), int(s["hints"]), format_time(float(s["time"]))])
	return "\n".join(lines)


func export_protocol() -> String:
	var path := "user://protocol_%d.txt" % int(Time.get_unix_time_from_system())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(protocol_text())
		return ProjectSettings.globalize_path(path)
	return ""


static func format_time(sec: float) -> String:
	var s := int(sec)
	return "%d:%02d:%02d" % [s / 3600, (s / 60) % 60, s % 60]


func load_settings() -> void:
	_load_settings()
