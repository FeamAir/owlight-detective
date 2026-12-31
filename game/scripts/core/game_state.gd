class_name GameState
extends RefCounted
## Everything that goes into a save: difficulty, flags, bag, notebook, position, hint timer, stats.
## Pure logic (no nodes) — covered by tests/test_game_state.gd.
##
## Flags (slice-01-spec 8): seen.<id>, solved.<PZ>, has.<IT> (from the bag), ev.<EV>, vp.<VP> (visited),
## line.<DLG> (was shown), difficulty.<level>, gate.<GT> (open); v1.4 talks: heard.<TOPIC> (the topic sounded to its
## last line), met.<DIALOG> (the dialog's intro sounded).

## Something happened that the player should hear (AudioManager via Game.game_event):
## given (id), attempt_wrong / attempt_ok (puzzle), solved (puzzle).
signal event(kind: String, id: String)

const SAVE_VERSION := 1
const LINE_LOG_MAX := 50

var data: GameData
var difficulty := "normal"
var flags: Dictionary = {}
var inventory: Array = []
var clues: Array = []
var documents: Array = []
var snapshots: Array = []
var codes: Array = []
var questions: Array = []
var thoughts_log: Array = []      # [{line, vp}]
var solved_order: Array = []
var line_log: Array = []          # [line_id]
var vp := ""
var yaw := 0.0
var pitch := 0.0
var intro_done := false
var slice_ended := false
var play_time := 0.0
var errors := 0
var hints_used := 0
var puzzle_stats: Dictionary = {} # pz -> {attempts, errors, hints, time}
var puzzle_progress: Dictionary = {}
var last_puzzle := ""
var auto_lines: Array = []        # brief 99: Clara's thoughts of the auto-grants of the last solve() (not saved)
var hint: Dictionary = {}
var tutorial: Dictionary = {}
var news: Dictionary = {"bag": 0, "notebook": 0}
var last_reaction_tag := ""       # tone of the last after-solve reaction (spec 13.2 п. 2); old saves: ""
var line_cycle: Dictionary = {}   # zone → index of its last line among line + lines (repeated taps, playtest 29.11 п. 7)
var goals_seen: Variant = null    # active goals the last goal plate reflected (13.2 п. 4); null — not yet known
var chapter: Dictionary = {}      # v2.0: the certified report of CASE-01 (blank → chip) — «Глава 1» of the notebook
var anti: Dictionary = {}         # v2.0 anti brute force: pz → {conf, resets, streak} (AntiBrute)
var people: Dictionary = {}       # v1.4: who stands where — npc → placement id, "patch:<id>" → true (NpcLogic.refresh);
                                  # recomputed only on entering a viewpoint, so people never pop up in view


func _init(game_data: GameData = null, level: String = "normal") -> void:
	data = game_data
	difficulty = level
	if data:
		data.text_level = level           # zone 3: the numbers of the texts by the level in play (GameData.zone_text_params)
	reset_hint()
	tutorial = {"step": 0, "done": false, "extra_shown": false}


func reset_hint() -> void:
	hint = {"pending": false, "remaining": 0.0, "ready": false, "pending_target": "",
			"last_target": "", "last_stage": "", "counts": {}, "requests": 0}


# ------------------------------------------------------------ flags & conditions

func has(flag: String) -> bool:
	if flag.begins_with("has."):
		return inventory.has(flag.substr(4))
	if flag.begins_with("difficulty."):
		return difficulty == flag.substr(11)
	# zone 2: a card / a document in the notebook; a puzzle that can be opened now and is not solved yet
	if flag.begins_with("has_clue."):
		return clues.has(flag.substr(9))
	if flag.begins_with("has_doc."):
		return documents.has(flag.substr(8))
	if flag.begins_with("ready."):
		var pz := flag.substr(6)
		return not is_solved(pz) and requirements_met(data.node(pz))
	return flags.has(flag)


func set_flag(flag: String) -> void:
	flags[flag] = true


## Condition: null / "" → true; "flag" ; {flag: …} / {not_flag: …}; Array → all of them.
## v1.4 (people/npcs.yaml): {heard: TOPIC}, {met: DIALOG}, {not: cond}, {all: [cond…]}, {any: [cond…]}.
func cond_ok(cond: Variant) -> bool:
	if cond == null:
		return true
	match typeof(cond):
		TYPE_STRING:
			return cond == "" or has(cond)
		TYPE_DICTIONARY:
			if cond.has("flag") and not has(cond["flag"]):
				return false
			if cond.has("not_flag") and has(cond["not_flag"]):
				return false
			if cond.has("heard") and not has("heard." + str(cond["heard"])):
				return false
			if cond.has("met") and not has("met." + str(cond["met"])):
				return false
			if cond.has("not") and cond_ok(cond["not"]):
				return false
			if cond.has("all") and not cond_ok(Array(cond["all"])):
				return false
			if cond.has("any"):
				var any_ok := false
				for c in cond["any"]:
					if cond_ok(c):
						any_ok = true
						break
				if not any_ok:
					return false
			return true
		TYPE_ARRAY:
			for c in cond:
				if not cond_ok(c):
					return false
			return true
	return true


func is_solved(pz: String) -> bool:
	return has("solved." + pz)


func gate_open(gt: String) -> bool:
	return has("gate." + gt)


# ------------------------------------------------------------ giving things

## Adds an entity by its ID prefix. Returns the collection name, or "" if it was already there.
func give(id: String) -> String:
	var coll := ""
	var arr: Array
	if id.begins_with("IT-"):
		coll = "bag"; arr = inventory
	elif id.begins_with("CL-") or id.begins_with("INF-"):   # v2.0: an inference card of the board (INF-ASLEEP-AT-DESK)
		coll = "clues"; arr = clues
	elif id.begins_with("DOC-"):
		coll = "documents"; arr = documents
	elif id.begins_with("SNAP-"):
		coll = "snapshots"; arr = snapshots
	elif id.begins_with("CODE-"):
		coll = "codes"; arr = codes
	elif id.begins_with("Q-"):
		coll = "questions"; arr = questions
	elif id.begins_with("GT-"):
		if gate_open(id):
			return ""
		set_flag("gate." + id)
		return "gates"
	else:
		return ""
	if arr.has(id):
		return ""
	arr.append(id)
	event.emit("given", id)
	if coll == "bag":
		news["bag"] = int(news.get("bag", 0)) + 1
	else:
		news["notebook"] = int(news.get("notebook", 0)) + 1
	return coll


func remove_item(id: String) -> void:
	inventory.erase(id)


## Snapshot auto-rule {easy: true} / {all: SNAP-…}: returns true when the level gets it automatically.
static func level_rule(rule: Variant, level: String) -> Variant:
	if typeof(rule) != TYPE_DICTIONARY:
		return rule
	if rule.has("all"):
		return rule["all"]
	return rule.get(level)


func question_visible(qid: String) -> bool:
	var q := data.question(qid)
	if q.is_empty():
		return false
	if not (difficulty in q.get("levels", [])):
		return false
	return true


## Adds a question if the level shows it (7.2: hard — only locked objects).
func give_question(qid: String) -> bool:
	if not question_visible(qid):
		return false
	return give(qid) != ""


func note_line(line_id: String) -> void:
	set_flag("line." + line_id)
	line_log.append(line_id)
	if line_log.size() > LINE_LOG_MAX:
		line_log = line_log.slice(line_log.size() - LINE_LOG_MAX)


# ------------------------------------------------------------ puzzles & progression

func requirements_met(node: Dictionary) -> bool:
	var req: Dictionary = node.get("requires", {})
	if not _deps_met(req.get("all_of", [])):
		return false
	for it in req.get("items", []):
		if not inventory.has(it):
			return false
	# zone 2 (slice-02-spec 8.3): clues in the notebook, flags, any_of — one of the sets is enough
	for c in req.get("clues", []):
		if not clues.has(c):
			return false
	for f in req.get("flags", []):
		if not has(str(f)):
			return false
	var alts: Array = req.get("any_of", [])
	if not alts.is_empty():
		var ok := false
		for alt in alts:
			if _deps_met(Array(alt) if typeof(alt) == TYPE_ARRAY else [alt]):
				ok = true
				break
		if not ok:
			return false
	return true


## PZ-… solved, GT-… open, CL-… in the notebook, IT-… in the bag.
func _deps_met(deps: Array) -> bool:
	for dep in deps:
		var d := str(dep)
		if d.begins_with("GT-"):
			if not gate_open(d):
				return false
		elif d.begins_with("CL-"):
			if not clues.has(d):
				return false
		elif d.begins_with("IT-"):
			if not inventory.has(d):
				return false
		elif not is_solved(d):
			return false
	return true


## Knowledge needed to solve (seen.* flags). The hint system says "ready" or "missing" from this.
func knows_met(node: Dictionary) -> bool:
	for f in node.get("requires", {}).get("knows", []):
		if not has(f):
			return false
	for d in node.get("requires", {}).get("docs", []):
		if not (documents.has(d) or snapshots.has(d)):
			return false
	return true


func stats_for(pz: String) -> Dictionary:
	if not puzzle_stats.has(pz):
		puzzle_stats[pz] = {"attempts": 0, "errors": 0, "hints": 0, "time": 0.0}
	return puzzle_stats[pz]


func record_attempt(pz: String, correct: bool) -> void:
	var s := stats_for(pz)
	s["attempts"] = int(s["attempts"]) + 1
	event.emit("attempt_ok" if correct else "attempt_wrong", pz)
	if not correct:
		s["errors"] = int(s["errors"]) + 1
		errors += 1


## Marks a puzzle solved and applies its unlocks. Returns the list of given IDs (for toasts).
func solve(pz: String) -> Array:
	auto_lines = []
	if is_solved(pz):
		return []
	var node := data.node(pz)
	set_flag("solved." + pz)
	solved_order.append(pz)
	event.emit("solved", pz)
	var given: Array = []
	var unl: Array = Array(node.get("unlocks", [])).duplicate()
	for u in Array(node.get("unlocks_by_level", {}).get(difficulty, [])):   # v2.0: DIN-01 hard — the clock passport
		if not unl.has(u):
			unl.append(u)
	for u in unl:
		if give(u) != "":
			given.append(u)
	for iid in data.ids("items"):
		var it := data.item(iid)
		if pz in it.get("consumed_by", []) and inventory.has(iid):
			remove_item(iid)
			var to_doc: Variant = it.get("after_consumed", {}).get("to_doc")
			if to_doc != null and give(to_doc) != "":
				given.append(to_doc)
	var snap: Variant = node.get("on_solved_snap")
	if snap != null and give(snap) != "":
		given.append(snap)
	for g in auto_grant(node):
		given.append(g)
	if last_puzzle == pz:
		last_puzzle = ""
	return given


## Brief 99: a source of a later mandatory puzzle that only an optional touch gives (the gate recorder, the hall
## painting, Tarn's cuttings…) — if that touch was skipped, the mandatory step of the same room hands it over
## (progression.yaml <node>.auto_grant: [{from, give, question, line}]). Gives what is still missing; when anything
## was given, Clara's line goes to auto_lines (the explore screen says it after the solve). Returns the given IDs.
func auto_grant(node: Dictionary, with_lines: bool = true) -> Array:
	var given: Array = []
	for ag in node.get("auto_grant", []):
		var got := false
		for id in ag.get("give", []):
			if give(str(id)) != "":
				given.append(str(id))
				got = true
		var q: Variant = ag.get("question")
		if got and q != null and give_question(str(q)):
			given.append(str(q))
		if got and with_lines and str(ag.get("line", "")) != "":
			auto_lines.append(str(ag["line"]))
		if got and str(ag.get("from", "")) != "":
			Interactions.visit_silently(self, str(ag["from"]))   # QA full-run r2 Н-11: its first touch is spent
	return given


func puzzles() -> Array:
	var out: Array = []
	for id in data.node_order:
		if data.node(id).get("kind") == "puzzle":
			out.append(id)
	return out


func solved_count() -> int:
	var n := 0
	for p in puzzles():
		if is_solved(p):
			n += 1
	return n


func clues_found(counted: Array) -> int:
	var n := 0
	for c in counted:
		if clues.has(c):
			n += 1
	return n


# ------------------------------------------------------------ notebook views

## Open goals, main goals first: [{id, main}]
func active_goals() -> Array:
	var main: Array = []
	var side: Array = []
	for gid in data.ids("goals"):
		var g := data.goal(gid)
		if goal_opened(g) and not goal_closed(g):
			if g.get("main", false):
				main.append(gid)
			else:
				side.append(gid)
	return main + side


## A goal is done by `closes_on` or (zone 2) any flag of `closes_on_any`: the steps of zone 1 that lead to the house
## (G-00…G-02) are done once the player is inside (EV-ZONE2-ENTER), whatever way they got there.
func goal_closed(g: Dictionary) -> bool:
	if has(str(g.get("closes_on", ""))):
		return true
	for f in g.get("closes_on_any", []):
		if has(str(f)):
			return true
	return false


## A goal opens on `opens_on` or (v1.4) any flag of `opens_on_any` (G-01 by the topic «Сторожка» before the farewell).
## A goal whose `closes_on` already holds never shows (spec 14.9 п. 5) — active_goals checks that.
func goal_opened(g: Dictionary) -> bool:
	if has(str(g.get("opens_on", ""))):
		return true
	for f in g.get("opens_on_any", []):
		if has(str(f)):
			return true
	return false


func open_questions() -> Array:
	var out: Array = []
	for qid in questions:
		if not question_closed(str(qid)):
			out.append(qid)
	return out


## A notebook question is answered: its closes_on, or any flag of closes_on_any (QA full-run r2: Q-WIRE — the wire
## in the cellar or PASS-01 in the passages, whichever branch the player took).
func question_closed(qid: String) -> bool:
	var q := data.question(qid)
	var closes: Variant = q.get("closes_on")
	if closes != null and has(str(closes)):
		return true
	for f in q.get("closes_on_any", []):
		if has(str(f)):
			return true
	return false


# ------------------------------------------------------------ save

func to_dict() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"difficulty": difficulty,
		"flags": flags.keys(),
		"inventory": inventory, "clues": clues, "documents": documents, "snapshots": snapshots,
		"codes": codes, "questions": questions, "thoughts_log": thoughts_log,
		"solved_order": solved_order, "line_log": line_log,
		"vp": vp, "yaw": yaw, "pitch": pitch,
		"intro_done": intro_done, "slice_ended": slice_ended,
		"play_time": play_time, "errors": errors, "hints_used": hints_used,
		"puzzle_stats": puzzle_stats, "puzzle_progress": puzzle_progress,
		"last_puzzle": last_puzzle, "hint": hint, "tutorial": tutorial, "news": news,
		"last_reaction_tag": last_reaction_tag, "goals_seen": goals_seen, "line_cycle": line_cycle,
		"people": people, "anti": anti, "chapter": chapter,
		"saved_at": Time.get_unix_time_from_system(),
	}


## Old saves (owner notes v3): a clue whose snapshot is the source of a puzzle, without the snapshot — grant it.
const CLUE_SNAPS := {"CL-STUDY-CUP": "SNAP-STUDY-CUP"}


func _heal_sources() -> void:
	for c in CLUE_SNAPS:
		if clues.has(c) and not snapshots.has(CLUE_SNAPS[c]):
			snapshots.append(CLUE_SNAPS[c])
	# brief 99: a save made after the step that now hands a source over, without the source — grant it quietly
	if data:
		for pz in data.nodes_by_id:
			var n: Dictionary = data.nodes_by_id[pz]
			if n.has("auto_grant") and is_solved(str(pz)):
				auto_grant(n, false)


## Returns "" on success or an error text. Older versions are migrated here when the format changes.
func from_dict(d: Dictionary) -> String:
	var ver := int(d.get("version", 0))
	if ver < 1 or ver > SAVE_VERSION:
		return "unsupported save version %d" % ver
	difficulty = str(d.get("difficulty", "normal"))
	if not (difficulty in GameData.LEVELS):
		return "bad difficulty %s" % difficulty
	if data:
		data.text_level = difficulty
	flags.clear()
	for f in d.get("flags", []):
		flags[str(f)] = true
	inventory = Array(d.get("inventory", []))
	clues = Array(d.get("clues", []))
	documents = Array(d.get("documents", []))
	snapshots = Array(d.get("snapshots", []))
	codes = Array(d.get("codes", []))
	questions = Array(d.get("questions", []))
	thoughts_log = Array(d.get("thoughts_log", []))
	solved_order = Array(d.get("solved_order", []))
	line_log = Array(d.get("line_log", []))
	vp = str(d.get("vp", ""))
	yaw = float(d.get("yaw", 0.0))
	pitch = float(d.get("pitch", 0.0))
	intro_done = bool(d.get("intro_done", false))
	slice_ended = bool(d.get("slice_ended", false))
	play_time = float(d.get("play_time", 0.0))
	errors = int(d.get("errors", 0))
	hints_used = int(d.get("hints_used", 0))
	puzzle_stats = d.get("puzzle_stats", {})
	puzzle_progress = d.get("puzzle_progress", {})
	last_puzzle = str(d.get("last_puzzle", ""))
	reset_hint()
	hint.merge(d.get("hint", {}), true)
	tutorial.merge(d.get("tutorial", {}), true)
	news.merge(d.get("news", {}), true)
	last_reaction_tag = str(d.get("last_reaction_tag", ""))
	line_cycle = d.get("line_cycle", {}) if typeof(d.get("line_cycle")) == TYPE_DICTIONARY else {}
	people = d.get("people", {}) if typeof(d.get("people")) == TYPE_DICTIONARY else {}
	anti = d.get("anti", {}) if typeof(d.get("anti")) == TYPE_DICTIONARY else {}
	chapter = d.get("chapter", {}) if typeof(d.get("chapter")) == TYPE_DICTIONARY else {}
	_heal_sources()
	var gs: Variant = d.get("goals_seen")
	goals_seen = Array(gs) if typeof(gs) == TYPE_ARRAY else null
	return ""
