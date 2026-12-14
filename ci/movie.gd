extends SceneTree

# Fixed-step cuts through the real playable scenes, for the phone preview.
func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.command("reset")
	var player = game.scenes.current.player
	for i in 288:
		match i:
			64:
				game.command("skip")
			118:
				Input.action_press("ui_up")
				Input.action_press("ui_right")
			144:
				Input.action_release("ui_up")
				Input.action_release("ui_right")
			151:
				assert(game.scenes.current.nearest().key == "terminal")
				game.use()
			211:
				game.story.advance(1)
				game.story.advance()
				player.position = Vector3(3.43,0,1.46)
				game.use()
				game.story.advance()
				assert(game.state.data.room == "corridor")
				player = game.scenes.current.player
			256: Input.action_press("ui_up")
			275: Input.action_release("ui_up")
		if i >= 64 and i < 118:
			player.yaw = lerpf(.26,0.,smoothstep(64.,118.,i))
			player.aim()
		await RenderingServer.frame_post_draw
		var file := OS.get_environment("ZERO_FRAMES").path_join("%03d.png"%i)
		var err = root.get_texture().get_image().save_png(file)
		assert(err == OK)
	print("Movie OK")
	quit()
