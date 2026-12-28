class_name TouchScroll
extends ScrollContainer
## Scroll list for the phone (owner playtest 29.11, п. 19б: the list «Записи с мостков» did not scroll).
## A plain ScrollContainer scrolls by finger only when the drag starts on the container itself: buttons and
## other STOP controls inside eat the touch, so a list made of buttons does not move. Here every control inside
## passes the touch on (MOUSE_FILTER_PASS): a tap still presses the button, a drag scrolls the list and cancels
## the press (Godot cancels it on scroll start). The scroll bar is wide enough to drag with a thumb.

const BAR := 40.0                 # 20 dp; the grabber itself is at least 48 dp long (theme)

var bar := BAR


func _ready() -> void:
	get_v_scroll_bar().custom_minimum_size.x = bar
	get_h_scroll_bar().custom_minimum_size.y = bar
	_pass_tree(self)
	get_tree().node_added.connect(_on_node_added)
	sort_children.connect(_clear_bar)


## EN pass r1 (EN-9 …): the bar is wider (BAR) than the room the container keeps for it — the content ran under it
## (the ends of texts and buttons under the grabber). After each layout the content stops short of the bar.
func _clear_bar() -> void:
	var vb := get_v_scroll_bar()
	if not vb.visible:
		return
	var w := size.x - vb.size.x - 4.0
	for c in get_children():
		if c is MarginContainer and (c as MarginContainer).get_theme_constant("margin_right") >= vb.size.x:
			continue                       # the column keeps its own strip for the bar already (zones 5–13, KIT-02)
		if c is Control and not (c is ScrollBar) and (c as Control).size.x > w:
			var cc := c as Control
			cc.size.x = maxf(w, cc.get_combined_minimum_size().x)


func _exit_tree() -> void:
	if get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)


func _on_node_added(n: Node) -> void:
	if n is Control and is_ancestor_of(n):
		_pass_tree.call_deferred(n)        # after the node's own _ready (it may set its filter there)


func _pass_tree(n: Variant) -> void:      # Variant: a deferred call may come after the node was freed (rebuilt rows)
	if not is_instance_valid(n) or n is ScrollBar:
		return
	if n != self and n is Control and (n as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
		(n as Control).mouse_filter = Control.MOUSE_FILTER_PASS
	for c in n.get_children(true):
		if c is ScrollBar:
			continue
		_pass_tree(c)
