class_name BoardLogic
extends RefCounted
## PZ-CASE-01 (T20) «Ушёл ли Тарн сам?» — the case board in the notebook (slice-02-spec 5.11; values PZ-CASE-01).
## Slots «…доказывает, что» (S1…S6 by level) take one card each; the pool is the board cards the player owns (on hard —
## every act I card owned: decoys too); a conclusion A…D. «Готово» checks. Card codes K1…K8 / K1b map to clue IDs
## (values cards); the hard links name some clues directly (CL-STUDY-CUP). Pure logic.

const CONCLUSIONS := ["A_drowned", "B_left_at_gate", "C_no_stroll", "D_evening_walk"]


static func card_id(v: Dictionary, code: String) -> String:
	return str(v.get("cards", {}).get(code, code))


static func slots(v: Dictionary) -> Array:
	return v.get("slots", [])


## Clue IDs that fit a slot on this level.
static func slot_cards(v: Dictionary, slot: String) -> Array:
	var out: Array = []
	for c in v.get("links", {}).get(slot, []):
		out.append(card_id(v, str(c)))
	return out


## The pool on the screen: owned cards of the level pool (easy / normal: the codes listed; hard: every owned clue of
## act I — the board cards and the decoys of pool C).
static func pool(v: Dictionary, owned: Array, all_clues: Array = []) -> Array:
	var out: Array = []
	var p: Variant = v.get("pool")
	if typeof(p) == TYPE_ARRAY:
		for code in p:
			var cid := card_id(v, str(code))
			if owned.has(cid) and not out.has(cid):
				out.append(cid)
	else:
		for cid in (all_clues if not all_clues.is_empty() else owned):
			if owned.has(cid) and not out.has(cid):
				out.append(cid)
	return out


## Board cards in the notebook (S-08 opens at 3): the owned clues that are board cards (values cards).
static func board_cards_owned(v: Dictionary, owned: Array) -> int:
	var n := 0
	for code in v.get("cards", {}):
		if owned.has(card_id(v, str(code))):
			n += 1
	return n


## Check of the board: {rule, n, m, wrong_slots: [slot]}. n — right parts of m (slots + the conclusion, normal: «Верно
## N из M»). Rules (progression feedback_rules): gate_card — CL-GATE-2310 in a slot (easy E1); wrong_slot — another
## card in a wrong slot; concl_A / concl_B / concl_D — every slot right, the conclusion is not C; correct.
static func check(v: Dictionary, placed: Dictionary, conclusion: String) -> Dictionary:
	var wrong: Array = []
	var n := 0
	var gate_card := card_id(v, "K7")
	var gate_in := false
	for s in slots(v):
		var c := str(placed.get(s, ""))
		if c == gate_card:
			gate_in = true
		if c != "" and slot_cards(v, s).has(c):
			n += 1
		else:
			wrong.append(s)
	var answer := str(v.get("answer", "C_no_stroll"))
	if conclusion == answer:
		n += 1
	var m := slots(v).size() + 1
	if wrong.is_empty() and conclusion == answer:
		return {"rule": "correct", "n": n, "m": m, "wrong_slots": []}
	var rule := ""
	if gate_in:
		rule = "gate_card"
	elif not wrong.is_empty():
		rule = "wrong_slot"
	else:
		match conclusion:
			"A_drowned": rule = "concl_A"
			"B_left_at_gate": rule = "concl_B"
			"D_evening_walk": rule = "concl_D"
			_: rule = "other"
	return {"rule": rule, "n": n, "m": m, "wrong_slots": wrong}


## The «Почему» card of the board: the card in S1 (normal, hard) or, on easy, by what the player owns.
static func s1_card(v: Dictionary, placed: Dictionary) -> String:
	return str(placed.get("S1", ""))


## The answer for the debug build / tests: {slot: clue} using the owned cards.
static func answer(v: Dictionary, owned: Array) -> Dictionary:
	var out := {}
	for s in slots(v):
		for c in slot_cards(v, s):
			if owned.has(c):
				out[s] = c
				break
	return out


## The «доказывает, что» string key of a slot: S1 → pz.case01.slot.c1.
static func slot_key(slot: String) -> String:
	return "pz.case01.slot.c" + slot.substr(1)


static func conclusion_key(c: String) -> String:
	return "pz.case01.concl." + c.substr(0, 1)
