class_name DeduceLogic
extends RefCounted
## PZ-PIER-01 «доводы из сцены» (screen deduce, spec 5.2 and 13.1; v1.4 — 5.2, 14.4). The player looks at things in
## the scene (a look line, nothing is counted) and puts looked-at things into three signed points (claims); only
## «Done» checks. v1.4: no conclusion to pick — with `auto_conclusion` the three right points ARE the answer and the
## conclusion appears by itself in the question bar. Pure logic — covered by tests/test_puzzles.gd.
## Values: values/<profile>.yaml → PZ-PIER-01.<lvl>.deduce (claims_shown, conclusions, keep_right) and
## PZ-PIER-01.deduce_logic (claims, answer, roles, wrong_rules, count_parts, conclusion_keys).
## Layout: data/puzzles/layouts.yaml → PZ-PIER-01.objects (rect, look, detail) — the same zones as the search screen.

const SLOTS := 3


static func level_cfg(v: Dictionary) -> Dictionary:
	return v.get("deduce", {})


static func logic(v: Dictionary) -> Dictionary:
	return v.get("deduce_logic", {})


static func claims(v: Dictionary) -> Array:
	return Array(logic(v).get("claims", ["rain", "dry", "from_below"]))


static func claims_shown(v: Dictionary) -> bool:
	return bool(level_cfg(v).get("claims_shown", true))


## v1.4: {text, line, anchor} — the conclusion builds itself from three right points ({} — legacy: pick one).
static func auto_conclusion(v: Dictionary) -> Dictionary:
	return logic(v).get("auto_conclusion", {})


## Ink dot «looked at» on the scene (values deduce.seen_marks; v1.4: easy, normal — yes, hard — no).
static func seen_marks(v: Dictionary, fallback: bool = false) -> bool:
	return bool(level_cfg(v).get("seen_marks", fallback))


## Conclusion ids of the level in display order (letters А, Б, В… follow this order). Empty with auto_conclusion.
static func conclusions(v: Dictionary) -> Array:
	if not auto_conclusion(v).is_empty():
		return []
	return Array(level_cfg(v).get("conclusions", []))


static func conclusion_key(v: Dictionary, c: String) -> String:
	return str(logic(v).get("conclusion_keys", {}).get(c, "pz.pier01.concl." + c))


## What a scene object proves when put into a point: its `detail`, or its id when it has none.
static func detail_of(obj: Dictionary) -> String:
	var d: Variant = obj.get("detail")
	return str(d) if d != null and str(d) != "" else str(obj.get("id", ""))


static func find_object(layout: Dictionary, level: String, id: String) -> Dictionary:
	for o in SearchLogic.objects(layout, level):
		if str(o.get("id", "")) == id:
			return o
	return {}


## «Done» is available when all three points are filled (and, legacy, a conclusion is picked).
static func can_submit(slots: Array, conclusion: String, v: Dictionary = {}) -> bool:
	if slots.size() < SLOTS:
		return false
	for s in slots:
		if str(s) == "":
			return false
	if not v.is_empty() and not auto_conclusion(v).is_empty():
		return true
	return conclusion != ""


## Rule name for a wrong detail in point `claim` (wrong_rules: by_detail → by_role[roles[detail]] → other).
static func wrong_rule(claim: String, detail: String, v: Dictionary) -> String:
	var lg := logic(v)
	var wr: Dictionary = lg.get("wrong_rules", {}).get(claim, {})
	var by_detail: Dictionary = wr.get("by_detail", {})
	if by_detail.has(detail):
		return str(by_detail[detail])
	var role: Variant = lg.get("roles", {}).get(detail)
	var by_role: Dictionary = wr.get("by_role", {})
	if role != null and by_role.has(role):
		return str(by_role[role])
	return str(wr.get("other", "other"))


## Check of three details (in point order) and a conclusion (ignored with auto_conclusion):
##   {ok, rule, n, m, parts: [bool × 3 points (+ conclusion, legacy)]}
## Points shown (easy, normal): point c is right when its detail ∈ answer[c].
## Points hidden (hard): the three details must cover the claims one each (answer lists do not overlap, so
##   exactly one detail from each list); parts then say which claims are covered.
## rule — the first wrong point from the top (conclusion last); n — right parts; m — count_parts.
static func check(details: Array, conclusion: String, v: Dictionary) -> Dictionary:
	var lg := logic(v)
	var ans: Dictionary = lg.get("answer", {})
	var cl := claims(v)
	var parts: Array = []
	var rule := ""
	if claims_shown(v):
		for i in cl.size():
			var d := str(details[i]) if i < details.size() else ""
			var ok: bool = d in Array(ans.get(cl[i], []))
			parts.append(ok)
			if not ok and rule == "":
				rule = wrong_rule(cl[i], d, v)
	else:
		for c in cl:
			var hits := 0
			for d in details:
				if str(d) in Array(ans.get(c, [])):
					hits += 1
			parts.append(hits == 1)
		for i in cl.size():
			if not parts[i] and rule == "":
				# a detail that covers nothing, or a second one of the same claim (spec 5.2: hard → «Неверно»)
				rule = "hidden_" + str(cl[i])
	if auto_conclusion(v).is_empty():
		var concl_ok: bool = conclusion == str(ans.get("conclusion", ""))
		parts.append(concl_ok)
		if rule == "" and not concl_ok:
			rule = str(lg.get("wrong_rules", {}).get("conclusion", "wrong_conclusion"))
	var n := 0
	for p in parts:
		if p:
			n += 1
	var m := int(lg.get("count_parts", parts.size()))
	return {"ok": rule == "", "rule": rule, "n": n, "m": m, "parts": parts}
