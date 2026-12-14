extends Node3D
class_name FarmingZone

const PLOT_SCENE := preload("res://scenes/props/crop_plot.tscn")
const PLOT_SIZE := 1.35
const BED_ROWS := 3
const BED_COLS := 4
const BED_SPACING := 1.55
const PATH_WIDTH := 1.6
const BED_HEIGHT := 0.28

@onready var visual_root: Node3D = $VisualRoot
@onready var plots_root: Node3D = $PlotsRoot

var all_plots: Array[Node3D] = []

func _ready() -> void:
	_build_beds_and_decor()
	_spawn_plots()

func _build_beds_and_decor() -> void:
	var mat_wood := MaterialLib.toon("bed_wood", Color(0.52, 0.34, 0.18), Color(0.28, 0.16, 0.09))
	var mat_dirt_bed := MaterialLib.toon("bed_base_dirt", Color(0.34, 0.22, 0.13), Color(0.18, 0.11, 0.07))
	var mat_path := MaterialLib.toon("farm_path", Color(0.76, 0.62, 0.42), Color(0.48, 0.36, 0.25))
	var mat_stone := MaterialLib.toon("farm_stone", Color(0.52, 0.54, 0.58), Color(0.28, 0.30, 0.36))
	var mat_iron := MaterialLib.toon("barrel_iron", Color(0.22, 0.22, 0.26), Color(0.09, 0.09, 0.12))
	var mat_crys_p := MaterialLib.crystal("farm_crys_p", Color(0.68, 0.28, 0.95), Color(0.88, 0.55, 1.0), 0.2, 1.8)
	var mat_crys_c := MaterialLib.crystal("farm_crys_c", Color(0.20, 0.78, 0.98), Color(0.45, 0.96, 1.0), 1.6, 1.8)
	var mat_moss := MaterialLib.toon("farm_moss", Color(0.28, 0.52, 0.22), Color(0.14, 0.28, 0.12))

	var bed_width := BED_COLS * BED_SPACING + 0.4
	var bed_depth := BED_ROWS * BED_SPACING + 0.4
	var border_thick := 0.16
	var border_height := 0.36

	# Base de terra do canteiro - procedural (flat)
	var bed := Node3D.new()
	bed.position = Vector3(0.2, 0, 0)
	visual_root.add_child(bed)
	
	MeshFactory.add_box(bed, Vector3(bed_width, BED_HEIGHT, bed_depth), Vector3(0, BED_HEIGHT * 0.5, 0), mat_dirt_bed)
	
	# Bordas de madeira - procedural (simple boxes)
	MeshFactory.add_box(bed, Vector3(bed_width + border_thick * 2, border_height, border_thick), Vector3(0, border_height * 0.5, -bed_depth * 0.5), mat_wood)
	MeshFactory.add_box(bed, Vector3(bed_width + border_thick * 2, border_height, border_thick), Vector3(0, border_height * 0.5, bed_depth * 0.5), mat_wood)
	MeshFactory.add_box(bed, Vector3(border_thick, border_height, bed_depth + border_thick * 2), Vector3(-bed_width * 0.5, border_height * 0.5, 0), mat_wood)
	MeshFactory.add_box(bed, Vector3(border_thick, border_height, bed_depth + border_thick * 2), Vector3(bed_width * 0.5, border_height * 0.5, 0), mat_wood)
	
	# Cantos decorativos de madeira - procedural
	for cx in [-1, 1]:
		for cz in [-1, 1]:
			MeshFactory.add_cylinder(bed, 0.12, 0.14, border_height + 0.04, 
				Vector3(cx * (bed_width * 0.5 + border_thick * 0.5), border_height * 0.5, cz * (bed_depth * 0.5 + border_thick * 0.5)), 
				mat_wood, 8)

	# Caminho de terra batida levando ao canteiro (procedural)
	MeshFactory.add_box(visual_root, Vector3(bed_width + 0.4, 0.04, 2.5), Vector3(0.2, 0.02, bed_depth * 0.5 + 1.25), mat_path)

	# Barris decorativos - use REAL barrel models
	var barrel_positions := [
		Vector3(-bed_width * 0.5 - 0.7, 0, -bed_depth * 0.5 - 0.3),
		Vector3(-bed_width * 0.5 - 0.7, 0, bed_depth * 0.5 + 0.3),
	]
	for bp in barrel_positions:
		ModelLibrary.place_model("barrel_apples", visual_root, bp + Vector3(0, 0.42, 0), 0.85)
		# Anéis de ferro - procedural
		MeshFactory.add_torus(visual_root, 0.35, 0.4, bp + Vector3(0, 0.22, 0), mat_iron, Vector3(90, 0, 0))
		MeshFactory.add_torus(visual_root, 0.37, 0.42, bp + Vector3(0, 0.68, 0), mat_iron, Vector3(90, 0, 0))
		# Cristais nos barris - procedural
		MeshFactory.add_cylinder(visual_root, 0.025, 0.14, 0.5, bp + Vector3(-0.1, 0.95, 0.05), mat_crys_p, 6, Vector3(12, 0, 14))
		MeshFactory.add_cylinder(visual_root, 0.025, 0.12, 0.42, bp + Vector3(0.12, 0.92, -0.06), mat_crys_c, 6, Vector3(-10, 0, -18))

	# Pedras com musgo e cristais - use REAL rock models
	var stone_positions := [
		Vector3(bed_width * 0.5 + 0.9, 0, -bed_depth * 0.5 - 0.2),
		Vector3(bed_width * 0.5 + 1.2, 0, -bed_depth * 0.5 + 0.5),
		Vector3(bed_width * 0.5 + 0.9, 0, bed_depth * 0.5 + 0.2),
		Vector3(bed_width * 0.5 + 1.2, 0, bed_depth * 0.5 - 0.5),
		Vector3(-bed_width * 0.5 - 1.2, 0, -bed_depth * 0.5),
		Vector3(-bed_width * 0.5 - 1.5, 0, bed_depth * 0.5)
	]
	for sp in stone_positions:
		ModelLibrary.place_model("rock_medium", visual_root, sp, 0.7, Vector3(0, randf() * 360, 0))
		# Cristais nas pedras - procedural
		MeshFactory.add_cylinder(visual_root, 0.025, 0.25, 1.05, sp + Vector3(-0.1, 0.75, 0), mat_crys_p, 6, Vector3(12, 0, -15))
		MeshFactory.add_cylinder(visual_root, 0.025, 0.2, 0.85, sp + Vector3(0.2, 0.65, 0.2), mat_crys_c, 6, Vector3(-15, 0, 18))
		# Musgo nas pedras - use REAL moss model
		ModelLibrary.place_model("moss_1", visual_root, sp + Vector3(0.3, 0.5, 0.2), 0.2)

	# Lanternas de jardim - use REAL lantern model
	var lantern_positions := [
		Vector3(-bed_width * 0.5 - 0.3, 0, -bed_depth * 0.5 - 0.8),
		Vector3(-bed_width * 0.5 - 0.3, 0, bed_depth * 0.5 + 0.8),
		Vector3(bed_width * 0.5 + 0.3, 0, -bed_depth * 0.5 - 0.8),
		Vector3(bed_width * 0.5 + 0.3, 0, bed_depth * 0.5 + 0.8)
	]
	for lp in lantern_positions:
		var lantern := Node3D.new()
		lantern.position = lp
		visual_root.add_child(lantern)
		# Poste de ferro - procedural
		MeshFactory.add_cylinder(lantern, 0.02, 0.02, 1.1, Vector3(0, 0.55, 0), mat_iron, 6)
		# Caixa da lanterna - procedural
		MeshFactory.add_box(lantern, Vector3(0.28, 0.22, 0.28), Vector3(0, 1.2, 0), mat_wood)
		# Luz - procedural
		MeshFactory.add_sphere(lantern, 0.13, 0.14, Vector3(0, 1.32, 0), 
			MaterialLib.glow_unshaded("lantern_light_" + str(lp), Color(1.0, 0.82, 0.35), 1.8))
		var light := OmniLight3D.new()
		light.position = Vector3(0, 1.35, 0)
		light.light_color = Color(1.0, 0.78, 0.3)
		light.light_energy = 1.2
		light.omni_range = 3.5
		lantern.add_child(light)

	# Arbustos decorativos nas laterais - use REAL bush models
	var bush_positions := [
		Vector3(-bed_width * 0.5 - 1.5, 0, -bed_depth * 0.5 - 1.0),
		Vector3(-bed_width * 0.5 - 1.5, 0, bed_depth * 0.5 + 1.0),
		Vector3(bed_width * 0.5 + 1.5, 0, -bed_depth * 0.5 - 1.0),
		Vector3(bed_width * 0.5 + 1.5, 0, bed_depth * 0.5 + 1.0),
	]
	for bp in bush_positions:
		var bush_type = randi() % 2
		var bush_key = "bush_berry" if bush_type == 0 else "shrub_green"
		ModelLibrary.place_model(bush_key, visual_root, bp, randf_range(0.8, 1.2), Vector3(0, randf() * 360, 0))

func _spawn_plots() -> void:
	var presets := [
		{"crop": "lunar_root", "stage": 3, "water": true},
		{"crop": "star_flower", "stage": 3, "water": true},
		{"crop": "mana_herb", "stage": 2, "water": true},
		{"crop": "lunar_root", "stage": 2, "water": false},
		{"crop": "sun_tomato", "stage": 3, "water": true},
		{"crop": "sun_tomato", "stage": 2, "water": false},
		{"crop": "", "stage": 0, "water": false},
		{"crop": "", "stage": 0, "water": false},
		{"crop": "star_flower", "stage": 2, "water": true},
		{"crop": "mana_herb", "stage": 3, "water": true},
		{"crop": "lunar_root", "stage": 1, "water": false},
		{"crop": "", "stage": 0, "water": false}
	]
	
	var bed_width := BED_COLS * BED_SPACING + 0.4
	var bed_depth := BED_ROWS * BED_SPACING + 0.4
	var start_x := -(BED_COLS - 1) * BED_SPACING * 0.5
	var start_z := -(BED_ROWS - 1) * BED_SPACING * 0.5
	
	var idx := 0
	for row in range(BED_ROWS):
		for col in range(BED_COLS):
			var plot := PLOT_SCENE.instantiate() as Node3D
			plot.position = Vector3(0.2 + start_x + col * BED_SPACING, 0.24 + BED_HEIGHT, start_z + row * BED_SPACING)
			plots_root.add_child(plot)
			all_plots.append(plot)
			
			if idx < presets.size():
				var p: Dictionary = presets[idx]
				if p["crop"] != "":
					plot.setup_initial_crop(p["crop"], p["stage"], p["water"])
			idx += 1

func advance_all_plots(amount: float) -> void:
	for p in all_plots:
		if is_instance_valid(p) and p.has_method("advance_growth"):
			p.advance_growth(amount)

func get_plot_count() -> int:
	return all_plots.size()