class_name TilesLogic
extends RefCounted
## PZ-LIV-01 (T07) «Изразцы камина» (slice-02-spec 5.3; values PZ-LIV-01): a 3×3 tile panel round the compass rose;
## a tile fits a socket when its four edges [top, right, bottom, left] continue the ornament of the neighbours
## (A arc, R ray, D rhomb, P plain, V wave — only the shard of another stove). On hard every tile lies turned and is
## turned by a tap. Tiles: one per gap (sign tiles — N, NE, E, SE; plain ones — the rest), plus the shard on hard.
## State: {placed: {socket: tile}, rot: {tile: quarter turns}}. Pure logic — tests/test_zone2_puzzles.gd.

const PANEL := ["NW", "N", "NE", "W", "", "E", "SW", "S", "SE"]   # 3×3, the rose in the centre


## Edges of a tile turned `r` quarter turns clockwise.
static func rot_edges(e: Array, r: int) -> Array:
	var out: Array = []
	for i in 4:
		out.append(e[posmod(i - r, 4)])
	return out


## Tiles of the level: [{id, edges, sign (or ""), shard}] — the id of a tile is the socket it belongs to.
static func tile_list(v: Dictionary) -> Array:
	var out: Array = []
	var edges: Dictionary = v.get("edges", {})
	var layout: Dictionary = v.get("layout", {})
	for s in v.get("gaps", []):
		out.append({"id": str(s), "edges": Array(edges.get(s, [])), "sign": str(layout.get(s, "")), "shard": false})
	var sh: Variant = v.get("shard")
	if typeof(sh) == TYPE_DICTIONARY:
		out.append({"id": "shard", "edges": Array(sh.get("edges", [])), "sign": "", "shard": true})
	return out


static func tile(v: Dictionary, id: String) -> Dictionary:
	for t in tile_list(v):
		if t["id"] == id:
			return t
	return {}


static func new_state(v: Dictionary) -> Dictionary:
	var rot := {}
	var start: Dictionary = v.get("start_rotation", {})
	for t in tile_list(v):
		rot[t["id"]] = int(start.get(t["id"], 0)) / 90 % 4
	return {"placed": {}, "rot": rot}


static func rotatable(v: Dictionary) -> bool:
	return not Dictionary(v.get("start_rotation", {})).is_empty()


## A tap on a loose tile (hard): a quarter turn clockwise.
static func turn(v: Dictionary, st: Dictionary, id: String) -> void:
	if rotatable(v):
		st["rot"][id] = (int(st["rot"].get(id, 0)) + 1) % 4


## Does the tile in its current rotation continue the ornament of the socket?
static func fits(v: Dictionary, st: Dictionary, id: String, socket: String) -> bool:
	var t := tile(v, id)
	if t.is_empty() or t["shard"]:
		return false
	var want: Array = v.get("edges", {}).get(socket, [])
	return rot_edges(t["edges"], int(st["rot"].get(id, 0))) == want


## Drop a tile into a socket: {ok, rule}. A tile that does not fit bounces back: wrong_socket (FB-LIV01-E1 on easy
## and normal), the shard — shard (FB-LIV01-H1 on hard). A taken socket ignores the drop.
static func drop(v: Dictionary, st: Dictionary, id: String, socket: String) -> Dictionary:
	if not (socket in Array(v.get("gaps", []))) or st["placed"].has(socket):
		return {"ok": false, "rule": ""}
	var t := tile(v, id)
	if t.is_empty():
		return {"ok": false, "rule": ""}
	if t["shard"]:
		return {"ok": false, "rule": "shard"}
	if not fits(v, st, id, socket):
		return {"ok": false, "rule": "wrong_socket"}
	st["placed"][socket] = id
	return {"ok": true, "rule": ""}


static func loose(v: Dictionary, st: Dictionary) -> Array:
	var out: Array = []
	for t in tile_list(v):
		if not (t["id"] in st["placed"].values()):
			out.append(t["id"])
	return out


## Solved: every gap holds its tile (the shard stays out).
static func solved(v: Dictionary, st: Dictionary) -> bool:
	return st["placed"].size() == Array(v.get("gaps", [])).size()


# ------------------------------------------------------------ v2.0 5.3: normal / hard check when every gap is full

static func check_each(v: Dictionary, level: String) -> bool:
	return str(v.get("check_at", {}).get(level, "all_filled")).begins_with("each")


## Normal / hard: a tile goes into any empty gap (no answer yet).
static func drop_free(v: Dictionary, st: Dictionary, id: String, socket: String) -> bool:
	if not (socket in Array(v.get("gaps", []))) or st["placed"].has(socket) or tile(v, id).is_empty():
		return false
	for k in st["placed"].keys():
		if str(st["placed"][k]) == id:
			st["placed"].erase(k)
	st["placed"][socket] = id
	return true


## All gaps filled: {ok, rule}. Wrong → the lamp stays dark (normal) / the tiles fall to the hearth (hard); either
## way they come off (the caller clears placed and pauses).
static func check_all(v: Dictionary, st: Dictionary) -> Dictionary:
	for sock in st["placed"]:
		var id := str(st["placed"][sock])
		if tile(v, id).get("shard", false):
			return {"ok": false, "rule": "shard"}
		if not fits(v, st, id, str(sock)):
			return {"ok": false, "rule": "wrong_socket"}
	return {"ok": true, "rule": ""}
