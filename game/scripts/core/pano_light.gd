class_name PanoLight
## The light of the panoramas now (slice-08-spec 4.5; brief: the evening tone in the engine). The zone the player is
## in — the latest slice whose entry event is set — gives it by `enter.light` (slice_05…07: day, slice_08: evening).
## In the evening a painted day panorama is toned by the engine (PanoramaView.set_light, pano_evening.gdshader);
## a panorama painted for its own hour (`_eve`, `_dusk`, `_night` in its name: pan_sec_1_eve, pan_gard_n1_dusk) is not.

const OWN_HOUR := ["_eve", "_dusk", "_night", "_lantern"]


## The zone's light: "evening", "day" or "" (the slice says nothing).
static func zone_light(st: GameState) -> String:
	var best := 0
	var light := ""
	for key: String in st.data.raw:
		if not key.begins_with("slice"):
			continue
		var n := 1 if key == "slice" else int(key.substr(5))
		var en: Dictionary = st.data.raw[key].get("enter", {}) if st.data.raw[key] is Dictionary else {}
		var evs: Array = en.get("events", [])
		if evs.is_empty() or not st.has("ev." + str(evs[0])) or n < best:
			continue
		best = n
		light = str(en.get("light", ""))
	return light


## The tone for this panorama: "evening" or "" (as painted).
static func of(st: GameState, panorama: String) -> String:
	if zone_light(st) != "evening":
		return ""
	for suf: String in OWN_HOUR:
		if panorama.ends_with(suf) or panorama.contains(suf + "_"):
			return ""
	return "evening"
