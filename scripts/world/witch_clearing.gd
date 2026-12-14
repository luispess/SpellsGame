extends Node3D
class_name WitchClearing

@onready var terrain_root: Node3D = $TerrainAndWater
@onready var farming_zone: Node3D = $FarmingZone
@onready var hud: CanvasLayer = $MobileHUD
@onready var fireflies: GPUParticles3D = $FireflyParticles

func _ready() -> void:
	_build_clearing_terrain_and_stream()
	if is_instance_valid(fireflies):
		fireflies.emitting = true
	if is_instance_valid(hud) and hud.has_signal("rest_transition_finished"):
		hud.rest_transition_finished.connect(_on_rest_finished)

func _on_rest_finished() -> void:
	if farming_zone.has_method("advance_all_plots"):
		farming_zone.advance_all_plots(0.65)

func _build_clearing_terrain_and_stream() -> void:
	var mat_grass := MaterialLib.toon("clearing_grass", Color(0.36, 0.64, 0.28), Color(0.20, 0.38, 0.24))
	var mat_path := MaterialLib.toon("clearing_path", Color(0.76, 0.61, 0.42), Color(0.46, 0.35, 0.26))
	var mat_stone := MaterialLib.toon("clearing_stone", Color(0.54, 0.56, 0.58), Color(0.28, 0.30, 0.36))
	var mat_bark := MaterialLib.toon("bg_bark", Color(0.36, 0.23, 0.14), Color(0.18, 0.10, 0.07))
	var mat_leaf := MaterialLib.toon("bg_leaf", Color(0.30, 0.60, 0.24), Color(0.15, 0.34, 0.18), Color.BLACK, 0.0, 0.06)
	var mat_water := MaterialLib.magic_water()
	var mat_moss := MaterialLib.toon("bg_moss", Color(0.24, 0.48, 0.20), Color(0.12, 0.26, 0.10))
	var mat_flower := MaterialLib.glow_unshaded("wildflower", Color(1.0, 0.88, 0.35), 1.3)

	# Gramado principal da clareira (procedural - large flat plane)
	MeshFactory.add_box(terrain_root, Vector3(42.0, 0.4, 38.0), Vector3(0, -0.2, 0), mat_grass)
	
	# Colisão do chão (layer 1)
	_add_ground_collision(Vector3(0, -0.2, 0), Vector3(42.0, 0.4, 38.0))

	# Caminho sinuoso de terra batida (procedural - flat)
	var path_nodes := [
		Vector3(-5.2, 0.02, 6.2),
		Vector3(-2.4, 0.02, 5.2),
		Vector3(0.0, 0.02, 2.2),
		Vector3(1.5, 0.02, -0.8),
		Vector3(3.2, 0.02, -2.5),
		Vector3(3.8, 0.02, 1.5),
		Vector3(6.2, 0.02, 3.0)
	]
	for p_i in path_nodes.size():
		MeshFactory.add_cylinder(terrain_root, 1.6, 1.7, 0.05, path_nodes[p_i], mat_path, 16)
		# Bordas do caminho com musgo
		MeshFactory.add_cylinder(terrain_root, 1.65, 1.75, 0.03, path_nodes[p_i] + Vector3(0, 0.01, 0), mat_moss, 16)

	# Riacho Turquesa Mágico (procedural - water shader)
	var water_areas := [
		{"pos": Vector3(-9.8, 0.4, -0.5), "size": Vector3(7.0, 0.14, 2.8), "rot": Vector3(0, -24, 0)},
		{"pos": Vector3(-6.3, 0.2, 1.5), "size": Vector3(2.0, 0.6, 0.4), "rot": Vector3(45, -35, 0)},
		{"pos": Vector3(-3.0, 0.05, 5.0), "size": Vector3(8.5, 0.14, 3.0), "rot": Vector3(0, -42, 0)},
		{"pos": Vector3(0.5, 0.05, 8.5), "size": Vector3(6.0, 0.14, 3.2), "rot": Vector3(0, -52, 0)}
	]
	for w in water_areas:
		MeshFactory.add_box(terrain_root, w["size"], w["pos"], mat_water, w["rot"])
		_add_water_collision(w["pos"], w["size"], w["rot"])

	# Margens do riacho - use REAL rock models
	var stream_stones := [
		Vector3(-10.5, 0, -1.5), Vector3(-9.8, 0, -0.8), Vector3(-8.5, 0, -0.2),
		Vector3(-7.2, 0, 1.2), Vector3(-6.0, 0, 1.8), Vector3(-5.0, 0, 2.2),
		Vector3(-4.2, 0, 3.0), Vector3(-3.0, 0, 4.0), Vector3(-2.0, 0, 4.8),
		Vector3(-1.0, 0, 5.5), Vector3(0.5, 0, 6.2), Vector3(1.8, 0, 7.0),
		Vector3(3.0, 0, 7.8), Vector3(4.2, 0, 8.2)
	]
	for ss in stream_stones:
		var rock_type = randi() % 3
		var rock_key = "rock_large" if rock_type == 0 else ("rock_medium" if rock_type == 1 else "rock_small")
		ModelLibrary.place_model(rock_key, terrain_root, ss, randf_range(0.5, 1.2), Vector3(0, randf() * 360, 0))
		_add_obstacle_collision(ss, 0.6, 0.6)
		if randf() < 0.4:
			var moss_pos := ss + Vector3(randf() * 0.4 - 0.2, 0.5, randf() * 0.4 - 0.2)
			ModelLibrary.place_model("moss_1", terrain_root, moss_pos, 0.2)

	# Muro baixo de pedras - use REAL rock models
	var wall_stones := [
		Vector3(-8.4, 0, 1.4), Vector3(-7.4, 0, 1.8), Vector3(-6.2, 0, 2.3),
		Vector3(-5.1, 0, 2.8), Vector3(-4.0, 0, 3.3),
		Vector3(1.8, 0, 6.2), Vector3(2.9, 0, 6.6), Vector3(4.0, 0, 6.9),
		Vector3(-7.8, 0, -3.5), Vector3(-6.4, 0, -4.1), Vector3(-4.8, 0, -4.4)
	]
	for ws in wall_stones:
		ModelLibrary.place_model("rock_medium", terrain_root, ws, 0.8, Vector3(0, randf() * 360, 0))
		_add_obstacle_collision(ws, 0.8, 0.8)

	# Barris decorativos - use REAL barrel model
	var barrels := [
		Vector3(-9.5, 0, 7.5),
		Vector3(-8.5, 0, 8.3),
		Vector3(-4.5, 0, 8.9),
		Vector3(8.2, 0, -7.5)
	]
	for b in barrels:
		ModelLibrary.place_model("barrel", terrain_root, b, 0.95)
		_add_obstacle_collision(b + Vector3(0, 0.475, 0), 0.45, 0.95)

	# Árvores da borda da floresta - use REAL tree models
	var bg_trees := [
		Vector3(-13.0, 0, -9.5), Vector3(-5.0, 0, -10.5), Vector3(2.0, 0, -11.0),
		Vector3(11.5, 0, -9.5), Vector3(14.0, 0, -3.0), Vector3(13.5, 0, 6.0),
		Vector3(-13.5, 0, 4.0), Vector3(-10.0, 0, 9.0), Vector3(5.0, 0, 9.5)
	]
	for i, bt in enumerate(bg_trees):
		var tree_type = i % 4
		var tree_key = "tree_large" if tree_type == 0 else ("tree_medium" if tree_type == 1 else ("tree_small" if tree_type == 2 else "tree_swamp"))
		var h = randf_range(5.0, 7.0)
		ModelLibrary.place_model(tree_key, terrain_root, bt, h, Vector3(0, randf() * 360, 0), randf_range(0.9, 1.2))
		_add_obstacle_collision(bt, 0.6, h)

	# Flores silvestres - keep procedural (too many, small)
	var flower_cols := [
		Color(1.0, 0.92, 0.42),
		Color(0.98, 0.62, 0.82),
		Color(0.55, 0.84, 1.0),
		Color(0.98, 0.98, 0.95),
		Color(1.0, 0.55, 0.65),
		Color(0.65, 0.95, 0.55)
	]
	for f_i in 60:
		var ang := float(f_i) * 2.399
		var rad := 2.8 + float(f_i % 12) * 1.1
		var fpos := Vector3(cos(ang) * rad, 0.09, sin(ang) * rad * 0.8)
		if (fpos.x > -3.0 and fpos.x < 6.0 and fpos.z > -3.0 and fpos.z < 5.0):
			continue
		if (fpos.x < -1.5 and fpos.z > 2.5):
			continue
		var fmat := MaterialLib.glow_unshaded("wildflower_" + str(f_i % 6), flower_cols[f_i % 6], 1.1 + randf() * 0.3)
		MeshFactory.add_sphere(terrain_root, 0.07 + randf() * 0.04, 0.06 + randf() * 0.03, fpos, fmat)
		MeshFactory.add_cylinder(terrain_root, 0.01, 0.012, 0.15, fpos + Vector3(0, 0.07, 0), 
			MaterialLib.toon("flower_stem", Color(0.2, 0.5, 0.2), Color(0.1, 0.25, 0.1)), 4)

	# Arbustos e grama alta nas bordas - use REAL models
	var bush_positions := [
		Vector3(-12.0, 0, -8.0), Vector3(-10.0, 0, -9.0), Vector3(-8.0, 0, -7.0),
		Vector3(10.0, 0, -8.0), Vector3(12.0, 0, -5.0), Vector3(11.0, 0, 5.0),
		Vector3(-11.0, 0, 5.0), Vector3(-8.0, 0, 8.0), Vector3(4.0, 0, 8.5)
	]
	for bp in bush_positions:
		var bush_type = randi() % 3
		var bush_key = "bush_berry" if bush_type == 0 else ("shrub_green" if bush_type == 1 else "bush_leaf_cluster")
		ModelLibrary.place_model(bush_key, terrain_root, bp, randf_range(0.8, 1.5), Vector3(0, randf() * 360, 0))
		_add_obstacle_collision(bp, 0.5, 1.0)

	# Grama alta em grupos
	var grass_patches := [
		Vector3(-6.0, 0, -6.0), Vector3(-4.0, 0, -8.0), Vector3(-2.0, 0, -9.0),
		Vector3(6.0, 0, -7.0), Vector3(8.0, 0, -4.0), Vector3(7.0, 0, 4.0),
		Vector3(-5.0, 0, 7.0), Vector3(-3.0, 0, 6.0), Vector3(2.0, 0, 7.5)
	]
	for gp in grass_patches:
		for i in 5:
			var offset := Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5))
			ModelLibrary.place_model("grass_tall", terrain_root, gp + offset, randf_range(0.6, 1.0))

	# Vaga-lumes melhorados
	_enhance_fireflies()

	# Colisores invisíveis da margem do riacho
	_add_invisible_wall(Vector3(-9.0, 0.6, 0.0), Vector3(6.5, 1.4, 3.0), -25.0)
	_add_invisible_wall(Vector3(-5.5, 0.6, 3.5), Vector3(3.0, 1.4, 2.5), -38.0)
	_add_invisible_wall(Vector3(0.5, 0.6, 8.2), Vector3(4.5, 1.4, 2.8), -48.0)
	# Limites externos suaves da clareira
	_add_invisible_wall(Vector3(0, 1.0, -12.0), Vector3(34, 3, 1.5), 0.0)
	_add_invisible_wall(Vector3(0, 1.0, 12.0), Vector3(34, 3, 1.5), 0.0)
	_add_invisible_wall(Vector3(-15.0, 1.0, 0), Vector3(1.5, 3, 28), 0.0)
	_add_invisible_wall(Vector3(15.0, 1.0, 0), Vector3(1.5, 3, 28), 0.0)

func _enhance_fireflies() -> void:
	fireflies.amount = 80
	fireflies.lifetime = 8.0
	fireflies.preprocess = 2.0
	fireflies.emitting = true
	
	var pm: ParticleProcessMaterial = fireflies.process_material
	if pm:
		pm.spread = 180.0
		pm.initial_velocity_min = 0.05
		pm.initial_velocity_max = 0.25
		pm.gravity = Vector3(0, -0.02, 0)
		pm.scale_min = 0.04
		pm.scale_max = 0.12
		pm.color = Color(1.0, 0.95, 0.4, 0.9)
		
		var grad := Gradient.new()
		grad.set_offsets(PackedFloat32Array([0.0, 0.5, 1.0]))
		grad.set_colors(PackedColorArray([
			Color(1.0, 0.9, 0.3, 0.3),
			Color(1.0, 1.0, 0.5, 1.0),
			Color(1.0, 0.8, 0.2, 0.2)
		]))
		var grad_tex := GradientTexture1D.new()
		grad_tex.gradient = grad
		pm.color_ramp = grad_tex

func _add_invisible_wall(pos: Vector3, sz: Vector3, rot_y_deg: float) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	sb.position = pos
	sb.rotation_degrees = Vector3(0, rot_y_deg, 0)
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = sz
	cs.shape = box
	sb.add_child(cs)
	terrain_root.add_child(sb)

# Colisão do chão (layer 1 - pisável)
func _add_ground_collision(pos: Vector3, sz: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	sb.position = pos
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = sz
	cs.shape = box
	sb.add_child(cs)
	terrain_root.add_child(sb)

# Colisão de água (layer 8 - intransponível)
func _add_water_collision(pos: Vector3, sz: Vector3, rot_deg: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 8
	sb.collision_mask = 0
	sb.position = pos
	sb.rotation_degrees = rot_deg
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = sz
	cs.shape = box
	sb.add_child(cs)
	terrain_root.add_child(sb)

# Colisão de obstáculos sólidos (layer 5 - árvores, pedras, barris, muros)
func _add_obstacle_collision(pos: Vector3, radius: float, height: float) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 5
	sb.collision_mask = 0
	sb.position = pos
	var cs := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	cs.shape = cylinder
	sb.add_child(cs)
	terrain_root.add_child(sb)

# Colisão de caixa para obstáculos (layer 5)
func _add_box_obstacle_collision(pos: Vector3, sz: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 5
	sb.collision_mask = 0
	sb.position = pos
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = sz
	cs.shape = box
	sb.add_child(cs)
	terrain_root.add_child(sb)