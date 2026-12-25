class_name EpiloguePlayer
extends Control
## The epilogue of the game (slice-13-spec 15.1; decision 87 п. 5 — watching, no free walk): the scenes E1 … E6 of
## slice_13 epilogue over their pictures (a dark plate while a picture is not painted), the lines of E3 for the
## optional finds, Tarn's box at E5 — the STUDY-07 screen or «Открою в поезде», then the final film (a placeholder: the
## title cards vid.final.*) → `finished`. A save in the middle starts the epilogue again from E1.

signal finished

const CARD_S := 1.6

var _pic: TextureRect
var _cap: Label
var scene: ScenePlayer               # the lines now on screen (smoke drives it)
var gift: Zone13PuzzleScreen         # the box now open (smoke drives it)
var film_on := false


func _ready() -> void:
	UiKit.full_rect(self)
	var plate := ColorRect.new()
	plate.color = UiKit.LAKE_DUSK.darkened(0.5)
	UiKit.full_rect(plate)
	add_child(plate)
	_pic = TextureRect.new()
	UiKit.full_rect(_pic)
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pic)
	_cap = UiKit.label(Game.t(str(Zone13.epilogue_cfg(Game.data).get("title_key", ""))), UiKit.FONT_SUB, UiKit.LAMP)
	_cap.position = Vector2(40, 24)
	_cap.size = Vector2(900, 60)
	add_child(_cap)
	Audio.set_screen("end")
	_run.call_deferred()


func _bg(name: String) -> void:
	var tx: Texture2D = Game.data.texture("cu", name)
	if tx == null:
		tx = Game.data.texture("pano", name)
	_pic.texture = tx
	_pic.set_meta("bg", name)


func _lines(ids: Array) -> void:
	if ids.is_empty():
		return
	scene = ScenePlayer.new().setup(ids, true)
	add_child(scene)
	await scene.finished
	for ln in ids:
		Game.state.note_line(str(ln))
	scene = null


func _run() -> void:
	for sc in Zone13.epilogue_scenes(Game.state):
		_bg(str(sc.get("bg", "")))
		await _lines(Array(sc.get("lines", [])))
		var gid := str(sc.get("gift", ""))
		if gid != "":
			await _gift(gid, sc)
	await _film()
	finished.emit()


## E5: Tarn's box (STUDY-07) — solved: its things and DLG-EPI-GIFT…; «Открою в поезде»: DLG-EPI-GIFT-SKIP; then 071.
func _gift(pz: String, sc: Dictionary) -> void:
	if not Game.state.is_solved(pz) and not Game.state.has(Zone13.GIFT_LATER):
		gift = Zone13PuzzleScreen.new().setup(pz) as Zone13PuzzleScreen
		gift.solved.connect(func(id: String) -> void: Game.state.solve(id))     # IT-TARN-LOUPE, DOC-GIFT-NOTE
		add_child(gift)
		Game.current_puzzle = pz
		await gift.closed
		Game.current_puzzle = ""
		gift = null
		Game.autosave()
	if Game.state.is_solved(pz):
		await _lines(Array(sc.get("gift_lines", [])).filter(func(l: Variant) -> bool:
			return not Game.state.has("line." + str(l))))
	else:
		await _lines(Array(sc.get("skip_lines", [])))
	await _lines(Array(sc.get("then", [])))


## The final film (bible 10): a placeholder — its title cards on the dark screen; a tap goes on.
func _film() -> void:
	film_on = true
	_pic.texture = null
	_cap.text = ""
	Game.set_meta("videos_log", Array(Game.get_meta("videos_log", [])) + ["vid_final"])
	var l := UiKit.label("", UiKit.FONT_SUB + 8, UiKit.IVORY)
	UiKit.full_rect(l)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(l)
	for k in Zone13.film(Game.data):
		l.text = Game.t(str(k))
		await get_tree().create_timer(CARD_S).timeout
	l.queue_free()
	film_on = false


func on_back() -> void:
	if is_instance_valid(gift):
		gift.on_back()
	elif is_instance_valid(scene) and scene.skippable:
		scene.skip()
