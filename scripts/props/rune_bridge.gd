extends StaticBody3D

@onready var visual_root: Node3D = $VisualRoot

func _ready() -> void:
	_build_visual()

func _build_visual() -> void:
	var mat_stone := MaterialLib.toon("bridge_stone", Color(0.62, 0.62, 0.60), Color(0.32, 0.34, 0.42))
	var mat_stone_dark := MaterialLib.toon("bridge_stone_dark", Color(0.46, 0.47, 0.50), Color(0.24, 0.25, 0.32))
	var mat_rune := MaterialLib.crystal("bridge_rune", Color(0.28, 0.85, 1.0), Color(0.65, 0.98, 1.0), 0.7, 2.0)

	# Blocos de pedra em arco da ponte
	var plank_count := 9
	for i in plank_count:
		var t := float(i) / float(plank_count - 1) - 0.5
		var x := t * 3.8
		var y := (1.0 - (t * 2.0) * (t * 2.0)) * 0.42 + 0.16
		var tilt := -t * 28.0
		MeshFactory.add_box(visual_root, Vector3(0.46, 0.22, 2.2), Vector3(x, y, 0), mat_stone, Vector3(0, 0, tilt))

	# Parapeitos laterais arqueados
	for side_z in [-1.05, 1.05]:
		for i in 7:
			var t := float(i) / 6.0 - 0.5
			var x := t * 3.6
			var y := (1.0 - (t * 2.0) * (t * 2.0)) * 0.42 + 0.44
			var tilt := -t * 26.0
			MeshFactory.add_box(visual_root, Vector3(0.55, 0.34, 0.24), Vector3(x, y, side_z), mat_stone_dark, Vector3(0, 0, tilt))

	# Pedras da lateral do arco com runas brilhantes gravadas
	for i in range(-2, 3):
		var rx := float(i) * 0.55
		var ry: float = 0.30 + (2 - abs(i)) * 0.08
		MeshFactory.add_box(visual_root, Vector3(0.14, 0.18, 0.04), Vector3(rx, ry, 1.14), mat_rune, Vector3(0, 0, float(i) * -10.0))
		MeshFactory.add_box(visual_root, Vector3(0.14, 0.18, 0.04), Vector3(rx, ry, -1.14), mat_rune, Vector3(0, 0, float(i) * -10.0))
