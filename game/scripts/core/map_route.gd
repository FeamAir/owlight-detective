class_name MapRoute
extends RefCounted
## «Как дойти» on the zone map (spec 14.7, круглый стол п. 10): no teleport — a tap on a place shows the shortest
## walk along the transition marks (BFS over viewpoints.exits) and the labels of the marks to follow, in order.
## Same on every level (it says how to get there, not what to do). Pure logic — tests/test_map_route.gd.


## Shortest path of viewpoints from → to (both included); [from] when equal; [] when unreachable.
static func path(data: GameData, from: String, to: String) -> Array:
	if from == to:
		return [from]
	var prev := {from: ""}
	var queue: Array = [from]
	while not queue.is_empty():
		var cur: String = queue.pop_front()
		for ex in data.viewpoint(cur).get("exits", []):
			var nx := str(ex.get("to", ""))
			if nx == "" or prev.has(nx) or data.viewpoint(nx).is_empty():
				continue
			prev[nx] = cur
			if nx == to:
				var out: Array = [to]
				var p := cur
				while p != "":
					out.push_front(p)
					p = str(prev[p])
				return out
			queue.append(nx)
	return []


## The exit of `from` that leads to `to` ({} if none).
static func exit_between(data: GameData, from: String, to: String) -> Dictionary:
	for ex in data.viewpoint(from).get("exits", []):
		if str(ex.get("to", "")) == to:
			return ex
	return {}


## Label keys of the marks to follow along a path (the exit's label_key, else the target's name vp.<VP>).
static func step_keys(data: GameData, p: Array) -> Array:
	var out: Array = []
	for i in range(p.size() - 1):
		var ex := exit_between(data, str(p[i]), str(p[i + 1]))
		out.append(str(ex["label_key"]) if ex.get("label_key") != null else "vp." + str(p[i + 1]))
	return out


## Direction text: «К фонтану → К озеру → К мосткам» (strings map.route.sep).
static func directions(data: GameData, p: Array, lang: String) -> String:
	var parts: Array = []
	for k in step_keys(data, p):
		parts.append(data.ui(k, lang))
	return data.ui("map.route.sep", lang).join(parts)


## The next viewpoint to walk to from `here` on the way to `target` ("" when there or no way).
static func next_step(data: GameData, here: String, target: String) -> String:
	var p := path(data, here, target)
	return str(p[1]) if p.size() >= 2 else ""
