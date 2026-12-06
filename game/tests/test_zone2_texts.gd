extends TestCase
## slice-02-texts 13.4 (v2.1, 06.12): the programmer's part — the speakers of two re-assigned lines, the parameters of
## Martha's book in the document viewer (text and extra_by_level), the KIT-02 documents put together from values on
## both profiles (release has its own sums, so KIT-02 adds up there).


func _tr(lang: String) -> Callable:
	return func(key: String, params: Dictionary = {}) -> String: return data.ui(key, lang, params)


## 13.4 п. 1 + 13.3: DLG-END2-010 is Veronica's (Д6), DLG-BILJ-006 is Julian's version (spec 5.11 v2).
func test_reassigned_lines_have_their_speakers() -> void:
	var a := data.line("DLG-END2-010")
	eq(str(a.get("speaker_id")), "VERONICA", "END2-010 speaker")
	eq(str(a.get("style")), "speech", "END2-010 style")
	eq(str(a.get("emotion")), "guarded", "END2-010 emotion")
	var b := data.line("DLG-BILJ-006")
	eq(str(b.get("speaker_id")), "JULIAN", "BILJ-006 speaker")
	eq(str(b.get("style")), "speech", "BILJ-006 style")
	eq(str(b.get("emotion")), "smile", "BILJ-006 emotion")


## 13.4 п. 2: the document viewer fills {mark_sum}, {envelope}, {post_fee} — in the page and in extra_by_level —
## on every level, RU and EN, with the numbers of the active values profile.
func test_ledger_document_has_no_raw_params() -> void:
	var keep_data: GameData = Game.data
	var keep_state: GameState = Game.state
	var keep_lang: String = Game.settings["lang"]
	var keep_prof := data.values_profile
	Game.data = data
	for prof in ["test", "release"]:
		data.values_profile = prof
		for lvl in ["easy", "normal", "hard"]:
			Game.state = new_state(lvl)
			var v := data.values("PZ-KIT-02", lvl)
			var mark := str(int(v["envelope"]) + int(v["post_fees"]["letter"]))
			for lang in ["ru", "en"]:
				Game.settings["lang"] = lang
				var txt := DocumentView.doc_text("DOC-MARTHA-LEDGER")
				check(not txt.contains("{"), "%s/%s/%s: no raw parameter in the book: %s" % [prof, lvl, lang, txt.substr(txt.find("{"), 16)])
				# the earlier weeks (extra_by_level): four marked letters, each with the values sum
				check(txt.count("— " + mark) >= 5, "%s/%s/%s: the marked letter costs %s on the page and the earlier weeks" % [prof, lvl, lang, mark])
				var r := LedgerText.receipt("post_318", v, _tr(lang))
				check(not r.contains("{") and r.contains("— %d" % int(v["post_318"]["declared"])), "%s/%s/%s: receipt 318 from values: %s" % [prof, lvl, lang, r])
	data.values_profile = keep_prof
	Game.data = keep_data
	Game.state = keep_state
	Game.settings["lang"] = keep_lang


## 13.4 п. 3: on release the book, the prices, the fees and the receipts show the release numbers; on test the
## assembly gives back the strings themselves (the strings are the test layout).
func test_kit02_documents_from_values() -> void:
	var keep := data.values_profile
	for lvl in ["easy", "normal", "hard"]:
		data.values_profile = "test"
		var vt := data.values("PZ-KIT-02", lvl)
		var tr := _tr("ru")
		var raw: String = data.ui("doc.ledger." + lvl, "ru", LedgerText.params(vt))
		eq(LedgerText.book_page(vt, lvl, tr), raw, "test/%s: the page is the string itself" % lvl)
		data.values_profile = "release"
		var v := data.values("PZ-KIT-02", lvl)
		var page := LedgerText.book_page(v, lvl, tr)
		check(page.contains("— %d" % int(v["weekly_cash"])), "release/%s: the week's cash %d on the page" % [lvl, int(v["weekly_cash"])])
		var total := 0
		for row in v["rows"]:
			total += int(row[3])
			check(page.contains("— %d" % int(row[3])), "release/%s: row %s %d on the page" % [lvl, str(row[1]), int(row[3])])
		if typeof(v.get("totals_written")) == TYPE_DICTIONARY:
			check(page.contains("— %d" % total) and page.contains("— %d" % (int(v["weekly_cash"]) - total)),
				"release/%s: written totals %d / %d" % [lvl, total, int(v["weekly_cash"]) - total])
		check(not page.contains("— 200"), "release/%s: no test week cash (200) left" % lvl)
		var pl := LedgerText.pricelist(v, tr)
		check(pl.contains("— %d" % int(v["prices"]["bread"])) and not pl.contains("— 3\n"), "release/%s: shop prices from values: %s" % [lvl, pl.split("\n")[0]])
		eq(pl.split("\n").size(), v["prices"].size() + (1 if v.has("price_note") else 0), "release/%s: pencilled line only with price_note" % lvl)
		var po := LedgerText.postal(v, tr)
		check(po.contains("— %d" % int(v["post_fees"]["letter"])), "release/%s: postal fees" % lvl)
		for rc in v.get("receipts", []):
			var t := LedgerText.receipt(str(rc), v, tr)
			check(not t.contains("{"), "release/%s: receipt %s filled" % [lvl, str(rc)])
			if str(rc) == "shop_12oct":
				check(t.ends_with("22"), "release/%s: shop receipt total 12 + 10 = 22: %s" % [lvl, t])
			if str(rc) == "shop_old_kerosene":
				check(t.ends_with("— 12"), "release/%s: old kerosene 2 l × 6 = 12: %s" % [lvl, t])
		# KIT-02 adds up on release: the purse = the cash − the rows (normal, hard), the till answer the same
		var ans: Dictionary = v.get("answer", {}).get("till", {})
		if ans.has(lvl) and v.has("purse"):
			eq(int(ans[lvl]), int(v["weekly_cash"]) - total, "release/%s: till answer = cash − rows" % lvl)
			eq(LedgerLogic.purse_cash(v), int(v["weekly_cash"]) - total, "release/%s: purse = cash − rows" % lvl)
	data.values_profile = keep
