extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.command("reset")
	game.command("skip")
	var player = game.scenes.current.player
	player.position = Vector3(2.42,0,-1.23)
	for i in 216:
		match i:
			0: game.use()
			60:
				game.story.advance(1)
				game.story.advance()
				player.position = Vector3(-3.5,0,1.05)
				game.use()
			144:
				game.story.advance()
				player.position = Vector3(3.43,0,1.46)
				game.use()
				game.story.advance()
				game.scenes.current.player.position = Vector3(0,0,-2.62)
				game.use()
				assert(game.story.id == "voice")
		await RenderingServer.frame_post_draw
		var file := OS.get_environment("ZERO_FRAMES").path_join("%03d.png"%i)
		var err = root.get_texture().get_image().save_png(file)
		assert(err == OK)
	print("Movie OK")
	quit()
