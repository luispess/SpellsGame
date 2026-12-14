extends StaticBody3D

@onready var visual_root: Node3D = $VisualRoot

var _player: Node3D
var _t: float = 0.0

func _ready() -> void:
	_build_visual()
	call_deferred("_find_player")

func _find_player() -> void:
	var list := get_tree().get_nodes_in_group("player")
	if list.size() > 0:
		_player = list[0]

func _build_visual() -> void:
	var mat_robe := MaterialLib.toon("wizard_robe", Color(0.38, 0.33, 0.28), Color(0.18, 0.15, 0.14))
	var mat_cloak := MaterialLib.toon("wizard_cloak", Color(0.46, 0.36, 0.24), Color(0.22, 0.17, 0.12))
	var mat_beard := MaterialLib.toon("wizard_beard", Color(0.93, 0.92, 0.90), Color(0.58, 0.56, 0.65))
	var mat_skin := MaterialLib.toon("wizard_skin", Color(0.92, 0.74, 0.62), Color(0.60, 0.42, 0.36))
	var mat_wood := MaterialLib.toon("wizard_staff", Color(0.40, 0.24, 0.12), Color(0.20, 0.10, 0.05))

	# Corpo, túnica e manto
	MeshFactory.add_cylinder(visual_root, 0.24, 0.38, 0.96, Vector3(0, 0.48, 0), mat_robe, 12)
	MeshFactory.add_cylinder(visual_root, 0.26, 0.32, 0.42, Vector3(0, 0.85, 0), mat_cloak, 12)
	MeshFactory.add_sphere(visual_root, 0.19, 0.38, Vector3(0, 1.24, 0), mat_skin)

	# Barba branca longa e bigode
	MeshFactory.add_cylinder(visual_root, 0.14, 0.03, 0.46, Vector3(0, 1.02, 0.14), mat_beard, 10, Vector3(-12, 0, 0))
	MeshFactory.add_box(visual_root, Vector3(0.22, 0.07, 0.08), Vector3(0, 1.18, 0.18), mat_beard)

	# Chapéu pontudo cinza-marrom
	MeshFactory.add_cylinder(visual_root, 0.40, 0.42, 0.04, Vector3(0, 1.38, 0), mat_robe, 14)
	MeshFactory.add_cylinder(visual_root, 0.04, 0.22, 0.52, Vector3(0, 1.64, -0.02), mat_robe, 12, Vector3(-10, 0, 0))

	# Cajado rústico
	MeshFactory.add_cylinder(visual_root, 0.03, 0.03, 1.55, Vector3(0.32, 0.78, 0.18), mat_wood, 8)
	MeshFactory.add_sphere(visual_root, 0.06, 0.12, Vector3(0.32, 1.55, 0.18), mat_beard)

func _process(delta: float) -> void:
	_t += delta * 1.8
	visual_root.position.y = sin(_t) * 0.02
	if is_instance_valid(_player) and global_position.distance_to(_player.global_position) < 4.5:
		var d := _player.global_position - global_position
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, atan2(d.x, d.z), 4.0 * delta)

func can_interact() -> bool:
	return true

func get_interaction_prompt() -> Dictionary:
	return {"label": "Conversar", "color": Color(0.95, 0.76, 0.34), "has_target": true}

func interact(_player_node: Node) -> void:
	var lines: Array[String] = []
	if not GameState.wizard_gifted_starter:
		lines = [
			"Olá, jovem bruxinha! A clareira está transbordando magia hoje.",
			"Regue suas plantinhas com o Cajado Mágico para que floresçam muito mais rápido!",
			"Quando colher Raiz Lunar, Flor Estelar e Erva de Mana, leve tudo ao caldeirão da tenda de alquimia.",
			"Tome estas sementes extras para começar seus canteiros com fartura!"
		]
		GameState.dialogue_requested.emit("Mago Ancião", lines, _give_starter_seeds)
	else:
		lines = [
			"Dica de alquimia: o Tônico Estelar da Bruxa combina todas as três ervas mágicas da clareira.",
			"Se quiser que o jardim amadureça num instante, entre na sua cabana para descansar com um chá quente!"
		]
		GameState.dialogue_requested.emit("Mago Ancião", lines, Callable())

func _give_starter_seeds() -> void:
	if GameState.wizard_gifted_starter:
		return
	GameState.wizard_gifted_starter = true
	GameState.add_seed("lunar_root", 3)
	GameState.add_seed("star_flower", 2)
	GameState.add_seed("mana_herb", 2)
	GameState.toast_requested.emit("Recebeu sementes iniciais do Mago Ancião!", Color(0.95, 0.80, 0.35))
