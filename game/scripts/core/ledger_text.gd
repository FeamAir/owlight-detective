class_name LedgerText
extends RefCounted
## PZ-KIT-02 documents put together from values (slice-02-texts 5.3 / 13.4, v2.1, director decision 9): Martha's
## book page (doc.ledger.<level>), the earlier weeks (doc.ledger.prev), the shop prices (doc.pricelist), the postal
## fees (doc.postal) and the receipts (doc.receipt.*). The strings give only the words, the order and the line format
## («Статья, кол-во — сумма»); every sum, price, fee and the week's cash come from values, so the release profile
## (week 240, letter 62, its own prices) shows its own numbers and KIT-02 adds up there. data_build.py checks that the
## strings and the values line up (the same assembly in Python: test strings + test values = the strings themselves).
##
## tr: Callable(key: String, params: Dictionary) -> String — Game.t in the game, GameData.ui(…, lang, …) in tests.

const RECEIPT_KEYS := {"shop_12oct": "doc.receipt.shop", "post_318": "doc.receipt.post", "tarn_note": "doc.receipt.note",
	"shop_old_kerosene": "doc.receipt.old"}


static func _int(x: Variant) -> int:
	return int(x) if x != null else 0


## {mark_sum} (the marked letter: the envelope + the letter fee), {envelope}, {post_fee} — the parameters the texts use.
static func params(v: Dictionary) -> Dictionary:
	var p318: Dictionary = v.get("post_318", {})
	var env := _int(p318.get("declared", v.get("envelope", 0)))
	var fee := _int(p318.get("fee", Dictionary(v.get("post_fees", {})).get("letter", 0)))
	return {"mark_sum": str(_int(v.get("envelope", env)) + _int(Dictionary(v.get("post_fees", {})).get("letter", 0))),
		"envelope": str(env), "post_fee": str(fee)}


## Every «— N» of a line, in order, gets the next number of nums (missing numbers leave the text as is).
static func sub_sums(line: String, nums: Array) -> String:
	var re := RegEx.new()
	re.compile("— (\\d+)")
	var out := ""
	var at := 0
	var k := 0
	for m in re.search_all(line):
		out += line.substr(at, m.get_start() - at)
		out += "— %d" % int(nums[k]) if k < nums.size() else m.get_string()
		at = m.get_end()
		k += 1
	return out + line.substr(at)


static func count_sums(line: String) -> int:
	var re := RegEx.new()
	re.compile("— (\\d+)")
	return re.search_all(line).size()


## «Хлеб, 2 буханки» — the quantity right after the comma comes from the row too.
static func _sub_qty(line: String, qty: int) -> String:
	var re := RegEx.new()
	re.compile("^([^,—]*, )(\\d+)( )")
	var m := re.search(line)
	if m == null:
		return line
	return m.get_string(1) + str(qty) + m.get_string(3) + line.substr(m.get_end())


## The page of the level: the first line with a sum is the week's cash, then every one-sum line is the next values row
## (its sum and quantity), a two-sum line is the written totals (spent, left).
static func book_page(v: Dictionary, level: String, tr: Callable) -> String:
	var lines: PackedStringArray = str(tr.call("doc.ledger." + level, params(v))).split("\n")
	var rows: Array = v.get("rows", [])
	var tw: Variant = v.get("totals_written", false)
	var ri := 0
	var header_done := false
	for i in lines.size():
		var n := count_sums(lines[i])
		if n == 0:
			continue
		if not header_done:
			lines[i] = sub_sums(lines[i], [_int(v.get("weekly_cash", 0))])
			header_done = true
		elif n >= 2 and typeof(tw) == TYPE_DICTIONARY:
			lines[i] = sub_sums(lines[i], [_int(tw.get("spent", 0)), _int(tw.get("left", 0))])
		elif ri < rows.size():
			lines[i] = _sub_qty(sub_sums(lines[i], [_int(rows[ri][3])]), _int(rows[ri][2]))
			ri += 1
	return "\n".join(lines)


static func prev_pages(v: Dictionary, tr: Callable) -> String:
	return str(tr.call("doc.ledger.prev", params(v)))


## The shop prices: line i ↔ the i-th price of values (their order), the pencilled last line ↔ price_note.new; a level
## without price_note (easy) has no pencilled line (as on the KIT-02 screen).
static func pricelist(v: Dictionary, tr: Callable) -> String:
	var lines: PackedStringArray = str(tr.call("doc.pricelist", {})).split("\n")
	var prices: Dictionary = v.get("prices", {})
	var keys: Array = prices.keys()
	var out: PackedStringArray = []
	for i in lines.size():
		if i < keys.size():
			out.append(sub_sums(lines[i], [_int(prices[keys[i]])]))
		elif v.has("price_note"):
			out.append(sub_sums(lines[i], [_int(Dictionary(v["price_note"]).get("new", 0))]))
	return "\n".join(out)


## The postal fees, in the order of values post_fees.
static func postal(v: Dictionary, tr: Callable) -> String:
	return sub_sums(str(tr.call("doc.postal", {})), Dictionary(v.get("post_fees", {})).values())


## A receipt: the shop one sums the rows of its day (and its total at the end); the old one is the kerosene row
## at the price before the pencilled change; the postal one has {envelope} / {post_fee}.
static func receipt(id: String, v: Dictionary, tr: Callable) -> String:
	var txt := str(tr.call(str(RECEIPT_KEYS.get(id, "doc.receipt.note")), params(v)))
	var rows: Array = v.get("rows", [])
	if id == "shop_12oct":
		var sums: Array = []
		for r in rows:
			if str(r[0]) == "12 Oct":
				sums.append(_int(r[3]))
		txt = sub_sums(txt, sums)
		var total := 0
		for s in sums:
			total += int(s)
		var re := RegEx.new()
		re.compile("(\\d+)\\s*$")
		var m := re.search(txt)
		if m != null and sums.size() > 0 and txt.substr(maxi(0, m.get_start() - 2), 2) != "— ":
			txt = txt.substr(0, m.get_start()) + str(total)
	elif id == "shop_old_kerosene":
		var qty := 0
		for r in rows:
			if str(r[1]) == "kerosene":
				qty = _int(r[2])
				break
		txt = sub_sums(txt, [qty * _int(Dictionary(v.get("prices", {})).get("kerosene", 0))])
	return txt
