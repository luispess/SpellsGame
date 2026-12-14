extends Area3D

func can_interact() -> bool:
	return true

func get_interaction_prompt() -> Dictionary:
	return {"label": "Entrar na Casa", "color": Color(1.0, 0.80, 0.38), "has_target": true}

func interact(_player: Node) -> void:
	GameState.cottage_rest_requested.emit()
