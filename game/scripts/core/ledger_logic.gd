class_name LedgerLogic
extends RefCounted
## PZ-KIT-02 (T15, bonus) «Счета Марты» (slice-02-spec 5.2; values PZ-KIT-02). Three statements of Clara:
## line «эта строка расходится с ценами» ← a row of the book; explain «это объясняет, куда ушла разница» ← a receipt,
## a price or a fee; till «касса сходится до кроны» ← the purse (or the written total on easy).
## Evidence IDs: "row:<i>" (row index), "total" (the written total, easy), "rc:<receipt>", "price:<item>",
## "fee:<kind>", "purse". Pure logic — tests/test_zone2_puzzles.gd.


static func rows(v: Dictionary) -> Array:
	return v.get("rows", [])


## Every piece of evidence on the screen, in column order: book rows (+ the total on easy), the purse and the
## receipts, the price list and the postal fees.
static func evidence(v: Dictionary) -> Array:
	var out: Array = []
	for i in rows(v).size():
		out.append("row:%d" % i)
	if typeof(v.get("totals_written")) == TYPE_DICTIONARY:
		out.append("total")
	if v.has("purse"):
		out.append("purse")
	for r in v.get("receipts", []):
		out.append("rc:" + str(r))
	for p in v.get("prices", {}):
		out.append("price:" + str(p))
	for f in v.get("post_fees", {}):
		out.append("fee:" + str(f))
	return out


static func row_item(v: Dictionary, ev: String) -> String:
	if not ev.begins_with("row:"):
		return ""
	var i := int(ev.substr(4))
	return str(rows(v)[i][1]) if i >= 0 and i < rows(v).size() else ""


static func row_sum(v: Dictionary, ev: String) -> int:
	if not ev.begins_with("row:"):
		return 0
	var i := int(ev.substr(4))
	return int(rows(v)[i][3]) if i >= 0 and i < rows(v).size() else 0


static func spent(v: Dictionary) -> int:
	var n := 0
	for r in rows(v):
		n += int(r[3])
	return n


static func purse_cash(v: Dictionary) -> int:
	var p: Dictionary = v.get("purse", {})
	return int(p.get("notes10", 0)) * 10 + int(p.get("coins1", 0))


## The till balances: weekly cash − rows = the purse (or the written «left» on easy).
static func till_balances(v: Dictionary) -> bool:
	var left := int(v.get("weekly_cash", 0)) - spent(v)
	if typeof(v.get("totals_written")) == TYPE_DICTIONARY:
		return left == int(v["totals_written"].get("left", -1))
	return left == purse_cash(v)


static func correct_for(v: Dictionary, claim: String, ev: String) -> bool:
	var ans: Dictionary = v.get("answer", {})
	match claim:
		"line":
			return row_item(v, ev) in Array(ans.get("line", []))
		"explain":
			return ev.begins_with("rc:") and ev.substr(3) in Array(ans.get("explain", []))
		"till":
			# the purse (normal, hard) or, on easy where the total is written, that total
			return (ev == "purse" and "purse" in Array(ans.get("till", []))) or (ev == "total" and not v.has("purse"))
	return false


## {rule, n, m}: n correct statements of m. Rules (progression feedback_rules): total_row — the «Итого» row as the
## odd line; kerosene — the paraffin row (its new price is pencilled at the bottom); fee_as_explain — the line is
## right, the explanation is a postal fee; till_wrong — the till is not the purse; other.
static func classify(v: Dictionary, claims: Dictionary) -> Dictionary:
	var parts: Array = v.get("claims", ["line", "explain", "till"])
	var n := 0
	for c in parts:
		if correct_for(v, c, str(claims.get(c, ""))):
			n += 1
	var m := parts.size()
	if n == m:
		return {"rule": "correct", "n": n, "m": m}
	var line := str(claims.get("line", ""))
	var rule := "other"
	if line == "total":
		rule = "total_row"
	elif row_item(v, line) == "kerosene":
		rule = "kerosene"
	elif correct_for(v, "line", line) and str(claims.get("explain", "")).begins_with("fee:"):
		rule = "fee_as_explain"
	elif not correct_for(v, "till", str(claims.get("till", ""))):
		rule = "till_wrong"
	return {"rule": rule, "n": n, "m": m}


## Clara's margin: the sums of the tapped rows, one under the other, and their total.
static func margin(v: Dictionary, tapped: Array) -> Dictionary:
	var sums: Array = []
	var total := 0
	for ev in tapped:
		var s := row_sum(v, str(ev))
		sums.append(s)
		total += s
	return {"sums": sums, "total": total}
