extends SceneTree

const SCENE = preload("res://main.tscn")

func _initialize():
	run.call_deferred()

func run():
	var game = SCENE.instantiate()
	root.add_child(game)
	await physics_frame
	game.open_dialog()
	assert(not game.dialog.visible)
	var pad = game.hud.get_node("Movement")
	var right = pad.get_child(5)
	var up = pad.get_child(1)
	for arrow in [right, up]:
		arrow.button_down.emit()
		for frame in range(48):
			await physics_frame
		arrow.button_up.emit()
	await physics_frame
	assert(not game.interact.disabled)
	assert(game.touch_dirs.is_empty())
	var traits = ["pragmatism", "curiosity", "caution", "restraint"]
	for i in range(traits.size()):
		game.interact.pressed.emit()
		await process_frame
		await process_frame
		assert(game.dialog.visible and not game.hud.visible)
		assert(root.get_visible_rect().encloses(game.dialog.get_global_rect()))
		var content = game.dialog.get_child(0)
		var replies = content.find_children("*", "Button", false, false)
		assert(replies.size() == 5)
		replies[i].pressed.emit()
		var saved = JSON.parse_string(FileAccess.get_file_as_string(game.SAVE))
		assert(saved.first_reply == i and saved.trait == traits[i])
		content.get_child(-1).pressed.emit()
		assert(not game.dialog.visible and game.status.text == game.COMPLETE)
	game.queue_free()
	await process_frame
	var resumed = SCENE.instantiate()
	root.add_child(resumed)
	assert(resumed.flags.trait == traits.back() and resumed.status.text == resumed.COMPLETE)
	print("ZERO SIGNAL smoke OK")
	quit()
