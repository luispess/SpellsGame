extends StaticBody3D

@export var cap_color: Color = Color(0.28, 0.56, 0.96)
@export var mush_scale: float = 1.0

@onready var visual_root: Node3D = $VisualRoot

func _ready() -> void:
	_build_visual()

func _build_visual() -> void:
	visual_root.scale = Vector3.ONE * mush_scale
	var mat_stem := MaterialLib.toon("mush_stem", Color(0.94, 0.89, 0.78), Color(0.58, 0.52, 0.48))
	var mat_cap := MaterialLib.toon("mush_cap_" + cap_color.to_html(), cap_color, cap_color.darkened(0.45))
	var mat_spot := MaterialLib.glow_unshaded("mush_spot_" + cap_color.to_html(), Color(0.92, 0.96, 1.0), 1.35)

	MeshFactory.add_cylinder(visual_root, 0.14, 0.22, 0.85, Vector3(0, 0.42, 0), mat_stem, 10)
	MeshFactory.add_sphere(visual_root, 0.56, 0.52, Vector3(0, 0.86, 0), mat_cap, Vector3(1.1, 0.72, 1.1))

	for s_i in 5:
		var ang := float(s_i) * TAU / 5.0
		MeshFactory.add_sphere(visual_root, 0.085, 0.06, Vector3(cos(ang) * 0.34, 0.96, sin(ang) * 0.34), mat_spot)
	MeshFactory.add_sphere(visual_root, 0.10, 0.06, Vector3(0.05, 1.08, 0.04), mat_spot)

	# Cogumelo pequeno irmão ao lado
	MeshFactory.add_cylinder(visual_root, 0.07, 0.10, 0.38, Vector3(0.42, 0.19, 0.24), mat_stem, 8)
	MeshFactory.add_sphere(visual_root, 0.26, 0.24, Vector3(0.42, 0.39, 0.24), mat_cap, Vector3(1.0, 0.72, 1.0))
