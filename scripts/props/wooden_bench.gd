extends StaticBody3D

@onready var visual_root: Node3D = $VisualRoot

func _ready() -> void:
	var mat_wood := MaterialLib.toon("bench_wood", Color(0.56, 0.36, 0.18), Color(0.28, 0.16, 0.08))
	MeshFactory.add_box(visual_root, Vector3(1.6, 0.10, 0.55), Vector3(0, 0.42, 0), mat_wood)
	MeshFactory.add_box(visual_root, Vector3(1.6, 0.48, 0.09), Vector3(0, 0.76, -0.24), mat_wood, Vector3(-12, 0, 0))
	for lx in [-0.65, 0.65]:
		MeshFactory.add_box(visual_root, Vector3(0.10, 0.42, 0.46), Vector3(lx, 0.21, 0), mat_wood)
