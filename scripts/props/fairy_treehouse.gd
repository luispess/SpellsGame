extends StaticBody3D

@export var include_rope_bridge: bool = true

@onready var visual_root: Node3D = $VisualRoot

func _ready() -> void:
	_build_visual()

func _build_visual() -> void:
	var mat_bark := MaterialLib.toon("ftree_bark", Color(0.36, 0.23, 0.14), Color(0.18, 0.10, 0.07))
	var mat_leaf := MaterialLib.toon("ftree_leaf", Color(0.28, 0.62, 0.25), Color(0.14, 0.36, 0.18), Color.BLACK, 0.0, 0.07)
	var mat_house := MaterialLib.toon("fhouse_wood", Color(0.68, 0.48, 0.28), Color(0.34, 0.22, 0.12))
	var mat_roof := MaterialLib.toon("fhouse_roof", Color(0.48, 0.30, 0.18), Color(0.24, 0.14, 0.08))
	var mat_glow := MaterialLib.glow_unshaded("fhouse_glow", Color(1.0, 0.86, 0.38), 1.6)
	var mat_rope := MaterialLib.toon("fhouse_rope", Color(0.74, 0.60, 0.36), Color(0.40, 0.30, 0.18))

	# Árvore gigante principal com raízes
	MeshFactory.add_cylinder(visual_root, 0.72, 1.25, 6.2, Vector3(0, 3.1, 0), mat_bark, 12)
	for r_i in 4:
		var ang := float(r_i) * TAU / 4.0 + 0.4
		MeshFactory.add_cylinder(visual_root, 0.18, 0.42, 1.8, Vector3(cos(ang) * 0.95, 0.45, sin(ang) * 0.95), mat_bark, 8, Vector3(sin(ang) * 35.0, 0, -cos(ang) * 35.0))

	for cpos in [Vector3(0, 6.4, 0), Vector3(-1.4, 5.8, 0.6), Vector3(1.5, 5.9, -0.5), Vector3(0.4, 7.1, 0.2)]:
		MeshFactory.add_sphere(visual_root, 1.75, 2.4, cpos, mat_leaf, Vector3(1.2, 0.88, 1.2))

	# Casinha de fada no tronco
	MeshFactory.add_box(visual_root, Vector3(0.75, 0.85, 0.75), Vector3(0.55, 2.7, 0.55), mat_house)
	MeshFactory.add_cylinder(visual_root, 0.04, 0.58, 0.65, Vector3(0.55, 3.38, 0.55), mat_roof, 8)
	MeshFactory.add_box(visual_root, Vector3(0.24, 0.28, 0.06), Vector3(0.55, 2.75, 0.94), mat_glow)

	# Lanternas amarelas suspensas e cordão de fairy lights
	for l_i in 5:
		var lx := -1.8 + float(l_i) * 0.9
		var ly := 4.4 - sin(float(l_i) * 0.7) * 0.35
		MeshFactory.add_sphere(visual_root, 0.08, 0.14, Vector3(lx, ly, 1.1), mat_glow)
	MeshFactory.add_cylinder(visual_root, 0.12, 0.15, 0.28, Vector3(-1.1, 3.75, 1.0), mat_glow, 6)
	MeshFactory.add_cylinder(visual_root, 0.12, 0.15, 0.28, Vector3(1.3, 3.85, 1.0), mat_glow, 6)

	var lantern_light := OmniLight3D.new()
	lantern_light.position = Vector3(0.2, 3.8, 1.2)
	lantern_light.light_color = Color(1.0, 0.84, 0.42)
	lantern_light.light_energy = 1.3
	lantern_light.omni_range = 5.5
	visual_root.add_child(lantern_light)

	if include_rope_bridge:
		# Ponte de corda ligando a segunda casinha de fada à esquerda
		MeshFactory.add_cylinder(visual_root, 0.45, 0.75, 4.8, Vector3(-3.4, 2.4, 0.8), mat_bark, 10)
		MeshFactory.add_sphere(visual_root, 1.4, 1.9, Vector3(-3.4, 5.0, 0.8), mat_leaf, Vector3(1.1, 0.85, 1.1))
		MeshFactory.add_box(visual_root, Vector3(0.65, 0.72, 0.65), Vector3(-2.9, 2.7, 0.9), mat_house)
		MeshFactory.add_cylinder(visual_root, 0.04, 0.50, 0.55, Vector3(-2.9, 3.28, 0.9), mat_roof, 8)
		MeshFactory.add_box(visual_root, Vector3(0.20, 0.24, 0.06), Vector3(-2.9, 2.7, 1.24), mat_glow)

		for p_i in 7:
			var t := float(p_i) / 6.0
			var px := lerpf(-2.4, 0.1, t)
			var py := 2.45 - sin(t * PI) * 0.28
			MeshFactory.add_box(visual_root, Vector3(0.28, 0.05, 0.42), Vector3(px, py, 0.82), mat_rope)
