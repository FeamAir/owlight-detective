class_name HouseLife
extends RefCounted
## v2.1 «Живой дом» (slice_02.yaml `life`, texts 4.8, spec v2.1-D). Pure logic — tests/test_house_life.gd.
##   details  — a thing «just life» (Veronica's notebook, late asters, the cat…): a touch zone of the panorama (comes
##              with the new panoramas); the first touch says its line once, later touches only show the caption.
##              No «?» mark, no notebook entry.
##   ambient  — background phrases of a person in a viewpoint: a strip at the bottom, no subtitle window; not more
##              often than every_s [min, max] seconds, the lines in turn; skipped (not delayed) while a talk, a scene,
##              a line or a window is on — a background phrase never cuts into anything.
## One instance lives with the game screen (the timers are not saved: a new interval on every entry); the turn of
## the lines is saved in GameState.line_cycle («life.amb.<vp>.<npc>»).

var _vp := ""
var _timers := {}          # ambient index → seconds left


static func life(data: GameData) -> Dictionary:
	return data.raw.get("slice2", {}).get("life", {})


## The detail of a touch zone ({} if the zone is not a «just life» thing).
static func detail(data: GameData, hs_id: String) -> Dictionary:
	for d in life(data).get("details", []):
		if str(d.get("hotspot", "")) == hs_id:
			return d
	return {}


## A touch on a detail: its line the first time (flag life.<hotspot>), null afterwards (only the caption).
static func tap_detail(st: GameState, hs_id: String) -> Variant:
	var d := detail(st.data, hs_id)
	if d.is_empty() or not st.cond_ok(d.get("when")):
		return null
	if st.has("life." + hs_id):
		return null
	st.set_flag("life." + hs_id)
	return d.get("line")


static func _interval(spec: Dictionary, rng: RandomNumberGenerator) -> float:
	var e: Variant = spec.get("every_s", [180, 240])
	if typeof(e) == TYPE_ARRAY and e.size() >= 2:
		return rng.randf_range(float(e[0]), float(e[1]))
	return float(e)


## Advance the clocks of the viewpoint by dt. busy — a talk, a scene, a line on screen or waiting, a window, a
## puzzle. Returns {npc, line} when a background phrase is due now (and not busy), else {}.
func tick(st: GameState, vp: String, dt: float, busy: bool, rng: RandomNumberGenerator) -> Dictionary:
	if vp != _vp:
		_vp = vp
		_timers.clear()
	var amb: Array = life(st.data).get("ambient", [])
	var out := {}
	for i in amb.size():
		var a: Dictionary = amb[i]
		if str(a.get("vp", "")) != vp or not st.cond_ok(a.get("when")):
			_timers.erase(i)
			continue
		if not _timers.has(i):
			_timers[i] = _interval(a, rng)
			continue
		_timers[i] = float(_timers[i]) - dt
		if float(_timers[i]) > 0.0:
			continue
		_timers[i] = _interval(a, rng)          # due: the next one is a whole interval away, said or skipped
		if busy or not out.is_empty():
			continue                             # never cuts into a talk or a line: this one is skipped
		var lines: Array = a.get("lines", [])
		if lines.is_empty():
			continue
		var key := "life.amb.%s.%s" % [vp, str(a.get("npc", ""))]
		var k := (int(st.line_cycle.get(key, -1)) + 1) % lines.size()
		st.line_cycle[key] = k
		out = {"npc": str(a.get("npc", "")), "line": str(lines[k])}
	return out


## Seconds until the next background phrase of the viewpoint (tests, debug); INF if none.
func next_in(vp: String) -> float:
	if vp != _vp or _timers.is_empty():
		return INF
	var m := INF
	for v in _timers.values():
		m = minf(m, float(v))
	return m
