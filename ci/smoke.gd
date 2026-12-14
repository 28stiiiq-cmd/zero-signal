extends SceneTree

const SCENE = preload("res://main.tscn")
var game
var player

func _initialize():
	run.call_deferred()

func button(key):
	assert(game.view.buttons.has(key))
	var b = game.view.buttons[key]
	assert(b.visible and not b.disabled)
	assert(root.get_visible_rect().encloses(b.get_global_rect()))
	b.pressed.emit()

func touch(index:int, point:Vector2, pressed:bool):
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = pressed
	root.push_input(event,true)

func drag(index:int, pos:Vector2, delta:Vector2):
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = pos
	event.relative = delta
	root.push_input(event,true)

func frames(n:int):
	for i in range(n):
		await physics_frame

func run():
	game = SCENE.instantiate()
	root.add_child(game)
	await frames(2)
	assert(game.mode == "menu" and not game.view.buttons.has("continue"))
	button("settings")
	button("cfg_lang")
	assert(game.view.buttons.back.text == "Back")
	button("cfg_quality")
	assert(is_equal_approx(root.scaling_3d_scale,1))
	button("cfg_lang")
	button("back")
	var start = game.view.buttons.new.get_global_rect().get_center()
	for pressed in [true,false]:
		var event := InputEventScreenTouch.new()
		event.position = root.get_screen_transform()*start
		event.pressed = pressed
		Input.parse_input_event(event)
		await frames(2)
	await frames(3)
	assert(game.mode == "intro" and game.intro.audio.stream.get_length() > 19)
	game.back()
	assert(game.mode == "pause")
	button("resume")
	game.intro.step(8.2)
	await frames(2)
	button("catch")
	assert(game.intro.qte.result == "caught")
	game.intro.step(8.5)
	assert(game.intro.logo.visible)
	game.intro.t = 19.999
	await frames(3)
	assert(game.state.data.flags.radio == "caught")
	player = game.scenes.current.player
	assert(game.mode == "play" and game.scenes.current.nearest() == null)
	assert(player.pose.rig.get_bone_count() == 20)
	assert(game.scenes.current.find_children("*","MeshInstance3D",true,false).size() >= 10)
	for mesh in game.scenes.current.find_children("*","MeshInstance3D",true,false):
		assert(not mesh.mesh is BoxMesh)
	assert(not game.state.data.flags.has("opening"))
	var stage = game.scenes.current
	assert(stage.air.visible and stage.air.multimesh.visible_instance_count == 128)
	assert(stage.soft_lights.size() > 5)
	button("pause")
	button("settings")
	button("cfg_quality")
	assert(not stage.air.visible and not stage.soft_lights[0].visible)
	assert(stage.paint.get_shader_parameter("simple"))
	button("cfg_quality")
	assert(stage.air.visible and stage.air.multimesh.visible_instance_count == 56)
	assert(stage.soft_lights[0].visible and not stage.paint.get_shader_parameter("simple"))
	button("back")
	button("resume")
	var stick = game.view.stick.get_global_rect().get_center()
	touch(0,stick,true)
	drag(0,stick+Vector2(70,0),Vector2(70,0))
	touch(1,Vector2(920,370),true)
	drag(1,Vector2(980,370),Vector2(60,0))
	assert(player.axis.x > 0.8 and player.yaw < -0.1)
	touch(1,Vector2(980,370),false)
	assert(player.move_finger == 0 and player.look_finger == -1)
	player.yaw = 0.0
	player.aim()
	await frames(26)
	assert(player.position.x > 0.75)
	assert(player.pose.stride > .5 and player.pose.phase > 0)
	touch(0,stick,false)
	assert(player.axis.is_zero_approx())
	game.notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
	var frozen = player.position
	await frames(5)
	assert(game.mode == "pause" and player.position == frozen)
	game.notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
	button("resume")
	Input.action_press("ui_right")
	await frames(87)
	Input.action_release("ui_right")
	assert(player.position.x < 4.2 and player.position.x > 3.9)
	button("use")
	assert(game.story.id == "locked" and player.in_portrait and player.camera.h_offset > 0)
	assert(player.pose.tag.get_parent().bone_name == "Spine")
	var lens = player.camera.fov
	var moving_mouth = false
	for i in 28:
		await physics_frame
		if player.pose.opening > .3: moving_mouth = true
	assert(moving_mouth and player.camera.fov < lens)
	game.back()
	var paused_at = player.camera.shot_time
	await frames(5)
	button("resume")
	assert(player.camera.shot_time == paused_at)
	button("advance")
	assert(not player.in_portrait and player.camera.h_offset == 0)
	for key in ["mirror","window","photo"]:
		player.position = {"mirror":Vector3(-3.55,0,2.1),"window":Vector3(0,0,-2.62),"photo":Vector3(-3.5,0,1.05)}[key]
		await frames(2)
		button("use")
		assert(game.story.id == key)
		button("advance")
	assert(game.state.data.secrets.photo)
	player.position = Vector3(2.6,0,1.2)
	Input.action_press("ui_up")
	await frames(70)
	Input.action_release("ui_up")
	assert(player.position.z > -2.05 and player.position.z < -1.7)
	touch(2,game.view.interact.get_global_rect().get_center(),true)
	assert(game.mode == "dialogue" and game.story.id == "terminal")
	assert(game.story.options.size() == 4)
	button("cancel")
	assert(game.state.data.choices.is_empty())
	button("use")
	game.pause_game()
	var remaining = game.story.seconds
	await frames(6)
	assert(game.story.seconds == remaining)
	button("resume")
	button("pick1")
	assert(game.state.data.choices.order == "curiosity")
	button("advance")
	player.position = Vector3(3.43,0,1.46)
	await frames(3)
	button("use")
	button("advance")
	await frames(3)
	assert(game.state.data.room == "corridor")
	player = game.scenes.current.player
	Input.action_press("ui_down")
	await frames(25)
	Input.action_release("ui_down")
	button("use")
	assert(game.state.data.room == "apartment")
	button("use")
	button("advance")
	Input.action_press("ui_up")
	await frames(62)
	Input.action_release("ui_up")
	button("use")
	assert(game.story.id == "echo")
	await frames(150)
	assert(is_equal_approx(game.scenes.current.player.camera.fov,42.0))
	assert(game.scenes.current.player.pose.opening == 0.0)
	button("advance")
	assert(game.story.options.size() == 4)
	button("pick3")
	assert(game.state.data.trust.signal == 1)
	button("advance")
	assert(game.mode == "arrival" and game.saved)
	assert(game.state.data.room == "street")
	game.back()
	assert(game.mode == "pause" and game.scenes.current.ambience.stream_paused)
	button("resume")
	assert(game.mode == "arrival")
	button("skip")
	player = game.scenes.current.player
	assert(player.position.z > 8.)
	Input.action_press("ui_up")
	await frames(437)
	Input.action_release("ui_up")
	await frames(20)
	assert(player.position.z < -15 and player.position.z > -17.3)
	assert(game.scenes.current.nearest().key == "pickup")
	button("use")
	assert(game.story.id == "gate_listen")
	button("advance")
	assert(game.story.id == "threshold")
	button("advance")
	assert(game.mode == "summary" and game.saved)
	button("menu")
	game.queue_free()
	await process_frame
	game = SCENE.instantiate()
	root.add_child(game)
	button("continue")
	assert(game.state.data.room == "street" and game.state.data.choices.route == "listen")
	assert(game.state.data.secrets.photo and game.state.data.progress.ep01 == "gate")
	assert(game.scenes.current.player.position.z < -15)
	for route in ["stairs","express","service","listen"]:
		game.state.data.room = "corridor"
		game.state.data.progress.ep01 = "landing"
		game.state.data.choices.route = route
		game.state.data.at = [0.,-2.46]
		assert(game.saves.checkpoint(game.state.data))
		game.load_run(false)
		assert(game.mode == "arrival")
		game.arrive(4.21)
		assert(game.mode == "play" and is_equal_approx(game.state.data.at[0],game.EXITS[route][0]) and is_equal_approx(game.state.data.at[1],game.EXITS[route][1]))
		var street = game.scenes.current
		assert(street.cars.size() == 2 and street.people.size() == 8)
		street.player.position.z = -3
		for j in 128: street.step(.1)
		for car in street.cars: assert(absf(car.position.x) > 8.5)
		assert(street.stopped == [true,true])
		street.player.position.z = -16
		street.step(.1)
		assert(street.stopped == [false,false])
		assert(street.rain.multimesh.visible_instance_count == 1900)
		street.set_effects(.6)
		assert(not street.people[6].visible)
		street.set_effects(1.)
		assert(street.people[6].visible)
		assert(street.ambience.stream.get_length()>11.)
		for spot in street.points:
			street.player.position = Vector3(spot.position.x*.89,0,spot.position.z+(.98 if spot.key=="pickup" else 0.))
			if spot.key == "pickup":
				street.player.position.z = -16.12
			game.use()
			if spot.key == "pickup":
				assert(game.story.id == ("pickup" if route=="express" else "gate_"+route))
				game.story.advance()
				game.story.advance()
				assert(game.mode == "summary" and game.saved)
				game.play()
			else:
				assert(game.mode == "dialogue")
				game.story.advance()
				assert(game.mode == "play")
		await frames(2)
	button("pause")
	button("menu")
	button("new")
	assert(game.mode == "confirm")
	button("back")
	button("new")
	button("reset")
	button("skip")
	assert(game.mode == "play" and game.intro == null)
	var q = preload("res://systems/qte_manager.gd").new()
	q.start(4,"easy")
	q.step(5)
	assert(q.result == "")
	q.step(1)
	assert(q.result == "lost")
	q.start(4,"auto")
	assert(q.result == "auto")
	assert(game.state.data.choices.is_empty() and not game.state.data.secrets.has("photo"))
	# The dummy mixer uses wall time even when tests advance at a fixed frame rate.
	var deadline = Time.get_ticks_msec()+250
	while Time.get_ticks_msec() < deadline:
		OS.delay_msec(10)
		await process_frame
	print("ZERO SIGNAL smoke OK")
	quit()
