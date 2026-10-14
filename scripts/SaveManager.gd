class_name SaveManager
extends RefCounted

const SAVE_PATH := "user://training_progress.json"
var last_error: String = ""

func load_progress() -> Dictionary:
	last_error = ""
	for path in [SAVE_PATH, SAVE_PATH + ".bak"]:
		if not FileAccess.file_exists(path):
			continue
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			continue
		var parser := JSON.new()
		var parse_error := parser.parse(file.get_as_text())
		var parsed = parser.data if parse_error == OK else null
		file.close()
		if _valid(parsed):
			return parsed
	if FileAccess.file_exists(SAVE_PATH):
		last_error = "Saved progress could not be loaded. Start a new training session."
	return {}

func _valid(data: Variant) -> bool:
	if not data is Dictionary or data.get("version") != 1:
		return false
	if not data.get("completed_scenarios") is Array or not data.get("decision_history") is Array:
		return false
	if data.completed_scenarios.size() != data.decision_history.size():
		return false
	var seen: Array = []
	for id in data.completed_scenarios:
		if not id is String or seen.has(id):
			return false
		seen.append(id)
	for entry in data.decision_history:
		if not entry is Dictionary or not entry.get("scenario_title") is String or not entry.get("rating") is String:
			return false
		if typeof(entry.get("score")) not in [TYPE_INT, TYPE_FLOAT]:
			return false
	return true

func save_progress(data: Dictionary) -> bool:
	last_error = ""
	var temporary := SAVE_PATH + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return _failed()
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		return _failed()
	# Keep the previous valid save if writing or replacing the new one fails.
	if FileAccess.file_exists(SAVE_PATH) and _valid(JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))):
		if DirAccess.copy_absolute(SAVE_PATH, SAVE_PATH + ".bak") != OK:
			return _failed()
	if DirAccess.rename_absolute(temporary, SAVE_PATH) != OK:
		return _failed()
	return true

func _failed() -> bool:
	last_error = "Progress could not be saved. Check available storage and folder permissions."
	push_warning(last_error)
	return false
