extends SceneTree
var game
func _initialize():
	run.call_deferred()

func shot(key):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	for b in game.view.buttons.values():
		assert(root.get_visible_rect().encloses(b.get_global_rect()))
		if b.role in ["pause","cancel"]: continue
		var margin = 96 if b.role == "pick" else 60 if b.role.begins_with("cfg_") else 82
		assert(b.face.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,b.pixels).x+margin < b.size.x,b.text)
	var err = root.get_texture().get_image().save_png(OS.get_environment("ZERO_SHOTS").path_join(key+".png"))
	assert(err == OK)

func run():
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await shot("home")
	game.command("settings")
	await shot("settings")
	game.command("back")
	game.command("credits")
	await shot("credits")
	game.command("back")
	game.command("reset")
	await shot("city")
	game.intro.step(8.2)
	await shot("radio")
	game.command("skip")
	await shot("room")
	var stage = game.scenes.current
	stage.set_effects(.6)
	await shot("low")
	stage.set_effects(1.0)
	await shot("high")
	stage.set_effects(game.settings.values.quality)
	game.command("pause")
	await shot("paused")
	game.command("resume")
	game.scenes.current.player.position = Vector3(2.42,0,-1.23)
	await shot("near")
	game.use()
	await shot("order")
	game.story.advance(1)
	await shot("details")
	game.story.advance()
	game.settings.values.size = 24
	for pair in [["photo",-3.5,1.1],["mirror",-3.47,2.4],["window",0,-2.99],["door",4.1,1.45]]:
		game.scenes.current.player.position = Vector3(pair[1],0,pair[2])
		game.use()
		await shot(pair[0])
		game.story.advance()
	await shot("hall")
	game.scenes.current.player.position = Vector3(0,0,-2.62)
	game.use()
	await shot("signal")
	game.story.advance()
	await shot("route")
	game.story.advance(2)
	game.story.advance()
	await shot("descent")
	game.command("skip")
	var street = game.scenes.current
	await shot("alley")
	street.player.position = Vector3(0,.01,5.86)
	await shot("street")
	street.player.position = Vector3(0,.01,1.4)
	await shot("crossing")
	street.player.yaw = 1.57
	await shot("shops")
	street.player.yaw = 0.
	street.player.position = Vector3(0,.01,-10)
	await shot("gate")
	street.player.position = Vector3(0,.01,-16.11)
	await shot("booth")
	game.use()
	await shot("voice_gate")
	game.story.advance()
	game.story.advance()
	await shot("summary")
	game.command("menu")
	await shot("continued")
	game.command("new")
	await shot("confirm")
	game.command("back")
	game.settings.values.lang = "en"
	game.command("continue")
	game.use()
	await shot("english")
	game.command("menu")
	for i in 22:
		OS.delay_msec(12)
		await process_frame
	print("Visual walkthrough OK")
	quit()
