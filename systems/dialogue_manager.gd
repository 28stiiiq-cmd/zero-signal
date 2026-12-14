extends RefCounted

signal changed
signal finished(action: String)
signal decision
const Choices = preload("res://systems/choice_manager.gd")
var choices := Choices.new()
var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dialogues/ep01.json"))
var id := ""
var options := []
var data: Dictionary
var seconds := 0.0
var line: Dictionary

func start(key: String, state: Dictionary):
	data = state
	id = key
	line = lines[key]
	for branch in line.get("branches", []):
		if choices.matches(data, branch.when):
			start(branch.next, state)
			return
	options = []
	for option in line.get("options", []):
		if choices.matches(data, option.get("when", {})):
			options.append(option)
	seconds = line.get("time", 0.0)
	changed.emit()

func advance(index := 0):
	if id.is_empty():
		return
	var next_id = line.get("next", "")
	if not options.is_empty():
		if index < 0 or index >= options.size():
			return
		var option = options[index]
		if line.has("choice"):
			choices.apply(data, line.choice, option)
			decision.emit()
		next_id = option.next
	if next_id == "":
		id = ""
		finished.emit(line.get("action", ""))
	else:
		start(next_id, data)

func tick(delta: float):
	if id.is_empty() or seconds <= 0.0:
		return
	seconds -= delta
	if seconds <= 0.0:
		advance(int(line.get("default", 0)))
