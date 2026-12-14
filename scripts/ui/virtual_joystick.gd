extends Control

signal direction_changed(dir: Vector2)

@export var max_radius: float = 56.0
@export var deadzone: float = 0.12

@onready var base_ring: Panel = $BaseRing
@onready var knob: Panel = $BaseRing/Knob

var _touch_index: int = -1
var _center: Vector2 = Vector2.ZERO
var _current_dir: Vector2 = Vector2.ZERO

func _ready() -> void:
	_center = base_ring.position + base_ring.size * 0.5
	_reset_knob()

func _reset_knob() -> void:
	if base_ring and knob:
		knob.position = base_ring.size * 0.5 - knob.size * 0.5
	_current_dir = Vector2.ZERO
	direction_changed.emit(Vector2.ZERO)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_update_stick(event.position)
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_reset_knob()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_stick(event.position)
		accept_event()

func _update_stick(local_pos: Vector2) -> void:
	var delta := local_pos - _center
	var dist := delta.length()
	var clamped := delta.normalized() * minf(dist, max_radius) if dist > 0.001 else Vector2.ZERO
	knob.position = base_ring.size * 0.5 + clamped - knob.size * 0.5

	var norm := clamped / max_radius
	if norm.length() < deadzone:
		_current_dir = Vector2.ZERO
	else:
		_current_dir = norm
	direction_changed.emit(_current_dir)
