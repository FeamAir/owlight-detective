class_name SaveCode
extends RefCounted
## Owner's test run (the director, decision on the save code): the whole state as a short text code — the owner
## sends it with a note, a new build loads it and he goes on from the same place. Test builds only: values
## DEBUG-TOOLS.save_code (test.yaml true, release.yaml false) — remove the flag and both buttons go.
##
## Code: "OWL<format>-<base64 of the gzip of the JSON payload>-<first 8 hex of md5 of that base64>".
## Payload (format 2): {f, save: GameState.to_dict(), lang, vp_at: {location, page, u, v},
##                      known: {nodes: [...], events: [...]}, fp: {puzzle with progress: fingerprint of its values}}
## Format 1 (first draft): {f, save, lang} — migrated: no build info, so no «new in this build» and no fingerprints.
## Between builds (apply): nothing passed is reset. Unknown IDs are skipped, a vanished viewpoint goes to the nearest
## known one of the same place, a puzzle keeps solved / unsolved by its ID (its half-done input is dropped only when its
## values changed), and a puzzle or event new in this build inside the part already passed is counted done — all
## written to the returned log (and by Game.load_code to user://save_code_log.txt).
## Python twin: game/tools/save_code.py (decode a code to JSON and back).

const FORMAT := 2
const PREFIX := "OWL"
## The arrays of the state whose entries are IDs of a data collection.
const ID_LISTS := {"inventory": "items", "clues": "clues", "documents": "documents", "snapshots": "snapshots",
	"codes": "codes", "questions": "questions"}


## The buttons «Код сохранения» / «Загрузить код»: only where the values profile says so (test builds).
static func allowed(data: GameData) -> bool:
	return data != null and bool(data.values("DEBUG-TOOLS", "normal").get("save_code", false))


# ------------------------------------------------------------ encode

static func payload(st: GameState, lang: String) -> Dictionary:
	var data := st.data
	var pz_fp := {}
	for pz in st.puzzle_progress.keys():
		if not st.is_solved(str(pz)):
			pz_fp[str(pz)] = fingerprint(data, str(pz), st.difficulty)
	var nodes: Array = []
	for n in data.raw.get("progression", {}).get("nodes", []):
		nodes.append(str(n.get("id", "")))
	return {"f": FORMAT, "save": st.to_dict(), "lang": lang, "vp_at": vp_place(data, st.vp),
		"known": {"nodes": nodes, "events": data.ids("events")}, "fp": pz_fp}


static func encode(st: GameState, lang: String) -> String:
	return pack(payload(st, lang), FORMAT)


## Any dictionary to a code of the given format (tests: an old-format code).
static func pack(p: Dictionary, fmt: int) -> String:
	var raw := JSON.stringify(p).to_utf8_buffer()
	var b64 := Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_GZIP))
	return "%s%d-%s-%s" % [PREFIX, fmt, b64, b64.md5_text().substr(0, 8)]


## Where a viewpoint stands: its location and its point on its map page — to find the nearest one if it vanishes.
static func vp_place(data: GameData, vp: String) -> Dictionary:
	var loc := str(data.viewpoint(vp).get("location", ""))
	var page := str(data.raw.get("locations", {}).get(loc, {}).get("map", {}).get("page", "grounds"))
	var m: Dictionary = data.map_page_of(vp).get("viewpoints", {}).get(vp, {})
	return {"location": loc, "page": page, "u": float(m.get("u", -1.0)), "v": float(m.get("v", -1.0))}


## A puzzle's values on a level, hashed: another value in a new build → its half-done input no longer fits.
static func fingerprint(data: GameData, pz: String, level: String) -> String:
	return JSON.stringify(data.values(pz, level), "", true).md5_text().substr(0, 8)


# ------------------------------------------------------------ decode

## {ok, err, payload} — err is a key of the UI texts (savecode.err.*) plus a detail for the log.
static func decode(code: String) -> Dictionary:
	var c := ""
	for ch in code:                       # a chat may wrap the code or add spaces
		if not (ch in " \t\r\n"):
			c += ch
	var re := RegEx.create_from_string("^OWL(\\d+)-([A-Za-z0-9+/=]+)-([0-9a-f]{8})$")
	var m := re.search(c)
	if m == null:     # starts as a code but does not end as one — cut or changed in the chat
		return {"ok": false, "err": "savecode.err.damaged" if c.begins_with(PREFIX) else "savecode.err.format", "detail": "not an OWL code"}
	var fmt := int(m.get_string(1))
	var b64 := m.get_string(2)
	if b64.md5_text().substr(0, 8) != m.get_string(3):
		return {"ok": false, "err": "savecode.err.damaged", "detail": "checksum"}
	if fmt < 1 or fmt > FORMAT:
		return {"ok": false, "err": "savecode.err.version", "detail": "format %d" % fmt}
	var packed := Marshalls.base64_to_raw(b64)
	var raw := packed.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP) if packed.size() > 0 else PackedByteArray()
	var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8()) if raw.size() > 0 else null
	if typeof(parsed) != TYPE_DICTIONARY or typeof(parsed.get("save")) != TYPE_DICTIONARY:
		return {"ok": false, "err": "savecode.err.damaged", "detail": "payload"}
	return {"ok": true, "err": "", "payload": migrate(parsed, fmt)}


## Older formats up to the current one.
static func migrate(p: Dictionary, fmt: int) -> Dictionary:
	var out := p.duplicate(true)
	if fmt < 2:
		out["vp_at"] = {}
		out["known"] = {}                 # unknown: nothing is taken as «new in this build»
		out["fp"] = {}
	out["f"] = FORMAT
	return out


# ------------------------------------------------------------ apply

## {ok, err, state: GameState, lang, log: [lines]} — the payload into a state of this build.
static func apply(p: Dictionary, data: GameData) -> Dictionary:
	var st := GameState.new(data)
	var err := st.from_dict(p.get("save", {}))
	if err != "":
		return {"ok": false, "err": "savecode.err.version", "detail": err, "log": []}
	var log: Array = []
	# unknown IDs: skipped (an item, a clue … of the old build that this build does not have)
	for k in ID_LISTS:
		var coll: Dictionary = data.raw.get(ID_LISTS[k], {})
		var arr: Array = st.get(k)
		for id in arr.duplicate():
			if not coll.has(str(id)):
				arr.erase(id)
				log.append("skipped %s %s: not in this build" % [k, id])
	for k in ["puzzle_progress", "puzzle_stats"]:
		var dct: Dictionary = st.get(k)
		for id in dct.keys():
			if data.node(str(id)).is_empty():
				dct.erase(id)
				log.append("skipped %s %s: no such puzzle" % [k, id])
	# a half-done puzzle whose values changed: its input dropped, the puzzle stays as it was (unsolved)
	var fp: Dictionary = p.get("fp", {})
	for pz in st.puzzle_progress.keys():
		if fp.has(pz) and str(fp[pz]) != fingerprint(data, str(pz), st.difficulty):
			st.puzzle_progress.erase(pz)
			log.append("progress of %s dropped: its values changed (still unsolved)" % pz)
	# the place: a vanished viewpoint → the nearest known one of the same place
	if data.viewpoint(st.vp).is_empty():
		var to := nearest_vp(data, p.get("vp_at", {}))
		log.append("viewpoint %s not in this build → %s" % [st.vp, to])
		st.vp = to
	log.append_array(complete_passed(st, p.get("known", {})))
	return {"ok": true, "err": "", "state": st, "lang": str(p.get("lang", "")), "log": log}


## The known viewpoint nearest to a place: the same location first, then the same map page; else the start.
static func nearest_vp(data: GameData, at: Dictionary) -> String:
	var best := ""
	var best_d := INF
	for pass_ in ["location", "page"]:
		for id in data.ids("viewpoints"):
			var pl := vp_place(data, str(id))
			if str(pl[pass_]) != str(at.get(pass_, "?")):
				continue
			var d := Vector2(pl["u"], pl["v"]).distance_to(Vector2(float(at.get("u", 0)), float(at.get("v", 0))))
			if d < best_d:
				best_d = d
				best = str(id)
		if best != "":
			return best
	return str(data.slice().get("start", {}).get("then", {}).get("vp", "VP-GATE-1"))


## What lies inside the part already passed counts as passed (the owner must not go back):
## Only what is new in this build (not in the code's lists — a code without them, format 1, gets nothing): what was in
## the old build stays exactly as the owner left it (a «Тест: начать с зоны» start skips puzzles on purpose).
##  • a new puzzle that a solved one needs (requires.all_of), a new event that a solved one needs (requires.flags);
##  • a new puzzle in a zone before the latest zone with a solved puzzle.
## Repeated until nothing changes (a solve may give what another needs). Returns the log lines.
static func complete_passed(st: GameState, known: Dictionary) -> Array:
	var data := st.data
	var log: Array = []
	var old_nodes := {}
	for id in known.get("nodes", []):
		old_nodes[str(id)] = true
	var old_events := {}
	for id in known.get("events", []):
		old_events[str(id)] = true
	var nodes: Array = data.raw.get("progression", {}).get("nodes", [])
	var max_zone := -1
	for n in nodes:
		if n.get("kind") == "puzzle" and st.is_solved(str(n["id"])):
			max_zone = maxi(max_zone, _zone(n))
	for _i in 8:
		var changed := false
		for n in nodes:
			var nid := str(n["id"])
			if n.get("kind") == "puzzle" and st.is_solved(nid):
				var req: Variant = n.get("requires")
				if typeof(req) != TYPE_DICTIONARY:
					continue
				for dep in req.get("all_of", []):
					var dn := data.node(str(dep))
					if dn.get("kind") == "puzzle" and _is_new(str(dep), old_nodes) and not st.is_solved(str(dep)):
						st.solve(str(dep))
						log.append("counted solved %s: %s (solved) needs it" % [dep, nid])
						changed = true
				for f in req.get("flags", []):
					var ev := str(f).trim_prefix("ev.")
					if str(f).begins_with("ev.") and not old_events.is_empty() and not old_events.has(ev) \
							and not data.event(ev).is_empty() and not st.has(str(f)):
						st.set_flag(str(f))
						log.append("counted done %s: %s (solved) needs it" % [f, nid])
						changed = true
			elif n.get("kind") == "puzzle" and _is_new(nid, old_nodes) and _zone(n) < max_zone:
				st.solve(nid)
				log.append("counted solved %s: new in this build, zone %d is passed" % [nid, _zone(n)])
				changed = true
		if not changed:
			break
	return log


static func _is_new(id: String, old_nodes: Dictionary) -> bool:
	return not old_nodes.is_empty() and not old_nodes.has(id)


## A node's zone (zone 1 has none in the data).
static func _zone(n: Dictionary) -> int:
	return 1 if n.get("zone") == null else int(n["zone"])
