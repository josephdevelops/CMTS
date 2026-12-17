class_name FeedbackSystem
extends Node

const MAX_RESPONSE_SCORE := 3


static func is_valid_score(score: Variant) -> bool:
	return (typeof(score) in [TYPE_INT, TYPE_FLOAT]
		and score >= 0 and score <= MAX_RESPONSE_SCORE and score == int(score))


func build_feedback(selected_option: Dictionary, scenario: Dictionary) -> Dictionary:
	var score: int = int(selected_option.get("score", 0))
	var rating := "Needs Reflection"

	if score == MAX_RESPONSE_SCORE:
		rating = "Effective Response"
	elif score == 2:
		rating = "Developing Response"
	elif score == 1:
		rating = "Partially Effective"

	return {
		"scenario_title": str(scenario.get("title", "Scenario")),
		"rating": rating,
		"score": score,
		"feedback": str(selected_option.get("feedback", "No feedback available.")),
		"learning_goal": str(scenario.get("learning_goal", ""))
	}
