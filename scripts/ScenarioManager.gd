class_name ScenarioManager
extends Node

const SCENARIO_PATH := "res://data/scenarios.json"

var scenarios: Array = []
var current_index: int = 0
var load_error: String = ""

func _ready() -> void:
	load_scenarios()

func load_scenarios() -> void:
	scenarios = []
	current_index = 0
	load_error = ""
	var file := FileAccess.open(SCENARIO_PATH, FileAccess.READ)
	if file == null:
		_report_load_failure("Could not read %s (%s)." % [SCENARIO_PATH, FileAccess.get_open_error()])
		return

	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	file.close()
	if parse_error != OK or not parser.data is Dictionary:
		_report_load_failure("Expected a JSON object in %s." % SCENARIO_PATH)
		return

	var catalog: Variant = parser.data.get("scenarios")
	if not catalog is Array or catalog.is_empty():
		_report_load_failure("The scenario catalog is empty or missing.")
		return

	var seen_ids := {}
	for scenario in catalog:
		if not _valid_scenario(scenario) or seen_ids.has(scenario.id):
			_report_load_failure("Each scenario needs a unique ID and three valid responses.")
			return
		seen_ids[scenario.id] = true
	scenarios = catalog

func _valid_scenario(scenario: Variant) -> bool:
	if not scenario is Dictionary:
		return false
	for key in ["id", "title", "behavior_prompt"]:
		if not _has_text(scenario, key):
			return false
	var options: Variant = scenario.get("response_options")
	if not options is Array or options.size() != 3:
		return false
	for option in options:
		if not option is Dictionary or not _has_text(option, "text") or not _has_text(option, "feedback"):
			return false
		if not FeedbackSystem.is_valid_score(option.get("score")):
			return false
	return true

func _has_text(entry: Dictionary, key: String) -> bool:
	var value: Variant = entry.get(key)
	return value is String and not value.strip_edges().is_empty()

func _report_load_failure(detail: String) -> void:
	load_error = "Training scenarios could not be loaded. Reopen the simulator and contact support if this continues."
	push_warning(detail)

func get_scenarios() -> Array:
	return scenarios

func get_current_scenario() -> Dictionary:
	if scenarios.is_empty():
		return {}
	return scenarios[current_index]

func set_current_scenario(index: int) -> void:
	if index >= 0 and index < scenarios.size():
		current_index = index

func get_response_options() -> Array:
	return get_current_scenario().get("response_options", [])
