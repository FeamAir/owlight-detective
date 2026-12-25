extends Control
## Screen router: main menu → difficulty → prologue → game → slice end (дизайн 3.1).
## Android "Back" always goes one level up (дизайн 2.4); in the panorama it opens the pause menu.

var _screen: Control


func _ready() -> void:
	UiKit.full_rect(self)
	theme = UiKit.make_theme()
	if Game.data.raw.is_empty():
		var l := UiKit.label("Content missing: " + Game.data.load_error, UiKit.FONT_UI, UiKit.MAPLE)
		UiKit.full_rect(l)
		add_child(l)
		return
	show_main_menu()


func _set_screen(c: Control) -> void:
	if _screen:
		_screen.queue_free()
	_screen = c
	add_child(c)


func show_main_menu() -> void:
	Game.current_puzzle = ""
	Audio.stop_voice()
	Audio.set_screen("menu")
	var m := MainMenu.new()
	m.continue_game.connect(_continue)
	m.new_game.connect(_choose_difficulty)
	m.debug_start.connect(func(lvl: String, sp: Dictionary) -> void:
		Game.new_game_at(lvl, sp)
		Game.autosave()
		if Game.state.slice_ended and Game.state.has("ev." + Zone12.END) and not Zone13.in_zone(Game.state):
			_show_end12()          # zone 13 start points: on the «Конец зоны 12» screen — its «Дальше» goes up
			return
		var e := _explore(true)
		if Zone13.in_zone(Game.state):
			e.resume_zone13()      # zone 13 test start z13_case: the accusation opens
		elif Zone12.pending_entry(Game.state):
			e.enter_zone12()       # zone 12 start points: right after «Конец зоны 11» — the tower's lower landing
		elif Zone11.pending_entry(Game.state):
			e.enter_zone11()       # zone 11 start points: right after «Конец зоны 10» — Ida with the lantern
		elif Zone10.pending_entry(Game.state):
			e.enter_zone10()       # zone 10 start points: right after «Конец зоны 9» — the morning in the kitchen
		elif Zone9.pending_entry(Game.state):
			e.enter_zone9()        # zone 9 start points: right after «Конец зоны 8» — the nursery door
		elif Zone8.pending_entry(Game.state):
			e.enter_zone8())       # zone 8 start points (z8_enter): the supper of day 2 → the evening (QA z8–9 paint r2)
	_set_screen(m)


func _choose_difficulty() -> void:
	var d := DifficultyScreen.new()
	d.back.connect(show_main_menu)
	d.start.connect(_start_new)
	_set_screen(d)


func _start_new(level: String) -> void:
	Game.new_game(level)
	var intro := IntroPlayer.new()
	intro.finished.connect(func() -> void:
		Game.finish_intro()
		_explore(true))
	_set_screen(intro)


func _continue() -> void:
	if not Game.load_game():
		show_main_menu()
		return
	if Zone13.game_ended(Game.state):
		_show_end13()              # the case is closed: the final screen (no free walk, decision 87 п. 5)
	elif Zone13.in_epilogue(Game.state):
		_epilogue()                # a save in the epilogue: it starts again from E1
	elif Zone13.pending_entry(Game.state):
		# a save after «Дальше» on «Конец зоны 12»: up into the observatory
		Game.state.slice_ended = false
		var e13 := _explore(false)
		e13.enter_zone13()
	elif Zone13.in_zone(Game.state):
		var e13b := _explore(false)
		e13b.resume_zone13()       # Felix's scene, the accusation or the night where the save left them
	elif Game.state.slice_ended and Game.state.has("ev." + Zone12.END):
		_show_end12()
	elif Zone12.pending_entry(Game.state):
		# a save after «Дальше» on «Конец зоны 11»: the tower's lower landing
		Game.state.slice_ended = false
		var e12 := _explore(false)
		e12.enter_zone12()
	elif Game.state.slice_ended and Game.state.has("ev." + Zone11.END):
		_show_end11()
	elif Zone11.pending_entry(Game.state):
		# a save after «Дальше» on «Конец зоны 10» (or in the middle of Ida's scene): the afternoon goes on
		Game.state.slice_ended = false
		var e11 := _explore(false)
		e11.enter_zone11()
	elif Game.state.slice_ended and Game.state.has("ev." + Zone10.END):
		_show_end10()
	elif Zone10.pending_entry(Game.state):
		# decision 55: a save from the «Конец зоны 9» screen («Дальше»): the morning of day three
		Game.state.slice_ended = false
		var e10 := _explore(false)
		e10.enter_zone10()
	elif Game.state.slice_ended and Game.state.has("ev." + Zone9.END):
		_show_end9()
	elif Zone9.pending_entry(Game.state):
		# decision 55: a save from the «Конец зоны 8» screen (or right at the nursery door): zone 9 goes on
		Game.state.slice_ended = false
		var e9 := _explore(false)
		e9.enter_zone9()
	elif Game.state.slice_ended and Game.state.has("ev." + Zone8.END):
		_show_end8()
	elif Zone8.pending_entry(Game.state):
		# decision 55: a save from the «Конец зоны 7» screen (or during the supper of day 2): zone 8 goes on
		Game.state.slice_ended = false
		var e8 := _explore(false)
		e8.enter_zone8()
	elif Game.state.slice_ended and Game.state.has("ev." + Zone7.END):
		_show_end7()
	elif Zone7.pending_entry(Game.state):
		# decision 55: a save from the «Конец зоны 6» screen (or during Ida's lines with the tray): zone 7 goes on
		Game.state.slice_ended = false
		var e7 := _explore(false)
		e7.enter_zone7()
	elif Game.state.slice_ended and Game.state.has("ev." + Zone6.END):
		_show_end6()
	elif Zone6.pending_entry(Game.state):
		# decision 55: a save from the «Конец зоны 5» screen (or before the hall talk): the afternoon of day two
		Game.state.slice_ended = false
		var e6 := _explore(false)
		e6.enter_zone6()
	elif Game.state.slice_ended and Game.state.has("ev." + Zone5.END):
		_show_end5()
	elif Zone5.pending_entry(Game.state):
		# decision 55: a save from the «Конец зоны 4» screen (or during the morning frame): the morning of day two
		Game.state.slice_ended = false
		var e5 := _explore(false)
		e5.enter_zone5()
	elif Game.state.slice_ended and Game.state.has("ev.EV-ZONE4-END"):
		_show_end4()
	elif Zone4.pending_entry(Game.state):
		# decision 55: a save from the «Конец зоны 3» screen (or before the supper): the game goes on into zone 4
		Game.state.slice_ended = false
		var e := _explore(false)
		e.enter_zone4()
	elif Game.state.slice_ended and Game.state.has("ev.EV-ZONE3-END"):
		_show_end3()
	elif Game.state.slice_ended and Game.state.has("ev.EV-ZONE2-END") and not Zone3.handoff(Game.data).is_empty():
		# a save from the «Конец зоны 2» screen of an earlier build: the game goes on — the hall door leads into zone 3
		Game.state.slice_ended = false
		_explore(false)
	elif Game.state.slice_ended and Game.state.has("ev.EV-ZONE2-END"):
		_show_end2()
	elif Game.state.slice_ended:
		_show_end()
	else:
		_explore(false)


func _explore(fresh: bool) -> ExploreScreen:
	var e := ExploreScreen.new()
	e.request_main_menu.connect(show_main_menu)
	e.slice_finished.connect(_show_end)
	e.zone2_finished.connect(_show_end2)
	e.zone3_finished.connect(_show_end3)
	e.zone4_finished.connect(_show_end4)
	e.zone5_finished.connect(_show_end5)
	e.zone6_finished.connect(_show_end6)
	e.zone7_finished.connect(_show_end7)
	e.zone8_finished.connect(_show_end8)
	e.zone9_finished.connect(_show_end9)
	e.zone10_finished.connect(_show_end10)
	e.zone11_finished.connect(_show_end11)
	e.zone12_finished.connect(_show_end12)
	e.zone13_finished.connect(_epilogue)
	_set_screen(e)
	e.start(fresh)
	return e


func _show_end() -> void:
	Audio.set_screen("end")
	var s := EndScreen.new()
	s.back_to_slice.connect(func() -> void:
		Game.state.slice_ended = false
		Game.state.flags.erase("ev.EV-SLICE-END")
		Game.autosave()
		_explore(false))
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 2» (slice-02-spec 2.5); «Вернуться в дом» — back to the hall, the end can be reached again.
func _show_end2() -> void:
	Audio.set_screen("end")
	var s := EndScreen2.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Game.state.flags.erase("ev.EV-ZONE2-END")
		Game.autosave()
		_explore(false))
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 3» (slice-03-spec 2.2 п. 13); «Вернуться в дом» — back to the hall, Martha ends the zone again.
func _show_end3() -> void:
	Audio.set_screen("end")
	var s := EndScreen3.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Zone3.cancel_end(Game.state)
		Game.autosave()
		_explore(false))
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 4» (slice-04-spec 2.2 п. 9); «Вернуться в дом» — back to the hall, Martha ends the zone again.
func _show_end4() -> void:
	Audio.set_screen("end")
	var s := EndScreen4.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Zone4.cancel_end(Game.state)
		Game.autosave()
		_explore(false))
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 5» (slice-05-spec 2.2 п. 11); «Вернуться в дом» — back to the hall, Martha calls to lunch again.
func _show_end5() -> void:
	Audio.set_screen("end")
	var s := EndScreen5.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Zone5.cancel_end(Game.state)
		Game.autosave()
		_explore(false))
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 6» (slice-06-spec 2.2 п. 8); «Вернуться в дом» — back to the library, the zone stays done.
func _show_end6() -> void:
	Audio.set_screen("end")
	var s := EndScreen6.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Game.autosave()
		_explore(false))
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 7» (slice-07-spec 2.2 п. 10); «Вернуться в дом» — back to the gallery, the zone stays done.
func _show_end7() -> void:
	Audio.set_screen("end")
	var s := EndScreen7.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Game.autosave()
		_explore(false))
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 8» (slice-08-spec 7.3); «Вернуться в дом» — back to the gallery, the zone stays done.
func _show_end8() -> void:
	Audio.set_screen("end")
	var s := EndScreen8.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Game.autosave()
		_explore(false))
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 9» (slice-09-spec 7.2); «Вернуться в дом» — back to the house after «Ночь 2», the zone stays done.
func _show_end9() -> void:
	Audio.set_screen("end")
	var s := EndScreen9.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Game.autosave()
		_explore(false))
	s.next_zone.connect(func() -> void:
		# decision 55 / slice-10-spec 2.1: «Дальше» — the morning of day three in the kitchen
		Game.state.slice_ended = false
		Game.autosave()
		var e := _explore(false)
		e.enter_zone10())
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 10» (slice-10-spec 7.3); «Вернуться в дом» — back to the house after lunch, the zone stays done.
func _show_end10() -> void:
	Audio.set_screen("end")
	var s := EndScreen10.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Game.autosave()
		_explore(false))
	s.next_zone.connect(func() -> void:
		# slice-11-spec 2.1: «Дальше» — the afternoon of day three, the kitchen, Ida with the lantern
		Game.state.slice_ended = false
		Game.autosave()
		var e := _explore(false)
		e.enter_zone11())
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 11» (slice-11-spec 7.3); «Вернуться в дом» — back to the house, the zone stays done.
func _show_end11() -> void:
	Audio.set_screen("end")
	var s := EndScreen11.new()
	s.back_to_house.connect(func() -> void:
		Game.state.slice_ended = false
		Game.autosave()
		_explore(false))
	s.next_zone.connect(func() -> void:
		# slice-12-spec 2.1: «Дальше» — the tower's lower landing behind П36
		Game.state.slice_ended = false
		Game.autosave()
		var e := _explore(false)
		e.enter_zone12())
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## «Конец зоны 12» (slice-12-spec 7.3): past П39 there is no way back into the house — a new game or the main menu.
func _show_end12() -> void:
	Audio.set_screen("end")
	var s := EndScreen12.new()
	s.next_zone.connect(func() -> void:
		# slice-13-spec 2.1: «Дальше» — up through П39 into the observatory
		Game.state.slice_ended = false
		Game.autosave()
		var e := _explore(false)
		e.enter_zone13())
	s.new_game.connect(_choose_difficulty)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


## The epilogue (slice-13-spec 15.1) → the final screen. Watching only; the case is closed for the profile at its end.
func _epilogue() -> void:
	Game.current_puzzle = ""
	Audio.stop_voice()
	var ep := EpiloguePlayer.new()
	ep.finished.connect(func() -> void:
		Zone13.game_end(Game.state, Game.settings)
		Game.save_settings()
		Game.autosave()
		_show_end13())
	_set_screen(ep)


## The final screen (15.2): «Титры» → the credits → the main menu with «Дело закрыто»; a new game from the menu.
func _show_end13() -> void:
	Audio.set_screen("end")
	var s := EndScreen13.new()
	s.credits.connect(_credits)
	s.main_menu.connect(show_main_menu)
	_set_screen(s)


func _credits() -> void:
	var c := CreditsScreen.new()
	c.done.connect(show_main_menu)
	_set_screen(c)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _screen and _screen.has_method("on_back"):
		_screen.on_back()


func _unhandled_input(ev: InputEvent) -> void:
	# Desktop testing: Esc = Android Back
	if ev is InputEventKey and ev.pressed and ev.keycode == KEY_ESCAPE and _screen and _screen.has_method("on_back"):
		_screen.on_back()
