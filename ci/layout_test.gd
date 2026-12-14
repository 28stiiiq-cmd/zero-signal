extends SceneTree

const SCENE = preload("res://main.tscn")
var game
var checked := 0

func _initialize():
	run.call_deferred()

func check_buttons():
	var bounds = game.view.safe.get_global_rect()
	for b in game.view.buttons.values():
		if not b.visible: continue
		assert(bounds.encloses(b.get_global_rect()), b.role)
		if b.role in ["pause","cancel"]: continue
		var margin = 96 if b.role == "pick" else 60 if b.role.begins_with("cfg_") else 82
		assert(b.face.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,b.pixels).x+margin < b.size.x,b.text)

func run():
	game = SCENE.instantiate()
	root.add_child(game)
	game.load_run(true)
	game.command("skip")
	await process_frame
	var view = game.view
	var cfg = game.settings
	game.settings.values.size = 24
	for language in ["ru","en"]:
		cfg.values.lang = language
		view.menu(true,"")
		check_buttons()
		view.credits()
		check_buttons()
		view.confirm()
		check_buttons()
		view.pause_screen()
		check_buttons()
		view.settings(false)
		check_buttons()
		for id in game.story.lines:
			var data = game.state.data.duplicate(true)
			if id == "route":
				data.secrets.photo = true
				data.choices.order = "curiosity"
			game.story.start(id,data)
			await process_frame
			await process_frame
			var subtitle = view.safe.find_child("Subtitle",true,false)
			assert(subtitle.text == cfg.local(game.story.lines[id].text))
			assert(view.safe.get_global_rect().encloses(subtitle.get_global_rect()),id)
			var next = view.buttons.get("advance",view.buttons.get("pick0"))
			assert(subtitle.global_position.y+subtitle.get_minimum_size().y < next.global_position.y, id)
			check_buttons()
			checked += 1
	print(checked," subtitle layouts at maximum text size")
	print("ZERO SIGNAL layout OK")
	quit()
