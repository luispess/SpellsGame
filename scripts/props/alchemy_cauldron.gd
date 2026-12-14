extends Area3D

func can_interact() -> bool:
	return true

func get_interaction_prompt() -> Dictionary:
	return {"label": "Caldeirão", "color": Color(0.84, 0.42, 0.98), "has_target": true}

func interact(_player: Node) -> void:
	GameState.alchemy_requested.emit()
