class_name WiringLogic
extends RefCounted
## PZ-KIT-01 (T17) «Звонок без звонившего» on data (slice-02-spec 5.1; values PZ-KIT-01): a grid of jumper tiles behind
## the bell board. S = straight «│», C = corner «└»; rotation — quarter turns clockwise; fixed tiles sit on a screw.
## The bell rings only when the copper runs from the battery (source row, west) to the bell (sink row, east).
## Cells are Vector2i(row, col), 1-based as in the values. Pure logic — tests/test_zone2_puzzles.gd.

const SIDES := ["N", "E", "S", "W"]
const DELTA := {"N": Vector2i(-1, 0), "E": Vector2i(0, 1), "S": Vector2i(1, 0), "W": Vector2i(0, -1)}
const OPP := {"N": "S", "S": "N", "E": "W", "W": "E"}


static func cell(key: String) -> Vector2i:
	var rc := key.trim_prefix("r").split("c")
	return Vector2i(int(rc[0]), int(rc[1]))


static func key_of(c: Vector2i) -> String:
	return "r%dc%d" % [c.x, c.y]


static func grid(v: Dictionary) -> Vector2i:
	var g: Array = v.get("grid", [4, 4])
	return Vector2i(int(g[0]), int(g[1]))


## {cell: {kind, rot0, fixed}}
static func tiles(v: Dictionary) -> Dictionary:
	var out := {}
	var fixed: Array = v.get("fixed", [])
	for k in v.get("tiles", {}):
		var t: Array = v["tiles"][k]
		out[cell(k)] = {"kind": str(t[0]), "rot0": int(t[1]), "fixed": fixed.has(k)}
	return out


## Rotations as the puzzle starts (the values' tile rotations): {cell: rot}.
static func start_rotations(v: Dictionary) -> Dictionary:
	var out := {}
	var t := tiles(v)
	for c in t:
		out[c] = int(t[c]["rot0"])
	return out


## Sides joined by a tile: S «│» = N,S; C «└» = N,E — turned `rot` quarters clockwise.
static func sides(kind: String, rot: int) -> Array:
	var base: Array = ["N", "S"] if kind == "S" else ["N", "E"]
	var out: Array = []
	for s in base:
		out.append(SIDES[(SIDES.find(s) + rot) % 4])
	return out


static func source(v: Dictionary) -> Dictionary:
	var g := grid(v)
	var s: Dictionary = v.get("source", {})
	return {"cell": Vector2i(int(s.get("row", 1)), 1 if str(s.get("side", "W")) == "W" else g.y), "side": str(s.get("side", "W"))}


static func sink(v: Dictionary) -> Dictionary:
	var g := grid(v)
	var s: Dictionary = v.get("sink", {})
	return {"cell": Vector2i(int(s.get("row", 1)), g.y if str(s.get("side", "E")) == "E" else 1), "side": str(s.get("side", "E"))}


## Follows the copper from the battery with the current rotations: {closed, cells (lit, in order), break_at}.
## break_at — the cell where the current stops (no tile, or the tile does not take the wire in); Vector2i(-1, -1)
## when the bell rings.
static func trace(v: Dictionary, rots: Dictionary) -> Dictionary:
	var t := tiles(v)
	var g := grid(v)
	var src := source(v)
	var snk := sink(v)
	var c: Vector2i = src["cell"]
	var entry: String = src["side"]
	var lit: Array = []
	var guard := 0
	while guard < 200:
		guard += 1
		if not t.has(c) or lit.has(c):
			return {"closed": false, "cells": lit, "break_at": c}
		var s := sides(str(t[c]["kind"]), int(rots.get(c, t[c]["rot0"])))
		if not s.has(entry):
			return {"closed": false, "cells": lit, "break_at": c}
		lit.append(c)
		var ex: String = s[1] if s[0] == entry else s[0]
		if c == snk["cell"] and ex == snk["side"]:
			return {"closed": true, "cells": lit, "break_at": Vector2i(-1, -1)}
		var n: Vector2i = c + DELTA[ex]
		if n.x < 1 or n.y < 1 or n.x > g.x or n.y > g.y:
			return {"closed": false, "cells": lit, "break_at": c}
		c = n
		entry = OPP[ex]
	return {"closed": false, "cells": lit, "break_at": c}


static func is_closed(v: Dictionary, rots: Dictionary) -> bool:
	return bool(trace(v, rots)["closed"])


## A tap on a tile: turns it a quarter clockwise. Returns {turned, rule}: rule fixed_tile — on a screw (FB-KIT01-E1).
static func tap(v: Dictionary, rots: Dictionary, c: Vector2i) -> Dictionary:
	var t := tiles(v)
	if not t.has(c):
		return {"turned": false, "rule": ""}
	if bool(t[c]["fixed"]):
		return {"turned": false, "rule": "fixed_tile"}
	rots[c] = (int(rots.get(c, t[c]["rot0"])) + 1) % 4
	return {"turned": true, "rule": ""}


## «Проверка»: correct when the circuit is closed, else open_circuit.
static func classify(v: Dictionary, rots: Dictionary) -> String:
	return "correct" if is_closed(v, rots) else "open_circuit"


## The rotations of the values' solution (tests, the debug build).
static func solution_rotations(v: Dictionary) -> Dictionary:
	var out := start_rotations(v)
	for k in v.get("solution", {}):
		out[cell(k)] = int(v["solution"][k])
	return out


## The «лишний провод» of the spec: the fixed clean segment with fresh solder at the right edge (the spark runs down
## its wire to the cellar on success) — the last column of the sink row, drawn by the screen.
static func spare_wire_cell(v: Dictionary) -> Vector2i:
	return sink(v)["cell"]
