class_name Zone8Puzzles
extends RefCounted
## Checks of the zone-8 puzzles (slice-08-spec v0.2, 6.1–6.7) on values; the same rules as the solvers of
## tools/zone8_data.py (data_build proves the answers unique and derivable). Every check returns
## {ok: bool, rule: String, params: {}} — rule is the feedback rule of the node (progression.yaml feedback_rules.when):
##   wrong_insert (STUDY-05; params.wrong — the sockets that did not click), wrong_ring (SEC-02, MUS-02; params.wrong),
##   p1…p5 / verdict (SEC-03 — the board of zone 4), slower / faster (MUS-01), wrong_phrase (MUS-03; params.wrong —
##   the gaps). SEC-01 has no wrong answer (a study of the lamp, as CHAP-02). Pure functions — tests/test_zone8.gd.

const DIRS := ["up", "right", "down", "left"]
const WING := {"up": 12, "right": 3, "down": 6, "left": 9}
const NOTES := ["R", "Y", "G", "B", "W"]
const WEEK := ["mon", "tue", "wed", "thu", "fri", "sat", "sun"]
const HALL_COLOURS := {"red": "R", "yellow": "Y", "green": "G", "blue": "B", "white": "W"}


static func _ok() -> Dictionary:
	return {"ok": true, "rule": "", "params": {}}


static func _bad(rule: String, params: Dictionary = {}) -> Dictionary:
	return {"ok": false, "rule": rule, "params": params}


static func _ints(a: Variant) -> Array:
	var out: Array = []
	for x in Array(a if a != null else []):
		out.append(int(x))
	return out


static func _strs(a: Variant) -> Array:
	var out: Array = []
	for x in Array(a if a != null else []):
		out.append(str(x))
	return out


# ------------------------------------------------------------ STUDY-05 (6.1): Midnight reads the card

## The plate the poses spell: [[sign, dir]…] — the left wing a number of the hall legend (1–7 a sign, 11 the sign
## again), the right wing where the teeth point; [] when a pose breaks the cipher.
static func study05_plate(v: Dictionary) -> Array:
	var out: Array = []
	var poses: Array = v.get("poses", [])
	for i in poses.size():
		var p: Array = poses[i]
		var n := int(p[0])
		if n == 12:
			return out if i == poses.size() - 1 else []
		if p.size() != 2 or not WING.has(str(p[1])):
			return []
		var sign := ""
		if n == 11:
			if out.is_empty():
				return []
			sign = str(out[out.size() - 1][0])
		elif n >= 1 and n <= 7:
			sign = str(Zone5Puzzles.SIGNS[n - 1])
		else:
			return []
		out.append([sign, str(p[1])])
	return []


## plate: [[sign, dir] or null …] socket by socket. Easy (per_socket) names the sockets that did not click.
static func study05_check(v: Dictionary, plate: Array) -> Dictionary:
	var ans: Array = v.get("answer", [])
	var wrong: Array = []
	for i in ans.size():
		var p: Variant = plate[i] if i < plate.size() else null
		if p == null or str(p[0]) != str(ans[i][0]) or str(p[1]) != str(ans[i][1]):
			wrong.append(i)
	if wrong.is_empty():
		return _ok()
	return _bad("wrong_insert", {"wrong": wrong, "n": int(wrong[0]) + 1})


# ------------------------------------------------------------ SEC-01 (6.2): the carbon under the lamp

## [[part, stroke direction, place]] of the level: A — the telegram, its note (with the text, or across the margin on
## hard), B — the old telegram across, C — the note about the bill (hard, diagonal). B_faint (easy) reads never.
static func sec01_parts(v: Dictionary) -> Array:
	var texts := _strs(v.get("texts", []))
	var out: Array = [["A", "horizontal", "main"]]
	if str(v.get("note_orient", "")) == "across":
		out.append(["note", "vertical", "margin"])
	else:
		out.append(["note", "horizontal", "main"])
	if texts.has("B"):
		out.append(["B", "vertical", "main"])
	if texts.has("C"):
		out.append(["C", "diagonal", "corner"])
	return out


## The parts that read with the lamp at azimuth az (N, NE, …) and height h (high / mid / low).
static func sec01_readable(v: Dictionary, az: String, h: String) -> Array:
	if not _strs(v.get("read_h", [])).has(h):
		return []
	var ra: Dictionary = v.get("read_at", {})
	var out: Array = []
	for p in sec01_parts(v):
		if _strs(ra.get(str(p[1]), [])).has(az):
			out.append(str(p[0]))
	return out


## Done when the telegram and its receipt note are read (6.2 «Готово»).
static func sec01_done(read: Array) -> bool:
	return read.has("A") and read.has("note")


## A lamp position that reads the part (tests, smoke): [az, h] or [].
static func sec01_lamp_for(v: Dictionary, part: String) -> Array:
	var lamp: Dictionary = v.get("lamp", {})
	for h in lamp.get("h", []):
		for az in lamp.get("az", []):
			if sec01_readable(v, str(az), str(h)).has(part):
				return [str(az), str(h)]
	return []


# ------------------------------------------------------------ SEC-02 (6.3): Felix's safe

static func weekday(v: Dictionary, day: int) -> String:
	var m: Dictionary = v.get("month", {})
	var first := WEEK.find(str(m.get("first_weekday", "mon")))
	return str(WEEK[posmod(first + day - 1, 7)])


## Felix's violet dots in the order of the rows of his schedule (a row without a dot is skipped).
static func sec02_code(v: Dictionary) -> Array:
	var by_day := {}
	for d in _ints(v.get("felix_dots", [])):
		by_day[weekday(v, d)] = d
	var out: Array = []
	for w in v.get("schedule", []):
		if by_day.has(str(w)):
			out.append(int(by_day[str(w)]))
	return out


## rings: the numbers on the rings, left to right. Easy (per_ring): the rings that did not click.
static func sec02_check(v: Dictionary, rings: Array) -> Dictionary:
	var ans := _ints(v.get("answer", []))
	var wrong: Array = []
	for i in ans.size():
		if i >= rings.size() or int(rings[i]) != int(ans[i]):
			wrong.append(i)
	if wrong.is_empty():
		return _ok()
	return _bad("wrong_ring", {"wrong": wrong, "n": int(wrong[0]) + 1})


# ------------------------------------------------------------ SEC-03 (6.4): the telegram sheet (the board of zone 4)

static func all_owned() -> Callable:
	return func(_s: String) -> bool: return true


static func sec03_check(v: Dictionary, level: String, placed: Dictionary) -> Dictionary:
	return Zone4Puzzles.case02_check(v, level, all_owned(), placed)


static func sec03_solution(v: Dictionary, level: String) -> Dictionary:
	var out := {}
	var pool := Zone4Puzzles.case02_pool(v, level, all_owned())
	for row in Zone4Puzzles.case02_blanks(v, all_owned()):
		out[row[1]] = Zone4Puzzles.case02_answer(row[2], level, pool)
	return out


# ------------------------------------------------------------ MUS-01 (6.5): the phonograph's speed

## pos: the value of the regulator (rpm; hard — rps). slower / faster: how the voice sounds.
static func mus01_check(v: Dictionary, pos: float) -> Dictionary:
	var ans := float(v.get("answer", 0))
	if absf(pos - ans) < 0.001:
		return _ok()
	return _bad("slower" if pos < ans else "faster", {"diff": pos - ans})


# ------------------------------------------------------------ MUS-02 (6.6): the cylinder of the year

## Tarn's cipher of a year: four dials (1–9; 0 → 10; the digit again → 11).
static func tarn_cipher(year: int) -> Array:
	var out: Array = []
	var prev := -1
	for ch in str(year):
		var d := int(ch)
		out.append(11 if d == prev else (10 if d == 0 else d))
		prev = d
	return out


## The year four dials read (-1 — the dials read no year: 12 or an «again» first).
static func tarn_read(dials: Array) -> int:
	var s := ""
	var prev := -1
	for x in dials:
		var n := int(x)
		var d := prev if n == 11 else (0 if n == 10 else n)
		if d < 0 or d > 9:
			return -1
		s += str(d)
		prev = d
	return int(s) if s.length() == 4 else -1


## rings: four positions 1–12. The cylinder of Veronica's year — solved; 1901 (MUS-01's) — fed again, no mistake
## (params.replay); anything else — the holder comes back empty. Easy (per_ring): the rings out of place.
static func mus02_check(v: Dictionary, rings: Array) -> Dictionary:
	var ans := _ints(v.get("answer", []))
	var wrong: Array = []
	for i in ans.size():
		if i >= rings.size() or int(rings[i]) != int(ans[i]):
			wrong.append(i)
	if wrong.is_empty():
		return _ok()
	var y := tarn_read(rings)
	var first: Dictionary = v.get("first_cylinder", {})
	if y > 0 and y == int(first.get("year", 1901)):
		return _bad("", {"replay": y})
	return _bad("wrong_ring", {"wrong": wrong, "n": int(wrong[0]) + 1})


# ------------------------------------------------------------ MUS-03 (6.7): the pianola

## The song: the phrases of the boxes in Tarn's order.
static func mus03_song(v: Dictionary) -> Array:
	var boxes: Dictionary = v.get("boxes", {})
	var out: Array = []
	for b in v.get("order", []):
		out.append(_strs(boxes.get(str(b), [])))
	return out


## The cut places of the roll (1-based positions of the song).
static func mus03_gaps(v: Dictionary) -> Array:
	var present := _ints(v.get("roll_present", []))
	var out: Array = []
	for i in Array(v.get("order", [])).size():
		if not present.has(i + 1):
			out.append(i + 1)
	return out


static func mus03_answer(v: Dictionary) -> Array:
	var song := mus03_song(v)
	var out: Array = []
	for g in mus03_gaps(v):
		out.append(song[int(g) - 1])
	return out


## The tune of the hall clock (PZ-HALL-01 melody) in notes R / Y / G / B / W — the house box plays it (LL-3).
static func hall_melody(data: GameData, level: String) -> Array:
	var out: Array = []
	for m in data.values("PZ-HALL-01", level).get("melody", []):
		out.append(str(HALL_COLOURS.get(str(m[0]) if typeof(m) == TYPE_ARRAY else str(m), "?")))
	return out


## The phrase a box plays (the house — the hall clock's tune).
static func box_phrase(data: GameData, v: Dictionary, level: String, box: String) -> Array:
	var b: Variant = Dictionary(v.get("boxes", {})).get(box)
	if typeof(b) == TYPE_ARRAY:
		return _strs(b)
	return hall_melody(data, level)


## played: the phrases put in the gaps, in order. Easy (per_gap) names the gaps that are wrong.
static func mus03_check(v: Dictionary, played: Array) -> Dictionary:
	var ans := mus03_answer(v)
	var wrong: Array = []
	for i in ans.size():
		var p: Variant = played[i] if i < played.size() else null
		if p == null or _strs(p) != Array(ans[i]):
			wrong.append(i)
	if wrong.is_empty():
		return _ok()
	return _bad("wrong_phrase", {"wrong": wrong, "n": int(wrong[0]) + 1})


# ------------------------------------------------------------ answers (tests, smoke)

static func solution(data: GameData, pz: String, level: String) -> Variant:
	var v := data.values(pz, level)
	match pz:
		"PZ-STUDY-05":
			return study05_plate(v)
		"PZ-SEC-01":
			return [sec01_lamp_for(v, "A"), sec01_lamp_for(v, "note")]
		"PZ-SEC-02":
			return sec02_code(v)
		"PZ-SEC-03":
			return sec03_solution(v, level)
		"PZ-MUS-01":
			return float(v.get("answer", 0))
		"PZ-MUS-02":
			return tarn_cipher(int(v.get("veronica_year", 0)))
		"PZ-MUS-03":
			return mus03_answer(v)
	return null


## A wrong answer of the same form (smoke: the first try is a mistake); SEC-01 has none.
static func mistake(data: GameData, pz: String, level: String) -> Variant:
	var v := data.values(pz, level)
	var ans: Variant = solution(data, pz, level)
	match pz:
		"PZ-STUDY-05":
			var m: Array = Array(ans).duplicate(true)
			m[0][1] = DIRS[posmod(DIRS.find(str(m[0][1])) + 1, 4)]
			return m
		"PZ-SEC-02":
			var m2: Array = Array(ans).duplicate()
			var t: Variant = m2[0]
			m2[0] = m2[1]
			m2[1] = t
			return m2
		"PZ-SEC-03":
			var s: Dictionary = Dictionary(ans).duplicate()
			s["verdict"] = "v_town"
			return s
		"PZ-MUS-01":
			var sc: Array = v.get("scale", [])
			return float(sc[0]) if absf(float(sc[0]) - float(ans)) > 0.001 else float(sc[sc.size() - 1])
		"PZ-MUS-02":
			var m3: Array = Array(ans).duplicate()
			m3[3] = posmod(int(m3[3]), 9) + 1
			return m3
		"PZ-MUS-03":
			var m4: Array = Array(ans).duplicate(true)
			m4.reverse()
			if m4 == ans:
				m4[0] = ["R", "R", "R"]
			return m4
	return null
