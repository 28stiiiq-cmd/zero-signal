extends Node

const State = preload("res://systems/game_state.gd")
const Save = preload("res://systems/save_manager.gd")
const SceneManager = preload("res://systems/scene_manager.gd")
const Dialogue = preload("res://systems/dialogue_manager.gd")
const Settings = preload("res://systems/settings_manager.gd")
const View = preload("res://ui/game_view.gd")

var state := State.new()
var saves := Save.new()
var scenes := SceneManager.new()
var story := Dialogue.new()
var settings := Settings.new()
var view := View.new()
var mode := ""
var paused_from := ""
var saved := true
var intro
var arrival_time := 0.0
const EXITS = {"stairs":[-4.13,9.37],"express":[0.,6.66],"service":[4.,9.37],"listen":[0.,9.49]}
var mouse_stick := false

func _ready():
	get_tree().quit_on_go_back = false
	add_child(scenes)
	view.cfg = settings
	add_child(view)
	settings.apply(get_viewport())
	view.action.connect(command)
	story.changed.connect(show_dialogue)
	story.finished.connect(after_dialogue)
	story.decision.connect(checkpoint)
	menu()

func drop_intro():
	if intro:
		intro.audio.stop()
		intro.hide()
		intro.queue_free()
		intro = null

func finish_intro():
	state.data.flags.erase("opening")
	state.data.flags.radio = intro.qte.result if intro.qte.result != "" else "skip"
	drop_intro()
	var p = scenes.current.player
	p.portrait(false)
	p.camera.fov = 54
	p.aim()
	checkpoint()
	play()

func menu():
	drop_intro()
	mode = "menu"
	scenes.unload()
	var restored = saves.restore()
	var message = "recovered" if saves.recovered else ""
	if restored == null and FileAccess.file_exists(Save.FILE): message = "corrupt"
	if not saved: message = "failed"
	view.menu(restored != null,message)

func play():
	scenes.current.player.portrait(false)
	mode = "play"
	scenes.current.player.sensitivity = settings.values.sensitivity
	view.hud(scenes.current,state.data)
	refresh()
	if not saved: view.notice.text = settings.word("failed")

func checkpoint(reset := false):
	if not scenes.current: return
	var p = scenes.current.player
	state.data.at = [p.position.x,p.position.z]
	state.data.yaw = p.yaw
	saved = saves.checkpoint(state.data,reset)
	if not saved and view.notice: view.notice.text = settings.word("failed")

func load_run(fresh: bool):
	state = State.new()
	if not fresh:
		var result = saves.restore()
		if result == null:
			menu()
			return
		state.data = result
		if result.progress.ep01 == "landing" and result.choices.has("route"):
			descend()
			return
	scenes.enter(state.data)
	scenes.current.set_effects(settings.values.quality)
	if fresh: state.data.flags.opening = true
	checkpoint(fresh)
	if state.data.flags.get("opening",false):
		mode = "intro"
		intro = preload("res://cinematics/prologue.gd").new()
		intro.begin(view,scenes.current)
	else: play()

func descend():
	var route = state.data.choices.route
	state.data.room = "street"
	state.data.progress.ep01 = "street"
	state.data.at = EXITS[route].duplicate()
	state.data.yaw = 0.
	scenes.enter(state.data)
	scenes.current.set_effects(settings.values.quality)
	checkpoint()
	arrival_time = 0.0
	resume_arrival()

func resume_arrival():
	mode = "arrival"
	scenes.current.descending = true
	view.arrival(state.data.choices.route)
	arrive(0.)

func arrive(delta:float):
	arrival_time += delta
	var t = clampf(arrival_time/4.2,0.,1.)
	var route = state.data.choices.route
	view.floor_count.text = "%02d" % roundi(47*(1.-smoothstep(.0,.85,t)))
	scenes.current.sweep(smoothstep(0.,1.,t),route)
	if t >= 1.0: on_street()

func on_street():
	scenes.current.descending = false
	play()

func switch_room(key: String):
	state.data.room = key
	state.data.at = [0.0,1.08] if key == "corridor" else [3.1,1.45]
	state.data.yaw = 0.0
	scenes.enter(state.data)
	scenes.current.set_effects(settings.values.quality)
	checkpoint()
	play()

func use():
	var spot = scenes.current.nearest()
	if not spot: return
	halt()
	scenes.current.player.reach = 0.55
	match spot.key:
		"return": switch_room("apartment")
		"door": story.start("exit" if state.data.choices.has("order") else "locked",state.data)
		"photo":
			state.data.secrets.photo = true
			checkpoint()
			story.start("photo",state.data)
		_: story.start(spot.key,state.data)

func show_dialogue():
	scenes.current.player.portrait(true,story.id,story.line.speaker,settings.local(story.line.text))
	scenes.current.update_walls()
	mode = "dialogue"
	view.dialogue(story,settings.values.timer)

func after_dialogue(action: String):
	match action:
		"corridor": switch_room("corridor")
		"end": descend()
		"gate":
			state.data.progress.ep01 = "gate"
			checkpoint()
			mode = "summary"
			view.summary(state.data,story,saved)
		_: play()

func command(key: String, index := -1):
	match key:
		"skip":
			if mode == "intro": finish_intro()
			elif mode == "arrival": on_street()
		"catch":
			if mode == "intro": intro.qte.tap()
		"new":
			if saves.restore() == null: load_run(true)
			else:
				mode = "confirm"
				view.confirm()
		"reset": load_run(true)
		"continue": load_run(false)
		"credits":
			mode = "credits"
			view.credits()
		"pause": pause_game()
		"resume":
			if state.data.room == "street": scenes.current.ambience.stream_paused = false
			if paused_from == "arrival": resume_arrival()
			elif paused_from == "intro":
				mode = "intro"
				intro.setup()
			elif paused_from == "dialogue": show_dialogue()
			else: play()
		"settings":
			mode = "settings"
			view.settings(scenes.current != null)
		"back":
			if scenes.current:
				mode = "pause"
				view.pause_screen()
			else: menu()
		"menu":
			if scenes.current: checkpoint()
			menu()
		"use":
			if mode == "play": use()
		"cancel":
			story.id = ""
			play()
		"pick","advance":
			if mode == "dialogue": story.advance(maxi(0,index))
		_:
			if key.begins_with("cfg_"):
				var ok = settings.cycle(key.trim_prefix("cfg_"))
				settings.apply(get_viewport())
				if scenes.current: scenes.current.set_effects(settings.values.quality)
				view.settings(scenes.current != null)
				if not ok: view.label(view.safe,settings.word("failed"),Vector2.ZERO)

func halt():
	mouse_stick = false
	scenes.current.player.stop()

func pause_game():
	if mode not in ["play","dialogue","intro","arrival"]: return
	if state.data.room == "street": scenes.current.ambience.stream_paused = true
	if mode == "intro": intro.suspend()
	paused_from = mode
	halt()
	checkpoint()
	mode = "pause"
	view.pause_screen()

func back():
	match mode:
		"play","dialogue","intro","arrival": pause_game()
		"pause": command("resume")
		"summary": menu()
		"menu": get_tree().quit()
		_: command("back")

func _notification(what):
	if not is_node_ready(): return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST: back()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]: pause_game()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			back()
			return
		if mode == "play" and event.keycode == KEY_E:
			use()
			return
		if mode == "dialogue":
			if event.keycode == KEY_SPACE and story.options.is_empty(): story.advance()
			elif event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4] and not story.options.is_empty():
				story.advance(event.keycode-KEY_1)
			return
	if mode != "play": return
	var player = scenes.current.player
	var center = view.stick.get_global_rect().get_center()
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if event is InputEventScreenTouch and event.pressed:
			for button in [view.pause_key,view.interact]:
				if button.visible and button.get_global_rect().has_point(event.position):
					get_viewport().set_input_as_handled()
					button.pressed.emit()
					return
		if player.touch(event,center): get_viewport().set_input_as_handled()
	elif event is InputEventMouse and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			mouse_stick = event.pressed and event.position.distance_to(center) < 112
			if player.move_finger == -1:
				player.axis = ((event.position-center)/76.0).limit_length() if mouse_stick else Vector2.ZERO
		if event is InputEventMouseMotion:
			if mouse_stick: player.axis = ((event.position-center)/76.0).limit_length()
			elif event.button_mask & MOUSE_BUTTON_MASK_RIGHT: player.orbit(event.relative)

func refresh():
	var room = scenes.current
	room.update_walls()
	view.stick.axis = room.player.axis
	view.markers(room.player.camera,room.nearest())

func _physics_process(delta):
	if mode in ["arrival","play","dialogue"] and state.data.room == "street":
		scenes.current.step(delta)
		if mode == "arrival":
			arrive(delta)
			return
	if mode == "intro":
		scenes.current.player.step(delta,false)
		intro.step(delta)
		if intro.t >= 20: finish_intro()
		return
	if mode in ["play","dialogue"]:
		scenes.current.player.step(delta,mode=="play")
	if mode == "play":
		refresh()
	elif mode == "dialogue" and settings.values.timer:
		story.tick(delta)
		if mode == "dialogue" and view.meter:
			view.meter.size.x = 526*story.seconds/story.line.time
