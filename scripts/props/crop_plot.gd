extends Area3D
class_name CropPlot

enum Stage { EMPTY, SEEDED, GROWING, READY }

@onready var soil_mesh: MeshInstance3D = $SoilMesh
@onready var plant_root: Node3D = $PlantRoot
@onready var water_sparkle: GPUParticles3D = $WaterSparkle
@onready var indicator_label: Label3D = $IndicatorLabel

var stage: int = Stage.EMPTY
var crop_id: String = ""
var watered: bool = false
var growth_progress: float = 0.0
var last_water_time: float = 0.0
var water_cooldown: float = 0.0

var _soil_dry_mat: ShaderMaterial
var _soil_wet_mat: ShaderMaterial
var _sway_t: float = 0.0
var _sway_offset: float = 0.0
var _seed_particles: GPUParticles3D

# Constantes para escalas visuais
const PLANT_SCALE_BASE := 1.3
const PLANT_SCALE_SEEDED := 0.5
const PLANT_SCALE_GROWING := 0.8
const PLANT_SCALE_READY := 1.3

# Tempo entre regas para plantas longas (> 60s)
const WATER_INTERVAL: float = 60.0

func _ready() -> void:
	_soil_dry_mat = MaterialLib.toon("soil_dry", Color(0.42, 0.28, 0.16), Color(0.22, 0.14, 0.08))
	_soil_wet_mat = MaterialLib.toon("soil_wet", Color(0.24, 0.15, 0.08), Color(0.12, 0.07, 0.04))
	soil_mesh.material_override = _soil_dry_mat
	
	_sway_t = randf() * TAU
	_sway_offset = randf() * TAU
	
	# Partículas de plantio
	_seed_particles = MeshFactory.make_particle_burst(Color(0.6, 0.9, 0.5), 12, 0.8, 0.8, 45.0, 0.3, 0.04, 0.08)
	_seed_particles.emitting = false
	plant_root.add_child(_seed_particles)
	
	# Configurar indicador
	indicator_label.visible = false

func setup_initial_crop(initial_crop: String, initial_stage: int, start_watered: bool = false) -> void:
	crop_id = initial_crop
	stage = initial_stage
	watered = start_watered
	last_water_time = Time.get_ticks_msec() / 1000.0 if start_watered else 0.0
	water_cooldown = 0.0
	if stage == Stage.READY:
		growth_progress = 1.0
	elif stage == Stage.GROWING:
		growth_progress = 0.6
	elif stage == Stage.SEEDED:
		growth_progress = 0.15
	_refresh_visuals()
	_update_indicator()

func advance_growth(amount: float) -> void:
	if stage == Stage.EMPTY or stage == Stage.READY:
		return
	growth_progress = minf(1.0, growth_progress + amount)
	if growth_progress >= 1.0:
		stage = Stage.READY
	elif growth_progress >= 0.45:
		stage = Stage.GROWING
	_refresh_visuals()
	_update_indicator()

func _process(delta: float) -> void:
	if water_cooldown > 0.0:
		water_cooldown -= delta
	
	if stage == Stage.SEEDED or stage == Stage.GROWING:
		if not GameState.CROP_DATA.has(crop_id):
			return
		var total_time: float = GameState.CROP_DATA[crop_id]["grow_time"]
		var mult := 2.4 if watered else 1.0
		var prev_stage := stage
		growth_progress += (delta * mult) / total_time
		if growth_progress >= 1.0:
			growth_progress = 1.0
			stage = Stage.READY
			watered = false
		elif growth_progress >= 0.45 and stage == Stage.SEEDED:
			stage = Stage.GROWING
		if stage != prev_stage:
			_refresh_visuals()
		else:
			var target_scale := lerpf(PLANT_SCALE_SEEDED, PLANT_SCALE_GROWING, growth_progress / 0.45)
			plant_root.scale = Vector3.ONE * target_scale * PLANT_SCALE_BASE
		_update_indicator()
	elif stage == Stage.READY:
		_sway_t += delta * 1.8
		var sway_amount := sin(_sway_t + _sway_offset) * 0.035
		plant_root.rotation.x = sway_amount * 0.5
		plant_root.rotation.z = sway_amount
		var pulse := sin(_sway_t * 2.0) * 0.08 + 1.0
		plant_root.scale = Vector3.ONE * PLANT_SCALE_READY * PLANT_SCALE_BASE * pulse
		indicator_label.visible = false

func _can_water() -> bool:
	if stage == Stage.EMPTY or stage == Stage.READY:
		return false
	if not watered:
		return true
	var total_time: float = GameState.CROP_DATA[crop_id]["grow_time"]
	if total_time <= 60.0:
		return false
	if water_cooldown <= 0.0:
		return true
	return false

func _get_water_cooldown_remaining() -> float:
	if stage == Stage.EMPTY or stage == Stage.READY:
		return 0.0
	if not watered:
		return 0.0
	var total_time: float = GameState.CROP_DATA[crop_id]["grow_time"]
	if total_time <= 60.0:
		return 0.0
	return maxf(0.0, water_cooldown)

func _get_time_to_harvest() -> float:
	if stage == Stage.EMPTY or stage == Stage.READY:
		return 0.0
	if not GameState.CROP_DATA.has(crop_id):
		return 0.0
	var total_time: float = GameState.CROP_DATA[crop_id]["grow_time"]
	var mult := 2.4 if watered else 1.0
	var remaining_progress := 1.0 - growth_progress
	return (remaining_progress * total_time) / mult

func can_interact() -> bool:
	return true

func get_interaction_prompt() -> Dictionary:
	if stage == Stage.READY:
		return {"label": "Colher", "color": Color(0.38, 0.92, 0.48), "has_target": true}
	var tool := GameState.get_selected_tool()
	if stage == Stage.EMPTY:
		if tool == "staff":
			return {"label": "Selecionar Semente", "color": Color(0.65, 0.65, 0.72), "has_target": true}
		return {"label": "Plantar", "color": Color(0.95, 0.78, 0.30), "has_target": true}
	if _can_water():
		var cd := _get_water_cooldown_remaining()
		if cd > 0.0:
			return {"label": "Regar em %.0fs" % cd, "color": Color(0.32, 0.85, 1.0), "has_target": true}
		return {"label": "Regar", "color": Color(0.32, 0.85, 1.0), "has_target": true}
	var pct := int(growth_progress * 100.0)
	var time_left := _get_time_to_harvest()
	if time_left > 60.0:
		return {"label": "Crescendo (%d%%) - %.0fm" % [pct, time_left / 60.0], "color": Color(0.68, 0.88, 0.56), "has_target": true}
	else:
		return {"label": "Crescendo (%d%%) - %.0fs" % [pct, time_left], "color": Color(0.68, 0.88, 0.56), "has_target": true}

func interact(_player: Node) -> void:
	if stage == Stage.READY:
		_harvest()
		return

	var tool := GameState.get_selected_tool()
	if stage == Stage.EMPTY:
		if tool == "staff":
			GameState.toast_requested.emit("Escolha uma semente na barra inferior para plantar!", Color(1.0, 0.82, 0.38))
			return
		if GameState.consume_seed(tool):
			_plant_seed(tool)
		else:
			GameState.toast_requested.emit("Sem sementes de %s! Compre na mochila." % GameState.CROP_DATA[tool]["name"], Color(1.0, 0.55, 0.45))
		return

	if _can_water():
		_water()

func _plant_seed(crop: String) -> void:
	crop_id = crop
	stage = Stage.SEEDED
	growth_progress = 0.05
	watered = false
	last_water_time = 0.0
	water_cooldown = 0.0
	_refresh_visuals()
	_update_indicator()
	_play_plant_effect()
	GameState.toast_requested.emit("Plantou %s!" % GameState.CROP_DATA[crop_id]["name"], GameState.CROP_DATA[crop_id]["color"])

func _water() -> void:
	watered = true
	last_water_time = Time.get_ticks_msec() / 1000.0
	var total_time: float = GameState.CROP_DATA[crop_id]["grow_time"]
	if total_time > 60.0:
		water_cooldown = WATER_INTERVAL
	_refresh_visuals()
	_update_indicator()
	GameState.toast_requested.emit("Planta regada! (Crescimento 2.4x%s)" % ["" if total_time <= 60.0 else ", próxima rega em 60s"], Color(0.34, 0.88, 1.0))

func _harvest() -> void:
	var cname: String = GameState.CROP_DATA[crop_id]["name"]
	var qty := 2 if watered else 1
	GameState.add_crop(crop_id, qty)
	GameState.add_seed(crop_id, 1)
	GameState.toast_requested.emit("Colheu %dx %s (+1 semente)!" % [qty, cname], GameState.CROP_DATA[crop_id]["color"])
	
	var harvest_particles := MeshFactory.make_particle_burst(GameState.CROP_DATA[crop_id]["color"], 18, 1.0, 1.5, 60.0, 0.4, 0.06, 0.12)
	harvest_particles.position = Vector3(0, 0.3, 0)
	plant_root.add_child(harvest_particles)
	
	stage = Stage.EMPTY
	crop_id = ""
	watered = false
	growth_progress = 0.0
	last_water_time = 0.0
	water_cooldown = 0.0
	_refresh_visuals()
	_update_indicator()

func _play_plant_effect() -> void:
	_seed_particles.emitting = true
	var tw := create_tween()
	tw.tween_callback(func(): _seed_particles.emitting = false)
	tw.tween_interval(0.3)

func _refresh_visuals() -> void:
	soil_mesh.material_override = _soil_wet_mat if watered else _soil_dry_mat
	water_sparkle.emitting = watered

	for c in plant_root.get_children():
		if c != _seed_particles:
			c.visible = false
			c.queue_free()

	if stage == Stage.EMPTY or crop_id.is_empty():
		plant_root.scale = Vector3.ONE * PLANT_SCALE_BASE
		plant_root.rotation = Vector3.ZERO
		return

	var mat_leaf := MaterialLib.toon("crop_leaf", Color(0.28, 0.72, 0.28), Color(0.14, 0.38, 0.16), Color.BLACK, 0.0, 0.04)
	var mat_stem := MaterialLib.toon("crop_stem", Color(0.24, 0.55, 0.22), Color(0.12, 0.28, 0.12))
	var mat_glow_leaf := MaterialLib.toon("crop_glow_leaf", Color(0.35, 0.85, 0.35), Color(0.18, 0.45, 0.18), Color(0.3, 0.9, 0.3), 0.15, 0.04)

	if stage == Stage.SEEDED:
		MeshFactory.add_sphere(plant_root, 0.09, 0.09, Vector3(0, 0.05, 0), mat_leaf)
		for i in 3:
			var ang := float(i) * TAU / 3.0 + 0.5
			MeshFactory.add_box(plant_root, Vector3(0.06, 0.16, 0.025), 
				Vector3(cos(ang) * 0.05, 0.12, sin(ang) * 0.05), mat_leaf, Vector3(15, rad_to_deg(ang), 25))
		plant_root.scale = Vector3.ONE * PLANT_SCALE_SEEDED * PLANT_SCALE_BASE
		return

	var base_h := 0.35
	var scale_mult := 1.0
	if stage == Stage.GROWING:
		scale_mult = PLANT_SCALE_GROWING
	else:
		scale_mult = PLANT_SCALE_READY
	
	plant_root.scale = Vector3.ONE * scale_mult * PLANT_SCALE_BASE

	match crop_id:
		"lunar_root":
			_build_lunar_root(mat_leaf, mat_stem, base_h)
		"star_flower":
			_build_star_flower(mat_leaf, mat_stem, base_h)
		"mana_herb":
			_build_mana_herb(mat_leaf, mat_stem, base_h)
		"sun_tomato":
			_build_sun_tomato(mat_leaf, mat_stem, base_h)

func _update_indicator() -> void:
	if stage == Stage.EMPTY or crop_id.is_empty():
		indicator_label.visible = false
		return
	
	if stage == Stage.READY:
		indicator_label.visible = false
		return
	
	var can_water_now := _can_water()
	var cd := _get_water_cooldown_remaining()
	var time_left := _get_time_to_harvest()
	
	if can_water_now:
		indicator_label.text = "[color=#52e8ff]💧 REGAR AGORA[/color]"
		indicator_label.visible = true
	elif cd > 0.0:
		indicator_label.text = "[color=#88aaff]💧 Próxima rega: %.0fs[/color]\n[color=#aaffaa]🌱 Colheita em: %s[/color]" % [cd, _format_time(time_left)]
		indicator_label.visible = true
	else:
		indicator_label.text = "[color=#aaffaa]🌱 Colheita em: %s[/color]" % _format_time(time_left)
		indicator_label.visible = true

func _format_time(seconds: float) -> String:
	if seconds >= 60.0:
		var mins := int(seconds / 60.0)
		var secs := int(fmod(seconds, 60.0))
		return "%dm %ds" % [mins, secs]
	else:
		return "%ds" % int(seconds)

func _build_lunar_root(mat_leaf: ShaderMaterial, mat_stem: ShaderMaterial, base_h: float) -> void:
	var root_mat := MaterialLib.toon("lunar_bulb", Color(0.92, 0.74, 0.46), Color(0.54, 0.36, 0.20), Color(0.95, 0.78, 0.42), 0.3)
	var root_glow := MaterialLib.crystal("lunar_root_glow", Color(0.95, 0.78, 0.42), Color(1.0, 0.9, 0.6), 0.0, 1.2)
	var mat_glow_leaf := MaterialLib.toon("lunar_leaf_glow", Color(0.55, 0.85, 0.45), Color(0.25, 0.5, 0.2), Color(0.6, 1.0, 0.4), 0.5)
	
	MeshFactory.add_sphere(plant_root, 0.22, 0.28, Vector3(0, base_h * 0.35, 0), root_mat)
	MeshFactory.add_sphere(plant_root, 0.18, 0.15, Vector3(0, base_h * 0.6, 0), root_glow)
	
	for i in 6:
		var ang := float(i) * TAU / 6.0
		var leaf_len := 0.42
		var leaf_w := 0.1
		MeshFactory.add_box(plant_root, Vector3(leaf_w, leaf_len, 0.035), 
			Vector3(cos(ang) * 0.12, base_h * 0.5 + leaf_len * 0.5, sin(ang) * 0.12), 
			mat_glow_leaf if stage == Stage.READY else mat_leaf, 
			Vector3(25, rad_to_deg(ang), 15))
		MeshFactory.add_box(plant_root, Vector3(leaf_w * 0.7, leaf_len * 0.7, 0.025), 
			Vector3(cos(ang + 0.3) * 0.18, base_h * 0.35, sin(ang + 0.3) * 0.18), 
			mat_leaf, Vector3(30, rad_to_deg(ang), -10))

func _build_star_flower(mat_leaf: ShaderMaterial, mat_stem: ShaderMaterial, base_h: float) -> void:
	var petal_mat := MaterialLib.toon("star_petal", Color(1.0, 0.88, 0.26), Color(0.70, 0.45, 0.10), Color(1.0, 0.9, 0.25), 0.8)
	var petal_glow := MaterialLib.crystal("star_petal_glow", Color(1.0, 0.9, 0.3), Color(1.0, 1.0, 0.6), 0.0, 1.5)
	var center_mat := MaterialLib.glow_unshaded("star_center", Color(1.0, 0.95, 0.3), 2.0)
	
	MeshFactory.add_cylinder(plant_root, 0.04, 0.05, base_h * 0.7, Vector3(0, base_h * 0.35, 0), mat_stem, 10)
	
	for i in 4:
		var ang := float(i) * TAU / 4.0 + 0.4
		MeshFactory.add_box(plant_root, Vector3(0.08, 0.22, 0.03), 
			Vector3(cos(ang) * 0.15, base_h * 0.18, sin(ang) * 0.15), 
			mat_leaf, Vector3(10, rad_to_deg(ang), 20))
	
	for layer in 2:
		var petal_count := 5 + layer
		var petal_size := 0.16 - layer * 0.02
		var petal_h := base_h * 0.85 + layer * 0.05
		for i in petal_count:
			var ang := float(i) * TAU / petal_count
			MeshFactory.add_box(plant_root, Vector3(petal_size * 0.7, 0.025, petal_size * 1.3), 
				Vector3(cos(ang) * (0.14 - layer * 0.02), petal_h, sin(ang) * (0.14 - layer * 0.02)), 
				petal_glow if (stage == Stage.READY and layer == 0) else petal_mat, 
				Vector3(0, -rad_to_deg(ang), 0))
	
	MeshFactory.add_sphere(plant_root, 0.1, 0.12, Vector3(0, base_h * 0.95, 0), center_mat)

func _build_mana_herb(mat_leaf: ShaderMaterial, mat_stem: ShaderMaterial, base_h: float) -> void:
	var herb_mat := MaterialLib.crystal("mana_herb_glow", Color(0.20, 0.76, 1.0), Color(0.45, 0.94, 1.0), 0.4, 1.6)
	var herb_core := MaterialLib.crystal("mana_herb_core", Color(0.15, 0.6, 0.95), Color(0.4, 0.9, 1.0), 1.57, 2.0)
	
	MeshFactory.add_cylinder(plant_root, 0.035, 0.045, base_h * 0.85, Vector3(0, base_h * 0.42, 0), mat_stem, 8)
	
	var stem_count := 7
	for i in stem_count:
		var ang := float(i) * TAU / stem_count
		var stem_h := base_h * (0.7 + randf() * 0.25)
		var offset_x := cos(ang) * 0.11
		var offset_z := sin(ang) * 0.11
		MeshFactory.add_capsule(plant_root, 0.045, stem_h, 
			Vector3(offset_x, stem_h * 0.5 + 0.05, offset_z), 
			herb_mat if i % 2 == 0 else herb_core, 
			Vector3(15 + randf() * 10, rad_to_deg(ang), 10 + randf() * 10))
	
	if stage == Stage.READY:
		var mana_particles := MeshFactory.make_particle_burst(Color(0.3, 0.85, 1.0), 8, 2.0, 0.3, 20.0, -0.1, 0.03, 0.06)
		mana_particles.position = Vector3(0, base_h * 0.95, 0)
		mana_particles.emitting = true
		plant_root.add_child(mana_particles)

func _build_sun_tomato(mat_leaf: ShaderMaterial, mat_stem: ShaderMaterial, base_h: float) -> void:
	var tom_mat := MaterialLib.toon("sun_tomato_fruit", Color(0.96, 0.28, 0.22), Color(0.52, 0.12, 0.12))
	var tom_glow := MaterialLib.glow_unshaded("sun_tomato_glow", Color(1.0, 0.4, 0.2), 1.2)
	var stake_mat := MaterialLib.toon("tomato_stake", Color(0.48, 0.30, 0.16), Color(0.24, 0.14, 0.08))
	
	MeshFactory.add_cylinder(plant_root, 0.025, 0.03, base_h * 1.1, Vector3(0.08, base_h * 0.55, 0), stake_mat, 6)
	MeshFactory.add_cylinder(plant_root, 0.03, 0.04, base_h * 0.75, Vector3(0, base_h * 0.37, 0), mat_stem, 8)
	
	for i in 5:
		var ang := float(i) * TAU / 5.0 + 0.3
		var leaf_y := base_h * 0.25 + float(i) * 0.12
		MeshFactory.add_box(plant_root, Vector3(0.12, 0.2, 0.04), 
			Vector3(cos(ang) * 0.16, leaf_y, sin(ang) * 0.16), 
			mat_leaf, Vector3(12, rad_to_deg(ang), 18))
	
	var tomato_positions := [
		Vector3(-0.12, base_h * 0.55, 0.1),
		Vector3(0.1, base_h * 0.68, -0.08),
		Vector3(-0.05, base_h * 0.45, -0.12)
	]
	for idx in tomato_positions.size():
		var tp: Vector3 = tomato_positions[idx]
		var size: float = 0.13 + idx * 0.015
		MeshFactory.add_sphere(plant_root, size, size * 1.3, tp, 
			tom_glow if stage == Stage.READY else tom_mat)
		MeshFactory.add_cylinder(plant_root, 0.012, 0.012, 0.08, tp + Vector3(0, size * 1.1, 0), mat_stem, 4)