class_name PuzzleRules
extends RefCounted
## Shared puzzle rules on data: reaction to a wrong answer by level (progression.yaml feedback_mode /
## feedback_rules) and parameters of the "show the logic" line (logic_line) per puzzle and level.
## Pure logic — covered by tests/test_puzzles.gd and tests/test_code_lock.gd.

const DEFAULT_MODE := {"easy": "line", "normal": "wrong_line", "hard": "wrong"}


## Reaction for a wrong answer: {ui: UI string key or "", ui_params: {}, line: line_id or ""}.
## rule — rule name from the screen logic; n / m — correct parts for "count" mode (UI-FB-COUNT).
static func feedback(rule: String, level: String, node: Dictionary, n: int = 0, m: int = 0) -> Dictionary:
	var modes: Dictionary = DEFAULT_MODE.duplicate()
	modes.merge(node.get("feedback_mode", {}), true)
	var mode: String = str(modes.get(level, "wrong"))
	var line := rule_line(rule, level, node)
	var out := {"ui": "", "ui_params": {}, "line": ""}
	match mode:
		"line":
			if line != "":
				out["line"] = line
			else:
				out["ui"] = "UI-FB-WRONG"
		"wrong_line":
			out["ui"] = "UI-FB-WRONG"
			out["line"] = line
		"count":
			out["ui"] = "UI-FB-COUNT"
			out["ui_params"] = {"n": n, "m": m}
			out["line"] = line             # zone 2: «Верно N из M» + the level's line when the rule has one (KIT-02 N1, CASE-01 N1)
		"line_only":
			out["line"] = line
		"confidence":                      # v2.0-C.2: «Неверно» (+ the level's line, if any) and −1 «уверенности»
			out["ui"] = "UI-FB-WRONG"
			out["line"] = line
			out["confidence"] = true
		"wrong":
			out["ui"] = "UI-FB-WRONG"
		"none":
			pass
	# zone 2: a rule may add «Неверно» on some levels (LIV-02 stage 2 on normal: UI-FB-WRONG + FB-LIV02-N1)
	for r in node.get("feedback_rules", []):
		if r.get("when") == rule and level in Array(r.get("wrong_too", [])) and out["ui"] == "":
			out["ui"] = "UI-FB-WRONG"
	return out


## Line for a rule at a level; falls back to the "other" rule. "" when there is none.
static func rule_line(rule: String, level: String, node: Dictionary) -> String:
	for r in node.get("feedback_rules", []):
		if r.get("when") == rule:
			return str(r.get(level, ""))
	for r in node.get("feedback_rules", []):
		if r.get("when") == "other":
			return str(r.get(level, ""))
	return ""


## Parameters of the puzzle's logic_line template for the level and language.
static func logic_params(pz: String, level: String, lang: String, data: GameData) -> Dictionary:
	var v := data.values(pz, level)
	match pz:
		"PZ-GATE-01":
			return CodeLockLogic.logic_params(v, lang, data)
		"PZ-GATE-02":
			return {"rain_end_words": str(v.get("rain_end_words", {}).get(lang, ""))}
		"PZ-GATE-03":
			return ClockLockLogic.logic_params(v, lang)
		"PZ-LIV-02":                      # LOGIC-LIV-02-S1 «От одной точки к {max_dots}…» (values max_dots_words)
			return {"max_dots": str(v.get("max_dots_words", {}).get(level, {}).get(lang, ""))}
	return {}


## Logic line of a puzzle on a level (zone 2): logic_line_by_level wins; CASE-01 — by the card in slot S1
## (ctx.s1_card), else by what the player owns (ctx.owned: CL-RAIN → the tape line, else the barrel line).
static func logic_line_id(pz: String, level: String, data: GameData, ctx: Dictionary = {}) -> String:
	var node := data.node(pz)
	var by_level: Dictionary = node.get("logic_line_by_level", {})
	if by_level.has(level):
		return str(by_level[level])
	if node.has("logic_line_by"):
		var by_card: Dictionary = data.values(pz, level).get("logic_line_by_card", {})
		var card := str(ctx.get("s1_card", ""))
		if card == "":
			card = "CL-RAIN" if Array(ctx.get("owned", ["CL-RAIN"])).has("CL-RAIN") else "CL-BARREL"
		if by_card.has(card):
			return str(by_card[card])
	return str(node.get("logic_line", ""))


## Ready text of the logic line (what the "solved" card and the notebook "Solved" tab show).
static func logic_text(pz: String, level: String, lang: String, data: GameData, ctx: Dictionary = {}) -> String:
	var ln := logic_line_id(pz, level, data, ctx)
	if ln == "":
		return ""
	var text := data.line_text(ln, lang, logic_params(pz, level, lang, data))
	# zone 10 (slice-10-spec 6.6): a second logic line right after the first on some levels (LOGIC-BOIL01-DIR)
	var more := str(data.node(pz).get("logic_line_more", {}).get(level, ""))
	if more != "":
		text += " " + data.line_text(more, lang, logic_params(pz, level, lang, data))
	return text
