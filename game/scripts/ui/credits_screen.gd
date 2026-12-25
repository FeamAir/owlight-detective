class_name CreditsScreen
extends Control
## The credits (slice-13-spec 15.4): the text rolls up; «Пропустить» or the end → `done` (the main menu).

signal done

const SPEED := 60.0                  # px / s

var _text: Label
var _over := false


func _ready() -> void:
	UiKit.full_rect(self)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.03, 0.05)
	UiKit.full_rect(bg)
	add_child(bg)
	var cr: Dictionary = Zone13.slice13(Game.data).get("credits", {})
	_text = UiKit.label(Game.t(str(cr.get("title", "credits.title"))) + "\n\n" + Game.t("credits.body"), UiKit.FONT_SUB, UiKit.IVORY)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.anchor_left = 0.15; _text.anchor_right = 0.85
	_text.position.y = 720
	add_child(_text)
	var sk := UiKit.button(Game.t(str(cr.get("skip", "credits.skip"))), 260)
	sk.anchor_left = 1.0; sk.anchor_right = 1.0; sk.anchor_top = 1.0; sk.anchor_bottom = 1.0
	sk.offset_left = -300; sk.offset_right = -40; sk.offset_top = -40 - UiKit.BIG_TAP; sk.offset_bottom = -40
	sk.pressed.connect(skip)
	add_child(sk)


func _process(delta: float) -> void:
	if _over:
		return
	_text.position.y -= SPEED * delta
	if _text.position.y + _text.size.y < 0.0:
		skip()


func skip() -> void:
	if _over:
		return
	_over = true
	done.emit()


func on_back() -> void:
	skip()
