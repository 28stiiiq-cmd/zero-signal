extends RefCounted

const State = preload("res://systems/game_state.gd")
const VERSION = 1
const FILE = "user://story.json"
const BACKUP = FILE + ".bak"
const LEGACY = "user://zero_signal.json"
var recovered := false

func _parse(text: String):
	var parser := JSON.new()
	return parser.data if parser.parse(text) == OK else null

func _read(path: String):
	if not FileAccess.file_exists(path):
		return null
	var envelope = _parse(FileAccess.get_file_as_string(path))
	if not envelope is Dictionary or envelope.get("version") != VERSION:
		return null
	var body = envelope.get("payload")
	if not body is String or body.sha256_text() != envelope.get("sha256"):
		return null
	var decoded = _parse(body)
	return decoded if State.valid(decoded) else null

func restore():
	recovered = false
	var result = _read(FILE)
	if result == null:
		result = _read(BACKUP)
		recovered = result != null
	if result != null or FileAccess.file_exists(FILE) or FileAccess.file_exists(BACKUP):
		return result
	if FileAccess.file_exists(LEGACY):
		var old = _parse(FileAccess.get_file_as_string(LEGACY))
		if old is Dictionary and typeof(old.get("first_reply")) in [TYPE_FLOAT, TYPE_INT] and old.first_reply >= 0 and old.first_reply < 4 and old.first_reply == int(old.first_reply):
			var trait_id = State.TRAITS[int(old.first_reply)]
			var migrated = State.new().data
			migrated.choices.order = trait_id
			migrated.traits[trait_id] = 1
			migrated.progress.ep01 = "accepted"
			return migrated
	return null

func _replace(path: String, data: Dictionary) -> bool:
	var temp := path + ".tmp"
	var stream := FileAccess.open(temp, FileAccess.WRITE)
	if not stream:
		return false
	var body := JSON.stringify(data)
	stream.store_string(JSON.stringify({"version": VERSION, "payload": body, "sha256": body.sha256_text()}))
	stream.close()
	return _read(temp) != null and DirAccess.rename_absolute(temp, path) == OK

func checkpoint(data: Dictionary, reset := false) -> bool:
	if not State.valid(data):
		return false
	var previous = _read(FILE)
	if not reset and previous != null and not _replace(BACKUP, previous):
		return false
	if not _replace(FILE, data):
		return false
	if reset or _read(BACKUP) == null:
		return _replace(BACKUP, data)
	return true
