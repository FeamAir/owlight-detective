class_name PanoramaView
extends Control
## 360° view of an equirectangular panorama (дизайн 2.2): swipe with inertia, tilt ±40° with a soft stop,
## tap → hotspot / transition mark by yaw/pitch, long press 0.4 s. Draws the detail layer (signs),
## ink transition marks, easy-level shimmer and the debug overlay (hotspot outlines + yaw/pitch).

signal tapped(pick: Dictionary)          # {type: "hotspot"/"exit"/"none", id, index, yaw, pitch}
signal long_pressed(pick: Dictionary)
signal swiped

const PITCH_LIMIT := 40.0
const TAP_SLOP := 24.0                   # px movement that still counts as a tap
const LONG_PRESS := 0.4
const MIN_TOUCH_UNITS := 48.0            # 24 dp radius = 48 dp target (дизайн 3.0)

var yaw := 0.0
var pitch := 0.0
## Asked vertical field of view; on a wide screen the projection variant may narrow it — projection() is what is drawn.
var vfov := 75.0
var interactive := true
var dim := 0.0:
	set(v):
		dim = v
		_update_veil()
var blur := 0.0:
	set(v):
		blur = v
		_update_veil()
## Owner notes art v1 п. 5 (brief 41): no interface marks over a talk or a window. While true (or while the view is
## blurred for a talk) the transition marks, door badges, «…» bubbles and the easy-level shimmer are not drawn;
## the world itself (people, things, signs in the stone) stays. Set by the explore screen.
var marks_hidden := false
## Screen rects (this view's coordinates) a transition mark must never sit under: the corner buttons. A mark that
## would touch one is moved the shortest way clear of them, staying on screen (mark_pos); taps follow the moved mark.
var avoid_rects: Array = []

var hotspots: Array = []    # [{id, yaw, pitch, size_deg, hit?}]
var exits: Array = []       # [{index, yaw, pitch, locked, icon, to, label, fresh, hotspot?}] — hotspot: a zone's mark
var decals: Array = []      # [{kind: "sign"/"wallclock"/"drawer", sign, yaw, pitch, size_deg, style}] — signs: relief in the stone
## zone 2 (director decision 6, spec 1.3): signs over door zones [{yaw, pitch, size_deg, kind: keyhole/hand/unvisited}]
var badges: Array = []
## v1.4 people and props over the panorama (sprites of world/people_sprites.yaml, NpcLogic.present / props):
## [{id, tex, yaw, pitch, width_deg, height_deg, talk (the «…» bubble), alpha, breathe}]. Drawn under the marks;
## their tap zones are hotspots of priority 0 (added by the screen): doors and marks always win, zones win only off
## the figure's own pixels (pick_hotspot).
var figures: Array = []
var route_to := ""          # v1.4 map route (spec 14.7): the mark leading to this viewpoint glows until arrival
var show_debug := false
var shimmer := false

var _mat: ShaderMaterial
var _mode := PanoMath.view_mode(null)   # per-viewpoint projection (set_projection; viewpoints.yaml projection)
var _rect: ColorRect
var _overlay: Control              # interface marks (exits, badges, «…»)
var _world: Control                # people, things, patches, clocks drawn over the panorama
var _tone: ColorRect               # the evening tone over the panorama and _world (PanoLight)
var _tone_bb: BackBufferCopy
var _tone_mat: ShaderMaterial
var light := ""                    # "" — as painted; "evening" — the engine's evening tone (set_light)
var _relief: ReliefLayer          # signs carved in the painted stone (SignDraw.relief)
var _veil: ColorRect              # talk background: blurs and dims the panorama with everything standing in it
var _veil_mat: ShaderMaterial
var _vel := Vector2.ZERO          # deg/s (yaw, pitch)
var _touch_down := false
var _touch_start := Vector2.ZERO
var _touch_last := Vector2.ZERO
var _touch_time := 0.0
var _moved := false
var _long_fired := false
var _last_drag_v := Vector2.ZERO
var _last_tap_info := ""
var _time := 0.0
var _mark_seen_at := {}           # exit "to" → time the mark first came on screen in this visit (pulse)

var fx: PanoFxLayer               # falling leaves, birds («живая картинка»)
var fx_enabled := false            # the viewpoint has effects and the setting «Анимация окружения» is on
var _fx_time := 0.0
var _idle := 0.0                   # seconds without input — the idle frame cap saves battery

var idle_fps := 30                 # frame cap while nobody touches the screen and effects run (0 = no cap)
const IDLE_AFTER := 3.0
const SPRITE_GRID := Vector2i(8, 4)   # figure / item layer mesh: columns × rows (perspective, round 6b)

const MARK_PULSE_TIME := 3.0      # strong pulse after a mark first appears on screen
const MARK_LABEL_FONT := 30


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_rect = ColorRect.new()
	UiKit.full_rect(_rect)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://scripts/core/panorama.gdshader")
	_rect.material = _mat
	add_child(_rect)
	fx = PanoFxLayer.new()
	fx.view = self
	UiKit.full_rect(fx)
	add_child(fx)
	_relief = ReliefLayer.add_to(self)
	_relief.draw.connect(_draw_relief)
	_world = Control.new()
	UiKit.full_rect(_world)
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.draw.connect(_draw_world)
	add_child(_world)
	# the evening tone (slice enter.light: evening) over the panorama and everything standing in it, under the marks
	_tone_bb = BackBufferCopy.new()
	_tone_bb.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(_tone_bb)
	_tone = ColorRect.new()
	UiKit.full_rect(_tone)
	_tone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tone_mat = ShaderMaterial.new()
	_tone_mat.shader = load("res://scripts/ui/pano_evening.gdshader")
	_tone.material = _tone_mat
	add_child(_tone)
	set_light("")
	_overlay = Control.new()
	UiKit.full_rect(_overlay)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	var bb := BackBufferCopy.new()
	bb.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(bb)
	_veil = ColorRect.new()
	UiKit.full_rect(_veil)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil_mat = ShaderMaterial.new()
	_veil_mat.shader = load("res://scripts/ui/pano_veil.gdshader")
	_veil.material = _veil_mat
	add_child(_veil)
	_veil.visibility_changed.connect(func() -> void: bb.visible = _veil.visible)
	_update_veil()


## The talk background: the panorama shader stops its effects (a tiny blur radius switches them off), the veil blurs
## and dims the whole picture — panorama, people, things and signs alike (blur in panorama uv: × 360° → degrees).
func _update_veil() -> void:
	if _mat == null or _veil == null:
		return
	_mat.set_shader_parameter("dim", 0.0)
	_mat.set_shader_parameter("blur", 0.00001 if blur > 0.0 else 0.0)
	_veil.visible = blur > 0.0 or dim > 0.0
	var px := blur * 360.0 * PanoMath.px_per_degree(size, projection().x) if size.y > 0.0 else 0.0
	_veil_mat.set_shader_parameter("step_uv", Vector2(px / maxf(size.x, 1.0), px / maxf(size.y, 1.0)))
	_veil_mat.set_shader_parameter("dim", dim)


## The whole drawn mark round its point p: the icon plate above, the ellipse, the label plate below.
func mark_bounds(p: Vector2, e: Dictionary) -> Rect2:
	var text := str(e.get("label", ""))
	var half := 75.0
	if text != "":
		half = maxf(half, ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, MARK_LABEL_FONT).x * 0.5 + 18.0)
	var top := p.y - 22.0 - 30.0 - 27.0
	var bottom := p.y + 22.0 + 10.0 + (MARK_LABEL_FONT + 18.0 if text != "" else 0.0)
	return Rect2(Vector2(p.x - half, top), Vector2(half * 2.0, bottom - top))


## Where a transition mark is drawn (and tapped): its point in the panorama, moved the shortest way off the corner
## buttons (avoid_rects) when it would touch one — never under a button (owner/director review r3) — and off the
## marks before it in `exits` (QA zone 7 paint r2: in the gallery «В комнату Иды» and «в холл», 12° apart, were both
## lifted over the bottom buttons to one height and their labels ran into each other). {visible, pos}.
func mark_pos(e: Dictionary) -> Dictionary:
	var s := _mark_pos_alone(e)
	if not s["visible"]:
		return s
	var p: Vector2 = s["pos"]
	var placed: Array = []
	for f in exits:
		if is_same(f, e):
			break
		var sf := mark_pos(f)
		if sf["visible"]:
			placed.append(mark_bounds(sf["pos"], f).grow(6.0))
	if placed.is_empty() or not _rects_hit(mark_bounds(p, e), placed):
		return s
	var screen := Rect2(Vector2.ZERO, size)
	var grown: Array = []
	for r in avoid_rects:
		grown.append((r as Rect2).grow(10.0))
	var best := Vector2.ZERO
	var best_len := INF
	for rr: Rect2 in placed:
		var b := mark_bounds(p, e)
		if not rr.intersects(b):
			continue
		for m: Vector2 in [Vector2(rr.position.x - b.end.x, 0), Vector2(rr.end.x - b.position.x, 0),
				Vector2(0, rr.position.y - b.end.y), Vector2(0, rr.end.y - b.position.y)]:
			var nb := Rect2(b.position + m, b.size)
			if m.length() >= best_len or not screen.encloses(nb) or _rects_hit(nb, grown) or _rects_hit(nb, placed):
				continue
			best = m
			best_len = m.length()
	if best_len < INF:
		p += best
	return {"visible": true, "pos": p}


func _mark_pos_alone(e: Dictionary) -> Dictionary:
	var s := screen_pos(e["yaw"], e["pitch"])
	if not s["visible"]:
		return s
	var p: Vector2 = s["pos"]
	var b := mark_bounds(p, e)
	if p.x >= 0.0 and p.x <= size.x and b.size.x < size.x:
		# the icon is on screen: its label too (not cut by the screen edge)
		p.x += maxf(0.0, -b.position.x) - maxf(0.0, b.end.x - size.x)
		b = mark_bounds(p, e)
		s = {"visible": true, "pos": p}
	if avoid_rects.is_empty():
		return s
	var grown: Array = []
	for r in avoid_rects:
		grown.append((r as Rect2).grow(10.0))
	if not _rects_hit(b, grown):
		return s
	# candidates: just outside each button on each side; the shortest that clears every button and keeps the icon
	# on screen wins (a row of buttons along the bottom: «up» clears them all)
	var screen := Rect2(Vector2.ZERO, size)
	if not screen.grow(-24.0).has_point(p):
		# the icon hangs over the screen edge next to a button: bring it in first
		p = p.clamp(Vector2(24, 24), size - Vector2(24, 24))
		b = mark_bounds(p, e)
		if b.size.x < size.x:
			p.x += maxf(0.0, -b.position.x) - maxf(0.0, b.end.x - size.x)
			b = mark_bounds(p, e)
		if not _rects_hit(b, grown):
			return {"visible": true, "pos": p}
	var best := Vector2.ZERO
	var best_len := INF
	for rr: Rect2 in grown:
		for m: Vector2 in [Vector2(0, rr.position.y - b.end.y), Vector2(0, rr.end.y - b.position.y),
				Vector2(rr.position.x - b.end.x, 0), Vector2(rr.end.x - b.position.x, 0)]:
			if m.length() >= best_len or not screen.has_point(p + m):
				continue
			if _rects_hit(Rect2(b.position + m, b.size), grown):
				continue
			best = m
			best_len = m.length()
	if best_len < INF:
		p += best
	return {"visible": true, "pos": p}


static func _rects_hit(b: Rect2, rects: Array) -> bool:
	for r: Rect2 in rects:
		if r.intersects(b):
			return true
	return false


## True while interface marks may be drawn over the view (not during a talk, a scene or a window).
func marks_allowed() -> bool:
	return not marks_hidden and blur <= 0.0


## Transition marks (icon + label) that still touch a corner button — must stay empty (checks, tests).
func marks_under_buttons() -> Array:
	var out: Array = []
	if not marks_allowed():
		return out
	for e in exits:
		var m := mark_pos(e)
		if not m["visible"]:
			continue
		var b := mark_bounds(m["pos"], e)
		for r in avoid_rects:
			if (r as Rect2).intersects(b):
				out.append({"to": str(e.get("to", e.get("index", ""))), "mark": b, "button": r})
	return out


## Interface marks on screen now — what _draw_overlay draws over the world: [{kind: exit/badge/talk/shimmer, id}]
## (tests: none while a dialog or a window is open).
func marks_on_screen() -> Array:
	var out: Array = []
	if not marks_allowed():
		return out
	for e in exits:
		if screen_pos(e["yaw"], e["pitch"])["visible"]:
			out.append({"kind": "exit", "id": str(e.get("to", e.get("index", "")))})
	for bd in badges:
		if screen_pos(float(bd["yaw"]), float(bd["pitch"]))["visible"]:
			out.append({"kind": "badge", "id": str(bd.get("kind", ""))})
	for f in figures:
		if f.get("talk", false) and float(f.get("alpha", 1.0)) > 0.01 and screen_pos(float(f["yaw"]), float(f["pitch"]))["visible"]:
			out.append({"kind": "talk", "id": str(f["id"])})
	if shimmer:
		for h in hotspots:
			if not str(h["id"]).begins_with("NPC:") and screen_pos(h["yaw"], h["pitch"])["visible"]:
				out.append({"kind": "shimmer", "id": str(h["id"])})
	return out


func set_texture(tex: Texture2D) -> void:
	_mat.set_shader_parameter("pano", tex)


## The light of the picture (PanoLight.of): "evening" — the engine darkens and warms the painted day (slice-08-spec 4.5,
## exposure −0.6, warmer, deeper low corners) while the lamps, fire and their halos keep their brightness; "" — off.
func set_light(kind: String) -> void:
	light = kind
	var on := kind == "evening"
	_tone.visible = on
	_tone_bb.visible = on
	_tone_mat.set_shader_parameter("amount", 1.0 if on else 0.0)


## The panorama shown (an item card of a thing the engine draws looks at it close — ItemCard).
func get_texture() -> Texture2D:
	return _mat.get_shader_parameter("pano") as Texture2D


## «Живая картинка» of a viewpoint: cfg = GameData.ambient_fx(vp) (world/ambient_fx.yaml + generated pano_fx.yaml);
## on = the setting «Анимация окружения». Empty cfg or off → the plain panorama, no extra work per frame.
func set_fx(cfg: Dictionary, mask: Texture2D, on: bool) -> void:
	fx_enabled = on and not cfg.is_empty() and mask != null
	_mat.set_shader_parameter("fx_on", fx_enabled)
	if not fx_enabled:
		fx.configure({}, {})
		fx.visible = false
		_set_fps_cap(false)
		return
	_mat.set_shader_parameter("fx_mask", mask)
	var water: Dictionary = cfg.get("water", {})
	_mat.set_shader_parameter("water_ripple", float(water.get("ripple", 0.0)))
	_mat.set_shader_parameter("water_glint", float(water.get("glint", 0.0)))
	var fog: Dictionary = cfg.get("fog", {})
	_mat.set_shader_parameter("fog_amount", float(fog.get("amount", 0.0)))
	_mat.set_shader_parameter("fog_speed", float(fog.get("speed", 1.0)))
	_mat.set_shader_parameter("fog_lake", float(fog.get("lake", 0.0)))
	_mat.set_shader_parameter("crown_sway", float(cfg.get("crowns", {}).get("sway", 0.0)))
	var lamps: Array = cfg.get("lamps", [])
	var flick := 0.0
	for i in 2:
		var v := Vector4.ZERO
		if i < lamps.size():
			var l: Dictionary = lamps[i]
			v = Vector4(deg_to_rad(float(l["yaw"])), deg_to_rad(float(l["pitch"])),
				deg_to_rad(maxf(float(l.get("size_deg", 1.0)) * 0.5, 0.3)), deg_to_rad(float(l.get("sway_deg", 0.0))))
			flick = maxf(flick, float(l.get("flicker", 0.0)))
		_mat.set_shader_parameter("lamp%d" % i, v)
	_mat.set_shader_parameter("lamp_flicker", flick)
	fx.configure(cfg.get("leaves", {}), cfg.get("birds", {}))
	fx.visible = fx.active()


func _set_fps_cap(on: bool) -> void:
	var want := idle_fps if on else 0
	if Engine.max_fps != want:
		Engine.max_fps = want


func _exit_tree() -> void:
	_set_fps_cap(false)


func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag or ev is InputEventMouseButton or ev is InputEventKey:
		_idle = 0.0
		_set_fps_cap(false)


## New viewpoint: marks pulse again when they first come on screen.
func reset_marks() -> void:
	_mark_seen_at.clear()


func look_at_angles(y: float, p: float) -> void:
	yaw = PanoMath.wrap_yaw(y)
	pitch = clampf(p, -PITCH_LIMIT, PITCH_LIMIT)
	_vel = Vector2.ZERO


func _process(delta: float) -> void:
	_time += delta
	if fx_enabled and blur <= 0.0:
		_fx_time += delta
		_mat.set_shader_parameter("fx_time", fposmod(_fx_time, 3600.0))
		if fx.visible:
			fx.step(delta)
		_idle += delta
		_set_fps_cap(_idle > IDLE_AFTER and _vel.length() < 0.5 and not _touch_down and is_visible_in_tree())
	if _touch_down and not _moved and not _long_fired and _time - _touch_time >= LONG_PRESS:
		_long_fired = true
		long_pressed.emit(pick(_touch_start))
	if not _touch_down and _vel.length() > 0.5:
		yaw = PanoMath.wrap_yaw(yaw + _vel.x * delta)
		pitch += _vel.y * delta
		_vel *= pow(0.04, delta)           # inertia with smooth decay
	elif not _touch_down:
		_vel = Vector2.ZERO
	# soft stop at ±40°
	if not _touch_down and absf(pitch) > PITCH_LIMIT:
		pitch = lerpf(pitch, signf(pitch) * PITCH_LIMIT, minf(1.0, delta * 12.0))
		_vel.y = 0.0
	var sz := size
	if sz.y > 0.0:
		_mat.set_shader_parameter("cam_yaw", deg_to_rad(yaw))
		_mat.set_shader_parameter("cam_pitch", deg_to_rad(pitch))
		var pv := projection()
		_mat.set_shader_parameter("tan_half", tan(deg_to_rad(pv.x) * 0.5))
		_mat.set_shader_parameter("pannini_d", pv.y)
		_mat.set_shader_parameter("pannini_s", float(_mode["s"]))
		_mat.set_shader_parameter("pitch_shift", bool(_mode["shift"]))
		_mat.set_shader_parameter("aspect", sz.x / sz.y)
	_world.queue_redraw()
	_overlay.queue_redraw()
	_relief.queue_redraw()
	if _veil.visible:
		_update_veil()


func _gui_input(ev: InputEvent) -> void:
	if not interactive:
		return
	if ev is InputEventScreenTouch:
		if ev.index != 0:
			return
		if ev.pressed:
			_touch_down = true
			_touch_start = ev.position
			_touch_last = ev.position
			_touch_time = _time
			_moved = false
			_long_fired = false
			_vel = Vector2.ZERO
			_last_drag_v = Vector2.ZERO
		else:
			_touch_down = false
			if not _moved and not _long_fired:
				var p := pick(ev.position)
				_last_tap_info = "tap yaw %.1f° pitch %.1f°" % [p["yaw"], p["pitch"]]
				tapped.emit(p)
			elif _moved:
				_vel = _last_drag_v
		accept_event()
	elif ev is InputEventScreenDrag:
		if ev.index != 0 or not _touch_down:
			return
		if not _moved and ev.position.distance_to(_touch_start) > TAP_SLOP:
			_moved = true
			swiped.emit()
		if _moved:
			var deg_per_px := projection().x / maxf(size.y, 1.0)
			var d: Vector2 = ev.position - _touch_last
			yaw = PanoMath.wrap_yaw(yaw - d.x * deg_per_px)
			var over := absf(pitch) > PITCH_LIMIT
			var k := 0.3 if over else 1.0
			if bool(_mode["shift"]):
				# level camera: the image moves by Δ tan(pitch) — the picture stays under the finger at any pitch
				var tpx := 2.0 * tan(deg_to_rad(projection().x) * 0.5) / maxf(size.y, 1.0)
				pitch = clampf(rad_to_deg(atan(tan(deg_to_rad(pitch)) + d.y * tpx * k)), -PITCH_LIMIT - 8.0, PITCH_LIMIT + 8.0)
			else:
				pitch = clampf(pitch + d.y * deg_per_px * k, -PITCH_LIMIT - 8.0, PITCH_LIMIT + 8.0)
			var dt := maxf(get_process_delta_time(), 1.0 / 120.0)
			_last_drag_v = _last_drag_v.lerp(Vector2(-d.x, d.y) * deg_per_px / dt, 0.5)
		_touch_last = ev.position
		accept_event()


## What is under a screen point — one rule for all panoramas and screens (spec 14.1 п. 5, 14.9 п. 1):
## doors and transition marks (and a zone's mark, e.g. «К дому») win over zones; a person wins over zones where the
## figure's pixels are seen (pick_hotspot); among zones the higher `priority` wins (default 1; figures of people 0),
## then the smaller zone, then the nearer centre. A hotspot is a circle of
## size_deg (at least 48 dp) or, with `hit`, a yaw/pitch box around its centre (hotspots.yaml: hit: {left, right,
## up, down} in degrees) — so a big zone (the fountain) does not swallow what stands behind it (the house).
func pick(pos: Vector2) -> Dictionary:
	var pv := projection()
	var d := PanoMath.screen_to_dir(pos, size, yaw, pitch, pv.x, pv.y, _mode["s"], _mode["shift"])
	var yp := PanoMath.yaw_pitch_from(d)
	var min_r := MIN_TOUCH_UNITS / PanoMath.px_per_degree_centre(size, pv.x)
	var best := {"type": "none", "id": "", "index": -1, "yaw": yp.x, "pitch": yp.y}
	var best_ratio := INF
	for e in exits:
		var r := maxf(5.0, min_r * 1.3)
		var dist := PanoMath.angular_distance(yp.x, yp.y, e["yaw"], e["pitch"])
		var sm := mark_pos(e)
		# a zone's mark: only its icon, ellipse and label plate (it stands next to the zone, must not eat it)
		var body := Rect2(Vector2(-75, -80), Vector2(150, 160)) if e.get("hotspot", "") != "" else Rect2(Vector2(-110, -70), Vector2(220, 140))
		if sm["visible"] and Rect2(sm["pos"] + body.position, body.size).has_point(pos):
			dist = minf(dist, r * 0.5)        # the whole mark (icon, ellipse, label) is a tap target
		if dist <= r and dist / r < best_ratio:
			if e.get("hotspot", "") != "":
				best = {"type": "hotspot", "id": e["hotspot"], "index": -1, "yaw": yp.x, "pitch": yp.y}
			else:
				best = {"type": "exit", "id": "", "index": e["index"], "yaw": yp.x, "pitch": yp.y}
			best_ratio = dist / r
	if best["type"] != "none":
		return best
	var hid := pick_hotspot(hotspots, figures, yp, min_r)
	if hid != "":
		best = {"type": "hotspot", "id": hid, "index": -1, "yaw": yp.x, "pitch": yp.y}
	return best


## The hotspot under a direction (pick without the marks). A person wins where the figure's own pixels are seen
## (alpha ≥ FIGURE_ALPHA_HIT, the topmost figure first): the fountain or a door zone round Martha no longer takes the
## tap on her (revisit 30.12, data_build touch rule); on the transparent rest of the figure's box the zones win as
## before, and a zone marked over_people wins everywhere it reaches. Otherwise: the higher `priority`, then the smaller zone, then the nearer centre.
static func pick_hotspot(hss: Array, figs: Array, yp: Vector2, min_r: float) -> String:
	var npc_zones := {}
	for h in hss:
		if zone_hit(h, yp, min_r).x < 0.0:
			continue
		if str(h["id"]).begins_with("NPC:"):
			npc_zones[str(h["id"])] = true
		elif bool(h.get("over_people", false)):
			# hotspots.yaml over_people: a small target a person stands in front of (the tower door behind Felix on
			# ALLEY-1) keeps its taps — the person is tapped round it
			npc_zones.clear()
			break
	for k in range(figs.size() - 1, -1, -1):
		var f: Dictionary = figs[k]
		if npc_zones.has(str(f.get("id", ""))) and figure_opaque_at(f, yp):
			return str(f["id"])
	var best := ""
	var best_pr := -INF
	var best_r := INF
	var best_ratio := INF
	for h in hss:
		var hz := zone_hit(h, yp, min_r)
		if hz.x < 0.0:
			continue
		var pr := float(h.get("priority", 1))
		if pr > best_pr or (pr == best_pr and (hz.x < best_r or (hz.x == best_r and hz.y < best_ratio))):
			best = str(h["id"])
			best_pr = pr
			best_r = hz.x
			best_ratio = hz.y
	return best


const FIGURE_ALPHA_HIT := 0.5


## Is the figure's picture opaque in this direction? (its sprite frame as drawn, without the breathing; the image is
## read once and kept in the figure dictionary)
static func figure_opaque_at(f: Dictionary, yp: Vector2) -> bool:
	var tex: Texture2D = f.get("tex")
	if tex == null or float(f.get("alpha", 1.0)) <= 0.01:
		return false
	var fr: Dictionary = f.get("frame", {})
	if fr.is_empty():
		fr = PanoMath.sprite_frame(float(f["yaw"]), float(f["pitch"]), float(f["width_deg"]), float(f["height_deg"]))
	var uv := PanoMath.sprite_uv(fr, PanoMath.dir_from(yp.x, yp.y))
	if uv.x < 0.0 or uv.y < 0.0 or uv.x >= 1.0 or uv.y >= 1.0:
		return false
	var img: Image = f.get("_img")
	if img == null:
		img = tex.get_image()
		if img == null:
			return false
		if img.is_compressed():
			img.decompress()
		f["_img"] = img
	var px := Vector2i(clampi(int(uv.x * img.get_width()), 0, img.get_width() - 1),
		clampi(int(uv.y * img.get_height()), 0, img.get_height() - 1))
	return img.get_pixelv(px).a >= FIGURE_ALPHA_HIT


## Hit test of one hotspot at a direction: Vector2(size key — smaller wins, 0..1 distance from the centre),
## x < 0 — outside. Circle: radius max(size_deg / 2, min_r). Box (`hit`): sides default to that radius.
static func zone_hit(h: Dictionary, yp: Vector2, min_r: float) -> Vector2:
	# zone 2 (QA m6): key small items ask for a larger minimum (hotspots.yaml min_touch_dp: 56)
	var rr := maxf(float(h["size_deg"]) * 0.5, min_r * float(h.get("min_touch_dp", 48.0)) / 48.0)
	var box: Dictionary = h.get("hit", {})
	if box.is_empty():
		var dist := PanoMath.angular_distance(yp.x, yp.y, h["yaw"], h["pitch"])
		return Vector2(rr, dist / rr) if dist <= rr else Vector2(-1.0, 0.0)
	var left := float(box.get("left", rr))
	var right := float(box.get("right", rr))
	var up := float(box.get("up", rr))
	var down := float(box.get("down", rr))
	var dy := PanoMath.yaw_delta(float(h["yaw"]), yp.x)       # + to the right
	var dp := yp.y - float(h["pitch"])                       # + up
	var nx := absf(dy) / maxf(right if dy >= 0.0 else left, 0.01)
	var ny := absf(dp) / maxf(up if dp >= 0.0 else down, 0.01)
	var ratio := maxf(nx, ny)
	if ratio > 1.0:
		return Vector2(-1.0, 0.0)
	return Vector2(sqrt((left + right) * 0.5 * (up + down) * 0.5), ratio)


func screen_pos(y: float, p: float) -> Dictionary:
	var pv := projection()
	return PanoMath.dir_to_screen(PanoMath.dir_from(y, p), size, yaw, pitch, pv.x, pv.y, _mode["s"], _mode["shift"])


## The projection drawn now: Vector2(effective vfov, Pannini d) of PanoMath.view_projection — the shader, taps and
## every layer over the panorama use this one.
func projection() -> Vector2:
	var pv := PanoMath.view_projection(size, vfov)
	if float(_mode["d"]) >= 0.0:
		pv.y = float(_mode["d"])
	return pv


## The viewpoint's projection (viewpoints.yaml `projection`, PanoMath.view_mode); null / {} — the game's variant.
## Called while the screen is faded between viewpoints (explore_screen._load_vp), so the switch is never seen.
func set_projection(proj: Variant) -> void:
	_mode = PanoMath.view_mode(proj)


## {d, s, shift} of the projection in use (debug, tests).
func projection_mode() -> Dictionary:
	var m := _mode.duplicate()
	m["d"] = projection().y
	return m


## Half of the horizontal field of view, degrees (effects pick their sectors in view by it).
func half_hfov() -> float:
	var pv := projection()
	return PanoMath.hfov(size, pv.x, pv.y) * 0.5 if size.y > 0.0 else vfov * 0.5


## Local magnification of the projection at a direction (vertical, 1 at the screen centre): a sign or a glow drawn
## over the panorama grows at the edge of the frame as the painted world there does, in every projection variant.
func scale_at(y: float, p: float) -> float:
	var a := screen_pos(y, p - 0.5)
	var b := screen_pos(y, p + 0.5)
	if size.y <= 0.0 or not (a["visible"] and b["visible"]):
		return 1.0
	return (b["pos"] as Vector2).distance_to(a["pos"]) / PanoMath.px_per_degree_centre(size, projection().x)


# ------------------------------------------------------------ overlay

## Signs of the world (the medallions of the gate pillars): raised in the painted stone, not drawn on top of it.
func _draw_relief() -> void:
	var ppd := PanoMath.px_per_degree(size, projection().x)
	for dc in decals:
		if dc.get("kind", "sign") != "sign":
			continue
		var s := screen_pos(dc["yaw"], dc["pitch"])
		if s["visible"]:
			SignDraw.relief(_relief, str(dc["sign"]), s["pos"], float(dc["size_deg"]) * 0.5 * ppd * scale_at(dc["yaw"], dc["pitch"]),
				str(dc.get("style", "standard")))


## The world over the panorama (under the evening tone): the signs' clocks and drawers, people, things, patches.
func _draw_world() -> void:
	var ppd := PanoMath.px_per_degree(size, projection().x)
	for dc in decals:
		if dc.get("kind", "sign") == "drawer":
			var sd := screen_pos(dc["yaw"], dc["pitch"])
			if sd["visible"]:
				_draw_drawer(sd["pos"], float(dc["size_deg"]) * ppd * scale_at(dc["yaw"], dc["pitch"]))
		if dc.get("kind", "sign") == "value8":     # zone 8: rings, hammers, boxes by values (ValueLayers8)
			var sv := screen_pos(dc["yaw"], dc["pitch"])
			if sv["visible"]:
				ValueLayers8.draw_decal(_world, dc, sv["pos"], float(dc["size_deg"]) * ppd * scale_at(dc["yaw"], dc["pitch"]), get_texture())
			continue
		if dc.get("kind", "sign") != "wallclock":
			continue
		if screen_pos(dc["yaw"], dc["pitch"])["visible"]:
			_draw_wallclock(dc)
	for f in figures:
		_draw_figure(f)


## The interface marks over the world (over the evening tone): «…» bubbles, shimmer, door badges, transition marks.
func _draw_overlay() -> void:
	var ppd := PanoMath.px_per_degree(size, projection().x)
	var marks := marks_allowed()
	if marks:
		for f in figures:
			_draw_bubble(f)
	if not marks:
		if show_debug:
			_draw_debug(ppd)
		return
	if shimmer:
		var a := 0.18 + 0.14 * sin(_time * 3.0)
		for h in hotspots:
			if str(h["id"]).begins_with("NPC:"):
				continue
			var s2 := screen_pos(h["yaw"], h["pitch"])
			if s2["visible"]:
				_overlay.draw_circle(s2["pos"], maxf(14.0, float(h["size_deg"]) * 0.12 * ppd * scale_at(h["yaw"], h["pitch"])), Color(UiKit.LAMP, a))
	for bd in badges:
		var sb := screen_pos(float(bd["yaw"]), float(bd["pitch"]) + minf(float(bd["size_deg"]) * 0.5, 8.0))
		if sb["visible"]:
			var bc: Vector2 = sb["pos"] + Vector2(0, -6)
			_overlay.draw_circle(bc, 22.0, Color(UiKit.LAKE_DUSK, 0.85))
			_overlay.draw_arc(bc, 22.0, 0, TAU, 28, Color(UiKit.BRASS, 0.95), 3.0)
			draw_lock_icon(_overlay, bc, str(bd["kind"]), 0.85, Color(UiKit.LAMP))
	for e in exits:
		var s3 := mark_pos(e)
		if not s3["visible"]:
			continue
		_draw_mark(s3["pos"], e)
	if show_debug:
		_draw_debug(ppd)


## A figure's screen quad worth drawing: at least about a pixel in area and not folded. A layer that is only a speck
## from this viewpoint (the coat from VP-PATH-1: 0.01° × 0.03°) collapses to one point — "triangulation failed".
static func quad_drawable(q: PackedVector2Array) -> bool:
	if q.size() != 4:
		return false
	var area := 0.0
	for i in 4:
		area += q[i].cross(q[(i + 1) % 4])
	area *= 0.5
	if absf(area) < 1.0:
		return false
	var sign_ := 0.0
	for i in 4:                                     # convex, all turns the same way
		var t := (q[(i + 1) % 4] - q[i]).cross(q[(i + 2) % 4] - q[(i + 1) % 4])
		if absf(t) < 1e-6:
			continue
		if sign_ != 0.0 and signf(t) != sign_:
			return false
		sign_ = signf(t)
	return true


## Screen quad of an angular box (yaw ± w/2, pitch ± h/2): [top-left, top-right, bottom-right, bottom-left] or [].
func angular_quad(cy: float, cp: float, w: float, h: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for c in [Vector2(-0.5, 0.5), Vector2(0.5, 0.5), Vector2(0.5, -0.5), Vector2(-0.5, -0.5)]:
		var s := screen_pos(cy + c.x * w, cp + c.y * h)
		if not s["visible"]:
			return PackedVector2Array()
		pts.append(s["pos"])
	return pts


## A figure sprite: the quad of its angular box (perspective of the render camera), a slow breath (scale Y 1.000 ↔
## 1.008 over 4 s, from the feet — designer.md 7.2) and the «…» bubble over the head while there is something to ask.
## The sign of a closed or unvisited door: keyhole — needs a key; hand (a palm) — closed by an event; unvisited — «?».
static func draw_lock_icon(ci: CanvasItem, ip: Vector2, kind: String, k: float, ic: Color) -> void:
	match kind:
		"hand":
			ci.draw_rect(Rect2(ip + Vector2(-8, -2) * k, Vector2(16, 14) * k), ic)
			for f in 4:
				ci.draw_rect(Rect2(ip + Vector2(-8 + f * 4.3, -14) * k, Vector2(3.2, 13) * k), ic)
			ci.draw_rect(Rect2(ip + Vector2(8, 0) * k, Vector2(4, 9) * k), ic)
		"unvisited":
			ci.draw_string(ThemeDB.fallback_font, ip + Vector2(-8, 11) * k, "?", HORIZONTAL_ALIGNMENT_LEFT, -1, int(30 * k), ic)
		_:
			ci.draw_circle(ip + Vector2(0, -4) * k, 7.0 * k, ic)
			ci.draw_colored_polygon(PackedVector2Array([ip + Vector2(-5, -2) * k, ip + Vector2(5, -2) * k, ip + Vector2(8, 13) * k, ip + Vector2(-8, 13) * k]), ic)


## The mesh of a sprite (figure or item layer) on screen: a SPRITE_GRID of vertices, each projected through the
## camera that rendered the sprite (PanoMath.sprite_dir), so the image keeps its perspective at the edge of the frame
## instead of being stretched as one flat quad (round 6b); its corners stay where the flat quad had them. A vertex counts only on screen within one screen size —
## cells reach past the edge, but nothing lands at the ~1e5 px where triangles break (М9); cells with such a vertex
## are skipped. {"points", "uvs", "indices", "top": screen point of the image's top centre or null}.
func sprite_mesh(cy: float, cp: float, w: float, h: float, grow_up: float = 1.0, frame: Dictionary = {}) -> Dictionary:
	var nx := SPRITE_GRID.x
	var ny := SPRITE_GRID.y
	var margin := maxf(size.x, size.y)
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var ok: Array[bool] = []
	# a patch layer brings the camera it was rendered with (PanoMath.cam_frame); figures and items the corner quad
	var fr := frame if not frame.is_empty() else PanoMath.sprite_frame(cy, cp, w, h, grow_up)
	var pv := projection()
	for j in ny + 1:
		for i in nx + 1:
			var uv := Vector2(float(i) / nx, float(j) / ny)
			var s := PanoMath.dir_to_screen(PanoMath.sprite_dir(fr, uv), size, yaw, pitch, pv.x, pv.y, _mode["s"], _mode["shift"])
			var good := PanoMath.on_screen(s, size, margin)
			ok.append(good)
			pts.append(s["pos"] if good else Vector2.ZERO)
			uvs.append(uv)
	var idx := PackedInt32Array()
	for j in ny:
		for i in nx:
			var a := j * (nx + 1) + i
			var b := a + 1
			var d := a + nx + 1
			var c := d + 1
			if ok[a] and ok[b] and ok[c] and ok[d]:
				idx.append_array(PackedInt32Array([a, b, c, a, c, d]))
	var ti := nx / 2
	return {"points": pts, "uvs": uvs, "indices": idx, "top": pts[ti] if ok[ti] else null}


func _draw_figure(f: Dictionary) -> void:
	f["_top"] = null
	var tex: Texture2D = f.get("tex")
	if tex == null and not f.get("placeholder", false):
		return
	var h := float(f["height_deg"])
	var breathe := 1.0 + (0.004 + 0.004 * sin(_time * TAU / 4.0 + float(f.get("phase", 0.0)))) if f.get("breathe", false) else 1.0
	var a := clampf(float(f.get("alpha", 1.0)), 0.0, 1.0)
	if a <= 0.01:
		return
	var col := Color(1, 1, 1, a)
	var q := PackedVector2Array()
	var top_v: Variant = null
	if tex != null:
		var m := sprite_mesh(float(f["yaw"]), float(f["pitch"]), float(f["width_deg"]), h, breathe, f.get("frame", {}))
		var idx: PackedInt32Array = m["indices"]
		if idx.is_empty():
			return
		var pts: PackedVector2Array = m["points"]
		var cols := PackedColorArray()
		cols.resize(pts.size())
		cols.fill(col)
		# a triangle list — no triangulation (draw_polygon failed on near-degenerate quads)
		RenderingServer.canvas_item_add_triangle_array(_world.get_canvas_item(), idx, pts, cols, m["uvs"],
			PackedInt32Array(), PackedFloat32Array(), tex.get_rid())
		top_v = m["top"]
	else:
		var h2 := h * breathe
		q = angular_quad(float(f["yaw"]), float(f["pitch"]) + (h2 - h) * 0.5, float(f["width_deg"]), h2)
		if q.is_empty() or not quad_drawable(q):
			return
		top_v = (q[0] + q[1]) * 0.5
	if tex == null:
		# zone 2: the figure is not rendered yet — a dark silhouette (body and head) where the person stands
		var sil := Color(0.12, 0.1, 0.09, 0.82 * a)
		var top := (q[0] + q[1]) * 0.5
		var bottom := (q[2] + q[3]) * 0.5
		var w := (q[1] - q[0]).length()
		var hh := (bottom - top).length()
		_world.draw_colored_polygon(PackedVector2Array([top + Vector2(-w * 0.32, hh * 0.22), top + Vector2(w * 0.32, hh * 0.22),
			bottom + Vector2(w * 0.5, 0), bottom + Vector2(-w * 0.5, 0)]), sil)
		_world.draw_circle(top + Vector2(0, hh * 0.11), w * 0.2, sil)
	f["_top"] = top_v                      # the «…» bubble (marks layer) hangs over it


## The «…» bubble over a person who has something to say (a mark: drawn on the marks layer, over the evening tone).
func _draw_bubble(f: Dictionary) -> void:
	var top_v: Variant = f.get("_top")
	if not f.get("talk", false) or top_v == null:
		return
	var a := clampf(float(f.get("alpha", 1.0)), 0.0, 1.0)
	if a <= 0.01:
		return
	var top: Vector2 = top_v
	var bob := sin(_time * 2.2 + float(f.get("phase", 0.0))) * 4.0
	var c := top + Vector2(0, -42.0 + bob)
	var bw := 72.0
	var bh := 52.0
	var pts := PackedVector2Array()
	for i in 33:
		var t := TAU * i / 32.0
		pts.append(c + Vector2(cos(t) * bw * 0.5, sin(t) * bh * 0.5))
	var tail := PackedVector2Array([c + Vector2(-8, bh * 0.42), c + Vector2(6, bh * 0.45), top + Vector2(-2, -10 + bob)])
	_overlay.draw_colored_polygon(tail, Color(UiKit.IVORY, a))
	_overlay.draw_colored_polygon(pts, Color(UiKit.IVORY, a))
	_overlay.draw_polyline(pts, Color(UiKit.INK, a), 3.0)
	_overlay.draw_polyline(tail, Color(UiKit.INK, a), 3.0)
	if f.get("important", false):
		# zone 2: «!» — a topic with a consequence (П21, spec 6)
		_overlay.draw_rect(Rect2(c + Vector2(-4, -16), Vector2(8, 20)), Color(UiKit.MAPLE, a))
		_overlay.draw_circle(c + Vector2(0, 14), 5.0, Color(UiKit.MAPLE, a))
	else:
		for k in 3:
			_overlay.draw_circle(c + Vector2((k - 1) * 17.0, 1.0), 5.0, Color(UiKit.INK, a))


## Art of the wall clock when the overlay gives none (viewpoints.yaml → overlay wallclock → art). Degrees are the
## angular box of the body picture; face u/v — the dial centre in the body picture (0…1 from its top-left corner),
## r — the dial radius as a share of the picture width; pivot — where the pendulum hangs in the body picture.
const WALLCLOCK_ART := {"width_deg": 9.3, "height_deg": 18.6, "face": {"u": 0.5, "v": 0.28, "r": 0.44},
	"pendulum": {"pivot_u": 0.5, "pivot_v": 0.53, "width_deg": 2.6, "height_deg": 7.6, "swing_deg": 6.0, "period_s": 1.0}}


## Time the wall clock shows: the overlay's `time_from` path into the active values («PZ-GATE-03.decoys.wall_clock»)
## for the level; "" when the path does not resolve.
static func wallclock_time(data: GameData, ov: Dictionary, level: String) -> String:
	var parts := str(ov.get("time_from", "")).split(".", false)
	if parts.size() < 2:
		return ""
	var v: Variant = data.values(parts[0], level)
	for k in parts.slice(1):
		if typeof(v) != TYPE_DICTIONARY or not (v as Dictionary).has(k):
			return ""
		v = v[k]
	return str(v)


## Hand angles of a wall clock showing «HH:MM»: (hour, minute) in radians, 0 = 12 o'clock, clockwise.
static func wallclock_hands(hhmm: String) -> Vector2:
	var t := ClockLockLogic.to_min(hhmm)
	return Vector2(ClockLockLogic.hour_angle(t), ClockLockLogic.minute_angle(t))


## A point of a sprite frame (image uv) on screen, or null when it is behind the camera or far off the screen.
func _frame_point(fr: Dictionary, uv: Vector2) -> Variant:
	var pv := projection()
	var s := PanoMath.dir_to_screen(PanoMath.sprite_dir(fr, uv), size, yaw, pitch, pv.x, pv.y, _mode["s"], _mode["shift"])
	return s["pos"] if PanoMath.on_screen(s, size, maxf(size.x, size.y)) else null


## A convex shape given in the frame's image uv, filled on screen (a triangle fan — no triangulation of tiny shapes).
func _fill_uv(fr: Dictionary, uvs: Array, col: Color) -> void:
	var pts := PackedVector2Array()
	for uv in uvs:
		var p: Variant = _frame_point(fr, uv)
		if p == null:
			return
		pts.append(p)
	var idx := PackedInt32Array()
	for i in range(1, pts.size() - 1):
		idx.append_array(PackedInt32Array([0, i, i + 1]))
	var cols := PackedColorArray()
	cols.resize(pts.size())
	cols.fill(col)
	RenderingServer.canvas_item_add_triangle_array(_world.get_canvas_item(), idx, pts, cols)


## Zone 6 (cabinet_drawer_open): a drawer of the plan cabinet pulled out — the dark opening over its closed front,
## the empty inside of the drawer coming towards the viewer (below: the camera looks down on the cabinet) and its
## front with the brass pull. Blockout stand-in in the place of the anchor (size w — the width of the front).
func _draw_drawer(c: Vector2, w: float) -> void:
	var h := w * 0.72
	var wood := Color("#8A6A45")
	var inner := Color("#B79A72")
	_world.draw_rect(Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h)), Color("#1E140C", 0.95))
	var top := c.y + h * 0.5 - h * 0.15
	var out := h * 0.55
	var spread := w * 0.06
	var pts := PackedVector2Array([Vector2(c.x - w * 0.46, top), Vector2(c.x + w * 0.46, top),
		Vector2(c.x + w * 0.46 + spread, top + out), Vector2(c.x - w * 0.46 - spread, top + out)])
	_world.draw_colored_polygon(pts, inner)
	_world.draw_polyline(PackedVector2Array([pts[0], pts[3]]), wood.darkened(0.3), maxf(1.0, w * 0.03))
	_world.draw_polyline(PackedVector2Array([pts[1], pts[2]]), wood.darkened(0.3), maxf(1.0, w * 0.03))
	var fw := w * 0.92 + spread * 2.0
	var fr := Rect2(Vector2(c.x - fw * 0.5, top + out), Vector2(fw, h * 0.55))
	_world.draw_rect(fr, wood)
	_world.draw_rect(fr, wood.darkened(0.45), false, maxf(1.0, w * 0.025))
	_world.draw_rect(Rect2(fr.get_center() - Vector2(w * 0.14, h * 0.05), Vector2(w * 0.28, h * 0.1)), Color("#C9A24A"))


## Ходики (hard only; spec 1670 — a false time for GATE-03): the painted body (gate_wallclock_body) and pendulum
## (gate_wallclock_pendulum) in the perspective of the panorama like the other layers (PanoMath.sprite_frame), the
## pendulum swinging on its pivot behind the body, and two dark hands over the dial showing `time` — the active
## values' decoy (explore_screen: PZ-GATE-03.decoys.wall_clock). Without the pictures — flat stand-ins in the same
## frame. The overlay's yaw/pitch is the dial centre.
func _draw_wallclock(dc: Dictionary) -> void:
	var art: Dictionary = WALLCLOCK_ART.duplicate(true)
	art.merge(dc.get("art", {}), true)
	var face: Dictionary = WALLCLOCK_ART["face"].duplicate()
	face.merge(art["face"], true)
	var pend: Dictionary = WALLCLOCK_ART["pendulum"].duplicate()
	pend.merge(art["pendulum"], true)
	var w := float(art["width_deg"])
	var h := float(art["height_deg"])
	var fu := float(face["u"])
	var fv := float(face["v"])
	var cy := float(dc["yaw"]) + (0.5 - fu) * w
	var cp := float(dc["pitch"]) + (fv - 0.5) * h
	var fr := PanoMath.sprite_frame(cy, cp, w, h)
	# degrees on the wall (x right, y down) round a body point → body uv
	var to_uv := func(o: Vector2, d: Vector2) -> Vector2: return o + Vector2(d.x / w, d.y / h)
	# pendulum: hangs from its top centre, swings ±swing_deg
	var a := deg_to_rad(float(pend["swing_deg"])) * sin(_time * TAU / maxf(float(pend["period_s"]), 0.1))
	var piv := Vector2(float(pend["pivot_u"]), float(pend["pivot_v"]))
	var pw := float(pend["width_deg"])
	var ph := float(pend["height_deg"])
	var pend_uv := func(st: Vector2) -> Vector2: return to_uv.call(piv, Vector2((st.x - 0.5) * pw, st.y * ph).rotated(-a))
	var ptex: Texture2D = dc.get("pendulum_tex")
	if ptex != null:
		var nx := 2
		var ny := 6
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		var ok := true
		for j in ny + 1:
			for i in nx + 1:
				var st := Vector2(float(i) / nx, float(j) / ny)
				var p: Variant = _frame_point(fr, pend_uv.call(st))
				ok = ok and p != null
				pts.append(p if p != null else Vector2.ZERO)
				uvs.append(st)
		if ok:
			var idx := PackedInt32Array()
			for j in ny:
				for i in nx:
					var q := j * (nx + 1) + i
					idx.append_array(PackedInt32Array([q, q + 1, q + nx + 2, q, q + nx + 2, q + nx + 1]))
			var cols := PackedColorArray()
			cols.resize(pts.size())
			cols.fill(Color.WHITE)
			RenderingServer.canvas_item_add_triangle_array(_world.get_canvas_item(), idx, pts, cols, uvs,
				PackedInt32Array(), PackedFloat32Array(), ptex.get_rid())
	else:
		var rod := 0.06
		var br := 0.5 * pw / ph                          # round bob, as wide as the picture
		_fill_uv(fr, [pend_uv.call(Vector2(0.5 - rod, 0.0)), pend_uv.call(Vector2(0.5 + rod, 0.0)),
			pend_uv.call(Vector2(0.5 + rod, 1.0 - br)), pend_uv.call(Vector2(0.5 - rod, 1.0 - br))], UiKit.BRASS)
		var bob: Array = []
		for k in 16:
			var t := TAU * k / 16.0
			bob.append(pend_uv.call(Vector2(0.5 + 0.5 * cos(t), 1.0 - br + br * sin(t))))
		_fill_uv(fr, bob, UiKit.BRASS)
	# body with the dial
	var btex: Texture2D = dc.get("body_tex")
	var rr := float(face["r"]) * w                     # dial radius, degrees
	var fc := Vector2(fu, fv)
	if btex != null:
		var m := sprite_mesh(cy, cp, w, h)
		var idx2: PackedInt32Array = m["indices"]
		if not idx2.is_empty():
			var bpts: PackedVector2Array = m["points"]
			var bcols := PackedColorArray()
			bcols.resize(bpts.size())
			bcols.fill(Color.WHITE)
			RenderingServer.canvas_item_add_triangle_array(_world.get_canvas_item(), idx2, bpts, bcols, m["uvs"],
				PackedInt32Array(), PackedFloat32Array(), btex.get_rid())
	else:
		_fill_uv(fr, [Vector2(0, 0), Vector2(1, 0), Vector2(1, minf(fv + float(face["r"]) * w / h * 1.3, 1.0)),
			Vector2(0, minf(fv + float(face["r"]) * w / h * 1.3, 1.0))], Color(UiKit.WALNUT, 0.95))
		var disc: Array = []
		var ring: Array = []
		for k in 32:
			var t := TAU * k / 32.0
			disc.append(to_uv.call(fc, Vector2(cos(t), sin(t)) * rr))
			ring.append(to_uv.call(fc, Vector2(cos(t), sin(t)) * rr * 1.06))
		_fill_uv(fr, ring, UiKit.INK)
		_fill_uv(fr, disc, UiKit.IVORY)
	# hands: the time of the values (never hard-coded)
	var hhmm := str(dc.get("time", ""))
	if ClockLockLogic.to_min(hhmm) < 0:
		return
	var ang := wallclock_hands(hhmm)
	for hand in [[ang.x, 0.55, 0.075], [ang.y, 0.85, 0.05]]:        # [angle, length, half-width] × dial radius
		var dir := Vector2(sin(hand[0]), -cos(hand[0]))
		var nrm := Vector2(-dir.y, dir.x)
		var L: float = hand[1] * rr
		var hw: float = hand[2] * rr
		_fill_uv(fr, [to_uv.call(fc, -dir * rr * 0.12 + nrm * hw * 0.6), to_uv.call(fc, dir * L * 0.8 + nrm * hw),
			to_uv.call(fc, dir * L), to_uv.call(fc, dir * L * 0.8 - nrm * hw), to_uv.call(fc, -dir * rr * 0.12 - nrm * hw * 0.6)],
			UiKit.INK)
	var cap: Array = []
	for k in 12:
		var t := TAU * k / 12.0
		cap.append(to_uv.call(fc, Vector2(cos(t), sin(t)) * rr * 0.08))
	_fill_uv(fr, cap, UiKit.INK)


## Clara's ink mark, enlarged for the phone (owner, 27.11): ellipse on the ground + chevron, an icon plate above
## (дизайн 2.3: arch = door, leaf/path = outdoors, keyhole = locked) and a label plate below saying where it leads.
## Pulses for a few seconds when it first comes on screen; keeps a soft glow while the place is not visited yet.
func _draw_mark(p: Vector2, e: Dictionary) -> void:
	var key := str(e.get("to", e["index"]))
	if not _mark_seen_at.has(key):
		_mark_seen_at[key] = _time
	var age := _time - float(_mark_seen_at[key])
	var pulse := 0.0
	if age < MARK_PULSE_TIME:
		pulse = (0.5 + 0.5 * sin(age * TAU * 1.4)) * (1.0 - age / MARK_PULSE_TIME)
	elif e.get("fresh", false):
		pulse = 0.25 * (0.5 + 0.5 * sin(_time * 3.0))
	var on_route: bool = route_to != "" and str(e.get("to", "")) == route_to
	if on_route:
		pulse = maxf(pulse, 0.55 + 0.45 * sin(_time * 4.0))
	var k := 1.0 + 0.22 * pulse
	var w := 120.0 * k
	var h := 44.0 * k
	var ink := Color(UiKit.INK, 0.85)
	var col := Color(UiKit.IVORY, 0.95)
	if pulse > 0.01:
		_overlay.draw_circle(p, w * 0.62, Color(UiKit.LAMP, 0.28 * pulse))
	if on_route:
		# the map route goes this way: a dashed pencil ring round the mark (spec 14.7)
		var rr := w * 0.72
		for i in 16:
			var a0 := TAU * i / 16.0 + _time * 0.8
			_overlay.draw_arc(p, rr, a0, a0 + TAU / 32.0, 4, Color(UiKit.LAMP, 0.95), 5.0)
	var pts := PackedVector2Array()
	for i in 41:
		var a := TAU * i / 40.0
		pts.append(p + Vector2(cos(a) * w * 0.5, sin(a) * h * 0.5))
	_overlay.draw_colored_polygon(pts, Color(UiKit.INK, 0.35))
	_overlay.draw_polyline(pts, ink, 9.0)
	_overlay.draw_polyline(pts, col, 4.5)
	var ch := PackedVector2Array([p + Vector2(-20, 7) * k, p + Vector2(0, -10) * k, p + Vector2(20, 7) * k])
	_overlay.draw_polyline(ch, ink, 9.0)
	_overlay.draw_polyline(ch, col, 5.0)
	# icon plate above
	var ip := p + Vector2(0, -h * 0.5 - 30.0 * k)
	_overlay.draw_circle(ip, 25.0 * k, Color(UiKit.LAKE_DUSK, 0.9))
	_overlay.draw_arc(ip, 25.0 * k, 0, TAU, 32, Color(UiKit.BRASS, 0.95), 3.0)
	var ic := Color(UiKit.LAMP)
	if e.get("locked", false):
		draw_lock_icon(_overlay, ip, str(e.get("lock_kind", "keyhole")), k, ic)
	elif e.get("icon") == "door":
		_overlay.draw_arc(ip + Vector2(0, -2) * k, 10.0 * k, PI, TAU, 12, ic, 4.0)
		_overlay.draw_line(ip + Vector2(-10, -2) * k, ip + Vector2(-10, 14) * k, ic, 4.0)
		_overlay.draw_line(ip + Vector2(10, -2) * k, ip + Vector2(10, 14) * k, ic, 4.0)
		_overlay.draw_circle(ip + Vector2(5, 6) * k, 2.5 * k, ic)
	else:
		# footsteps: two small soles
		for sx in [-1.0, 1.0]:
			var c := ip + Vector2(sx * 6.0, -sx * 5.0) * k
			_overlay.draw_set_transform(c, 0.0, Vector2(1.0, 1.7))
			_overlay.draw_circle(Vector2.ZERO, 5.0 * k, ic)
			_overlay.draw_set_transform(Vector2.ZERO)
	if e.get("fresh", false) and not e.get("locked", false) and e.get("icon") == "door":
		# «?» over a door not passed yet (spec 1.3)
		var qp := ip + Vector2(26, -20) * k
		_overlay.draw_circle(qp, 14.0 * k, Color(UiKit.LAKE_DUSK, 0.9))
		_overlay.draw_string(ThemeDB.fallback_font, qp + Vector2(-6, 8) * k, "?", HORIZONTAL_ALIGNMENT_LEFT, -1, int(22 * k), UiKit.LAMP)
	# label plate below
	var text := str(e.get("label", ""))
	if text != "":
		var font := ThemeDB.fallback_font
		var fs := MARK_LABEL_FONT
		var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var lp := p + Vector2(0, h * 0.5 + 10.0)
		var rect := Rect2(lp + Vector2(-tw * 0.5 - 16, 0), Vector2(tw + 32, fs + 16))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(UiKit.LAKE_DUSK, 0.88)
		sb.border_color = Color(UiKit.BRASS, 0.9 if pulse < 0.01 else 1.0)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(12)
		_overlay.draw_style_box(sb, rect)
		_overlay.draw_string(font, rect.position + Vector2(16, fs + 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.IVORY)


func _cone_points(cy: float, cp: float, radius_deg: float) -> PackedVector2Array:
	var c := PanoMath.dir_from(cy, cp)
	var t1 := PanoMath.dir_from(cy + 90.0, 0.0)
	var t2 := c.cross(t1).normalized()
	var pts := PackedVector2Array()
	var rho := deg_to_rad(radius_deg)
	var pv := projection()
	for i in 41:
		var th := TAU * i / 40.0
		var d := c * cos(rho) + (t1 * cos(th) + t2 * sin(th)) * sin(rho)
		var s := PanoMath.dir_to_screen(d, size, yaw, pitch, pv.x, pv.y, _mode["s"], _mode["shift"])
		if not s["visible"]:
			return PackedVector2Array()
		pts.append(s["pos"])
	return pts


func _box_points(h: Dictionary, box: Dictionary) -> PackedVector2Array:
	var rr := float(h["size_deg"]) * 0.5
	var y0 := float(h["yaw"]) - float(box.get("left", rr))
	var y1 := float(h["yaw"]) + float(box.get("right", rr))
	var p0 := float(h["pitch"]) - float(box.get("down", rr))
	var p1 := float(h["pitch"]) + float(box.get("up", rr))
	var pts := PackedVector2Array()
	# sides subdivided: with the Pannini variants a yaw/pitch box is curved on screen
	var cs := [Vector2(y0, p0), Vector2(y1, p0), Vector2(y1, p1), Vector2(y0, p1), Vector2(y0, p0)]
	for i in 4:
		for k in 8:
			var c: Vector2 = (cs[i] as Vector2).lerp(cs[i + 1], k / 8.0)
			var s := screen_pos(c.x, c.y)
			if not s["visible"]:
				return PackedVector2Array()
			pts.append(s["pos"])
	var s0 := screen_pos(y0, p0)
	if s0["visible"]:
		pts.append(s0["pos"])
	return pts


func _draw_debug(_ppd: float) -> void:
	var font := ThemeDB.fallback_font
	for h in hotspots:
		var pts := _cone_points(h["yaw"], h["pitch"], float(h["size_deg"]) * 0.5)
		var box: Dictionary = h.get("hit", {})
		if not box.is_empty():
			pts = _box_points(h, box)
		if pts.size() > 1:
			_overlay.draw_polyline(pts, Color(1, 0.3, 0.2, 0.9), 3.0)
		var s := screen_pos(h["yaw"], h["pitch"])
		if s["visible"]:
			_overlay.draw_circle(s["pos"], 5, Color(1, 0.3, 0.2))
			_overlay.draw_string(font, s["pos"] + Vector2(8, -8), "%s  %.0f/%.0f/%.0f" % [h["id"], h["yaw"], h["pitch"], h["size_deg"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 0.85, 0.8))
	for e in exits:
		var s2 := screen_pos(e["yaw"], e["pitch"])
		if s2["visible"]:
			_overlay.draw_string(font, s2["pos"] + Vector2(40, 10), "→ %s %.0f/%.0f" % [e.get("to", ""), e["yaw"], e["pitch"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.7, 1, 0.8))
	var c := size * 0.5
	_overlay.draw_line(c - Vector2(18, 0), c + Vector2(18, 0), Color.WHITE, 2.0)
	_overlay.draw_line(c - Vector2(0, 18), c + Vector2(0, 18), Color.WHITE, 2.0)
	var pv := projection()
	var txt := "yaw %.1f°  pitch %.1f°  fov %.0f°/%.0f° %s   %s" % [yaw, pitch, pv.x, PanoMath.hfov(size, pv.x, pv.y),
		PanoMath.projection, _last_tap_info]
	_overlay.draw_rect(Rect2(Vector2(size.x * 0.5 - 420, 104), Vector2(840, 40)), Color(0, 0, 0, 0.6))
	_overlay.draw_string(font, Vector2(size.x * 0.5 - 410, 134), txt, HORIZONTAL_ALIGNMENT_LEFT, 820, 26, Color(1, 1, 0.7))
