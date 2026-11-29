class_name MirrorLogic
extends RefCounted
## PZ-STUDY-03 (T06, class C) «Отпечаток на промокашке» (slice-02-spec 5.9; values PZ-STUDY-03): the hand mirror is a
## lens moved over the blotter; inside it the mirrored imprints read straight. Held over the key line for hold_s
## (on hard the lens is narrow: it must pass over all key_segments parts of the line) → CL-NOTARY-NOTE.
## Rects are in the blotter's local units; the key line rect comes from the text layout of the language (spec 9 п. 9).
## Pure logic.


static func lens_size(v: Dictionary) -> Vector2:
	return Vector2(360, 240) if str(v.get("lens", "wide")) == "wide" else Vector2(200, 120)


static func new_progress(v: Dictionary) -> Dictionary:
	var segs: Array = []
	for i in int(v.get("key_segments", 1)):
		segs.append(0.0)
	return {"segments": segs, "done": false}


## The lens covers enough of a segment of the key line to read it: its centre lies over the segment.
static func covers(lens: Rect2, seg: Rect2) -> bool:
	return seg.grow(6.0).has_point(lens.get_center())


## Split the key line rect into the level's parts (hard: 3).
static func segments(v: Dictionary, key_rect: Rect2) -> Array:
	var n := maxi(1, int(v.get("key_segments", 1)))
	var out: Array = []
	var w := key_rect.size.x / n
	for i in n:
		out.append(Rect2(key_rect.position + Vector2(w * i, 0), Vector2(w, key_rect.size.y)))
	return out


## A frame of holding the lens at `lens` for `dt` seconds. Returns true when the note is read.
static func hold(v: Dictionary, pr: Dictionary, lens: Rect2, key_rect: Rect2, dt: float) -> bool:
	if pr["done"]:
		return true
	var need := float(v.get("hold_s", 1.0)) / maxf(1.0, float(int(v.get("key_segments", 1))))
	var segs := segments(v, key_rect)
	for i in segs.size():
		if covers(lens, segs[i]):
			pr["segments"][i] = minf(need, float(pr["segments"][i]) + dt)
	var all_read := true
	for t in pr["segments"]:
		if float(t) < need - 0.0001:
			all_read = false
	pr["done"] = all_read
	return all_read
