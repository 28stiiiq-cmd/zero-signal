extends SceneTree

func _initialize():
	run.call_deferred()

# Begin on the express descent, then hold forward to reach the collection gate.
func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.command("reset")
	game.command("skip")
	game.story.start("terminal",game.state.data)
	game.story.advance(1)
	game.story.advance()
	game.switch_room("corridor")
	game.story.start("lift",game.state.data)
	game.story.advance()
	game.story.advance(1)
	game.story.advance()
	assert(game.mode == "arrival" and game.state.data.choices.route == "express")
	for i in 288:
		if i == 115: Input.action_press("ui_up")
		if i == 269: Input.action_release("ui_up")
		await RenderingServer.frame_post_draw
		var file := OS.get_environment("ZERO_FRAMES").path_join("%03d.png"%i)
		var err = root.get_texture().get_image().save_png(file)
		assert(err == OK)
	assert(game.scenes.current.nearest().key == "pickup")
	game.command("menu")
	for i in 22:
		OS.delay_msec(12)
		await process_frame
	print("Movie OK")
	quit()
