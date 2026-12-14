extends Node

signal inventory_changed
signal hotbar_changed(selected_index: int)
signal toast_requested(message: String, color: Color)
signal dialogue_requested(speaker: String, lines: Array[String], reward_callback: Callable)
signal alchemy_requested
signal crop_harvested(crop_id: String, amount: int)
signal cauldron_used
signal cottage_rest_requested

const CROP_DATA := {
	"lunar_root": {
		"name": "Raiz Lunar",
		"seed_name": "Semente de Raiz Lunar",
		"grow_time": 40.0,
		"sell_value": 12,
		"color": Color(0.95, 0.72, 0.42)
	},
	"star_flower": {
		"name": "Flor Estelar",
		"seed_name": "Semente de Flor Estelar",
		"grow_time": 90.0,
		"sell_value": 18,
		"color": Color(1.0, 0.85, 0.28)
	},
	"mana_herb": {
		"name": "Erva de Mana",
		"seed_name": "Semente de Erva de Mana",
		"grow_time": 150.0,
		"sell_value": 16,
		"color": Color(0.32, 0.82, 1.0)
	},
	"sun_tomato": {
		"name": "Tomate Solar",
		"seed_name": "Semente de Tomate Solar",
		"grow_time": 120.0,
		"sell_value": 24,
		"color": Color(0.96, 0.32, 0.25)
	}
}

const POTION_RECIPES := [
	{
		"id": "lunar_tea",
		"name": "Chá Lunar Suave",
		"desc": "Infusão calmante de raízes brilhantes.",
		"ingredients": {"lunar_root": 2},
		"stardust_value": 30,
		"color": Color(0.88, 0.45, 0.96)
	},
	{
		"id": "mana_elixir",
		"name": "Elixir de Mana Azul",
		"desc": "Brilha como o riacho da clareira.",
		"ingredients": {"mana_herb": 1, "star_flower": 1},
		"stardust_value": 45,
		"color": Color(0.30, 0.86, 1.0)
	},
	{
		"id": "starlight_tonic",
		"name": "Tônico Estelar da Bruxa",
		"desc": "Poção mestra que energiza todo o jardim.",
		"ingredients": {"lunar_root": 1, "star_flower": 1, "mana_herb": 1},
		"stardust_value": 75,
		"color": Color(1.0, 0.55, 0.88)
	}
]

var stardust: int = 35
var day_count: int = 1
var wizard_gifted_starter: bool = false

# 4 slots principais da Hotbar:
# 0: Cajado/Regador Mágico
# 1: Semente de Raiz Lunar
# 2: Semente de Flor Estelar
# 3: Semente de Erva de Mana (ou Tomate Solar se selecionado pela mochila)
var hotbar_slots: Array[String] = [
	"staff",
	"lunar_root",
	"star_flower",
	"mana_herb"
]
var selected_slot: int = 0

var seeds := {
	"lunar_root": 5,
	"star_flower": 3,
	"mana_herb": 3,
	"sun_tomato": 2
}

var crops := {
	"lunar_root": 1,
	"star_flower": 1,
	"mana_herb": 0,
	"sun_tomato": 0
}

var potions := {
	"lunar_tea": 0,
	"mana_elixir": 0,
	"starlight_tonic": 0
}

func get_selected_tool() -> String:
	if selected_slot < 0 or selected_slot >= hotbar_slots.size():
		return "staff"
	return hotbar_slots[selected_slot]

func select_hotbar_slot(idx: int) -> void:
	selected_slot = clampi(idx, 0, hotbar_slots.size() - 1)
	hotbar_changed.emit(selected_slot)

func set_slot_seed(slot_idx: int, crop_id: String) -> void:
	if slot_idx >= 1 and slot_idx < hotbar_slots.size() and CROP_DATA.has(crop_id):
		hotbar_slots[slot_idx] = crop_id
		selected_slot = slot_idx
		hotbar_changed.emit(selected_slot)
		inventory_changed.emit()

func has_seed(crop_id: String) -> bool:
	return seeds.get(crop_id, 0) > 0

func consume_seed(crop_id: String) -> bool:
	if seeds.get(crop_id, 0) <= 0:
		return false
	seeds[crop_id] -= 1
	inventory_changed.emit()
	return true

func add_seed(crop_id: String, amount: int) -> void:
	seeds[crop_id] = seeds.get(crop_id, 0) + amount
	inventory_changed.emit()

func add_crop(crop_id: String, amount: int) -> void:
	crops[crop_id] = crops.get(crop_id, 0) + amount
	crop_harvested.emit(crop_id, amount)
	inventory_changed.emit()

func can_brew(recipe: Dictionary) -> bool:
	var req: Dictionary = recipe["ingredients"]
	for crop_id in req.keys():
		if crops.get(crop_id, 0) < int(req[crop_id]):
			return false
	return true

func brew_potion(recipe_index: int) -> bool:
	if recipe_index < 0 or recipe_index >= POTION_RECIPES.size():
		return false
	var recipe: Dictionary = POTION_RECIPES[recipe_index]
	if not can_brew(recipe):
		toast_requested.emit("Ingredientes insuficientes para esta poção!", Color(1.0, 0.55, 0.45))
		return false
	var req: Dictionary = recipe["ingredients"]
	for crop_id in req.keys():
		crops[crop_id] -= int(req[crop_id])
	var pid: String = recipe["id"]
	potions[pid] = potions.get(pid, 0) + 1
	stardust += int(recipe["stardust_value"])
	cauldron_used.emit()
	inventory_changed.emit()
	toast_requested.emit("Preparou %s! +%d Poeira Estelar" % [recipe["name"], recipe["stardust_value"]], recipe["color"])
	return true

func sell_crop(crop_id: String) -> bool:
	if crops.get(crop_id, 0) <= 0:
		return false
	crops[crop_id] -= 1
	var val: int = CROP_DATA[crop_id]["sell_value"]
	stardust += val
	inventory_changed.emit()
	toast_requested.emit("Vendeu %s por +%d Poeira Estelar" % [CROP_DATA[crop_id]["name"], val], Color(1.0, 0.88, 0.42))
	return true

func buy_seed(crop_id: String, cost: int = 8) -> bool:
	if stardust < cost:
		toast_requested.emit("Poeira Estelar insuficiente!", Color(1.0, 0.55, 0.45))
		return false
	stardust -= cost
	add_seed(crop_id, 2)
	toast_requested.emit("+2 Sementes de %s!" % CROP_DATA[crop_id]["name"], CROP_DATA[crop_id]["color"])
	return true

# Novos helpers para UI profissional
func get_total_crop_count() -> int:
	var total := 0
	for count in crops.values():
		total += count
	return total

func get_total_seed_count() -> int:
	var total := 0
	for count in seeds.values():
		total += count
	return total

func get_farm_summary() -> Dictionary:
	return {
		"day": day_count,
		"stardust": stardust,
		"total_crops": get_total_crop_count(),
		"total_seeds": get_total_seed_count(),
		"potions": potions.duplicate(),
		"crops": crops.duplicate(),
		"seeds": seeds.duplicate()
	}
