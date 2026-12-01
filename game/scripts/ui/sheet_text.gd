class_name SheetText
extends RefCounted
## Art pilot 01 (vision designer 4.1, «documents in the world»): a sheet in a close-up carries its REAL text, written
## by the engine on the paper of the render — the same strings as the reader, so RU and EN need no new pictures.
## Where the paper is and which text goes on it: world/cu_zones.yaml <asset>.sheets (tools/cu_zones.py SHEETS):
## {zone, title, text, rot, top, money}. Lines «Name — 3» are set as a price list: name left, the amount right, a
## dotted leader between. Small in the close-up (the title reads, the rest says «a list of prices»); the tap opens
## the reader as before.

const INK := Color("#2A2620")


static func sheets_of(asset: String) -> Array:
	return Game.data.raw.get("cu_zones", {}).get(asset, {}).get("sheets", [])


## rect — the paper's place on the screen (bounding box of the tilted sheet).
static func draw(ci: CanvasItem, rect: Rect2, sh: Dictionary) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var font := ThemeDB.fallback_font
	var rot := deg_to_rad(-float(sh.get("rot", 0.0)))           # screen y goes down
	# the sheet itself inside its bounding box: undo the tilt's growth
	var c := absf(cos(rot))
	var s := absf(sin(rot))
	var det := c * c - s * s
	var w := (rect.size.x * c - rect.size.y * s) / det
	var h := (rect.size.y * c - rect.size.x * s) / det
	var title := Game.t(str(sh.get("title", "")))
	var body := Game.t(str(sh.get("text", ""))).replace("\\n", "\n")
	if bool(sh.get("money", false)):
		body = DocumentView.money(body)
	var lines := body.split("\n")
	var pad := w * 0.09
	var top := h * float(sh.get("top", 0.12))
	var avail := h - top - pad
	var lh := avail / float(lines.size() + 1.6)
	var fs := clampi(int(lh * 0.78), 6, 64)
	ci.draw_set_transform(rect.get_center(), rot, Vector2.ONE)
	var x0 := -w * 0.5 + pad
	var x1 := w * 0.5 - pad
	var y := -h * 0.5 + top
	var tfs := clampi(int(fs * 1.35), 7, 80)
	var tw := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x
	tfs = int(tfs * minf(1.0, (x1 - x0) / maxf(tw, 1.0)))
	y += float(tfs)
	ci.draw_string(font, Vector2(-w * 0.5, y), title, HORIZONTAL_ALIGNMENT_CENTER, w, tfs, INK)
	ci.draw_string(font, Vector2(-w * 0.5 + 0.6, y), title, HORIZONTAL_ALIGNMENT_CENTER, w, tfs, INK)   # printed bold
	# one size for all the names (the widest one fits), like a printed list
	var nfs_all := fs
	for ln in lines:
		var pp := ln.split(" — ")
		if pp.size() == 2 and not _addendum(pp[0]):
			var room := (x1 - x0) - font.get_string_size(pp[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x - fs
			var nw0 := font.get_string_size(pp[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if nw0 > room:
				nfs_all = mini(nfs_all, int(fs * room / maxf(nw0, 1.0)))
	y += lh * 0.25
	ci.draw_line(Vector2(x0, y), Vector2(x1, y), Color(INK, 0.7), maxf(1.0, fs * 0.08))
	for ln in lines:
		y += lh
		var parts := ln.split(" — ")
		if parts.size() == 2:
			var name := parts[0]
			var price := parts[1]
			var pw := font.get_string_size(price, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var nw := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var nfs := nfs_all
			var col := INK
			if _addendum(name):                                     # «From 10 October…» — added by hand, in red
				col = Color("#7A2A22")
				nfs = mini(fs, int(fs * ((x1 - x0) - pw - fs) / maxf(nw, 1.0)))
			nw = font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs).x
			ci.draw_string(font, Vector2(x0, y), name, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs, col)
			ci.draw_string(font, Vector2(x1 - pw, y), price, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
			var dx := x0 + nw + fs * 0.4
			while dx < x1 - pw - fs * 0.4:                          # the dotted leader
				ci.draw_circle(Vector2(dx, y - fs * 0.25), maxf(0.6, fs * 0.06), Color(INK, 0.8))
				dx += fs * 0.45
		else:
			var lfs := fs
			var lw := font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if lw > x1 - x0:
				lfs = int(fs * (x1 - x0) / lw)
			ci.draw_string(font, Vector2(x0, y), ln, HORIZONTAL_ALIGNMENT_LEFT, -1, lfs, Color("#7A2A22"))   # the hand-written addendum
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A dated line («С 10 октября керосин», "From 10 October, paraffin") is a later note on the printed list.
static func _addendum(name: String) -> bool:
	for ch in name:
		if ch >= "0" and ch <= "9":
			return true
	return false
