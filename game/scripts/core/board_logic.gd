class_name BoardLogic
extends RefCounted
## PZ-CASE-01 (T20) «Ушёл ли Тарн сам?» v2.0 (slice-02-spec 5.11 v2; values PZ-CASE-01) — two stages:
##   1 «Версии дома» (pz.case01.versions): each version is first heard in a talk («Что вы думаете?», heard.<topic>),
##     then it is on the board: a portrait and three phrases. The player picks the phrase that contradicts a clue and
##     the clue → «Возразить». One wrong phrase per version (wrong), refuted by a clue of `refute`. Julian (hard) —
##     two steps: put CL-DIARY-LAST + CL-BED together → INF-ASLEEP-AT-DESK, then object with it.
##   2 «Отчёт Клары» (pz.case01.report): sentences with a blank each; the chips of the blank's type come only from what
##     was found (values chips: «always» or the clue / document / solved puzzle it comes from). Checked by paragraph
##     («Заверить», easy / normal) or the whole report («Проверить отчёт», hard). The rain sentence of ¶1 by F-I-3:
##     the tape (CL-RAIN owned) or the barrel.
## Progress {stage: 1|2|3, refuted: [WHO], inferred: [INF], fills: {"p1.dry": chip}, stamped: [p1…]}. Pure logic.

const PARAS := ["p1", "p2", "p3", "verdict"]


static func versions(v: Dictionary) -> Array:
	return Array(v.get("versions", []))


static func vdef(v: Dictionary, who: String) -> Dictionary:
	return v.get("versions_def", {}).get(who, {})


static func new_progress() -> Dictionary:
	return {"stage": 1, "refuted": [], "inferred": [], "fills": {}, "stamped": []}


## The version is on the board: its topic was heard (H.1: topics are not puzzle gates — an unasked one shows
## «Ещё не спрашивала»).
static func heard(st: GameState, v: Dictionary, who: String) -> bool:
	return st.has("heard." + str(vdef(v, who).get("topic", "")))


## The clue pool of the board: the cards the player has (+ the inferences made on the board).
static func pool(st: GameState, pr: Dictionary) -> Array:
	var out: Array = st.clues.duplicate()
	for i in pr.get("inferred", []):
		if not out.has(i):
			out.append(i)
	return out


## «Возразить»: {ok, rule}. Rules: version_wrong_phrase (a true phrase objected to), version_wrong_clue (the right
## phrase, a clue that does not contradict it), julian_step (Julian's phrase needs the inference first).
static func object(v: Dictionary, pr: Dictionary, who: String, phrase: String, clue: String) -> Dictionary:
	var d := vdef(v, who)
	if pr["refuted"].has(who):
		return {"ok": true, "rule": ""}
	if phrase != str(d.get("wrong", "")):
		return {"ok": false, "rule": "version_wrong_phrase"}
	if not (clue in Array(d.get("refute", []))):
		if d.has("two_step") and clue in Array(d["two_step"].get("combine", [])):
			return {"ok": false, "rule": "julian_step"}
		return {"ok": false, "rule": "version_wrong_clue"}
	pr["refuted"].append(who)
	if versions_done(v, pr):
		pr["stage"] = 2
	return {"ok": true, "rule": ""}


## Julian, hard: two clues put together → the inference card. {ok, rule, infer}.
static func combine(v: Dictionary, pr: Dictionary, a: String, b: String) -> Dictionary:
	for who in versions(v):
		var ts: Dictionary = vdef(v, who).get("two_step", {})
		if ts.is_empty():
			continue
		var need: Array = Array(ts.get("combine", [])).duplicate()
		need.sort()
		var got := [a, b]
		got.sort()
		if got == need:
			var inf := str(ts.get("infer", ""))
			if not pr["inferred"].has(inf):
				pr["inferred"].append(inf)
			return {"ok": true, "rule": "", "infer": inf}
	return {"ok": false, "rule": "julian_step", "infer": ""}


static func versions_done(v: Dictionary, pr: Dictionary) -> bool:
	for who in versions(v):
		if not pr["refuted"].has(who):
			return false
	return true


# ------------------------------------------------------------ stage 2: the report

## The rain branch of ¶1 (F-I-3): "tape" when CL-RAIN is owned, else "barrel".
static func rain_branch(v: Dictionary, owned: Array) -> String:
	var rb: Dictionary = v.get("rain_branch", {})
	return "tape" if owned.has(str(rb.get("tape_if_owned", "CL-RAIN"))) else str(rb.get("else", "barrel"))


## The paragraphs of the level, verdict last.
static func paragraphs(v: Dictionary) -> Array:
	var out: Array = Array(v.get("report", {}).get("paragraphs", [])).duplicate()
	out.append("verdict")
	return out


## The blanks of a paragraph in order: [{key: "p1.dry", sentence: "dry", type, answer: []}]. Static sentences
## (letter_lead before letter_to) come as {key: "", sentence: "letter_lead"}.
static func blanks(v: Dictionary, para: String, level: String, owned: Array) -> Array:
	var out: Array = []
	var bl: Dictionary = v.get("blanks", {})
	if para == "verdict":
		var vb: Dictionary = bl.get("verdict", {})
		out.append({"key": "verdict", "sentence": "verdict", "type": str(vb.get("type", "")), "answer": _answer(vb, level)})
		return out
	var sents: Array = Array(v.get("report", {}).get(para + "_sentences", []))
	if sents.is_empty():
		sents = Dictionary(bl.get(para, {})).keys()
	for s in sents:
		var b: Dictionary = bl.get(para, {}).get(s, {})
		var sentence := str(s)
		if not b.has("type"):                # rain: one blank per branch
			var br := rain_branch(v, owned)
			b = b.get(br, {})
			sentence = "rain_" + br
		if sentence == "letter_to":
			out.append({"key": "", "sentence": "letter_lead", "type": "", "answer": []})
		out.append({"key": para + "." + str(s), "sentence": sentence, "type": str(b.get("type", "")), "answer": _answer(b, level)})
	return out


static func _answer(b: Dictionary, level: String) -> Array:
	var a: Variant = b.get("answer", [])
	if typeof(a) == TYPE_DICTIONARY:
		a = a.get(level, [])
	return Array(a)


## The chips of a type the player has found: clue → owned clue cards (+ inferences); other types → values chips whose
## source is «always» or owned (a clue, a document, a solved puzzle).
static func chips(v: Dictionary, type: String, st: GameState, pr: Dictionary) -> Array:
	if type == "clue":
		return pool(st, pr)
	var out: Array = []
	var lst: Dictionary = v.get("chips", {}).get(type, {})
	for chip in lst:
		var src: Variant = lst[chip]
		if typeof(src) == TYPE_DICTIONARY:
			if not (st.difficulty in Array(src.get("levels", ["easy", "normal", "hard"]))):
				continue
			src = src.get("from", "always")
		if _found(str(src), st):
			out.append(str(chip))
	return out


static func _found(src: String, st: GameState) -> bool:
	if src == "always":
		return true
	if src.begins_with("CL-") or src.begins_with("INF-"):
		return st.clues.has(src)
	if src.begins_with("DOC-"):
		return st.documents.has(src)
	if src.begins_with("PZ-"):
		return st.is_solved(src)
	return st.has(src)


## Check a paragraph: every blank filled with one of its answers. {ok, rule: the paragraph or "", wrong: [keys]}.
static func check_para(v: Dictionary, pr: Dictionary, para: String, level: String, owned: Array) -> Dictionary:
	var bad: Array = []
	for b in blanks(v, para, level, owned):
		if str(b["key"]) == "":
			continue
		var got := str(pr["fills"].get(b["key"], ""))
		if not (got in Array(b["answer"])):
			bad.append(b["key"])
	if bad.is_empty():
		if not pr["stamped"].has(para):
			pr["stamped"].append(para)
		if report_done(v, pr):
			pr["stage"] = 3
		return {"ok": true, "rule": "", "wrong": []}
	return {"ok": false, "rule": para, "wrong": bad}


## Hard: the whole report at once. {ok, rule: the first wrong paragraph, wrong: [keys]}.
static func check_report(v: Dictionary, pr: Dictionary, level: String, owned: Array) -> Dictionary:
	var bad: Array = []
	var rule := ""
	for para in paragraphs(v):
		var r := check_para(v, {"fills": pr["fills"], "stamped": [], "stage": 2, "refuted": [], "inferred": []}, para, level, owned)
		if not r["ok"]:
			bad.append_array(r["wrong"])
			if rule == "":
				rule = para
	if rule == "":
		pr["stamped"] = paragraphs(v)
		pr["stage"] = 3
		return {"ok": true, "rule": "", "wrong": []}
	return {"ok": false, "rule": rule, "wrong": bad}


static func report_done(v: Dictionary, pr: Dictionary) -> bool:
	for p in paragraphs(v):
		if not pr["stamped"].has(p):
			return false
	return true


static func solved(pr: Dictionary) -> bool:
	return int(pr.get("stage", 1)) >= 3


## The confidence hit zero: the current stage starts over (what was found stays).
static func reset_stage(pr: Dictionary) -> void:
	if int(pr["stage"]) == 1:
		pr["refuted"] = []
		pr["inferred"] = []
	else:
		pr["fills"] = {}
		pr["stamped"] = []


## The right answer of the whole board for a state (tests, smoke): {objections: {WHO: [phrase, clue]}, fills: {}}.
static func answer(v: Dictionary, st: GameState) -> Dictionary:
	var obj := {}
	for who in versions(v):
		var d := vdef(v, who)
		var clue := ""
		for c in Array(d.get("refute", [])):
			if st.clues.has(c) or str(c).begins_with("INF-"):
				clue = str(c)
				break
		obj[who] = [str(d.get("wrong", "")), clue]
	var fills := {}
	for para in paragraphs(v):
		for b in blanks(v, para, st.difficulty, st.clues):
			if str(b["key"]) == "":
				continue
			for a in Array(b["answer"]):
				var have := chips(v, str(b["type"]), st, {"inferred": []})
				if have.has(str(a)):
					fills[b["key"]] = str(a)
					break
	return {"objections": obj, "fills": fills}


## S-08 «доска»: how many of the cards the board needs the player has (requires_cards).
static func board_cards_owned(v: Dictionary, owned: Array) -> int:
	var n := 0
	for c in Array(v.get("requires_cards", [])):
		if owned.has(c):
			n += 1
	return n

