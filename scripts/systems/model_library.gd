extends RefCounted
class_name ModelLibrary

##
# Model Library - Loads .glb models, calculates AABB, auto-scales to target height,
# and aligns base exactly at Y=0. All models from res://assets/models/
##

# Model registry: key -> {path, category, default_height}
# Paths must match actual files in res://assets/models/<category>/
static var _model_registry: Dictionary = {
	# TREES
	"tree_large": {"path": "res://assets/models/nature/em_tree1a_pre.glb", "category": "nature", "default_height": 6.0},
	"tree_medium": {"path": "res://assets/models/nature/em_tree2a_pre.glb", "category": "nature", "default_height": 5.0},
	"tree_small": {"path": "res://assets/models/nature/em_tree3a_pre.glb", "category": "nature", "default_height": 4.0},
	"tree_swamp": {"path": "res://assets/models/witch_props/ea_swamp_tree6.glb", "category": "witch_props", "default_height": 7.0},
	"tree_swamp_moss": {"path": "res://assets/models/witch_props/ea_swamp_tree5_moss_01a.glb", "category": "witch_props", "default_height": 7.0},

	
	# ROCKS & STONES
	"rock_large": {"path": "res://assets/models/nature/ea_env_rock_01a_pre.glb", "category": "nature", "default_height": 1.5},
	"rock_medium": {"path": "res://assets/models/nature/ea_env_rock_02a_pre.glb", "category": "nature", "default_height": 1.0},
	"rock_small": {"path": "res://assets/models/nature/ea_env_rock_19_pre.glb", "category": "nature", "default_height": 0.6},
	"rock_moss": {"path": "res://assets/models/witch_props/ea_swamp_rock_big_moss_01a.glb", "category": "witch_props", "default_height": 1.8},
	"stone_pile": {"path": "res://assets/models/nature/ea_env_stone_01_pre.glb", "category": "nature", "default_height": 0.8},
	
	# BUSHES & SHRUBS
	"bush_berry": {"path": "res://assets/models/nature/ea_m_env_bush_berry_dome_01a_pre.glb", "category": "nature", "default_height": 1.2},
	"bush_leaf_cluster": {"path": "res://assets/models/nature/ea_m_env_bush_leaf_cluster_large_01ax_pre.glb", "category": "nature", "default_height": 1.5},
	"shrub_dry": {"path": "res://assets/models/nature/ea_m_env_dry_shrub_01a_pre.glb", "category": "nature", "default_height": 0.8},
	"shrub_green": {"path": "res://assets/models/nature/ea_m_env_shrub_01a_pre.glb", "category": "nature", "default_height": 1.0},
	
	# FLOWERS
	"flower_1": {"path": "res://assets/models/nature/ea_m_env_flower_01a_pre.glb", "category": "nature", "default_height": 0.4},
	"flower_2": {"path": "res://assets/models/nature/ea_m_env_flower_02a_pre.glb", "category": "nature", "default_height": 0.5},
	"flower_cluster": {"path": "res://assets/models/nature/ea_m_env_flower_cluster_01a_pre.glb", "category": "nature", "default_height": 0.5},
	
	# GRASS
	"grass_short": {"path": "res://assets/models/nature/ea_m_env_grass_01a_pre.glb", "category": "nature", "default_height": 0.3},
	"grass_tall": {"path": "res://assets/models/nature/ea_m_env_tall_grass_01a_pre.glb", "category": "nature", "default_height": 0.8},
	"dry_grass": {"path": "res://assets/models/nature/ea_m_env_dry_tall_grass_01a_pre.glb", "category": "nature", "default_height": 0.6},
	
	# FENCES (nature)
	"fence_wood": {"path": "res://assets/models/nature/ea_env_wood_fence_03_pre.glb", "category": "nature", "default_height": 1.2},
	"fence_rock": {"path": "res://assets/models/nature/ea_env_rock_fence_02_pre.glb", "category": "nature", "default_height": 1.0},
	
	# BARRELS & CRATES
	"barrel": {"path": "res://assets/models/fantasy/barrel.glb", "category": "fantasy", "default_height": 0.9},
	"barrel_apples": {"path": "res://assets/models/fantasy/barrel_apples.glb", "category": "fantasy", "default_height": 0.9},
	"crate_wooden": {"path": "res://assets/models/fantasy/crate_wooden.glb", "category": "fantasy", "default_height": 0.6},
	"crate_metal": {"path": "res://assets/models/fantasy/crate_metal.glb", "category": "fantasy", "default_height": 0.6},
	
	# FURNITURE
	"bed": {"path": "res://assets/models/fantasy/bed_twin1.glb", "category": "fantasy", "default_height": 0.8},
	"bench": {"path": "res://assets/models/fantasy/bench.glb", "category": "fantasy", "default_height": 0.5},
	"chair": {"path": "res://assets/models/fantasy/chair_1.glb", "category": "fantasy", "default_height": 0.9},
	"table": {"path": "res://assets/models/fantasy/table_large.glb", "category": "fantasy", "default_height": 0.8},
	"stool": {"path": "res://assets/models/fantasy/stool.glb", "category": "fantasy", "default_height": 0.5},
	"workbench": {"path": "res://assets/models/fantasy/workbench.glb", "category": "fantasy", "default_height": 0.9},
	"bookcase": {"path": "res://assets/models/fantasy/bookcase_2.glb", "category": "fantasy", "default_height": 2.0},
	"shelf_simple": {"path": "res://assets/models/fantasy/shelf_simple.glb", "category": "fantasy", "default_height": 1.5},
	"shelf_arch": {"path": "res://assets/models/fantasy/shelf_arch.glb", "category": "fantasy", "default_height": 1.8},
	
	# LIGHTING & DECOR
	"lantern_wall": {"path": "res://assets/models/fantasy/lantern_wall.glb", "category": "fantasy", "default_height": 0.6},
	"candle_1": {"path": "res://assets/models/fantasy/candle_1.glb", "category": "fantasy", "default_height": 0.3},
	"candle_2": {"path": "res://assets/models/fantasy/candle_2.glb", "category": "fantasy", "default_height": 0.3},
	"candle_stick": {"path": "res://assets/models/fantasy/candle_stick.glb", "category": "fantasy", "default_height": 0.4},
	"candle_stick_triple": {"path": "res://assets/models/fantasy/candle_stick_triple.glb", "category": "fantasy", "default_height": 0.5},
	"chandelier": {"path": "res://assets/models/fantasy/chandelier.glb", "category": "fantasy", "default_height": 0.6},
	"torch": {"path": "res://assets/models/fantasy/torch_metal.glb", "category": "fantasy", "default_height": 1.0},
	
	# POTIONS & BOTTLES
	"bottle": {"path": "res://assets/models/fantasy/bottle_1.glb", "category": "fantasy", "default_height": 0.3},
	"potion_1": {"path": "res://assets/models/fantasy/potion_1.glb", "category": "fantasy", "default_height": 0.25},
	"potion_2": {"path": "res://assets/models/fantasy/potion_2.glb", "category": "fantasy", "default_height": 0.25},
	"potion_4": {"path": "res://assets/models/fantasy/potion_4.glb", "category": "fantasy", "default_height": 0.25},
	"small_bottle": {"path": "res://assets/models/fantasy/small_bottle.glb", "category": "fantasy", "default_height": 0.15},
	"vase": {"path": "res://assets/models/fantasy/vase_2.glb", "category": "fantasy", "default_height": 0.4},
	
	# BOOKS & SCROLLS
	"book_single": {"path": "res://assets/models/fantasy/book_5.glb", "category": "fantasy", "default_height": 0.1},
	"book_stack": {"path": "res://assets/models/fantasy/book_stack_1.glb", "category": "fantasy", "default_height": 0.2},
	"book_group": {"path": "res://assets/models/fantasy/book_group_medium_1.glb", "category": "fantasy", "default_height": 0.3},
	"book_stand": {"path": "res://assets/models/fantasy/book_stand.glb", "category": "fantasy", "default_height": 0.4},
	"scroll": {"path": "res://assets/models/fantasy/scroll_1.glb", "category": "fantasy", "default_height": 0.15},
	
	# ALCHEMY & MAGIC
	"cauldron": {"path": "res://assets/models/fantasy/cauldron.glb", "category": "fantasy", "default_height": 0.8},
	"anvil": {"path": "res://assets/models/fantasy/anvil.glb", "category": "fantasy", "default_height": 0.6},
	"weapon_stand": {"path": "res://assets/models/fantasy/weapon_stand.glb", "category": "fantasy", "default_height": 1.5},
	
	# FARMING
	"farm_bed_mud": {"path": "res://assets/models/farming/ea_m_env_field_mud_01a_pre.glb", "category": "farming", "default_height": 0.3},
	"farm_path_mud": {"path": "res://assets/models/farming/ea_m_env_road_mud_01a_pre.glb", "category": "farming", "default_height": 0.2},
	"hay_bale_round": {"path": "res://assets/models/farming/ea_m_hay_bale_dry_01a_pre.glb", "category": "farming", "default_height": 1.0},
	"hay_bale_square": {"path": "res://assets/models/farming/ea_m_hay_bale_square_dry_01a_pre.glb", "category": "farming", "default_height": 0.8},
	"pumpkin": {"path": "res://assets/models/farming/ea_prop_vegetable_pumpkin_01a_pre.glb", "category": "farming", "default_height": 0.4},
	
	# WITCH PROPS - MUSHROOMS/FUNGI
	"mushroom_1": {"path": "res://assets/models/witch_props/ea_swamp_fungus_01a.glb", "category": "witch_props", "default_height": 0.5},
	"mushroom_2": {"path": "res://assets/models/witch_props/ea_swamp_fungus_02a.glb", "category": "witch_props", "default_height": 0.6},
	"mushroom_3": {"path": "res://assets/models/witch_props/ea_swamp_fungus_03a.glb", "category": "witch_props", "default_height": 0.7},
	"mushroom_4": {"path": "res://assets/models/witch_props/ea_swamp_fungus_04a.glb", "category": "witch_props", "default_height": 0.8},
	
	# WITCH PROPS - MOSS
	"moss_1": {"path": "res://assets/models/witch_props/ea_swamp_moss_01a.glb", "category": "witch_props", "default_height": 0.2},
	"moss_2": {"path": "res://assets/models/witch_props/ea_swamp_moss_01c.glb", "category": "witch_props", "default_height": 0.25},
	
	# WITCH PROPS - ROOTS
	"root_large": {"path": "res://assets/models/witch_props/ea_swamp_root_01a.glb", "category": "witch_props", "default_height": 1.5},
	"root_medium": {"path": "res://assets/models/witch_props/ea_swamp_root_02a.glb", "category": "witch_props", "default_height": 1.0},
	"root_moss": {"path": "res://assets/models/witch_props/ea_swamp_root_moss_01a.glb", "category": "witch_props", "default_height": 1.2},
	
	# WITCH PROPS - LEAVES/FRUITS/LIANAS
	"leaf_swamp": {"path": "res://assets/models/witch_props/ea_swamp_leaf_01a.glb", "category": "witch_props", "default_height": 0.3},
	"fruit_swamp": {"path": "res://assets/models/witch_props/ea_swamp_fruit_01a.glb", "category": "witch_props", "default_height": 0.2},
	"liana": {"path": "res://assets/models/witch_props/ea_swamp_liana_01a.glb", "category": "witch_props", "default_height": 2.0},
	
	# VILLAGE BUILDING PARTS
	"wall_plaster": {"path": "res://assets/models/village/wall_plaster_straight.glb", "category": "village", "default_height": 2.5},
	"wall_uneven_brick": {"path": "res://assets/models/village/wall_uneven_brick_straight.glb", "category": "village", "default_height": 2.5},
	"wall_plaster_door": {"path": "res://assets/models/village/wall_plaster_door_round.glb", "category": "village", "default_height": 2.5},
	"wall_plaster_window": {"path": "res://assets/models/village/wall_plaster_window_wide_round.glb", "category": "village", "default_height": 2.0},
	"roof_round_tiles": {"path": "res://assets/models/village/roof_round_tiles_6x6.glb", "category": "village", "default_height": 0.5},
	"roof_wooden": {"path": "res://assets/models/village/roof_wooden_2x1.glb", "category": "village", "default_height": 0.4},
	"door_round": {"path": "res://assets/models/village/door_1_round.glb", "category": "village", "default_height": 2.0},
	"door_flat": {"path": "res://assets/models/village/door_1_flat.glb", "category": "village", "default_height": 2.0},
	"floor_wood": {"path": "res://assets/models/village/floor_wood_dark.glb", "category": "village", "default_height": 0.1},
	"floor_brick": {"path": "res://assets/models/village/floor_brick.glb", "category": "village", "default_height": 0.1},
	"stairs": {"path": "res://assets/models/village/stairs_exterior_straight.glb", "category": "village", "default_height": 1.5},
	"fence_wooden": {"path": "res://assets/models/village/prop_wooden_fence_single.glb", "category": "village", "default_height": 1.2},
	"fence_metal": {"path": "res://assets/models/village/prop_metal_fence_simple.glb", "category": "village", "default_height": 1.2},
	"vine": {"path": "res://assets/models/village/prop_vine1.glb", "category": "village", "default_height": 3.0},
	"chimney": {"path": "res://assets/models/village/prop_chimney.glb", "category": "village", "default_height": 2.5},
	"wagon": {"path": "res://assets/models/village/prop_wagon.glb", "category": "village", "default_height": 1.5},
	"overhang_plaster": {"path": "res://assets/models/village/overhang_plaster_long.glb", "category": "village", "default_height": 0.5},
}

# Cache for loaded scenes
static var _scene_cache: Dictionary = {}

static func _get_scene(model_key: String) -> PackedScene:
	if _scene_cache.has(model_key):
		return _scene_cache[model_key]
	
	if not _model_registry.has(model_key):
		push_error("ModelLibrary: Unknown model key: " + model_key)
		return null
	
	var reg = _model_registry[model_key]
	var scene = load(reg.path)
	if scene == null:
		push_error("ModelLibrary: Failed to load model: " + reg.path)
		return null
	
	_scene_cache[model_key] = scene
	return scene

static func _calculate_aabb(node: Node3D) -> AABB:
	var aabb = AABB()
	var first = true
	
	for child in node.get_children():
		if child is MeshInstance3D and child.mesh != null:
			var mesh_aabb = child.mesh.get_aabb()
			# Transform to node's local space
			var xform = child.transform
			var transformed = mesh_aabb.transform(xform)
			
			if first:
				aabb = transformed
				first = false
			else:
				aabb = aabb.merge(transformed)
		elif child is Node3D:
			var child_aabb = _calculate_aabb(child)
			if child_aabb.size != Vector3.ZERO:
				if first:
					aabb = child_aabb
					first = false
				else:
					aabb = aabb.merge(child_aabb)
	
	return aabb

##
# Main function: Instantiate a model, scale to target height, align base at Y=0
# @param model_key: Key from _model_registry
# @param parent: Parent Node3D to add the instance to
# @param position: World position for the BASE of the model (Y=0)
# @param target_height: Desired height in meters (overrides default)
# @param rotation_deg: Rotation in degrees (optional)
# @param scale_multiplier: Additional scale multiplier (optional)
# @return: The instantiated Node3D (root of the model)
##
static func place_model(
	model_key: String,
	parent: Node3D,
	position: Vector3,
	target_height: float = -1.0,
	rotation_deg: Vector3 = Vector3.ZERO,
	scale_multiplier: float = 1.0
) -> Node3D:
	
	var scene = _get_scene(model_key)
	if scene == null:
		return null
	
	var instance = scene.instantiate() as Node3D
	parent.add_child(instance)
	
	# Calculate combined AABB
	var aabb = _calculate_aabb(instance)
	
	if aabb.size == Vector3.ZERO:
		push_warning("ModelLibrary: Model '" + model_key + "' has no mesh or zero size")
		instance.position = position
		instance.rotation_degrees = rotation_deg
		return instance
	
	# Current height of the model
	var current_height = aabb.size.y
	
	# Determine target height
	var final_height = target_height if target_height > 0.0 else _model_registry[model_key].default_height
	
	# Calculate scale to achieve target height
	var height_scale = final_height / current_height
	var final_scale = height_scale * scale_multiplier
	
	instance.scale = Vector3(final_scale, final_scale, final_scale)
	
	# Recalculate AABB after scaling
	aabb = _calculate_aabb(instance)
	
	# Position so that base (min Y) is exactly at position.y (Y=0)
	# The instance's origin is at its local (0,0,0), so we need to offset by -aabb.position.y
	var base_offset_y = -aabb.position.y
	instance.position = position + Vector3(0, base_offset_y, 0)
	instance.rotation_degrees = rotation_deg
	
	return instance

##
# Place model with explicit dimensions (width, height, depth)
# Scales non-uniformly to fit the exact dimensions
##
static func place_model_sized(
	model_key: String,
	parent: Node3D,
	position: Vector3,
	size: Vector3,
	rotation_deg: Vector3 = Vector3.ZERO
) -> Node3D:
	
	var scene = _get_scene(model_key)
	if scene == null:
		return null
	
	var instance = scene.instantiate() as Node3D
	parent.add_child(instance)
	
	var aabb = _calculate_aabb(instance)
	if aabb.size == Vector3.ZERO:
		instance.position = position
		instance.rotation_degrees = rotation_deg
		return instance
	
	# Calculate per-axis scale
	var scale_x = size.x / aabb.size.x
	var scale_y = size.y / aabb.size.y
	var scale_z = size.z / aabb.size.z
	
	instance.scale = Vector3(scale_x, scale_y, scale_z)
	
	# Recalculate and align base
	aabb = _calculate_aabb(instance)
	var base_offset_y = -aabb.position.y
	instance.position = position + Vector3(0, base_offset_y, 0)
	instance.rotation_degrees = rotation_deg
	
	return instance

##
# Place multiple copies in a grid/line
##
static func place_model_grid(
	model_key: String,
	parent: Node3D,
	start_pos: Vector3,
	count_x: int,
	count_z: int,
	spacing: Vector2,
	target_height: float = -1.0,
	rotation_deg: Vector3 = Vector3.ZERO,
	randomize_rotation: float = 0.0,
	randomize_scale: float = 0.0
) -> Array[Node3D]:
	
	var instances = []
	for x in range(count_x):
		for z in range(count_z):
			var pos = start_pos + Vector3(x * spacing.x, 0, z * spacing.y)
			var rot = rotation_deg
			if randomize_rotation > 0.0:
				rot.y += randf_range(-randomize_rotation, randomize_rotation)
			var scale_mult = 1.0
			if randomize_scale > 0.0:
				scale_mult = randf_range(1.0 - randomize_scale, 1.0 + randomize_scale)
			var inst = place_model(model_key, parent, pos, target_height, rot, scale_mult)
			if inst:
				instances.append(inst)
	return instances

##
# Place along a path (for fences, paths, etc.)
##
static func place_model_along_path(
	model_key: String,
	parent: Node3D,
	path_points: Array[Vector3],
	target_height: float = -1.0,
	spacing: float = 1.0,
	align_to_path: bool = true,
	randomize_scale: float = 0.0
) -> Array[Node3D]:
	
	var instances = []
	for i in range(path_points.size() - 1):
		var p1 = path_points[i]
		var p2 = path_points[i + 1]
		var dir = (p2 - p1).normalized()
		var dist = p1.distance_to(p2)
		var count = max(1, int(dist / spacing))
		
		for j in range(count):
			var t = float(j) / count
			var pos = p1.lerp(p2, t)
			var rot = Vector3.ZERO
			if align_to_path:
				rot.y = rad_to_deg(atan2(dir.x, dir.z))
			var scale_mult = 1.0
			if randomize_scale > 0.0:
				scale_mult = randf_range(1.0 - randomize_scale, 1.0 + randomize_scale)
			var inst = place_model(model_key, parent, pos, target_height, rot, scale_mult)
			if inst:
				instances.append(inst)
	return instances

##
# Convenience: Place a tree with trunk + canopy as separate models
##
static func place_tree(
	parent: Node3D,
	position: Vector3,
	height: float = 6.0,
	species: String = "tree_large",
	rotation_deg: Vector3 = Vector3.ZERO
) -> Node3D:
	return place_model(species, parent, position, height, rotation_deg)

##
# Convenience: Place a fence segment
##
static func place_fence(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	model_key: String = "fence_wood",
	height: float = 1.2,
	post_spacing: float = 1.5
) -> Array[Node3D]:
	var dir = (end_pos - start_pos).normalized()
	var dist = start_pos.distance_to(end_pos)
	var count = max(2, int(dist / post_spacing) + 1)
	
	var points = []
	for i in range(count):
		var t = float(i) / (count - 1) if count > 1 else 0.0
		points.append(start_pos.lerp(end_pos, t))
	
	return place_model_along_path(model_key, parent, points, height, post_spacing, true, 0.1)

##
# Convenience: Place a wall segment
##
static func place_wall(
	parent: Node3D,
	start_pos: Vector3,
	end_pos: Vector3,
	model_key: String = "wall_plaster",
	height: float = 2.5,
	segment_length: float = 2.0
) -> Array[Node3D]:
	var dir = (end_pos - start_pos).normalized()
	var dist = start_pos.distance_to(end_pos)
	var count = max(1, int(dist / segment_length))
	
	var points = []
	for i in range(count + 1):
		var t = float(i) / count
		points.append(start_pos.lerp(end_pos, t))
	
	return place_model_along_path(model_key, parent, points, height, segment_length, true, 0.0)

##
# Get model info
##
static func get_model_info(model_key: String) -> Dictionary:
	if _model_registry.has(model_key):
		return _model_registry[model_key].duplicate()
	return {}

##
# List all available model keys
##
static func list_models() -> Array[String]:
	var keys = _model_registry.keys()
	keys.sort()
	return keys