extends Camera3D

@export var target_path: NodePath
@export var follow_speed: float = 5.0
@export var camera_offset: Vector3 = Vector3(-1.2, 13.8, 12.6)
@export var fixed_pitch_deg: float = -48.0
@export var fixed_yaw_deg: float = -6.0
@export var min_bounds: Vector2 = Vector2(-10.5, -6.5)
@export var max_bounds: Vector2 = Vector2(10.5, 9.0)

var _target: Node3D
var _focus_pos: Vector3 = Vector3.ZERO

func _ready() -> void:
	rotation_degrees = Vector3(fixed_pitch_deg, fixed_yaw_deg, 0.0)
	if not target_path.is_empty():
		_target = get_node_or_null(target_path)
	if _target:
		_focus_pos = _target.global_position
		global_position = _focus_pos + camera_offset

func _physics_process(delta: float) -> void:
	if not _target:
		return
	var desired := _target.global_position
	desired.x = clampf(desired.x, min_bounds.x, max_bounds.x)
	desired.z = clampf(desired.z, min_bounds.y, max_bounds.y)
	_focus_pos = _focus_pos.lerp(desired, 1.0 - exp(-follow_speed * delta))
	global_position = _focus_pos + camera_offset
