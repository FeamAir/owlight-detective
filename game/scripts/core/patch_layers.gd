class_name PatchLayers
extends RefCounted
## Patch layers of painted viewpoints (slice-03-spec 5.5, QA zone 3 r1 Р6): a later state of a room that is already
## painted — the hall clock at six / seven, the library door ajar, the safe open — is drawn over its panorama
## (a sprite: yaw / pitch / width_deg / height_deg, like the figures) or close-up (a cut-out: rect x, y, w, h of the
## frame) while its condition holds. Where: world/patch_layers.yaml (tools/render_patches.sh), when:
## world/patches.yaml; pictures: assets/patches/<image>.png.


static func shown(st: GameState, id: String) -> bool:
	var p: Dictionary = st.data.raw.get("patches", {}).get(id, {})
	return not p.is_empty() and st.cond_ok(p.get("when"))


static func _where(st: GameState, key: String, target: String) -> Array:
	var out: Array = []
	if target == "":
		return out                     # QA full-run r1 Н-5: an empty viewpoint / close-up matches no place
	var all: Dictionary = st.data.raw.get("patch_layers", {})
	for id in all:
		if not shown(st, str(id)):
			continue
		for sh in all[id].get("shown_in", []):
			if str(sh.get(key, "")) == target:
				var e: Dictionary = sh.duplicate()
				e["id"] = str(id)
				out.append(e)
	return out


## Patch layers of a viewpoint now: [{id, image, yaw, pitch, width_deg, height_deg}].
static func for_vp(st: GameState, vp: String) -> Array:
	return _where(st, "vp", vp)


## A viewpoint's layers, the top one first: the smaller on the larger (the key plate on the ajar door of П26), unless
## patches.yaml says `over: [ids]` — a near thing drawn over a smaller far one (QA zone 10 r2 Н-3: the bookcase's
## leaf swung into the study is in front of the safe, 3.9 m against 5.8 m from VP-STUDY-1, so it goes over safe_open).
static func top_first(st: GameState, pls: Array) -> Array:
	var out := pls.duplicate()
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["width_deg"]) * float(a["height_deg"]) < float(b["width_deg"]) * float(b["height_deg"]))
	var pt: Dictionary = st.data.raw.get("patches", {})
	for a in out.duplicate():
		var over: Array = pt.get(str(a["id"]), {}).get("over", [])
		if over.is_empty():
			continue
		var i := out.find(a)
		var j := i
		for k in i:
			if over.has(str(out[k]["id"])):
				j = k
				break
		if j < i:
			out.remove_at(i)
			out.insert(j, a)
	return out


## Patch layers of a close-up now: [{id, image, rect: [x, y, w, h]}].
static func for_closeup(st: GameState, closeup: String) -> Array:
	return _where(st, "closeup", closeup)
