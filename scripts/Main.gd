extends Control

var scenario_manager: ScenarioManager
var feedback_system: FeedbackSystem

var root_box: VBoxContainer
var title_label: Label
var content_label: RichTextLabel
var buttons_box: VBoxContainer
var footer_label: Label

var save_manager := SaveManager.new()
var saved_training: Dictionary = {}
var response_selected: bool = false

var is_title: bool = true

var session_score: int = 0
var session_max_score: int = 0
var completed_scenarios: Array[String] = []
var decision_history: Array[Dictionary] = []
var is_training_session: bool = false


func _ready() -> void:
	scenario_manager = ScenarioManager.new()
	add_child(scenario_manager)

	feedback_system = FeedbackSystem.new()
	add_child(feedback_system)

	saved_training = save_manager.load_progress()
	_build_layout()

	$CompleteTraining.move_to_front()
	$SelectScenario.move_to_front()
	$Exit.move_to_front()

	$CompleteTraining.text = "Start New Training"
	$CompleteTraining.pressed.connect(_start_training_session)
	$SelectScenario.pressed.connect(_start_practice_mode)
	$Exit.pressed.connect(_quit_game)

	_show_main_menu()


func _process(_delta: float) -> void:
	$backgroundimg.visible = is_title
	$backgroundimg2.visible = not is_title


func _build_layout() -> void:
	root_box = VBoxContainer.new()
	root_box.anchor_left = 0.08
	root_box.anchor_top = 0.14
	root_box.anchor_right = 0.92
	root_box.anchor_bottom = 0.93
	root_box.add_theme_constant_override("separation", 18)
	add_child(root_box)

	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 34)
	root_box.add_child(title_label)

	content_label = RichTextLabel.new()
	content_label.fit_content = true
	content_label.bbcode_enabled = true
	content_label.custom_minimum_size = Vector2(900, 260)
	content_label.add_theme_font_size_override("normal_font_size", 22)
	root_box.add_child(content_label)

	buttons_box = VBoxContainer.new()
	buttons_box.add_theme_constant_override("separation", 10)
	root_box.add_child(buttons_box)

	footer_label = Label.new()
	footer_label.text = "CMTS prototype: UI → Simulation Engine → Scenario Data → Results/Feedback"
	footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_label.add_theme_font_size_override("font_size", 16)
	root_box.add_child(footer_label)

	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _show_menu_buttons(should_show: bool) -> void:
	$CompleteTraining.visible = should_show
	$SelectScenario.visible = should_show
	$Exit.visible = should_show


func _clear_buttons() -> void:
	for child in buttons_box.get_children():
		child.queue_free()


func _add_button(button_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(900, 48)
	button.add_theme_font_size_override("font_size", 18)
	button.pressed.connect(callback)
	buttons_box.add_child(button)


func _show_main_menu() -> void:
	is_title = true
	_show_menu_buttons(true)
	_clear_buttons()

	title_label.text = ""
	content_label.text = ""
	footer_label.text = save_manager.last_error if not save_manager.last_error.is_empty() else " "
	if not saved_training.is_empty():
		_add_button("Resume Saved Training / View Results", Callable(self, "_resume_training"))


func _show_scenario_select() -> void:
	is_title = false
	_show_menu_buttons(false)
	_clear_buttons()

	title_label.text = "Select a Scenario"
	content_label.text = "Choose one classroom situation to practice."

	var scenarios := scenario_manager.get_scenarios()

	for i in range(scenarios.size()):
		var scenario: Dictionary = scenarios[i]

		_add_button(
			str(i + 1) + ". " + str(scenario.get("title", "Scenario")),
			Callable(self, "_start_scenario").bind(i)
		)

	_add_button(
		"Back to Main Menu",
		Callable(self, "_show_main_menu")
	)


func _start_scenario(index: int) -> void:
	scenario_manager.set_current_scenario(index)
	_show_current_scenario()


func _start_practice_mode() -> void:
	is_training_session = false
	session_score = 0
	session_max_score = 0
	completed_scenarios.clear()
	decision_history.clear()

	_show_scenario_select()


func _start_training_session() -> void:
	is_training_session = true
	_reset_training_session()
	_save_training()
	_start_next_scenario()


func _reset_training_session() -> void:
	session_score = 0
	session_max_score = _calculate_session_max_score()
	completed_scenarios.clear()
	decision_history.clear()


func _calculate_session_max_score() -> int:
	var total: int = 0

	for scenario in scenario_manager.get_scenarios():
		var best_score: int = 0

		for option in scenario.get("response_options", []):
			best_score = max(
				best_score,
				int(option.get("score", 0))
			)

		total += best_score

	return total


func _start_next_scenario() -> void:
	var scenarios := scenario_manager.get_scenarios()

	for index in range(scenarios.size()):
		var scenario: Dictionary = scenarios[index]
		var scenario_id := str(scenario.get("id", ""))

		if not completed_scenarios.has(scenario_id):
			_start_scenario(index)
			return

	_show_session_summary()


func _show_current_scenario() -> void:
	response_selected = false
	is_title = false
	_show_menu_buttons(false)
	_clear_buttons()

	var scenario := scenario_manager.get_current_scenario()

	title_label.text = str(
		scenario.get("title", "Scenario")
	)

	var progress_text := "Practice mode"

	if is_training_session:
		progress_text = (
			"[b]Training progress:[/b] %d / %d scenarios    "
			+ "[b]Session score:[/b] %d / %d"
		) % [
			completed_scenarios.size() + 1,
			scenario_manager.get_scenarios().size(),
			session_score,
			session_max_score
		]

	content_label.text = (
		"%s\n\n"
		+ "[b]Student Behavior:[/b] %s"
	) % [
		progress_text,
		scenario.get("behavior_prompt", "")
	]

	var options := scenario_manager.get_response_options()

	for option in options:
		_add_button(
			str(option.get("text", "Response option")),
			Callable(self, "_select_response").bind(option)
		)

	if is_training_session:
		_add_button("Pause / Return to Main Menu", Callable(self, "_show_main_menu"))

	if not is_training_session:
		_add_button(
			"Choose Different Scenario",
			Callable(self, "_show_scenario_select")
		)


func _select_response(option: Dictionary) -> void:
	if response_selected:
		return
	response_selected = true
	_clear_buttons()

	var scenario := scenario_manager.get_current_scenario()
	var result := feedback_system.build_feedback(option, scenario)
	var scenario_id := str(scenario.get("id", ""))

	if not completed_scenarios.has(scenario_id):
		completed_scenarios.append(scenario_id)
		session_score += int(result.get("score", 0))

		decision_history.append({
			"scenario_title": result.get(
				"scenario_title",
				"Scenario"
			),
			"rating": result.get(
				"rating",
				"Result"
			),
			"score": result.get(
				"score",
				0
			)
		})

	if is_training_session:
		_save_training()

	title_label.text = (
		"Feedback: "
		+ str(result.get("rating", "Result"))
	)

	var score_text := (
		"[b]Response score:[/b] %s / 3"
		% result.get("score", 0)
	)

	if is_training_session:
		score_text += (
			"\n[b]Session score:[/b] %d / %d"
			% [
				session_score,
				session_max_score
			]
		)

	content_label.text = (
		"[b]Scenario:[/b] %s\n\n"
		+ "%s\n\n"
		+ "[b]Feedback:[/b] %s"
	) % [
		result.get("scenario_title", ""),
		score_text,
		result.get("feedback", "")
	]

	if is_training_session:
		if completed_scenarios.size() < scenario_manager.get_scenarios().size():
			_add_button(
				"Continue to Next Scenario",
				Callable(self, "_start_next_scenario")
			)
		else:
			_add_button(
				"View Session Summary",
				Callable(self, "_show_session_summary")
			)
	else:
		_add_button(
			"Try Another Scenario",
			Callable(self, "_show_scenario_select")
		)

	_add_button(
		"Return to Main Menu",
		Callable(self, "_show_main_menu")
	)


func _show_session_summary() -> void:
	is_title = false
	_show_menu_buttons(false)
	_clear_buttons()

	title_label.text = "Training Session Summary"

	var percentage: int = 0

	if session_max_score > 0:
		percentage = roundi(
			float(session_score)
			/ float(session_max_score)
			* 100.0
		)

	var performance := "Continue practicing the core strategies."

	if percentage >= 85:
		performance = (
			"Strong application of "
			+ "classroom-management strategies."
		)
	elif percentage >= 60:
		performance = (
			"Developing application; review "
			+ "the feedback and try again."
		)

	var history_text := ""

	for entry in decision_history:
		history_text += (
			"• %s: %s (%s / 3)\n"
			% [
				entry.get(
					"scenario_title",
					"Scenario"
				),
				entry.get(
					"rating",
					"Result"
				),
				entry.get(
					"score",
					0
				)
			]
		)

	content_label.text = (
		"[b]Final Score:[/b] %d / %d (%d%%)\n\n"
		+ "[b]Performance:[/b] %s\n\n"
		+ "[b]Decision Review:[/b]\n%s"
	) % [
		session_score,
		session_max_score,
		percentage,
		performance,
		history_text
	]

	_add_button(
		"Restart Complete Training Session",
		Callable(self, "_start_training_session")
	)

	_add_button(
		"Return to Main Menu",
		Callable(self, "_show_main_menu")
	)


func _quit_game() -> void:
	get_tree().quit()


func _save_training() -> void:
	saved_training = {
		"version": 1,
		"saved_at": Time.get_datetime_string_from_system(true),
		"completed_scenarios": completed_scenarios.duplicate(),
		"decision_history": decision_history.duplicate(true)
	}
	if save_manager.save_progress(saved_training):
		footer_label.text = "Training progress saved on this device."
	else:
		footer_label.text = save_manager.last_error


func _resume_training() -> void:
	is_training_session = true
	completed_scenarios.clear()
	decision_history.clear()
	session_score = 0
	session_max_score = _calculate_session_max_score()
	# Restore only scenarios that still exist in the current scenario catalog.
	var ids: Array = saved_training.get("completed_scenarios", [])
	var history: Array = saved_training.get("decision_history", [])
	for i in range(ids.size()):
		for scenario in scenario_manager.get_scenarios():
			if str(scenario.get("id", "")) == ids[i]:
				completed_scenarios.append(ids[i])
				decision_history.append(history[i].duplicate(true))
				session_score += int(history[i].get("score", 0))
				break
	_start_next_scenario()
