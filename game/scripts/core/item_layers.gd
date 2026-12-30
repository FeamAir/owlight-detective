class_name ItemLayers
extends RefCounted
## Taken things vanish from the world (slice-02-spec v2.0-C.1 п. 5, designer 2.3; owner notes 5, 11). The panoramas
## and close-ups are rendered without the things the player takes; each is a layer (world/item_layers.yaml, made by
## tools/render_layers.sh — programmer A): on a panorama a sprite (yaw / pitch / width_deg / height_deg), on a
## close-up a cut-out (rect: x, y, w, h of the frame). A layer is drawn while its thing is still in the world.


static func entries(data: GameData) -> Dictionary:
	return data.raw.get("item_layers", {})


## Where a layer's place is (item_layers.yaml place, QA pass 3 K1): a starting place — while not taken; a reveal
## container — once its puzzle is solved (and not taken); an end place — once the thing was put there.
const PLACE_OPEN := {"buffet": "solved.PZ-DIN-01", "box": "solved.PZ-LIV-02", "clock_tray": "solved.PZ-HALL-01"}
const PLACE_END := {"clock": "solved.PZ-HALL-01", "desk": "solved.PZ-STUDY-03"}


static func shown(st: GameState, id: String, place: String) -> bool:
	if PLACE_END.has(place):
		return st.has(str(PLACE_END[place]))       # the bob in the clock, the mirror by the blotter
	if PLACE_OPEN.has(place) and not st.has(str(PLACE_OPEN[place])):
		return false
	return in_world(st, id)


## The thing is still where it lies: an item not taken, a document or snapshot not found; DECOY-… always.
static func in_world(st: GameState, id: String) -> bool:
	if id.begins_with("DECOY-"):
		return true
	if id.begins_with("IT-"):
		return not st.has("taken." + id) and not st.inventory.has(id)
	if id.begins_with("DOC-"):
		return not st.documents.has(id)
	if id.begins_with("SNAP-"):
		return not st.snapshots.has(id)
	return true


## Layers of a viewpoint now: [{id, image, yaw, pitch, width_deg, height_deg}].
static func for_vp(st: GameState, vp: String) -> Array:
	var out: Array = []
	if vp == "":
		return out                     # QA full-run r1 Н-5: close-up places have no vp — "" must not match them
	var all := entries(st.data)
	for id in all:
		for sh in all[id].get("shown_in", []):
			if str(sh.get("vp", "")) == vp and shown(st, str(id), str(sh.get("place", ""))):
				var e: Dictionary = sh.duplicate()
				e["id"] = str(id)
				out.append(e)
	return out


## Layers of a close-up now: [{id, image, rect: [x, y, w, h]}].
static func for_closeup(st: GameState, closeup: String) -> Array:
	var out: Array = []
	var all := entries(st.data)
	for id in all:
		for sh in all[id].get("shown_in", []):
			if str(sh.get("closeup", "")) == closeup and shown(st, str(id), str(sh.get("place", ""))):
				var e: Dictionary = sh.duplicate()
				e["id"] = str(id)
				out.append(e)
	return out
