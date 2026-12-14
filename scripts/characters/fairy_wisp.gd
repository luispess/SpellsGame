extends Node3D

@export var wisp_color: Color = Color(1.0, 0.90, 0.38)
@export var orbit_radius: float = 2.6
@export var orbit_speed: float = 0.75
@export var bob_height: float = 0.45
@export var follow_player: bool = false

@onready var visual_root: Node3D = $VisualRoot

var _anchor_pos: Vector3
var _time_offset: float = 0.0
var _player: Node3D
var _wing_l: MeshInstance3D
var _wing_r: MeshInstance3D

func _ready() -> void:
	_anchor_pos = global_position
	_time_offset = randf() * TAU
	_build_visual()
	if follow_player:
		call_deferred("_find_player")

func _find_player() -> void:
	var list := get_tree().get_nodes_in_group("player")
	if list.size() > 0:
		_player = list[0]

func _build_visual() -> void:
	var glow_mat := MaterialLib.glow_unshaded("wisp_" + str(wisp_color.to_html()), wisp_color, 1.7)
	MeshFactory.add_sphere(visual_root, 0.11, 0.22, Vector3.ZERO, glow_mat)

	var wing_mat := MaterialLib.glow_unshaded("wisp_wing_" + str(wisp_color.to_html()), wisp_color.lightened(0.4), 1.3)
	_wing_l = MeshFactory.add_box(visual_root, Vector3(0.24, 0.14, 0.02), Vector3(-0.15, 0.05, -0.02), wing_mat, Vector3(0, 22, 12))
	_wing_r = MeshFactory.add_box(visual_root, Vector3(0.24, 0.14, 0.02), Vector3(0.15, 0.05, -0.02), wing_mat, Vector3(0, -22, -12))

	var light := OmniLight3D.new()
	light.light_color = wisp_color
	light.light_energy = 0.8
	light.omni_range = 2.6
	visual_root.add_child(light)

	var trail := MeshFactory.make_particle_burst(wisp_color, 14, 1.1, 0.35, 180.0, 0.1, 0.03, 0.07)
	visual_root.add_child(trail)

func _process(delta: float) -> void:
	_time_offset += delta * orbit_speed
	var center := _anchor_pos
	if follow_player and is_instance_valid(_player):
		center = _player.global_position + Vector3(0, 1.35, 0)
	var offset := Vector3(
		cos(_time_offset) * orbit_radius,
		sin(_time_offset * 2.1) * bob_height,
		sin(_time_offset * 0.85) * orbit_radius * 0.72
	)
	global_position = global_position.lerp(center + offset, 1.0 - exp(-3.5 * delta))

	var flap := sin(_time_offset * 18.0) * 28.0
	if _wing_l:
		_wing_l.rotation_degrees.y = 22.0 + flap
	if _wing_r:
		_wing_r.rotation_degrees.y = -22.0 - flap
