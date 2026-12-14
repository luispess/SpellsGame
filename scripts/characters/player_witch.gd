extends CharacterBody3D

@export var move_speed: float = 5.4
@export var acceleration: float = 14.0

@onready var visual_root: Node3D = $VisualRoot
@onready var interact_area: Area3D = $InteractArea
@onready var staff_particles: GPUParticles3D = $StaffBurst

var joystick_input: Vector2 = Vector2.ZERO
var nearby_interactables: Array[Node] = []
var closest_interactable: Node = null

var _body_pivot: Node3D
var _hat_node: Node3D
var _staff_pivot: Node3D
var _cast_timer: float = 0.0
var _walk_time: float = 0.0

signal interactable_changed(interactable: Node)

func _ready() -> void:
	add_to_group("player")
	_build_visual()
	interact_area.area_entered.connect(_on_area_entered)
	interact_area.area_exited.connect(_on_area_exited)
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)

func _build_visual() -> void:
	_body_pivot = Node3D.new()
	visual_root.add_child(_body_pivot)

	var mat_robe := MaterialLib.toon("witch_robe", Color(0.42, 0.24, 0.68), Color(0.20, 0.10, 0.36))
	var mat_robe_trim := MaterialLib.toon("witch_trim", Color(0.95, 0.78, 0.28), Color(0.55, 0.38, 0.10), Color(0.95, 0.75, 0.2), 0.25)
	var mat_skin := MaterialLib.toon("witch_skin", Color(0.97, 0.80, 0.68), Color(0.66, 0.45, 0.42))
	var mat_hair := MaterialLib.toon("witch_hair", Color(0.36, 0.20, 0.12), Color(0.18, 0.09, 0.06))
	var mat_leather := MaterialLib.toon("witch_leather", Color(0.45, 0.25, 0.14), Color(0.22, 0.11, 0.06))
	var mat_wood := MaterialLib.toon("witch_staff_wood", Color(0.46, 0.28, 0.15), Color(0.22, 0.12, 0.06))
	var mat_crystal := MaterialLib.crystal("witch_staff_crystal", Color(0.72, 0.28, 0.96), Color(0.92, 0.56, 1.0), 0.5, 2.2)

	# Botas marrons
	MeshFactory.add_capsule(_body_pivot, 0.09, 0.26, Vector3(-0.13, 0.14, 0.02), mat_leather)
	MeshFactory.add_capsule(_body_pivot, 0.09, 0.26, Vector3(0.13, 0.14, 0.02), mat_leather)

	# Saia / Vestido roxo em camadas
	MeshFactory.add_cylinder(_body_pivot, 0.20, 0.38, 0.52, Vector3(0, 0.46, 0), mat_robe, 14)
	MeshFactory.add_cylinder(_body_pivot, 0.37, 0.39, 0.06, Vector3(0, 0.22, 0), mat_robe_trim, 14)
	# Estrelas douradas na barra do vestido
	for i in 5:
		var ang := float(i) * TAU / 5.0
		MeshFactory.add_box(_body_pivot, Vector3(0.05, 0.05, 0.02), Vector3(sin(ang) * 0.33, 0.32, cos(ang) * 0.33), mat_robe_trim, Vector3(0, rad_to_deg(ang), 45))

	# Tronco e Cinto
	MeshFactory.add_cylinder(_body_pivot, 0.18, 0.22, 0.36, Vector3(0, 0.86, 0), mat_robe, 12)
	MeshFactory.add_cylinder(_body_pivot, 0.225, 0.225, 0.07, Vector3(0, 0.72, 0), mat_leather, 12)
	MeshFactory.add_box(_body_pivot, Vector3(0.09, 0.08, 0.04), Vector3(0, 0.72, 0.22), mat_robe_trim)

	# Bolsa tiracolo marrom
	MeshFactory.add_box(_body_pivot, Vector3(0.18, 0.20, 0.10), Vector3(-0.24, 0.62, 0.04), mat_leather, Vector3(0, 0, -10))

	# Braços
	MeshFactory.add_capsule(_body_pivot, 0.065, 0.32, Vector3(-0.24, 0.84, 0.08), mat_robe, Vector3(25, 0, 18))
	MeshFactory.add_capsule(_body_pivot, 0.065, 0.32, Vector3(0.24, 0.84, 0.10), mat_robe, Vector3(32, 0, -18))
	MeshFactory.add_sphere(_body_pivot, 0.065, 0.13, Vector3(-0.28, 0.72, 0.18), mat_skin)
	MeshFactory.add_sphere(_body_pivot, 0.065, 0.13, Vector3(0.28, 0.72, 0.22), mat_skin)

	# Cabeça, cabelo castanho e olhos
	MeshFactory.add_sphere(_body_pivot, 0.22, 0.44, Vector3(0, 1.24, 0), mat_skin)
	MeshFactory.add_sphere(_body_pivot, 0.24, 0.44, Vector3(0, 1.26, -0.05), mat_hair, Vector3(1.05, 1.0, 1.08))
	MeshFactory.add_capsule(_body_pivot, 0.10, 0.34, Vector3(-0.19, 1.12, -0.04), mat_hair, Vector3(0, 0, 10))
	MeshFactory.add_capsule(_body_pivot, 0.10, 0.34, Vector3(0.19, 1.12, -0.04), mat_hair, Vector3(0, 0, -10))
	var mat_eye := MaterialLib.toon("witch_eye", Color(0.16, 0.10, 0.08), Color(0.1, 0.05, 0.04))
	MeshFactory.add_sphere(_body_pivot, 0.032, 0.07, Vector3(-0.08, 1.24, 0.20), mat_eye)
	MeshFactory.add_sphere(_body_pivot, 0.032, 0.07, Vector3(0.08, 1.24, 0.20), mat_eye)

	# Chapéu pontudo roxo com fivela dourada
	_hat_node = Node3D.new()
	_hat_node.position = Vector3(0, 1.40, 0)
	_body_pivot.add_child(_hat_node)
	MeshFactory.add_cylinder(_hat_node, 0.44, 0.48, 0.04, Vector3(0, 0, 0), mat_robe, 18)
	MeshFactory.add_cylinder(_hat_node, 0.21, 0.25, 0.10, Vector3(0, 0.05, 0), mat_leather, 14)
	MeshFactory.add_box(_hat_node, Vector3(0.10, 0.09, 0.04), Vector3(0, 0.06, 0.24), mat_robe_trim)
	MeshFactory.add_cylinder(_hat_node, 0.12, 0.23, 0.32, Vector3(0, 0.23, -0.02), mat_robe, 14, Vector3(-8, 0, 0))
	MeshFactory.add_cylinder(_hat_node, 0.02, 0.12, 0.28, Vector3(0, 0.48, -0.08), mat_robe, 12, Vector3(-22, 0, 0))

	# Cajado com cristal ametista brilhante
	_staff_pivot = Node3D.new()
	_staff_pivot.position = Vector3(0.32, 0.72, 0.22)
	_body_pivot.add_child(_staff_pivot)
	MeshFactory.add_cylinder(_staff_pivot, 0.032, 0.028, 1.45, Vector3(0, 0.05, 0), mat_wood, 10)
	MeshFactory.add_torus(_staff_pivot, 0.055, 0.085, Vector3(0, 0.78, 0), mat_robe_trim, Vector3(90, 0, 0))
	MeshFactory.add_cylinder(_staff_pivot, 0.01, 0.085, 0.16, Vector3(0, 0.90, 0), mat_crystal, 6)
	MeshFactory.add_cylinder(_staff_pivot, 0.085, 0.01, 0.12, Vector3(0, 0.77, 0), mat_crystal, 6)

	var staff_light := OmniLight3D.new()
	staff_light.position = Vector3(0, 0.85, 0)
	staff_light.light_color = Color(0.84, 0.48, 1.0)
	staff_light.light_energy = 1.15
	staff_light.omni_range = 3.2
	_staff_pivot.add_child(staff_light)

func _physics_process(delta: float) -> void:
	var kb := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_2d := joystick_input if joystick_input.length() > 0.08 else kb
	if move_2d.length() > 1.0:
		move_2d = move_2d.normalized()

	var target_vel := Vector3(move_2d.x, 0.0, move_2d.y) * move_speed
	velocity.x = lerpf(velocity.x, target_vel.x, 1.0 - exp(-acceleration * delta))
	velocity.z = lerpf(velocity.z, target_vel.z, 1.0 - exp(-acceleration * delta))

	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.1

	move_and_slide()

	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	if horiz_speed > 0.15:
		var target_angle := atan2(velocity.x, velocity.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_angle, 12.0 * delta)
		_walk_time += delta * (4.0 + horiz_speed * 1.4)
		_body_pivot.position.y = abs(sin(_walk_time)) * 0.06
		_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.10, 10.0 * delta)
		_hat_node.rotation.x = sin(_walk_time * 2.0) * 0.06 - 0.05
		staff_particles.emitting = true
	else:
		_walk_time += delta * 2.2
		_body_pivot.position.y = sin(_walk_time) * 0.025
		_body_pivot.rotation.x = lerpf(_body_pivot.rotation.x, 0.0, 8.0 * delta)
		_hat_node.rotation.x = sin(_walk_time) * 0.025
		staff_particles.emitting = _cast_timer > 0.0

	if _cast_timer > 0.0:
		_cast_timer -= delta
		_staff_pivot.rotation.x = lerpf(_staff_pivot.rotation.x, 0.65, 16.0 * delta)
	else:
		_staff_pivot.rotation.x = lerpf(_staff_pivot.rotation.x, 0.08, 8.0 * delta)

	# Atualiza posição do emissor do cajado
	staff_particles.global_position = _staff_pivot.global_position + Vector3(0, 0.85, 0)
	_update_closest_interactable()

	if Input.is_action_just_pressed("interact"):
		trigger_context_action()

func play_cast_animation() -> void:
	_cast_timer = 0.45
	staff_particles.restart()
	staff_particles.emitting = true

func trigger_context_action() -> void:
	if is_instance_valid(closest_interactable) and closest_interactable.has_method("interact"):
		play_cast_animation()
		closest_interactable.interact(self)
	else:
		play_cast_animation()
		GameState.toast_requested.emit("Centelha mágica do cajado!", Color(0.84, 0.56, 1.0))

func get_context_prompt() -> Dictionary:
	if is_instance_valid(closest_interactable) and closest_interactable.has_method("get_interaction_prompt"):
		return closest_interactable.get_interaction_prompt()
	return {"label": "Magia", "color": Color(0.68, 0.40, 0.96), "has_target": false}

func _update_closest_interactable() -> void:
	var best: Node = null
	var best_dist := INF
	for item in nearby_interactables:
		if not is_instance_valid(item):
			continue
		if item.has_method("can_interact") and not item.can_interact():
			continue
		var d := global_position.distance_squared_to(item.global_position)
		if d < best_dist:
			best_dist = d
			best = item
	if best != closest_interactable:
		closest_interactable = best
		interactable_changed.emit(closest_interactable)

func _register_node(n: Node) -> void:
	if n == self:
		return
	var target: Node = n
	if not target.has_method("interact") and target.get_parent() and target.get_parent().has_method("interact"):
		target = target.get_parent()
	if target.has_method("interact") and not nearby_interactables.has(target):
		nearby_interactables.append(target)

func _unregister_node(n: Node) -> void:
	var target: Node = n
	if not target.has_method("interact") and target.get_parent() and target.get_parent().has_method("interact"):
		target = target.get_parent()
	nearby_interactables.erase(target)

func _on_area_entered(area: Area3D) -> void:
	_register_node(area)

func _on_area_exited(area: Area3D) -> void:
	_unregister_node(area)

func _on_body_entered(body: Node3D) -> void:
	_register_node(body)

func _on_body_exited(body: Node3D) -> void:
	_unregister_node(body)
