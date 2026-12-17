class_name SaveManager
extends RefCounted

const SAVE_PATH := "user://training_progress.json"
const BACKUP_PATH := SAVE_PATH + ".bak"
const TEMPORARY_PATH := SAVE_PATH + ".tmp"

var last_error: String = ""


func load_progress() -> Dictionary:
	last_error = ""
	for path in [SAVE_PATH, BACKUP_PATH]:
		var checkpoint := _read_checkpoint(path)
		if not checkpoint.is_empty():
			return checkpoint
	if FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH):
		last_error = "Saved progress could not be loaded. Start a new training session."
	return {}


func _read_checkpoint(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	var error := parser.parse(file.get_as_text())
	file.close()
	if error == OK and _valid(parser.data):
		return parser.data
	return {}


func _valid(data: Variant) -> bool:
	if not data is Dictionary or data.get("version") != 1:
		return false
	if not data.get("completed_scenarios") is Array or not data.get("decision_history") is Array:
		return false
	if data.completed_scenarios.size() != data.decision_history.size():
		return false
	var seen := {}
	for id in data.completed_scenarios:
		if not id is String or id.is_empty() or seen.has(id):
			return false
		seen[id] = true
	for entry in data.decision_history:
		if not entry is Dictionary or not entry.get("scenario_title") is String or not entry.get("rating") is String:
			return false
		if not FeedbackSystem.is_valid_score(entry.get("score")):
			return false
	return true


func save_progress(data: Dictionary, replace_session: bool = false) -> bool:
	last_error = ""
	if OS.has_feature("web") and not OS.is_userfs_persistent():
		return _failed()
	var file := FileAccess.open(TEMPORARY_PATH, FileAccess.WRITE)
	if file == null:
		return _failed()
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		return _failed()
	var has_valid_primary := not _read_checkpoint(SAVE_PATH).is_empty()
	if replace_session:
		if not _retire_previous_backup(has_valid_primary):
			return _failed()
	elif has_valid_primary:
		var backup_temporary := BACKUP_PATH + ".tmp"
		if DirAccess.copy_absolute(SAVE_PATH, backup_temporary) != OK:
			return _failed()
		if DirAccess.rename_absolute(backup_temporary, BACKUP_PATH) != OK:
			return _failed()
	if DirAccess.rename_absolute(TEMPORARY_PATH, SAVE_PATH) != OK:
		return _failed()
	return true


func _retire_previous_backup(has_valid_primary: bool) -> bool:
	if not FileAccess.file_exists(BACKUP_PATH):
		return true
	# Keep a recoverable checkpoint in the primary slot until the replacement is installed.
	if not has_valid_primary:
		return DirAccess.rename_absolute(BACKUP_PATH, SAVE_PATH) == OK
	return DirAccess.remove_absolute(BACKUP_PATH) == OK


func _failed() -> bool:
	last_error = "Progress could not be saved. Keep this session open to finish, and check storage settings before reloading."
	push_warning(last_error)
	return false
