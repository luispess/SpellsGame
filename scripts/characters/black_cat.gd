extends CharacterBody3D

@export var follow_distance: float = 1.45
@export var move_speed: float = 4.9

@onready var visual_root: Node3D = $VisualRoot
@onready var happy_particles: GPUParticles3D = $HappyParticles

var _player: Node3D
var _body_pivot: Node3D
var _tail_pivot: Node3D
var _sit_blend: float = 0.0
var _hop_timer: float = 0.0
var _walk_t: float = 0.0

func _ready() -> void:
	_build_visual()
	GameState.crop_harvested.connect(_on_happy_event_crop)
	GameState.cauldron_used.connect(_on_happy_event)
	call_deferred("_find_player")

func _find_player() -> void:
	var list := get_tree().get_nodes_in_group("player")
	if list.size() > 0:
		_player = list[0]

func _build_visual() -> void:
	_body_pivot = Node3D.new()
	visual_root.add_child(_body_pivot)

	var mat_fur := MaterialLib.toon("cat_fur", Color(0.08, 0.08, 0.11), Color(0.03, 0.03, 0.05), Color.BLACK, 0.0, 0.0, 0.75, 0.55)
	var mat_eye := MaterialLib.glow_unshaded("cat_eyes", Color(1.0, 0.88, 0.22), 1.35)
	var mat_collar := MaterialLib.toon("cat_collar", Color(0.55, 0.24, 0.78), Color(0.28, 0.10, 0.42))
	var mat_bell := MaterialLib.toon("cat_bell", Color(1.0, 0.82, 0.22), Color(0.6, 0.4, 0.1), Color(1.0, 0.8, 0.2), 0.3)

	# Corpo e patas
	MeshFactory.add_capsule(_body_pivot, 0.14, 0.40, Vector3(0, 0.24, 0), mat_fur, Vector3(90, 0, 0))
	MeshFactory.add_capsule(_body_pivot, 0.045, 0.20, Vector3(-0.08, 0.10, 0.12), mat_fur)
	MeshFactory.add_capsule(_body_pivot, 0.045, 0.20, Vector3(0.08, 0.10, 0.12), mat_fur)
	MeshFactory.add_capsule(_body_pivot, 0.05, 0.20, Vector3(-0.08, 0.10, -0.14), mat_fur)
	MeshFactory.add_capsule(_body_pivot, 0.05, 0.20, Vector3(0.08, 0.10, -0.14), mat_fur)

	# Cabeça grande estilizada, orelhas pontudas, olhos grandes amarelos
	MeshFactory.add_sphere(_body_pivot, 0.16, 0.30, Vector3(0, 0.42, 0.20), mat_fur)
	MeshFactory.add_cylinder(_body_pivot, 0.005, 0.06, 0.15, Vector3(-0.10, 0.59, 0.19), mat_fur, 8, Vector3(0, 0, 15))
	MeshFactory.add_cylinder(_body_pivot, 0.005, 0.06, 0.15, Vector3(0.10, 0.59, 0.19), mat_fur, 8, Vector3(0, 0, -15))
	MeshFactory.add_sphere(_body_pivot, 0.036, 0.075, Vector3(-0.06, 0.43, 0.34), mat_eye)
	MeshFactory.add_sphere(_body_pivot, 0.036, 0.075, Vector3(0.06, 0.43, 0.34), mat_eye)

	# Coleira com guizo dourado
	MeshFactory.add_torus(_body_pivot, 0.09, 0.13, Vector3(0, 0.32, 0.14), mat_collar, Vector3(45, 0, 0))
	MeshFactory.add_sphere(_body_pivot, 0.038, 0.076, Vector3(0, 0.27, 0.25), mat_bell)

	# Cauda curvada
	_tail_pivot = Node3D.new()
	_tail_pivot.position = Vector3(0, 0.28, -0.20)
	_body_pivot.add_child(_tail_pivot)
	MeshFactory.add_capsule(_tail_pivot, 0.032, 0.34, Vector3(0, 0.15, -0.06), mat_fur, Vector3(-35, 0, 0))

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_player):
		return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var dist := to_player.length()

	if dist > follow_distance + 0.15:
		var dir := to_player.normalized()
		var speed_factor := clampf((dist - follow_distance) * 1.4, 0.4, 1.15)
		velocity.x = lerpf(velocity.x, dir.x * move_speed * speed_factor, 8.0 * delta)
		velocity.z = lerpf(velocity.z, dir.z * move_speed * speed_factor, 8.0 * delta)
		var target_rot := atan2(dir.x, dir.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_rot, 10.0 * delta)
		_sit_blend = lerpf(_sit_blend, 0.0, 8.0 * delta)
		_walk_t += delta * 12.0
		_body_pivot.position.y = abs(sin(_walk_t)) * 0.04
	else:
		velocity.x = lerpf(velocity.x, 0.0, 10.0 * delta)
		velocity.z = lerpf(velocity.z, 0.0, 10.0 * delta)
		_sit_blend = lerpf(_sit_blend, 1.0, 5.0 * delta)
		_walk_t += delta * 2.5
		_body_pivot.position.y = 0.0
		if dist > 0.2:
			visual_root.rotation.y = lerp_angle(visual_root.rotation.y, atan2(to_player.x, to_player.z), 4.0 * delta)

	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.1

	move_and_slide()

	# Pose sentada quando para + balanço suave da cauda
	_body_pivot.rotation.x = lerpf(0.0, -0.22, _sit_blend)
	_tail_pivot.rotation.z = sin(_walk_t * 1.4) * 0.25

	if _hop_timer > 0.0:
		_hop_timer -= delta
		_body_pivot.position.y += abs(sin(_hop_timer * 14.0)) * 0.26

func _on_happy_event_crop(_c: String, _a: int) -> void:
	_on_happy_event()

func _on_happy_event() -> void:
	_hop_timer = 0.65
	happy_particles.restart()
	happy_particles.emitting = true
