class_name SolveFlow
extends RefCounted
## After a puzzle is solved (owner decision №20, spec 5.7 and 13.2): Clara's reaction (3 tones, never the same
## tone twice in a row), what was opened, and the goal plate «New goal / Done + Next / Also».
## Data: progression.yaml → <node>.on_solved_flow; world/notebook.yaml → goals (toast_priority, text_when).
## Pure logic — covered by tests/test_solve_flow.gd.

const TAG_CLEAN := "clean"
const TAG_STORY := "story"
const TAG_ERRORS := "after_errors"
const ERRORS_FOR_IRONY := 2


static func flow(node: Dictionary) -> Dictionary:
	return node.get("on_solved_flow", {})


## v1.4 (spec 5.4 п. 10, 14.5): Clara's thought after the solve — a question, not a conclusion — when the level is
## in `levels` and `when` holds (GATE-02: only hard and only if the gate tape was seen). "" — none.
static func thought_line(node: Dictionary, st: GameState) -> String:
	var th: Dictionary = flow(node).get("thought", {})
	if th.is_empty() or str(th.get("line", "")) == "":
		return ""
	if th.has("levels") and not (st.difficulty in Array(th["levels"])):
		return ""
	if not st.cond_ok(th.get("when")):
		return ""
	return str(th["line"])


## Tag of the reaction (13.2 п. 2): ≥ 2 errors in this puzzle → after_errors (unless the previous one was
## after_errors too → story); 1 error → story (never clean); else clean / story, not the previous tag (the first
## reaction is clean).
static func pick_tag(errors: int, last_tag: String) -> String:
	if errors >= ERRORS_FOR_IRONY:
		return TAG_STORY if last_tag == TAG_ERRORS else TAG_ERRORS
	if errors > 0:
		# QA zone9-blockout r1 М-3: a «clean» line says «с первого раза» — never after a mistake; one mistake is not
		#   irony yet, so the story tone (after a story one — the mild irony, a tone never repeats)
		return TAG_ERRORS if last_tag == TAG_STORY else TAG_STORY
	return TAG_STORY if last_tag == TAG_CLEAN else TAG_CLEAN


## {line, tag} of the reaction for the puzzle; {} when the node has no reactions.
## zone 10 (REACT-STUDY06-3E): a reaction with `levels` sounds only on those levels ("" — any level).
static func pick_reaction(node: Dictionary, errors: int, last_tag: String, level: String = "") -> Dictionary:
	var reactions: Array = flow(node).get("reactions", []).filter(func(r: Dictionary) -> bool:
		return level == "" or not r.has("levels") or level in Array(r["levels"]))
	if reactions.is_empty():
		return {}
	var tag := pick_tag(errors, last_tag)
	for r in reactions:
		if str(r.get("tag", "")) == tag:
			return {"line": str(r.get("line", "")), "tag": tag}
	return {"line": str(reactions[0].get("line", "")), "tag": str(reactions[0].get("tag", ""))}


## Text of a reaction line: parameters are filled by the same code as the logic line (13.2 п. 2).
static func reaction_text(line_id: String, pz: String, level: String, lang: String, data: GameData) -> String:
	if line_id == "":
		return ""
	var params := {}
	if data.line(line_id).has("params"):
		params = PuzzleRules.logic_params(pz, level, lang, data)
	return data.line_text(line_id, lang, params)


## What the puzzle opens, as IDs in the order of the «Opened» line: unlocks, documents from used items
## (the ticket → «Documents»), the flow question if the level shows it (give_question semantics).
static func opened_ids(pz: String, st: GameState) -> Array:
	var node := st.data.node(pz)
	var out: Array = []
	for u in node.get("unlocks", []):
		out.append(str(u))
	for iid in st.data.ids("items"):
		var it := st.data.item(iid)
		if pz in it.get("consumed_by", []):
			var to_doc: Variant = it.get("after_consumed", {}).get("to_doc")
			if to_doc != null and not out.has(to_doc):
				out.append(str(to_doc))
	var q: Variant = flow(node).get("question")
	if q != null and st.question_visible(str(q)):
		out.append(str(q))
	return out


## Player-facing name of an opened entity (clues — card text, documents — title, items — name, gates — opened.*).
static func opened_name(id: String, data: GameData, lang: String) -> String:
	if id.begins_with("CL-"):
		var c := data.clue(id)
		return data.ui(str(c.get("text", id)), lang, c.get("params", {}))
	if id.begins_with("DOC-"):
		return data.ui(str(data.document(id).get("title", id)), lang)
	if id.begins_with("IT-"):
		return data.ui(str(data.item(id).get("name_key", id)), lang)
	if id.begins_with("Q-"):
		return data.ui(str(data.question(id).get("text", id)), lang)
	if id.begins_with("SNAP-"):
		return data.ui(str(data.snapshot(id).get("title", id)), lang)
	if id.begins_with("CODE-"):                                   # zone 2: the melody of the hall clock
		return data.ui(str(data.code(id).get("title", id)), lang)
	if id == "GT-P03":
		return data.ui("opened.gatehouse", lang)
	var key := "opened." + id.to_lower()
	if id.begins_with("GT-") and not data.raw.get("strings", {}).has(key):
		# zone 4 (QA zone 4 r1 N1): a gate without its own «opened» name is named by the place it opens — the location
		# of its last viewpoint (GT-P11 → «Оранжерея», GT-MAZE → «Центр лабиринта»)
		var opens: Array = data.gate(id).get("opens", [])
		if not opens.is_empty():
			var loc := str(data.viewpoint(str(opens[opens.size() - 1])).get("location", ""))
			var ld: Dictionary = data._entry("locations", loc)
			if ld.has("name_key"):
				return data.ui(str(ld["name_key"]), lang)
	return data.ui(key, lang)


static func opened_text(pz: String, st: GameState, lang: String) -> String:
	var names: Array = []
	for id in opened_ids(pz, st):
		var n := opened_name(id, st.data, lang)
		if not names.has(n):                 # a clue and its document of one name are said once (QA zone 4 r1 N2)
			names.append(n)
	if names.is_empty():
		return ""
	return st.data.ui("pz.card.opened", lang, {"list": "; ".join(names)})


# ------------------------------------------------------------ goals

## Current text key of a goal: the first text_when whose condition holds on this level, else `text`.
static func goal_text_key(st: GameState, gid: String) -> String:
	var g := st.data.goal(gid)
	# v1.4 / zone 2 (slice-02-spec 2.3): on hard a goal with text_hard names only «what», never «where»
	if st.difficulty == "hard" and g.get("text_hard") != null:
		return str(g["text_hard"])
	for tw in g.get("text_when", []):
		if tw.has("levels") and not (st.difficulty in tw["levels"]):
			continue
		if st.cond_ok(tw.get("when")):
			return str(tw.get("text", g.get("text", gid)))
	return str(g.get("text", gid))


## The goal that ends the slice (main, closes on an ev.* flag — G-03 «Open the study»): shown last.
static func is_final(st: GameState, gid: String) -> bool:
	var g := st.data.goal(gid)
	if g.has("final"):                    # zone 2: G-07 «Открыть библиотеку» is the main goal, not a last door
		return bool(g["final"])
	return bool(g.get("main", false)) and str(g.get("closes_on", "")).begins_with("ev.")


## Goals ordered for the plate: toast_priority (smaller first), main first on a tie, stable otherwise.
static func by_priority(st: GameState, ids: Array) -> Array:
	var order: Array = st.data.ids("goals")
	var out := ids.duplicate()
	out.sort_custom(func(a: String, b: String) -> bool:
		var ga := st.data.goal(a)
		var gb := st.data.goal(b)
		var pa := int(ga.get("toast_priority", 99))
		var pb := int(gb.get("toast_priority", 99))
		if pa != pb:
			return pa < pb
		var ma := bool(ga.get("main", false))
		var mb := bool(gb.get("main", false))
		if ma != mb:
			return ma
		return order.find(a) < order.find(b))
	return out


## «Next» (spec 5.7 п. 4): the main goal unless it is the final one; else open side goals by toast_priority;
## the final goal last. "" when nothing is open.
static func next_goal(st: GameState, active: Array) -> String:
	var mains: Array = []
	var sides: Array = []
	var finals: Array = []
	for g in active:
		if is_final(st, g):
			finals.append(g)
		elif st.data.goal(g).get("main", false):
			mains.append(g)
		else:
			sides.append(g)
	for lst in [mains, by_priority(st, sides), finals]:
		if not lst.is_empty():
			return str(lst[0])
	return ""


## Plate after the set of active goals changed (13.2 п. 4): [{key, goal}] — one or two rows (UI-GOAL-*), [] = none.
static func goal_toast(st: GameState, before: Array, after: Array) -> Array:
	var appeared: Array = []
	var gone: Array = []
	for g in after:
		if not (g in before):
			appeared.append(g)
	for g in before:
		if not (g in after):
			gone.append(g)
	var rows: Array = []
	if not appeared.is_empty():
		var sorted := by_priority(st, appeared)
		rows.append({"key": "UI-GOAL-NEW", "goal": sorted[0]})
		if sorted.size() > 1:
			rows.append({"key": "UI-GOAL-ALSO", "goal": sorted[1]})
		elif is_final(st, sorted[0]):
			# the door is open now, but something outside is not done yet: show both (5.7.5)
			var sides: Array = []
			for g in after:
				if g != sorted[0] and not st.data.goal(g).get("main", false):
					sides.append(g)
			if not sides.is_empty():
				rows.append({"key": "UI-GOAL-ALSO", "goal": by_priority(st, sides)[0]})
	elif not gone.is_empty():
		rows.append({"key": "UI-GOAL-DONE", "goal": by_priority(st, gone)[0]})
		var nxt := next_goal(st, after)
		if nxt != "":
			rows.append({"key": "UI-GOAL-NEXT", "goal": nxt})
	return rows


## Text rows of the plate in the language.
static func toast_lines(st: GameState, rows: Array, lang: String) -> Array:
	var out: Array = []
	for r in rows:
		var gid := str(r["goal"])
		# a finished goal is named by its base text (5.7.3: «Выполнено: Кто-то принёс пальто к озеру»)
		var g := st.data.goal(gid)
		var key := str(g.get("text", gid)) if r["key"] == "UI-GOAL-DONE" else goal_text_key(st, gid)
		if r["key"] == "UI-GOAL-DONE" and st.difficulty == "hard" and g.get("text_hard") != null:
			key = str(g["text_hard"])       # «Выполнено» on hard — the hard text too (notebook.yaml engine note)
		var goal_text := st.data.ui(key, lang)
		out.append(st.data.ui(str(r["key"]), lang, {"goal": goal_text}))
	return out
