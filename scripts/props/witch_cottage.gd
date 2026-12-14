extends StaticBody3D

@onready var visual_root: Node3D = $VisualRoot
@onready var purple_smoke: GPUParticles3D = $PurpleChimneySmoke
@onready var cyan_smoke: GPUParticles3D = $CyanPipeSmoke
@onready var cauldron_particles: GPUParticles3D = $CauldronBubbles

func _ready() -> void:
	_build_visual()
	purple_smoke.emitting = true
	cyan_smoke.emitting = true
	cauldron_particles.emitting = true

func _build_visual() -> void:
	var mat_wall := MaterialLib.toon("cottage_wall", Color(0.92, 0.85, 0.72), Color(0.55, 0.48, 0.42))
	var mat_beam := MaterialLib.toon("cottage_beam", Color(0.32, 0.20, 0.12), Color(0.16, 0.09, 0.06))
	var mat_roof := MaterialLib.toon("cottage_roof", Color(0.76, 0.34, 0.22), Color(0.42, 0.16, 0.12))
	var mat_moss := MaterialLib.toon("cottage_moss", Color(0.34, 0.62, 0.26), Color(0.18, 0.36, 0.16))
	var mat_stone := MaterialLib.toon("cottage_stone", Color(0.54, 0.56, 0.60), Color(0.28, 0.30, 0.38))
	var mat_glass := MaterialLib.toon("cottage_glass", Color(1.0, 0.84, 0.42), Color(0.8, 0.5, 0.2), Color(1.0, 0.78, 0.36), 1.4)
	var mat_purple_glass := MaterialLib.toon("cottage_pglass", Color(0.82, 0.45, 0.96), Color(0.5, 0.2, 0.6), Color(0.85, 0.48, 1.0), 1.2)
	var mat_bark := MaterialLib.toon("ancient_bark", Color(0.38, 0.25, 0.15), Color(0.18, 0.11, 0.08))
	var mat_leaf := MaterialLib.toon("ancient_leaf", Color(0.32, 0.64, 0.26), Color(0.16, 0.38, 0.20), Color.BLACK, 0.0, 0.08)
	var mat_iron := MaterialLib.toon("cauldron_iron", Color(0.16, 0.16, 0.20), Color(0.06, 0.06, 0.08), Color.BLACK, 0.0, 0.0, 0.45)
	var mat_yellow := MaterialLib.toon("bike_yellow", Color(0.95, 0.76, 0.18), Color(0.58, 0.42, 0.08))
	var mat_straw := MaterialLib.toon("broom_straw", Color(0.85, 0.72, 0.38), Color(0.50, 0.40, 0.18))
	var mat_red := MaterialLib.toon("awning_red", Color(0.82, 0.28, 0.26), Color(0.45, 0.14, 0.16))
	var mat_cream := MaterialLib.toon("awning_cream", Color(0.96, 0.92, 0.82), Color(0.65, 0.58, 0.48))

	# BASE DA CABANA - use REAL wall models
	# Base de pedra
	ModelLibrary.place_model_sized("floor_brick", visual_root, Vector3(0, 0.25, 0), Vector3(4.6, 0.5, 4.2))
	
	# Paredes principais - use REAL wall models
	# Parede frontal (com porta)
	ModelLibrary.place_model("wall_plaster_door", visual_root, Vector3(0, 1.85, 1.9), 2.7, Vector3(0, 180, 0))
	# Parede traseira
	ModelLibrary.place_model("wall_plaster", visual_root, Vector3(0, 1.85, -1.9), 2.7, Vector3(0, 0, 0))
	# Parede esquerda
	ModelLibrary.place_model("wall_plaster", visual_root, Vector3(-2.1, 1.85, 0), 2.7, Vector3(0, -90, 0))
	# Parede direita
	ModelLibrary.place_model("wall_plaster", visual_root, Vector3(2.1, 1.85, 0), 2.7, Vector3(0, 90, 0))
	
	# Vigas de madeira (enxaimel) - procedural
	for x in [-2.08, -0.7, 0.7, 2.08]:
		MeshFactory.add_box(visual_root, Vector3(0.14, 2.75, 3.88), Vector3(x, 1.85, 0), mat_beam)
	for y in [0.55, 1.85, 3.15]:
		MeshFactory.add_box(visual_root, Vector3(4.28, 0.14, 3.88), Vector3(0, y, 0), mat_beam)

	# TELHADO - use REAL roof models
	# Telhado principal (duas águas)
	ModelLibrary.place_model("roof_round_tiles", visual_root, Vector3(-1.12, 3.92, 0), 0.22, Vector3(0, 0, 38))
	ModelLibrary.place_model("roof_round_tiles", visual_root, Vector3(1.12, 3.92, 0), 0.22, Vector3(0, 0, -38))
	# Cumeeira
	MeshFactory.add_box(visual_root, Vector3(0.28, 0.26, 4.56), Vector3(0, 4.76, 0), mat_beam)
	# Empena frontal e traseira
	MeshFactory.add_box(visual_root, Vector3(2.2, 1.5, 3.72), Vector3(0, 3.65, 0), mat_wall, Vector3(0, 0, 45))
	# Telhas salientes + manchas de musgo - procedural
	for i in range(-3, 4):
		MeshFactory.add_box(visual_root, Vector3(0.45, 0.08, 0.55), Vector3(-1.5 + abs(i) * 0.12, 3.55 + (3 - abs(i)) * 0.22, i * 0.58), mat_roof, Vector3(0, 0, 38))
	ModelLibrary.place_model("moss_1", visual_root, Vector3(-1.3, 3.85, 0.8), 0.35, Vector3(0, 0, 38))
	ModelLibrary.place_model("moss_1", visual_root, Vector3(1.1, 4.05, -0.7), 0.28, Vector3(0, 0, -38))

	# Janela circular com vitral no sótão - procedural
	MeshFactory.add_torus(visual_root, 0.26, 0.34, Vector3(0, 3.82, 1.92), mat_beam, Vector3(90, 0, 0))
	MeshFactory.add_cylinder(visual_root, 0.27, 0.27, 0.08, Vector3(0, 3.82, 1.90), mat_purple_glass, 14, Vector3(90, 0, 0))

	# CHAMINÉ - use REAL chimney model
	ModelLibrary.place_model("chimney", visual_root, Vector3(0.9, 4.9, -1.0), 2.2)
	MeshFactory.add_box(visual_root, Vector3(1.0, 0.18, 1.0), Vector3(0.9, 6.0, -1.0), mat_stone)
	# Cano metálico - procedural
	MeshFactory.add_cylinder(visual_root, 0.14, 0.16, 1.4, Vector3(-0.35, 4.95, 0.65), mat_iron, 10)

	# VARANDA FRONTAL - procedural (unique shape)
	MeshFactory.add_box(visual_root, Vector3(2.4, 0.24, 1.6), Vector3(-0.7, 0.38, 2.65), mat_beam)
	MeshFactory.add_box(visual_root, Vector3(1.5, 0.16, 0.45), Vector3(-0.7, 0.18, 3.65), mat_stone)
	MeshFactory.add_box(visual_root, Vector3(1.5, 0.16, 0.45), Vector3(-0.7, 0.08, 4.05), mat_stone)
	# Telhado da varanda
	MeshFactory.add_box(visual_root, Vector3(2.5, 0.16, 1.7), Vector3(-0.7, 2.55, 2.65), mat_roof, Vector3(16, 0, 0))
	# Colunas da varanda - procedural
	MeshFactory.add_cylinder(visual_root, 0.08, 0.08, 2.2, Vector3(-1.75, 1.45, 3.32), mat_beam, 8)
	MeshFactory.add_cylinder(visual_root, 0.08, 0.08, 2.2, Vector3(0.35, 1.45, 3.32), mat_beam, 8)
	# Porta arqueada
	MeshFactory.add_box(visual_root, Vector3(0.95, 1.75, 0.14), Vector3(-0.7, 1.35, 1.90), mat_beam)
	MeshFactory.add_sphere(visual_root, 0.12, 0.22, Vector3(-0.7, 1.65, 1.94), mat_glass)
	# Lanterna amarela pendurada na varanda
	MeshFactory.add_cylinder(visual_root, 0.12, 0.15, 0.26, Vector3(-1.52, 2.05, 3.25), mat_glass, 6)
	var porch_light := OmniLight3D.new()
	porch_light.position = Vector3(-1.52, 2.0, 3.35)
	porch_light.light_color = Color(1.0, 0.80, 0.35)
	porch_light.light_energy = 1.6
	porch_light.omni_range = 5.0
	visual_root.add_child(porch_light)

	# JANELAS - use REAL window models
	for wx in [1.15, -1.65]:
		var wz := 1.92
		if wx > 0:
			ModelLibrary.place_model("wall_plaster_window", visual_root, Vector3(wx, 1.65, wz), 1.1)
			MeshFactory.add_box(visual_root, Vector3(1.05, 0.22, 0.30), Vector3(wx, 1.02, wz + 0.15), mat_beam)
			ModelLibrary.place_model("moss_1", visual_root, Vector3(wx - 0.25, 1.22, wz + 0.18), 0.14)
			MeshFactory.add_sphere(visual_root, 0.14, 0.18, Vector3(wx + 0.22, 1.22, wz + 0.18), mat_purple_glass)

	# VASSOURA DE PALHA - procedural
	MeshFactory.add_cylinder(visual_root, 0.028, 0.028, 1.45, Vector3(0.28, 1.15, 3.45), mat_beam, 8, Vector3(18, 0, -14))
	MeshFactory.add_cylinder(visual_root, 0.04, 0.16, 0.38, Vector3(0.42, 0.45, 3.68), mat_straw, 10, Vector3(18, 0, -14))

	# BICICLETA AMARELA VINTAGE - procedural
	var bike := Node3D.new()
	bike.position = Vector3(1.15, 0.0, 3.15)
	bike.rotation_degrees = Vector3(0, -18, 0)
	visual_root.add_child(bike)
	MeshFactory.add_torus(bike, 0.24, 0.30, Vector3(-0.42, 0.32, 0), mat_iron, Vector3(0, 0, 0))
	MeshFactory.add_torus(bike, 0.24, 0.30, Vector3(0.42, 0.32, 0), mat_iron, Vector3(0, 0, 0))
	MeshFactory.add_cylinder(bike, 0.025, 0.025, 0.85, Vector3(0, 0.48, 0), mat_yellow, 8, Vector3(0, 0, 82))
	MeshFactory.add_cylinder(bike, 0.025, 0.025, 0.55, Vector3(-0.22, 0.48, 0), mat_yellow, 8, Vector3(0, 0, -18))
	MeshFactory.add_cylinder(bike, 0.025, 0.025, 0.62, Vector3(0.32, 0.56, 0), mat_yellow, 8, Vector3(0, 0, 15))
	MeshFactory.add_box(bike, Vector3(0.22, 0.18, 0.24), Vector3(0.44, 0.72, 0), mat_beam)

	# ÁRVORE ANCIÃ INTEGRADA - use REAL tree model
	ModelLibrary.place_model("tree_swamp_moss", visual_root, Vector3(2.65, 0, -1.2), 7.0, Vector3(0, 0, -8))
	# Raízes entrelaçadas - use REAL root models
	ModelLibrary.place_model("root_large", visual_root, Vector3(1.5, 0, -0.5), 2.8, Vector3(0, 0, 48))
	ModelLibrary.place_model("root_medium", visual_root, Vector3(1.6, 0, 0.9), 2.4, Vector3(38, 0, 45))
	ModelLibrary.place_model("root_medium", visual_root, Vector3(3.4, 0, 0.6), 2.2, Vector3(32, 0, -40))

	# TENDA DE ALQUIMIA - procedural (unique striped awning)
	var tent := Node3D.new()
	tent.position = Vector3(3.4, 0.0, 1.35)
	visual_root.add_child(tent)
	MeshFactory.add_cylinder(tent, 0.07, 0.07, 2.4, Vector3(1.15, 1.2, 1.1), mat_beam, 8)
	MeshFactory.add_cylinder(tent, 0.07, 0.07, 2.4, Vector3(1.15, 1.2, -1.1), mat_beam, 8)
	for s in range(-4, 5):
		var stripe_mat := mat_red if (s % 2 == 0) else mat_cream
		MeshFactory.add_box(tent, Vector3(2.3, 0.09, 0.28), Vector3(0.15, 2.48, float(s) * 0.28), stripe_mat, Vector3(0, 0, -18))

	# Bancada de poções - use REAL furniture models
	ModelLibrary.place_model("workbench", tent, Vector3(0.45, 0.48, -0.1), 0.95)
	ModelLibrary.place_model("shelf_simple", tent, Vector3(-0.35, 1.65, -0.1), 1.5)
	var potion_cols := [
		Color(0.95, 0.32, 0.72),
		Color(0.68, 0.28, 0.98),
		Color(0.24, 0.80, 1.0),
		Color(0.32, 0.92, 0.56)
	]
	for p_i in 6:
		var pcol: Color = potion_cols[p_i % potion_cols.size()]
		var pmat := MaterialLib.crystal("potion_" + str(p_i), pcol, pcol.lightened(0.2), float(p_i) * 0.9, 1.9)
		# Frascos - use REAL bottle/potion models
		ModelLibrary.place_model("potion_1", tent, Vector3(0.45, 1.08, -0.75 + float(p_i) * 0.30), 0.24)
		MeshFactory.add_cylinder(tent, 0.045, 0.055, 0.14, Vector3(0.45, 1.24, -0.75 + float(p_i) * 0.30), pmat, 8)
		if p_i < 4:
			ModelLibrary.place_model("bottle", tent, Vector3(-0.35, 1.80, -0.65 + float(p_i) * 0.42), 0.22)

	# Caixotes com ervas - use REAL crate model
	ModelLibrary.place_model("crate_wooden", tent, Vector3(1.45, 0.20, 0.45), 0.55)
	ModelLibrary.place_model("bush_leaf_cluster", tent, Vector3(1.45, 0.45, 0.45), 0.24)

	# Suporte com Livro de Feitiços - use REAL book stand
	ModelLibrary.place_model("book_stand", tent, Vector3(0.15, 0.42, 1.55), 0.85)
	MeshFactory.add_box(tent, Vector3(0.52, 0.06, 0.42), Vector3(0.15, 0.88, 1.55), mat_cream, Vector3(22, 15, 0))

	# CALDEIRÃO - use REAL cauldron model
	var cauldron_pos := Vector3(2.45, 0.0, 2.55)
	# Pedras da fogueira - use REAL rock models
	for r_i in 8:
		var ang := float(r_i) * TAU / 8.0
		var stone_pos := cauldron_pos + Vector3(cos(ang) * 0.52, 0.10, sin(ang) * 0.52)
		ModelLibrary.place_model("rock_small", visual_root, stone_pos, 0.2)
	var fire_mat := MaterialLib.glow_unshaded("campfire", Color(1.0, 0.52, 0.12), 1.6)
	MeshFactory.add_sphere(visual_root, 0.32, 0.22, cauldron_pos + Vector3(0, 0.14, 0), fire_mat)
	ModelLibrary.place_model("cauldron", visual_root, cauldron_pos, 0.82)
	MeshFactory.add_torus(visual_root, 0.36, 0.48, cauldron_pos + Vector3(0, 1.05, 0), mat_iron, Vector3(90, 0, 0))
	var brew_mat := MaterialLib.crystal("cauldron_brew", Color(0.84, 0.32, 1.0), Color(0.95, 0.55, 1.0), 0.2, 2.2)
	MeshFactory.add_cylinder(visual_root, 0.38, 0.38, 0.06, cauldron_pos + Vector3(0, 1.02, 0), brew_mat, 14)

	var cauldron_light := OmniLight3D.new()
	cauldron_light.position = cauldron_pos + Vector3(0, 1.35, 0)
	cauldron_light.light_color = Color(0.88, 0.45, 1.0)
	cauldron_light.light_energy = 1.8
	cauldron_light.omni_range = 4.5
	visual_root.add_child(cauldron_light)

	# Cogumelos mágicos ao redor do caldeirão - use REAL mushroom models
	for m_i in 4:
		var ang := float(m_i) * TAU / 4.0 + 0.5
		var mush_pos := cauldron_pos + Vector3(cos(ang) * 0.8, 0, sin(ang) * 0.8)
		var mush_type = m_i % 4
		var mush_key = "mushroom_1" if mush_type == 0 else ("mushroom_2" if mush_type == 1 else ("mushroom_3" if mush_type == 2 else "mushroom_4"))
		ModelLibrary.place_model(mush_key, visual_root, mush_pos, randf_range(0.4, 0.7))

	# Vinhas na parede - use REAL vine models
	ModelLibrary.place_model("vine", visual_root, Vector3(2.5, 0, 2.5), 3.0, Vector3(0, 0, 0))
	ModelLibrary.place_model("vine", visual_root, Vector3(-2.5, 0, 2.5), 3.0, Vector3(0, 0, 0))