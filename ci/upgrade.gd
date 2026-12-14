extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var v = ProjectSettings.get_setting("application/config/version","")
	if OS.get_cmdline_user_args()[0] == "create":
		game.command("reset")
		game.command("skip")
		game.scenes.current.player.position = Vector3(-3.47,0,1.05)
		game.use()
		game.story.advance()
		game.scenes.current.player.position = Vector3(2.5,0,-1.3)
		game.use()
		game.story.advance(1)
		game.story.advance()
		game.scenes.current.player.position = Vector3(3.43,0,1.46)
		game.use()
		game.story.advance()
		game.scenes.current.player.position = Vector3(0,0,-2.56)
		game.use()
		game.story.advance()
		assert(game.story.options.size()==4)
		game.story.advance(2)
		game.story.advance()
		assert(game.state.data.choices.route=="service")
		assert(game.mode in ["summary","arrival"])
		game.command("menu")
		assert(game.saved)
	else:
		assert(game.view.buttons.has("continue"))
		game.command("continue")
		assert(game.state.data.room=="street" and game.state.data.secrets.photo)
		assert(game.state.data.choices.order=="curiosity")
		assert(game.state.data.choices.route=="service")
		if game.mode == "arrival": game.command("skip")
		assert(game.mode=="play" and game.scenes.current.player.position.x>3.)
		assert(game.saved)
		game.command("menu")
	for i in 20:
		OS.delay_msec(12)
		await process_frame
	print("upgrade ",v," ",OS.get_cmdline_user_args()[0]," OK")
	quit()
