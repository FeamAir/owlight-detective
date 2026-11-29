class_name RingsLogic
extends RefCounted
## PZ-DIN-01 (T05) «Буфет с кольцами» (slice-02-spec 5.6; values PZ-DIN-01): three rings of 8 segments; the window on
## top shows one segment of each (index 0 at the start); a clockwise click brings the next segment. Pins (links):
## turning the drive ring turns the driven one by the same clicks (dir +1) or backwards (dir −1). The lock opens by
## itself when the window shows Tarn's border (target). Positions [outer, middle, inner]. Pure logic.

const RINGS := ["outer", "middle", "inner"]


static func size(v: Dictionary) -> int:
	return Array(v.get("rings", {}).get("outer", [])).size()


static func window(v: Dictionary, pos: Array) -> Array:
	var out: Array = []
	for i in 3:
		var ring: Array = v["rings"][RINGS[i]]
		out.append(str(ring[posmod(int(pos[i]), ring.size())]))
	return out


static func is_open(v: Dictionary, pos: Array) -> bool:
	var n := size(v)
	for i in 3:
		if posmod(int(pos[i]), n) != posmod(int(v["target"][i]), n):
			return false
	return true


## Turn ring `ring` (0 outer, 1 middle, 2 inner) by `step` clicks; the pins drag the driven rings. Returns
## {open, rule}: rule middle_drift — the middle ring was right and a pin pulled it off (FB-DIN01-N2, normal);
## shelf_cup — the window shows the border of a cup from the shelf (FB-DIN01-E1 / N1); "" otherwise.
static func turn(v: Dictionary, pos: Array, ring: int, step: int) -> Dictionary:
	var n := size(v)
	var middle_was_right := posmod(int(pos[1]), n) == posmod(int(v["target"][1]), n)
	pos[ring] = posmod(int(pos[ring]) + step, n)
	var name: String = RINGS[ring]
	for ln in v.get("links", []):
		if str(ln.get("drive", "")) == name:
			var j := RINGS.find(str(ln.get("driven", "")))
			if j >= 0:
				pos[j] = posmod(int(pos[j]) + step * int(ln.get("dir", 1)), n)
	if is_open(v, pos):
		return {"open": true, "rule": ""}
	var rule := ""
	if ring != 1 and middle_was_right and posmod(int(pos[1]), n) != posmod(int(v["target"][1]), n):
		var others_right := posmod(int(pos[0]), n) == posmod(int(v["target"][0]), n) \
			and posmod(int(pos[2]), n) == posmod(int(v["target"][2]), n)
		if others_right:
			rule = "middle_drift"
	if shelf_cup(v, pos) >= 0:
		rule = "shelf_cup"
	return {"open": false, "rule": rule}


## Index of the shelf cup whose border the window shows, −1 if none.
static func shelf_cup(v: Dictionary, pos: Array) -> int:
	var w := window(v, pos)
	var cups: Array = v.get("cups", [])
	for i in cups.size():
		if cups[i] != null and Array(cups[i]) == w:
			return i
	return -1


## Easy: a little flag drops at a ring that is right (values flags: true).
static func ring_right(v: Dictionary, pos: Array, ring: int) -> bool:
	var n := size(v)
	return posmod(int(pos[ring]), n) == posmod(int(v["target"][ring]), n)


## Shortest clicks of each ring for the debug build / tests: a solving sequence [[ring, step]…] (BFS).
static func solve_path(v: Dictionary) -> Array:
	var start := [0, 0, 0]
	var key := func(p: Array) -> String: return "%d,%d,%d" % [p[0], p[1], p[2]]
	var prev := {key.call(start): null}
	var q: Array = [start]
	while not q.is_empty():
		var cur: Array = q.pop_front()
		if is_open(v, cur):
			var path: Array = []
			var k: String = key.call(cur)
			while prev[k] != null:
				path.push_front(prev[k]["move"])
				k = prev[k]["from"]
			return path
		for r in 3:
			for s in [1, -1]:
				var nxt := cur.duplicate()
				turn(v, nxt, r, s)
				var nk: String = key.call(nxt)
				if not prev.has(nk):
					prev[nk] = {"from": key.call(cur), "move": [r, s]}
					q.append(nxt)
	return []
