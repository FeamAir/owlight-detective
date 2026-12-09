extends SceneTree
## Test of the exact distance pass of render_sample_z2.gd (09.12: format 1 read near walls up to ~0.35 m too near).
## A known wall straight ahead at 0.5…1 m (and 3 m, 11 m) must read back within 2 cm. Needs a real renderer:
##   xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 \
##       -s res://art_src/painted/z2/test_dist_pass.gd
## Prints «DIST PASS: OK» / «DIST PASS: FAIL», exit code 0 / 1. The math alone: python3 game/art_src/painted/z2/distcode.py

const Z2 := preload("res://art_src/painted/z2/render_sample_z2.gd")
const FAR := 14.0
const WALLS := [0.5, 0.6, 0.75, 0.9, 1.0, 3.0, 11.0]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var bad := 0
	for pair in await Z2.dist_selfcheck(root, FAR, WALLS):
		var err := float(pair[1]) - float(pair[0])
		var ok := absf(err) < 0.02
		if not ok:
			bad += 1
		print("dist wall %.3f m → %.4f m, error %+.2f cm %s" % [pair[0], pair[1], err * 100.0, "ok" if ok else "FAIL"])
	print("DIST PASS: %s" % ("OK" if bad == 0 else "FAIL (%d)" % bad))
	quit(0 if bad == 0 else 1)
