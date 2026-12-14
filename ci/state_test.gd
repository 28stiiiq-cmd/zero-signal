extends SceneTree
const State = preload("res://systems/game_state.gd")
const Save = preload("res://systems/save_manager.gd")
const Dialogue = preload("res://systems/dialogue_manager.gd")
const Settings = preload("res://systems/settings_manager.gd")

func _initialize():
	var save = Save.new()
	var story = Dialogue.new()
	var config = Settings.new()
	assert(save.restore() == null)
	var old = FileAccess.open(Save.LEGACY, FileAccess.WRITE)
	old.store_string('{"first_reply":2,"trait":"caution"}')
	old.close()
	assert(save.restore().choices.order == "caution")
	var outcomes := {}
	for i in range(4):
		for photo in [true,false]:
			for route in range(4):
				var data = State.new().data
				if photo: data.secrets.photo = true
				story.start("terminal",data)
				story.advance(i)
				assert(story.id == State.TRAITS[i] and data.traits[story.id] == 1)
				story.start("lift",data)
				story.advance()
				assert(story.id == "route")
				assert(story.options.size() == 2 + int(photo) + int(i == 1))
				if route >= story.options.size(): continue
				story.advance(route)
				assert(story.line.action == "end")
				outcomes[story.id] = true
				assert(save.checkpoint(data))
				assert(save.restore().choices == data.choices)
	assert(outcomes.size() == 6)
	var fresh = State.new().data
	story.start("terminal",fresh)
	story.tick(18.5)
	assert(fresh.choices.order == "restraint")
	assert(save.checkpoint(fresh,true))
	var broken = FileAccess.open(Save.FILE,FileAccess.WRITE)
	broken.store_string('{"version":1,"payload":"{}","sha256":"wrong"}')
	broken.close()
	assert(save.restore().choices.order == "restraint" and save.recovered)
	assert(save.checkpoint(State.new().data,true))
	assert(save.restore().choices.is_empty())
	for path in [Save.FILE,Save.BACKUP]:
		var broken_copy = FileAccess.open(path,FileAccess.WRITE)
		broken_copy.store_string("incomplete")
		broken_copy.close()
	assert(save.restore() == null)
	assert(save.checkpoint(State.new().data,true))
	for line in story.lines.values():
		assert(line.text.size() == 2 and config.strings.has(line.speaker))
		for opt in line.get("options",[]):
			assert(opt.text.size() == 2 and story.lines.has(opt.next))
	for key in config.OPTIONS:
		assert(config.cycle(key))
	assert(Settings.new().values == config.values)
	print("ZERO SIGNAL state OK")
	quit()
