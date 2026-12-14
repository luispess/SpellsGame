extends StaticBody3D

@export var crystal_type: String = "purple" # "purple" ou "cyan"
@export var cluster_scale: float = 1.0

@onready var visual_root: Node3D = $VisualRoot

func _ready() -> void:
	_build_visual()

func _build_visual() -> void:
	var mat_rock := MaterialLib.toon("crys_rock", Color(0.45, 0.48, 0.52), Color(0.24, 0.25, 0.32))
	var mat_moss := MaterialLib.toon("crys_moss", Color(0.32, 0.62, 0.28), Color(0.16, 0.34, 0.16))
	var mat_crys: ShaderMaterial
	var light_col: Color
	if crystal_type == "cyan":
		mat_crys = MaterialLib.crystal("crys_cyan", Color(0.18, 0.78, 0.98), Color(0.48, 0.96, 1.0), 1.4, 1.9)
		light_col = Color(0.32, 0.92, 1.0)
	else:
		mat_crys = MaterialLib.crystal("crys_purple", Color(0.66, 0.26, 0.94), Color(0.88, 0.52, 1.0), 0.3, 1.9)
		light_col = Color(0.82, 0.45, 1.0)

	visual_root.scale = Vector3.ONE * cluster_scale
	MeshFactory.add_sphere(visual_root, 0.55, 0.45, Vector3(0, 0.18, 0), mat_rock, Vector3(1.2, 0.7, 1.1))
	MeshFactory.add_sphere(visual_root, 0.35, 0.22, Vector3(-0.22, 0.28, 0.18), mat_moss, Vector3(1.1, 0.5, 1.0))

	MeshFactory.add_cylinder(visual_root, 0.01, 0.18, 1.05, Vector3(0, 0.65, 0), mat_crys, 6, Vector3(6, 0, -8))
	MeshFactory.add_cylinder(visual_root, 0.01, 0.14, 0.78, Vector3(-0.20, 0.52, 0.12), mat_crys, 6, Vector3(18, 0, 22))
	MeshFactory.add_cylinder(visual_root, 0.01, 0.13, 0.72, Vector3(0.22, 0.48, -0.10), mat_crys, 6, Vector3(-16, 0, -24))

	var light := OmniLight3D.new()
	light.position = Vector3(0, 0.85, 0)
	light.light_color = light_col
	light.light_energy = 1.1
	light.omni_range = 3.2 * cluster_scale
	visual_root.add_child(light)
