class_name GameData
extends RefCounted
## Read-only access to the content bundle res://content/game_data.json
## (built from game/data/*.yaml by game/tools/data_build.py).

const DEFAULT_PATH := "res://content/game_data.json"
const LEVELS := ["easy", "normal", "hard"]

var raw: Dictionary = {}
var nodes_by_id: Dictionary = {}
var node_order: Array = []
var values_profile := "test"
var load_error := ""


func load_file(path: String = DEFAULT_PATH) -> bool:
	if not FileAccess.file_exists(path):
		load_error = "content not found: %s (run game/tools/data_build.py)" % path
		return false
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		load_error = "content is not valid JSON: %s" % path
		return false
	raw = parsed
	_text_params.clear()
	nodes_by_id.clear()
	node_order.clear()
	for n in raw.get("progression", {}).get("nodes", []):
		nodes_by_id[n["id"]] = n
		node_order.append(n["id"])
	values_profile = str(raw.get("slice", {}).get("debug", {}).get("values_profile", "test"))
	return true


# ------------------------------------------------------------ collections

func _entry(coll: String, id: String) -> Dictionary:
	var c: Dictionary = raw.get(coll, {})
	return c.get(id, {})


func slice() -> Dictionary: return raw.get("slice", {})
func viewpoint(id: String) -> Dictionary: return _entry("viewpoints", id)
func hotspot(id: String) -> Dictionary: return _entry("hotspots", id)
func item(id: String) -> Dictionary: return _entry("items", id)
## The description key of an item on the level in play: desc_key_by_level (F6 on hard — no moon named, QA zone 10 r2),
## else desc_key.
func item_desc_key(id: String) -> String:
	var it := item(id)
	var by: Dictionary = it.get("desc_key_by_level", {})
	if text_level != "" and by.has(text_level):
		return str(by[text_level])
	return str(it.get("desc_key", ""))
## The icon of an item on the level in play (spec 13 19.4, decision 88): inspect.asset_by_level (F6 on hard —
## feather6_hard, the sign smeared); while that picture is not drawn yet, the regular icon darkened (no moon to read).
var _dark_icons := {}


func item_texture(id: String) -> Texture2D:
	var ins: Dictionary = item(id).get("inspect", {})
	var base := str(ins.get("asset", ""))
	var by: Dictionary = ins.get("asset_by_level", {})
	if text_level == "" or not by.has(text_level):
		return texture("items", base)
	var alt := str(by[text_level])
	if texture_path("items", alt) != "":
		return texture("items", alt)
	if not _dark_icons.has(alt):
		var t := texture("items", base)
		var tex: Texture2D = null
		if t != null:
			var img := t.get_image()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			for y in img.get_height():
				for x in img.get_width():
					var c := img.get_pixel(x, y)
					img.set_pixel(x, y, Color(c.r * 0.18, c.g * 0.17, c.b * 0.16, c.a))
			tex = ImageTexture.create_from_image(img)
		_dark_icons[alt] = tex
	return _dark_icons[alt]


## Whether the icon of the item on this level is its own (not the level variant's stand-in).
func item_icon_name(id: String) -> String:
	var ins: Dictionary = item(id).get("inspect", {})
	var by: Dictionary = ins.get("asset_by_level", {})
	if text_level != "" and by.has(text_level):
		var alt := str(by[text_level])
		return alt if texture_path("items", alt) != "" else alt + ":dark"
	return str(ins.get("asset", ""))


## A clue card; zone 9 (CL-DOLLHOUSE-MAP, QA zone9-blockout r1 В-2): text_by_level_keys gives the text of the level in play.
func clue(id: String) -> Dictionary:
	var c := _entry("clues", id)
	if c.has("text_by_level_keys") and text_level != "":
		c = c.duplicate()
		c["text"] = str(c["text_by_level_keys"].get(text_level, c.get("text", id)))
	return c


func document(id: String) -> Dictionary: return _entry("documents", id)
func snapshot(id: String) -> Dictionary: return _entry("snapshots", id)
func code(id: String) -> Dictionary: return _entry("codes", id)
func question(id: String) -> Dictionary: return _entry("questions", id)
func goal(id: String) -> Dictionary: return _entry("goals", id)
func event(id: String) -> Dictionary: return _entry("events", id)
func gate(id: String) -> Dictionary: return _entry("gates", id)
func speaker(id: String) -> Dictionary: return _entry("speakers", id)
func people_entry(id: String) -> Dictionary: return _entry("people", id)
func sign_def(id: String) -> Dictionary: return _entry("signs", id)
func line(id: String) -> Dictionary: return _entry("lines", id)
## Item card of a tap (world/item_cards.yaml via data_build): {asset, live, view: {yaw, pitch, tan_w, tan_h}} or {}.
func item_card(hs_id: String) -> Dictionary: return _entry("item_cards", hs_id)
func node(id: String) -> Dictionary: return nodes_by_id.get(id, {})
func layout(id: String) -> Dictionary: return raw.get("layouts", {}).get(id, {})
func map_data() -> Dictionary: return raw.get("map", {})
func map_vp(id: String) -> Dictionary: return map_data().get("viewpoints", {}).get(id, {})
## Map page of a viewpoint (zone 2): the house floor plan map.pages.<page> when its location says map.page (f1, f2;
## zone 4: garden — the sheet behind the house),
## else the grounds map. A page has image, size_px and viewpoints {id: {u, v, heading}} like the grounds map.
func map_page_of(vp_id: String) -> Dictionary:
	var loc := _entry("locations", str(viewpoint(vp_id).get("location", "")))
	var pages: Dictionary = map_data().get("pages", {})
	var pg := str(loc.get("map", {}).get("page", ""))
	return pages[pg] if pages.has(pg) else map_data()
## «Живая картинка» of a viewpoint (world/ambient_fx.yaml + generated world/pano_fx.yaml); {} = none.
func ambient_fx(vp_id: String) -> Dictionary: return raw.get("ambient_fx", {}).get(vp_id, {})


func fx_mask(vp_id: String) -> Texture2D:
	var m := str(ambient_fx(vp_id).get("mask", ""))
	var p := "res://assets/pano_fx/%s.png" % m
	return load(p) as Texture2D if m != "" and ResourceLoader.exists(p) else null


## Same world direction seen from another viewpoint: yaw is relative to the viewpoint's heading
## (world/pano_anchors.yaml). Viewpoints without a heading keep the yaw as is.
func carry_yaw(yaw: float, from_vp: String, to_vp: String) -> float:
	var a := map_vp(from_vp)
	var b := map_vp(to_vp)
	if a.is_empty() or b.is_empty():
		return yaw
	return PanoMath.wrap_yaw(yaw + float(a["heading"]) - float(b["heading"]))


func has_line(id: String) -> bool: return raw.get("lines", {}).has(id)
func ids(coll: String) -> Array: return raw.get(coll, {}).keys()


func difficulty_profile(level: String) -> Dictionary:
	return raw.get("difficulty_profile", {}).get("difficulty", {}).get(level, {})


func debug_profile() -> Dictionary:
	return raw.get("difficulty_profile", {}).get("debug", {})


## Values for an entity (PZ-…, IT-…, SNAP-…) and level: "all" merged with the level block.
## Release profile falls back to test while release values are not chosen yet.
func values(id: String, level: String) -> Dictionary:
	var prof: Dictionary = raw.get("values", {}).get(values_profile, {})
	if typeof(prof) != TYPE_DICTIONARY or not prof.has(id):
		prof = raw.get("values", {}).get("test", {})
	var entry: Dictionary = prof.get(id, {})
	var out := {}
	if entry.has("all"):
		out.merge(entry["all"])
	for k in entry.keys():
		if not (k in LEVELS) and k != "all":
			out[k] = entry[k]
	if entry.has(level) and typeof(entry[level]) == TYPE_DICTIONARY:
		out.merge(entry[level], true)
	return out


## Resolves "PZ-GATE-01.pillars" for a level.
func value_path(path: String, level: String) -> Variant:
	var parts := path.split(".", false, 1)
	if parts.size() < 2:
		return null
	return values(parts[0], level).get(parts[1])


# ------------------------------------------------------------ text

## UI string by key in the language, with {param} substitution.
func ui(key: String, lang: String, params: Dictionary = {}) -> String:
	var s: Dictionary = raw.get("strings", {}).get(key, {})
	var text := ""
	if s.is_empty():
		text = "[%s]" % key
	else:
		var v: Variant = s.get(lang)
		if v == null:
			v = s.get("ru", "[%s]" % key)
			if lang != "ru":
				text = "[%s] " % lang.to_upper()
		text += str(v)
	return _lang_fill(fill(fill(text, params), zone_text_params()), lang)


## Line text in the language. Missing EN → RU with "[EN]" mark; missing RU → [TEXT NEEDED: id].
## Lines with template_<lang> use the template when params are given (values differ per level).
func line_text(id: String, lang: String, params: Dictionary = {}) -> String:
	var ln := line(id)
	if ln.is_empty():
		return "[LINE MISSING: %s]" % id
	var text: Variant = null
	if not params.is_empty():
		text = ln.get("template_" + lang)
	if text == null:
		text = ln.get("text_" + lang)
	var mark := ""
	if text == null and lang != "ru":
		text = ln.get("template_ru") if not params.is_empty() and ln.get("template_ru") != null else ln.get("text_ru")
		mark = "[%s] " % lang.to_upper()
	if text == null:
		return "[TEXT NEEDED: %s]" % id
	return mark + _lang_fill(fill(fill(str(text), params), zone_text_params()), lang)


## Zone 8: a param whose words are in the language of the text — Tarn's order of the boxes ({song_order},
## DLG-TARN-1893-003, the card CL-SONG-ORDER), by name or by what they are (slice-08-texts 12.1).
func _lang_fill(text: String, lang: String) -> String:
	if text.contains("{song_order}") and text_level != "" and raw.has("slice8"):
		text = text.replace("{song_order}", Zone8.song_order(self, text_level,
			func(k: String, pp: Dictionary) -> String: return ui(k, lang, pp)))
	if text.contains("{") and text_level != "":      # M-11: durations of the ticket in the language (text_params fmt duration)
		var defs: Dictionary = raw.get("text_params", {})
		for k in defs:
			if typeof(defs[k]) == TYPE_DICTIONARY and str(defs[k].get("fmt", "")) == "duration" and text.contains("{%s}" % k):
				var v: Variant = text_param_value(defs[k], text_level, lang)
				if v != null:
					text = text.replace("{%s}" % k, str(v))
	if text.contains("{route_words}") and text_level != "" and raw.has("slice11"):
		text = text.replace("{route_words}", Zone11.route_words(self, text_level, lang))   # zone 11: CL-FORK-ROUTE
	if text.contains("{lock_steps}") and text_level != "" and raw.has("slice12"):
		text = text.replace("{lock_steps}", Zone12Puzzles.lock_steps(self, text_level, lang))   # zone 12: CL-LOCK-MODE
	return text


static func fill(text: String, params: Dictionary) -> String:
	var out := text
	for k in params.keys():
		out = out.replace("{%s}" % k, str(params[k]))
	return out


## Zone 3 (slice-03-spec 10.1): numbers of the texts that come from values ({iou_sum}, {money}, {plans_date},
## {shelf_label}, {safe_code}, {pocketed}, {veronica_year}, the debts) — filled into every UI string and line after
## the explicit params. The level is the one of the game in play (GameState sets text_level).
var text_level := ""
var _text_params: Dictionary = {}


func zone_text_params() -> Dictionary:
	if text_level == "":
		return {}
	var key := values_profile + ":" + text_level
	if not _text_params.has(key):
		# M-11 (QA zone 10 r1): the numbers of the notebook cards and texts (values/text_params.yaml: name → values path)
		_text_params[key] = card_text_params(text_level)
		if not raw.has("slice3"):
			return _text_params[key]
		_text_params[key].merge(Zone3.text_params(self, text_level))
		if raw.has("slice4"):                 # zone 4: the journal, the vial, the bag times (slice-04-spec 10.1)
			_text_params[key].merge(Zone4.text_params(self, text_level))
		if raw.has("slice7"):                 # zone 7: the years of the tower photographs (slice-07-spec 10.1, ARCH-05)
			_text_params[key].merge(Zone7.text_params(self, text_level))
		if raw.has("slice8"):                 # zone 8: the carbon, the telephone, the letters (slice-08-spec 10.1)
			_text_params[key].merge(Zone8.text_params(self, text_level))
		if raw.has("slice9"):                 # zone 9: Veronica's contract sum (slice-09-spec 10.1)
			_text_params[key].merge(Zone9.text_params(self, text_level))
		if raw.has("slice10"):                # zone 10: lunch, Felix back, the gate mark, the steam outlets (slice-10-spec 9, 10.4)
			_text_params[key].merge(Zone10.text_params(self, text_level))
		if raw.has("slice11"):                # zone 11: the telegram, Felix «back» (slice-11-spec 6.8, 8.1)
			_text_params[key].merge(Zone11.text_params(self, text_level))
		if raw.has("slice12"):                # zone 12: the cutting's time {found_at} (slice-12-spec 10.1, decision 85)
			_text_params[key].merge(Zone12.text_params(self, text_level))
		if raw.has("slice13"):                # zone 13: {felix_reg_no}, {telegram_time} in the accusation (slice-13-spec 6.6)
			_text_params[key].merge(Zone13.text_params(self, text_level))
	return _text_params[key]


## Numbers of the texts from values (values/text_params.yaml → raw text_params: {name: "values.<ID>.<key>…" or
## {from, else, fmt}}) for a level: a list is joined with ", ", a whole float is written without ".0"; fmt time — the
## last HH:MM of the value. fmt duration depends on the language — _lang_fill. data_build checks that the texts write
## {name}, not the numbers (check_card_numbers, check_text_numbers).
func card_text_params(level: String) -> Dictionary:
	var p := {}
	var defs: Dictionary = raw.get("text_params", {})
	for k in defs:
		var spec: Variant = defs[k]
		if typeof(spec) == TYPE_DICTIONARY and str(spec.get("fmt", "")) == "duration":
			continue
		var v: Variant = text_param_value(spec, level, "")
		if v != null:
			p[str(k)] = v
	return p


## One text_params entry for a level and language (null — not on this level).
func text_param_value(spec: Variant, level: String, lang: String) -> Variant:
	var d: Dictionary = spec if typeof(spec) == TYPE_DICTIONARY else {"from": spec}
	var v: Variant = null
	for path in [d.get("from", "")] + Array(d.get("else", [])):
		v = values_at(str(path).trim_prefix("values.").replace("{level}", level), level)
		if v != null:
			break
	if v == null:
		return null
	match str(d.get("fmt", "")):
		"time":
			var re := RegEx.new()
			re.compile("\\d{1,2}:\\d{2}")
			var ms := re.search_all(str(v))
			return ms[ms.size() - 1].get_string() if not ms.is_empty() else null
		"duration":
			return fmt_duration(int(v), lang)
	if typeof(v) == TYPE_ARRAY:
		return ", ".join(PackedStringArray(Array(v).map(func(x: Variant) -> String: return Zone6.num(x))))
	return Zone6.num(v)


## «2 ч 45 мин» from minutes (ticket.fmt.duration {h} {m}); whole hours — ticket.fmt.duration_h, under an hour —
## ticket.fmt.duration_m (as TicketView.fmt_duration).
func fmt_duration(minutes: int, lang: String) -> String:
	var h := minutes / 60
	var m := minutes % 60
	var key := "ticket.fmt.duration"
	if m == 0:
		key = "ticket.fmt.duration_h"
	elif h == 0:
		key = "ticket.fmt.duration_m"
	return fill(str(raw.get("strings", {}).get(key, {}).get(lang if lang != "" else "ru", "")), {"h": h, "m": m})


## Resolves "SNAP-GATE-TAPE.marks_14" or a deeper "PZ-MUS-01.first_cylinder.year" for a level (a list item by index
## or by its id: "PZ-GATE-02.tape.segments.r12.from").
func values_at(path: String, level: String) -> Variant:
	var parts := path.split(".", false)
	if parts.size() < 2:
		return null
	var cur: Variant = values(parts[0], level)
	for i in range(1, parts.size()):
		if typeof(cur) == TYPE_DICTIONARY:
			cur = (cur as Dictionary).get(parts[i])
		elif typeof(cur) == TYPE_ARRAY and parts[i].is_valid_int() and int(parts[i]) < (cur as Array).size():
			cur = cur[int(parts[i])]
		elif typeof(cur) == TYPE_ARRAY:
			var found: Variant = null
			for x in cur:
				if typeof(x) == TYPE_DICTIONARY and str(x.get("id", "")) == parts[i]:
					found = x
					break
			cur = found
		else:
			return null
		if cur == null:
			return null
	return cur


# ------------------------------------------------------------ assets

## Real art (res://assets/<kind>/<name>.*) wins over placeholders (res://assets/placeholder/<kind>/<name>.png).
## v1.4: figure sprites over the panoramas (data/world/people_sprites.yaml, rendered by tools/render_people.sh):
## [{id, figure, anchor, vp, image, yaw, pitch, width_deg, height_deg}] — image in res://assets/people/.
func people_sprites(vp_id: String = "") -> Array:
	var all: Array = raw.get("people_sprites", [])
	return all if vp_id == "" else all.filter(func(s: Dictionary) -> bool: return s.get("vp") == vp_id)


func texture_path(kind: String, asset_name: String) -> String:
	for ext in ["png", "webp", "jpg"]:
		var p := "res://assets/%s/%s.%s" % [kind, asset_name, ext]
		if ResourceLoader.exists(p):
			return p
	var ph := "res://assets/placeholder/%s/%s.png" % [kind, asset_name]
	if ResourceLoader.exists(ph):
		return ph
	return ""


func texture(kind: String, asset_name: String) -> Texture2D:
	var p := texture_path(kind, asset_name)
	if p == "":
		return null
	return load(p) as Texture2D


## Service notes about placeholder art («знаки рисует игра», frame codes…) written by tools/gen_placeholders.py
## to res://assets/placeholder/captions.json. Shown only by the owner's debug overlay, never baked into pictures.
const PLACEHOLDER_CAPTIONS := "res://assets/placeholder/captions.json"
var _captions: Variant = null


func is_placeholder(kind: String, asset_name: String) -> bool:
	return texture_path(kind, asset_name).begins_with("res://assets/placeholder/")


func debug_caption(kind: String, asset_name: String, prefix: String = "") -> String:
	if _captions == null:
		_captions = {}
		if FileAccess.file_exists(PLACEHOLDER_CAPTIONS):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACEHOLDER_CAPTIONS))
			if typeof(parsed) == TYPE_DICTIONARY:
				_captions = parsed
	var parts: Array = []
	if prefix != "":
		parts.append(prefix)
	parts.append("%s/%s" % [kind, asset_name])
	if is_placeholder(kind, asset_name):
		parts.append("ЗАГЛУШКА / PLACEHOLDER")
		var note := str(_captions.get("%s/%s" % [kind, asset_name], ""))
		if note != "":
			parts.append(note)
	return " · ".join(parts)


## «Тест: начать с зоны» (owner, hotfix v3) — only a debug build with the test values profile; never in release.
static func test_entry_allowed(debug: bool, profile: String) -> bool:
	return debug and profile == "test"
