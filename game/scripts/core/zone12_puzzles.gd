class_name Zone12Puzzles
extends RefCounted
## Rules of the zone-12 puzzles (docs/levels/slice-12-spec.md v0.2, 6.1–6.8; brief 85) — the same as the solvers of
## tools/zone12_data.py (tests/test_zone12.gd compares them on the values):
##   QUIET-01 «Дверь Тихой камеры» — four discs round the owl; the base of IT-OWL read from above: [s1, s4, s3, s2];
##   QUIET-02 «Записки на стене»   — two-hand dials: left = the sign (11 the same, 12 the end), right = the action;
##                                   a crossed line counts only when [11, 11] follows it;
##   MECH-01 «Передача»            — a coupling «через шестерню» where the direction changes; the missing wheel 2d − z1;
##   MECH-02 «Высокий рычаг»       — the hook pole (item gate, no mistake);
##   MECH-04 «Башенные часы»       — the hour of the cutting (DOC-CLIP-001.all.found_at) on a 12-hour face;
##   MECH-03 «Режим „замок“»       — levers (a ratchet), wheels (clicks 0–3), links that push, stops that hold;
##   MECH-05 «Колокола»            — the melody of PZ-HALL-01 by colour → the handle under that bell.

const SIGNS := ["owl", "key", "gear", "moon", "feather", "pendulum", "star", "wave"]   # signs.yaml 1–8
const RIGHT := {12: "up", 6: "down", 3: "right", 9: "left"}
const COLOR_SHAPE := {"red": "circle", "yellow": "square", "green": "triangle", "blue": "diamond", "white": "hexagon"}
const WHEEL_MAX := 3


static func _strs(a: Variant) -> Array:
	var out: Array = []
	if typeof(a) == TYPE_ARRAY:
		for x in a:
			out.append(str(x))
	return out


static func sign_of(n: int) -> String:
	return SIGNS[n - 1] if n >= 1 and n <= SIGNS.size() else ""


# ------------------------------------------------------------ QUIET-01 (6.1)

static func quiet01_answer(data: GameData, level: String) -> Array:
	var s := _strs(data.values("IT-OWL", level).get("owl_base_signs", []))
	return [s[0], s[3], s[2], s[1]] if s.size() == 4 else []


## {ok, right: [bool…]} — the discs P1…P4 (beak, right, tail, left).
static func quiet01_check(data: GameData, level: String, discs: Array) -> Dictionary:
	var ans := quiet01_answer(data, level)
	var right: Array = []
	for i in ans.size():
		right.append(i < discs.size() and str(discs[i]) == str(ans[i]))
	return {"ok": not right.has(false) and ans.size() == 4, "right": right}


# ------------------------------------------------------------ QUIET-02 (6.3)

static func parse_line(ln: Variant) -> Dictionary:
	var a: Array = ln if typeof(ln) == TYPE_ARRAY else [ln]
	var crossed := a.size() > 2 and str(a[2]).to_lower() == "x"
	return {"l": int(a[0]), "r": int(a[1]) if a.size() > 1 else -1, "x": crossed}


## The rules of 6.3 → {ok, actions: [[sign, dir]…], confirmed: [i…], ignored: [i…]}.
static func quiet02_decode(lines: Array) -> Dictionary:
	var acts: Array = []
	var conf: Array = []
	var ign: Array = []
	var last := ""
	var i := 0
	var L: Array = lines.map(func(x: Variant) -> Dictionary: return parse_line(x))
	while i < L.size():
		var ln: Dictionary = L[i]
		if int(ln["l"]) == 12 and int(ln["r"]) == -1:
			return {"ok": true, "actions": acts, "confirmed": conf, "ignored": ign}
		if ln["x"]:
			var nxt: Dictionary = L[i + 1] if i + 1 < L.size() else {}
			var confirmed: bool = not nxt.is_empty() and int(nxt["l"]) == 11 and int(nxt["r"]) == 11 and not nxt["x"]
			var sg := last if int(ln["l"]) == 11 else sign_of(int(ln["l"]))
			if confirmed:
				if sg == "" or not RIGHT.has(int(ln["r"])):
					return {"ok": false, "actions": acts, "confirmed": conf, "ignored": ign}
				acts.append([sg, RIGHT[int(ln["r"])]])
				last = sg
				conf.append(i)
				i += 2
				continue
			ign.append(i)
			i += 1
			continue
		if int(ln["l"]) == 11 and int(ln["r"]) == 11:
			return {"ok": false, "actions": acts, "confirmed": conf, "ignored": ign}
		var s2 := last if int(ln["l"]) == 11 else sign_of(int(ln["l"]))
		if s2 == "" or not RIGHT.has(int(ln["r"])):
			return {"ok": false, "actions": acts, "confirmed": conf, "ignored": ign}
		acts.append([s2, RIGHT[int(ln["r"])]])
		last = s2
		i += 1
	return {"ok": false, "actions": acts, "confirmed": conf, "ignored": ign}


static func quiet02_answer(data: GameData, level: String) -> Array:
	return quiet02_decode(data.values("PZ-QUIET-02", level).get("lines", []))["actions"]


## sockets: [[sign, dir]…] written by the player → {ok, right: [bool…]}.
static func quiet02_check(data: GameData, level: String, sockets: Array) -> Dictionary:
	var ans := quiet02_answer(data, level)
	var right: Array = []
	for i in ans.size():
		var ok: bool = i < sockets.size() and typeof(sockets[i]) == TYPE_ARRAY and sockets[i].size() == 2 \
			and str(sockets[i][0]) == str(ans[i][0]) and str(sockets[i][1]) == str(ans[i][1])
		right.append(ok)
	return {"ok": sockets.size() == ans.size() and not right.has(false), "right": right}


## {lock_steps} of CL-LOCK-MODE in the language: «перо: опустить; ключ: поднять; …».
static func lock_steps(data: GameData, level: String, lang: String) -> String:
	var parts: Array = []
	for a in quiet02_answer(data, level):
		parts.append("%s: %s" % [data.ui("sign." + str(a[0]), lang), data.ui("pz.quiet02.act." + str(a[1]), lang)])
	return (data.ui("pz.quiet02.join", lang).strip_edges() + " ").join(parts)


# ------------------------------------------------------------ MECH-01 (6.4)

static func mech01_drive(data: GameData, level: String) -> String:
	var t: Variant = data.values("PZ-BOIL-01", level).get("tower", {})
	return str(t.get("dir", "")) if typeof(t) == TYPE_DICTIONARY else ""


static func mech01_answer(data: GameData, level: String) -> Array:
	var prev := mech01_drive(data, level)
	var out: Array = []
	for p in data.values("PZ-MECH-01", level).get("pawls", []):
		out.append("I" if str(p) != prev else "D")
		prev = str(p)
	return out


static func mech01_wheel(data: GameData, level: String) -> int:
	var gap: Dictionary = data.values("PZ-MECH-01", level).get("gap", {})
	return 2 * int(gap.get("d", 0)) - int(gap.get("z1", 0))


## couplings: ["D"|"I"…], wheel: the teeth taken from the tray → {ok, right: [bool…], wheel_ok}.
static func mech01_check(data: GameData, level: String, couplings: Array, wheel: int) -> Dictionary:
	var ans := mech01_answer(data, level)
	var right: Array = []
	for i in ans.size():
		right.append(i < couplings.size() and str(couplings[i]) == str(ans[i]))
	var wok := wheel == mech01_wheel(data, level)
	return {"ok": not right.has(false) and wok and couplings.size() == ans.size(), "right": right, "wheel_ok": wok}


# ------------------------------------------------------------ MECH-04 (6.6)

## The hour of the cutting on a 12-hour face: [hour 1–12, minute].
static func mech04_answer(data: GameData, level: String) -> Array:
	var s := str(data.values("DOC-CLIP-001", level).get("found_at", "12:00"))
	var h := int(s.get_slice(":", 0)) % 12
	return [12 if h == 0 else h, int(s.get_slice(":", 1))]


## minutes: the minute hand moved from the start (12:00), any sign → the face shows [hour, minute].
static func mech04_face(data: GameData, level: String, minutes: int) -> Array:
	var st := str(data.values("PZ-MECH-04", level).get("start", "12:00"))
	var t := (int(st.get_slice(":", 0)) % 12) * 60 + int(st.get_slice(":", 1)) + minutes
	t = posmod(t, 12 * 60)
	var h := t / 60
	return [12 if h == 0 else h, t % 60]


static func mech04_check(data: GameData, level: String, minutes: int) -> Dictionary:
	var f := mech04_face(data, level, minutes)
	var a := mech04_answer(data, level)
	return {"ok": f == a, "hour_ok": int(f[0]) == int(a[0]), "minute_ok": int(f[1]) == int(a[1])}


# ------------------------------------------------------------ MECH-03 (6.7)

static func _pairs(a: Variant) -> Dictionary:
	var out := {}
	for x in (a if typeof(a) == TYPE_ARRAY else []):
		out[str(x[0])] = str(x[1])
	return out


static func panel(data: GameData, level: String) -> Dictionary:
	var v := data.values("PZ-MECH-03", level)
	var links: Array = []
	for l in v.get("links", []):
		links.append({"by": [str(l["by"][0]), str(l["by"][1])], "moves": [str(l["moves"][0]), str(l["moves"][1])]})
	var stops: Array = []
	for s in v.get("stops", []):
		stops.append({"sign": str(s["sign"]), "when": s["when"]})
	return {"levers": _pairs(v.get("levers", [])), "wheels": _pairs(v.get("wheels", [])), "links": links, "stops": stops}


## Every lever and wheel signs in the order of the panel (levers first).
static func panel_order(p: Dictionary) -> Array:
	return Array(p["levers"].keys()) + Array(p["wheels"].keys())


static func panel_start(p: Dictionary) -> Dictionary:
	var st := {}
	for s in panel_order(p):
		st[s] = 0
	return st


static func _held(p: Dictionary, st: Dictionary, sign: String) -> bool:
	for s in p["stops"]:
		if str(s["sign"]) != sign:
			continue
		var w: Dictionary = s["when"]
		var ws := str(w.get("sign", ""))
		if w.has("clicks") and int(st.get(ws, 0)) >= int(w["clicks"]):
			return true
		if bool(w.get("moved", false)) and int(st.get(ws, 0)) >= 1 and p["levers"].has(ws):
			return true
	return false


## A lever moved (a ratchet: once) or a wheel clicked (up to 3); the links push their targets unless a stop holds them.
## → {state, pushed: [[sign, pos]…]}.
static func panel_move(p: Dictionary, st0: Dictionary, sign: String) -> Dictionary:
	var st := st0.duplicate()
	var pushed: Array = []
	var first: Array = []
	if p["levers"].has(sign):
		if int(st[sign]) >= 1:
			return {"state": st, "pushed": pushed}
		st[sign] = 1
		first = [sign, str(p["levers"][sign])]
	elif p["wheels"].has(sign):
		if int(st[sign]) >= WHEEL_MAX:
			return {"state": st, "pushed": pushed}
		st[sign] = int(st[sign]) + 1
		first = [sign, str(p["wheels"][sign])]             # v0.4: a wheel's link pushes at each click
	else:
		return {"state": st, "pushed": pushed}
	var queue: Array = [first]
	var seen: Array = []
	while not queue.is_empty():
		var sd: Array = queue.pop_front()
		for ln in p["links"]:
			if ln["by"] != sd or seen.has(sd):
				continue
			var t := str(ln["moves"][0])
			var td := str(ln["moves"][1])
			if not p["levers"].has(t) or _held(p, st, t):
				continue
			var pos := 1 if td == str(p["levers"][t]) else 0
			if int(st[t]) != pos:
				st[t] = pos
				pushed.append([t, pos])
				if pos == 1:
					queue.append([t, td])
		seen.append(sd)
	return {"state": st, "pushed": pushed}


## The target of the «lock» list (CL-LOCK-MODE): each listed lever moved, each wheel clicked as often as listed.
static func panel_target(data: GameData, level: String) -> Dictionary:
	var p := panel(data, level)
	var t := panel_start(p)
	for a in quiet02_answer(data, level):
		var s := str(a[0])
		if p["levers"].has(s):
			t[s] = 1
		elif p["wheels"].has(s):
			t[s] = int(t[s]) + 1
	return t


static func panel_run(p: Dictionary, order: Array) -> Dictionary:
	var st := panel_start(p)
	for s in order:
		st = panel_move(p, st, str(s))["state"]
	return st


static func mech03_check(data: GameData, level: String, st: Dictionary) -> Dictionary:
	var want := panel_target(data, level)
	var right := {}
	for s in want:
		right[s] = int(st.get(s, 0)) == int(want[s])
	return {"ok": not right.values().has(false), "right": right}


# ------------------------------------------------------------ MECH-05 (6.8)

static func melody_colors(data: GameData, level: String) -> Array:
	var out: Array = []
	for n in data.values("PZ-HALL-01", level).get("melody", []):
		out.append(str(n[0]) if typeof(n) == TYPE_ARRAY else str(n))
	return out


## The handles 1–5 to pull in order (the handle whose bell has the note's colour).
static func mech05_answer(data: GameData, level: String) -> Array:
	var keys := _strs(data.values("PZ-MECH-05", level).get("keys", []))
	var out: Array = []
	for c in melody_colors(data, level):
		out.append(keys.find(c) + 1)
	return out


## The handle's shift (6.8, v0.3): handle k (0-based) rings the bell (k + shift) mod 5 of the ring.
static func shift(data: GameData, level: String) -> int:
	return int(data.values("PZ-MECH-05", level).get("shift", 0))


## The bells round the belfry from the bell over the stair (position 0), clockwise seen from below:
## bells[(k + shift) mod 5] = keys[k] (zone12_data.bells_ring).
static func bells_ring(data: GameData, level: String) -> Array:
	var keys := _strs(data.values("PZ-MECH-05", level).get("keys", []))
	var out: Array = []
	out.resize(keys.size())
	for k in keys.size():
		out[(k + shift(data, level)) % keys.size()] = keys[k]
	return out


## The bell (0-based ring position) that handle i (1-based) rings.
static func bell_of(data: GameData, level: String, i: int) -> int:
	return (i - 1 + shift(data, level)) % 5


## The shape on handle i (1-based): easy — the shape of the hammer its wire rings; normal, hard — none.
static func handle_shape(data: GameData, level: String, i: int) -> String:
	var v := data.values("PZ-MECH-05", level)
	if str(v.get("handle_marks", "none")) != "shape":
		return ""
	return str(COLOR_SHAPE.get(_strs(v.get("keys", []))[i - 1], ""))


## The wires: easy, normal — seen from each handle up to its bell; hard — into the casing (the wiring plate on it).
static func wires_visible(data: GameData, level: String) -> bool:
	return str(data.values("PZ-MECH-05", level).get("wires", "visible")) == "visible"


static func mech05_check(data: GameData, level: String, pulls: Array) -> Dictionary:
	var ans := mech05_answer(data, level)
	var right: Array = []
	for i in ans.size():
		right.append(i < pulls.size() and int(pulls[i]) == int(ans[i]))
	return {"ok": pulls.size() == ans.size() and not right.has(false), "right": right}


# ------------------------------------------------------------ the whole answers (screens, tests, smoke)

## The whole answer in the form of set_answer (tests, smoke, the review of a solved screen).
static func solution(data: GameData, id: String, lvl: String) -> Variant:
	match id:
		"PZ-QUIET-01":
			return quiet01_answer(data, lvl)
		"PZ-QUIET-02":
			return quiet02_answer(data, lvl)
		"PZ-MECH-01":
			return {"couplings": mech01_answer(data, lvl), "wheel": mech01_wheel(data, lvl)}
		"PZ-MECH-02":
			return "IT-HOOK-POLE"
		"PZ-MECH-04":
			var a := mech04_answer(data, lvl)
			var f := mech04_face(data, lvl, 0)
			return (int(a[0]) % 12 * 60 + int(a[1])) - (int(f[0]) % 12 * 60 + int(f[1]))
		"PZ-MECH-03":
			return panel_target(data, lvl)
		"PZ-MECH-05":
			return mech05_answer(data, lvl)
	return null


## A wrong whole answer of the same form (tests: the pause and the clearing).
static func mistake(data: GameData, id: String, lvl: String) -> Variant:
	var s: Variant = solution(data, id, lvl)
	match id:
		"PZ-QUIET-01":
			return [s[1], s[0], s[2], s[3]]
		"PZ-QUIET-02":
			var m: Array = Array(s).duplicate(true)
			m[0] = [m[0][0], "left" if str(m[0][1]) != "left" else "right"]
			return m
		"PZ-MECH-01":
			var c: Array = Array(s["couplings"]).duplicate()
			c[0] = "I" if str(c[0]) == "D" else "D"
			return {"couplings": c, "wheel": s["wheel"]}
		"PZ-MECH-02":
			return "IT-OWL"
		"PZ-MECH-04":
			return int(s) + 60
		"PZ-MECH-03":
			return panel_start(panel(data, lvl))
		"PZ-MECH-05":
			var p: Array = Array(s).duplicate()
			p[0] = posmod(int(p[0]), 5) + 1
			return p
	return null
