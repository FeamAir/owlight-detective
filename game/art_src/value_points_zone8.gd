## Value places of zone 8 that the blockout has no anchors for (slice-08-spec 6.3, 6.7; QA zone8-paint-r1 С-3…С-5):
## world points from the blockout's own constants (blockout_zone8.gd _safe, _pianola, _boxes_case), injected as
## anchors by value_places.gd (--points=res://art_src/value_points_zone8.gd). Not a render source: the blockout and its
## render stamps stay as they are.
##   sec_ring_1…5   the five ring places on the safe's door, left to right (the level shows the middle n);
##   mus_hammer_1…5 the five hammers over the pianola's keys, left to right (R Y G B W, Zone8Puzzles.NOTES);
##   mus_case_<slot> the boxes in the glass case: the upper shelf top_1…4 left to right, the lower shelf low_1…3.

const Z8 := preload("res://art_src/blockout_zone8.gd")

## cu_mus_boxes (artist 1, 25.12): the slots of the empty glass case measured on the repainted close-up, fractions of
## the 1600×720 picture (x, y, radius of the height) — the box's centre, as ValueLayers8.music_box takes it (its
## bottom at y + 0.55 r). The upper row stands on the upper shelf (its top at y ≈ 0.424, the shelf's front edge
## 0.43…0.465), four across between the case's back posts; the lower row on the bottom of the case (its foot at
## y ≈ 0.778, the bottom seen 0.73…0.83), three across right of Tarn's plate (x ≤ 0.25). The game reads them from
## ValueLayers8.CASE (art_src is not exported) — keep the two the same.
const CU_CASE := {"top_1": Vector3(0.2750, 0.3600, 0.1150), "top_2": Vector3(0.4250, 0.3600, 0.1150),
	"top_3": Vector3(0.5750, 0.3600, 0.1150), "top_4": Vector3(0.7250, 0.3600, 0.1150),
	"low_1": Vector3(0.3100, 0.7170, 0.1110), "low_2": Vector3(0.5000, 0.7170, 0.1110), "low_3": Vector3(0.6900, 0.7170, 0.1110)}


static func points() -> Array:
	var out: Array = []
	var front := Vector3(Z8.SEC_SAFE.x + 0.265, Z8.F + 0.78, Z8.SEC_SAFE.y)
	for k in 5:                       # the camera looks −x from the room: +z is on the left of the safe's door
		out.append({"id": "sec_ring_%d" % (k + 1), "pos": front + Vector3(0.03, 0.06, 0.16 - k * 0.08), "radius": 0.032,
			"vps": ["VP-SEC-1"]})
	var pc := Vector3(Z8.MUS_X1 - Z8.WALL_T - 0.35, Z8.F, Z8.MUS_PIANOLA.y)
	for k in 5:                       # the camera looks +x: +z is on the right
		out.append({"id": "mus_hammer_%d" % (k + 1), "pos": pc + Vector3(-0.33, 0.9, -0.5 + k * 0.25), "radius": 0.03,
			"vps": ["VP-MUS-1"]})
	var cc := Vector3(Z8.MUS_X0 + Z8.WALL_T + 0.22, Z8.F, Z8.MUS_BOXES.y)
	for k in 4:                       # the camera looks −x: +z is on the left
		out.append({"id": "mus_case_top_%d" % (k + 1), "pos": Vector3(cc.x + 0.02, Z8.F + 1.29, cc.z + 0.5 - k * 0.333),
			"radius": 0.11, "vps": ["VP-MUS-1"]})
	for k in 3:
		out.append({"id": "mus_case_low_%d" % (k + 1), "pos": Vector3(cc.x + 0.02, Z8.F + 0.96, cc.z + 0.42 - k * 0.42),
			"radius": 0.11, "vps": ["VP-MUS-1"]})
	return out
