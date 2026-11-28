class_name SoundMap
extends RefCounted
## What sounds where — pure lookups over the "audio" block of the content (data/audio/sound_map.yaml).
## No nodes: covered by tests/test_audio.gd. Playback is AudioManager (autoload "Audio").

const BUSES := ["Music", "Ambience", "SFX", "UI", "Voice"]
const EXTENSIONS := ["ogg", "wav", "mp3"]
const DEFAULT_ROOT := "res://assets/audio/"

var raw: Dictionary = {}
var root := DEFAULT_ROOT          # tests point this at user:// with synthesized stubs
var _exists_cache := {}


func _init(audio: Dictionary = {}) -> void:
	raw = audio


func crossfade() -> float:
	return float(raw.get("defaults", {}).get("crossfade_s", 1.5))


func bus_db(bus: String) -> float:
	return float(raw.get("defaults", {}).get("bus_db", {}).get(bus, 0.0))


## Event spec {files, bus, volume_db, pitch_var, cooldown_s}; {} if the event has no sound.
func event(ev: String) -> Dictionary:
	return raw.get("events", {}).get(ev, {})


## Overlay class (NotebookPanel…) → {open: event, close: event}.
func overlay_events(cls: String) -> Dictionary:
	return raw.get("overlays", {}).get(cls, {})


func surface(name: String) -> Dictionary:
	return raw.get("surfaces", {}).get(name, {})


## Surface under the feet when walking from → to: the exit's own `surface` (world/viewpoints.yaml) wins,
## then the target viewpoint's surface (sound_map viewpoints), then default_surface.
func surface_for(data: GameData, from_vp: String, to_vp: String) -> String:
	var ex_map: Dictionary = raw.get("exits", {})
	if ex_map.has("%s>%s" % [from_vp, to_vp]):
		return str(ex_map["%s>%s" % [from_vp, to_vp]])
	if data != null:
		for ex in data.viewpoint(from_vp).get("exits", []):
			if str(ex.get("to", "")) == to_vp and ex.get("surface") != null:
				return str(ex["surface"])
	var v: Dictionary = raw.get("viewpoints", {}).get(to_vp, {})
	if v.get("surface") != null:
		return str(v["surface"])
	return str(raw.get("default_surface", ""))


## Screen block: "intro:F3" falls back to "intro" when the frame has no block of its own.
func screen_block(id: String) -> Dictionary:
	var sc: Dictionary = raw.get("screens", {})
	if sc.has(id):
		return sc[id]
	if id.contains(":"):
		return sc.get(id.get_slice(":", 0), {})
	return {}


## Sounds of a puzzle outcome: puzzle_sounds.<PZ>.<wrong|solved> (one event or a list, with delays_s for «solved»),
## else the common puzzle_wrong / puzzle_solved. Returns [[event, delay_s], …]; [] = silent on purpose.
func puzzle_outcome(pz: String, outcome: String) -> Array:
	var common := "puzzle_wrong" if outcome == "wrong" else "puzzle_solved"
	var spec: Dictionary = raw.get("puzzle_sounds", {}).get(pz, {})
	if not spec.has(outcome):
		return [[common, 0.0]]
	var v: Variant = spec[outcome]
	if v == null or str(v) == "":
		return []
	var evs: Array = v if typeof(v) == TYPE_ARRAY else [v]
	var delays: Array = spec.get("delays_s", []) if outcome == "solved" else []
	var out: Array = []
	for i in evs.size():
		out.append([str(evs[i]), float(delays[i]) if i < delays.size() else 0.0])
	return out


## Looping layers of a viewpoint or a screen: [{file, volume_db}], conditions (only_if) applied with the state.
func ambience(kind: String, id: String, state: GameState = null) -> Array:
	var src: Dictionary = raw.get("viewpoints", {}).get(id, {}) if kind == "vp" else screen_block(id)
	var out: Array = []
	for ly in src.get("ambience", []):
		if ly.get("only_if") != null and (state == null or not state.cond_ok(ly["only_if"])):
			continue
		out.append({"file": str(ly["file"]), "volume_db": float(ly.get("volume_db", 0.0))})
	return out


func spots(kind: String, id: String) -> Array:
	if kind != "vp":
		return []
	return raw.get("viewpoints", {}).get(id, {}).get("spots", [])


## Voice file of a line in a language: audio_<lang> of the line, else the auto_path pattern. "" if no file.
func voice_path(line: Dictionary, line_id: String, lang: String) -> String:
	var explicit: Variant = line.get("audio_" + lang)
	if explicit != null and str(explicit) != "":
		return resolve(str(explicit))
	var pat := str(raw.get("voice", {}).get("auto_path", ""))
	if pat == "":
		return ""
	return resolve(pat.replace("{lang}", lang).replace("{id}", line_id))


func voice_explicit(line: Dictionary, lang: String) -> bool:
	var v: Variant = line.get("audio_" + lang)
	return v != null and str(v) != ""


func duck_db() -> float:
	return float(raw.get("voice", {}).get("duck_db", 0.0))


## "ui/ui_tap" → "res://assets/audio/ui/ui_tap.ogg" (first existing extension), "" if there is no such file.
func resolve(rel: String) -> String:
	if _exists_cache.has(rel):
		return _exists_cache[rel]
	var base := rel if rel.contains("://") else root + rel
	var found := ""
	if base.get_extension() in EXTENSIONS:
		found = base if _exists(base) else ""
	else:
		for ext in EXTENSIONS:
			if _exists(base + "." + ext):
				found = base + "." + ext
				break
	_exists_cache[rel] = found
	return found


func clear_cache() -> void:
	_exists_cache.clear()


static func _exists(path: String) -> bool:
	if path.begins_with("res://"):
		return ResourceLoader.exists(path)
	return FileAccess.file_exists(path)


## Settings slider 0…1 → bus volume in dB (0 = silent).
static func slider_to_db(v: float) -> float:
	if v <= 0.001:
		return -80.0
	return linear_to_db(clampf(v, 0.0, 1.0))


## Picks a file variant: random, but not the same as last time when there are several.
static func pick(files: Array, last: String, rng: RandomNumberGenerator) -> String:
	if files.is_empty():
		return ""
	if files.size() == 1:
		return str(files[0])
	var i := rng.randi() % files.size()
	if str(files[i]) == last:
		i = (i + 1 + rng.randi() % (files.size() - 1)) % files.size()
	return str(files[i])


## Which sound a game event means: GameState.event (kind, id) → sound event name ("" = none).
static func game_event_sound(kind: String, id: String) -> String:
	match kind:
		"given":
			if id.begins_with("IT-"):
				return "item_new"
			if id.begins_with("GT-"):
				return ""
			return "clue_new"
		"attempt_wrong":
			return "puzzle_wrong"       # AudioManager asks puzzle_outcome() for the puzzle's own sounds
		"solved":
			return "puzzle_solved"
	return ""
