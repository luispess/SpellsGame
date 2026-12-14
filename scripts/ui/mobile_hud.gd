extends CanvasLayer
class_name MobileHUD

signal rest_transition_finished

@onready var joystick: Control = $Root/VirtualJoystick
@onready var action_btn: Button = $Root/ActionButton
@onready var stardust_label: Label = $Root/TopBar/StardustLabel
@onready var day_label: Label = $Root/TopBar/DayLabel
@onready var crops_label: Label = $Root/TopBar/CropsLabel
@onready var bag_btn: Button = $Root/BagButton

@onready var slot_buttons: Array[Button] = [
	$Root/Hotbar/Slot0,
	$Root/Hotbar/Slot1,
	$Root/Hotbar/Slot2,
	$Root/Hotbar/Slot3
]

@onready var dialogue_panel: PanelContainer = $Root/DialoguePanel
@onready var speaker_label: Label = $Root/DialoguePanel/VBox/SpeakerLabel
@onready var dialogue_text: Label = $Root/DialoguePanel/VBox/DialogueText
@onready var dialogue_next_btn: Button = $Root/DialoguePanel/VBox/NextBtn

@onready var alchemy_panel: PanelContainer = $Root/AlchemyPanel
@onready var recipes_box: VBoxContainer = $Root/AlchemyPanel/VBox/RecipesBox
@onready var alchemy_close_btn: Button = $Root/AlchemyPanel/VBox/CloseBtn

@onready var bag_panel: PanelContainer = $Root/BagPanel
@onready var bag_box: VBoxContainer = $Root/BagPanel/VBox/BagBox
@onready var bag_close_btn: Button = $Root/BagPanel/VBox/CloseBtn

@onready var toast_panel: PanelContainer = $Root/ToastPanel
@onready var toast_label: Label = $Root/ToastPanel/ToastLabel
@onready var fade_rect: ColorRect = $Root/FadeOverlay

var _player: Node
var _dialogue_lines: Array[String] = []
var _dialogue_idx: int = 0
var _dialogue_cb: Callable
var _toast_timer: float = 0.0

func _ready() -> void:
	dialogue_panel.visible = false
	alchemy_panel.visible = false
	bag_panel.visible = false
	toast_panel.visible = false
	fade_rect.visible = false
	fade_rect.modulate.a = 0.0

	joystick.direction_changed.connect(_on_joystick_dir)
	action_btn.pressed.connect(_on_action_pressed)
	bag_btn.pressed.connect(_toggle_bag)
	dialogue_next_btn.pressed.connect(_on_dialogue_next)
	alchemy_close_btn.pressed.connect(func(): alchemy_panel.visible = false)
	bag_close_btn.pressed.connect(func(): bag_panel.visible = false)

	for i in slot_buttons.size():
		slot_buttons[i].pressed.connect(_on_slot_pressed.bind(i))

	GameState.inventory_changed.connect(_refresh_hud)
	GameState.hotbar_changed.connect(_refresh_hotbar)
	GameState.toast_requested.connect(_show_toast)
	GameState.dialogue_requested.connect(_open_dialogue)
	GameState.alchemy_requested.connect(_open_alchemy)
	GameState.cottage_rest_requested.connect(_play_cottage_rest)

	call_deferred("_bind_player")
	_refresh_hud()
	_refresh_hotbar(GameState.selected_slot)

func _bind_player() -> void:
	var list := get_tree().get_nodes_in_group("player")
	if list.size() > 0:
		_player = list[0]
		_player.interactable_changed.connect(_on_interactable_changed)
		_refresh_context_button()

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_panel.visible = false
	if is_instance_valid(_player):
		_refresh_context_button()

func _on_joystick_dir(dir: Vector2) -> void:
	if is_instance_valid(_player):
		_player.joystick_input = dir

func _on_action_pressed() -> void:
	if is_instance_valid(_player):
		_player.trigger_context_action()

func _on_slot_pressed(idx: int) -> void:
	GameState.select_hotbar_slot(idx)
	_refresh_context_button()

func _on_interactable_changed(_node: Node) -> void:
	_refresh_context_button()

func _refresh_context_button() -> void:
	if not is_instance_valid(_player):
		return
	var prompt: Dictionary = _player.get_context_prompt()
	action_btn.text = prompt["label"]
	action_btn.modulate = prompt["color"].lightened(0.18)

func _refresh_hud() -> void:
	stardust_label.text = "✦ %d" % GameState.stardust
	day_label.text = "Dia %d" % GameState.day_count
	crops_label.text = "🌾 %d  🌱 %d" % [GameState.get_total_crop_count(), GameState.get_total_seed_count()]
	_refresh_hotbar(GameState.selected_slot)
	if alchemy_panel.visible:
		_populate_alchemy()
	if bag_panel.visible:
		_populate_bag()

func _refresh_hotbar(selected: int) -> void:
	var names := {
		"staff": "Cajado Mágico",
		"lunar_root": "Raiz Lunar (%d)" % GameState.seeds["lunar_root"],
		"star_flower": "Flor Estelar (%d)" % GameState.seeds["star_flower"],
		"mana_herb": "Erva Mana (%d)" % GameState.seeds["mana_herb"],
		"sun_tomato": "Tomate Solar (%d)" % GameState.seeds["sun_tomato"]
	}
	for i in slot_buttons.size():
		var tool_id: String = GameState.hotbar_slots[i]
		slot_buttons[i].text = names.get(tool_id, tool_id)
		slot_buttons[i].modulate = Color(1.0, 0.92, 0.4) if i == selected else Color(0.85, 0.82, 0.94)

func _show_toast(msg: String, col: Color) -> void:
	toast_label.text = msg
	toast_label.modulate = col.lightened(0.25)
	toast_panel.visible = true
	_toast_timer = 3.0

func _open_dialogue(speaker: String, lines: Array[String], reward_cb: Callable) -> void:
	_dialogue_lines = lines
	_dialogue_idx = 0
	_dialogue_cb = reward_cb
	speaker_label.text = speaker
	dialogue_text.text = _dialogue_lines[0] if _dialogue_lines.size() > 0 else ""
	dialogue_next_btn.text = "Continuar" if _dialogue_lines.size() > 1 else "Fechar"
	dialogue_panel.visible = true

func _on_dialogue_next() -> void:
	_dialogue_idx += 1
	if _dialogue_idx >= _dialogue_lines.size():
		dialogue_panel.visible = false
		if _dialogue_cb.is_valid():
			_dialogue_cb.call()
		return
	dialogue_text.text = _dialogue_lines[_dialogue_idx]
	dialogue_next_btn.text = "Continuar" if _dialogue_idx < _dialogue_lines.size() - 1 else "Concluir"

func _open_alchemy() -> void:
	bag_panel.visible = false
	_populate_alchemy()
	alchemy_panel.visible = true

func _populate_alchemy() -> void:
	for c in recipes_box.get_children():
		recipes_box.remove_child(c)
		c.queue_free()

	for i in GameState.POTION_RECIPES.size():
		var rec: Dictionary = GameState.POTION_RECIPES[i]
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 12)

		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var req_parts: PackedStringArray = []
		for k in rec["ingredients"].keys():
			req_parts.append("%dx %s" % [rec["ingredients"][k], GameState.CROP_DATA[k]["name"]])
		info.text = "[b]%s[/b]\n%s\n[b]Recompensa:[/b] +%d✦" % [rec["name"], ", ".join(req_parts), rec["stardust_value"]]
		row.add_child(info)

		var btn := Button.new()
		btn.text = "Preparar"
		btn.disabled = not GameState.can_brew(rec)
		btn.custom_minimum_size = Vector2(120, 48)
		btn.pressed.connect(func(): GameState.brew_potion(i))
		row.add_child(btn)
		recipes_box.add_child(row)

func _toggle_bag() -> void:
	alchemy_panel.visible = false
	bag_panel.visible = not bag_panel.visible
	if bag_panel.visible:
		_populate_bag()

func _populate_bag() -> void:
	for c in bag_box.get_children():
		bag_box.remove_child(c)
		c.queue_free()

	# Cabeçalho
	var header := Label.new()
	header.text = "[b]Mochila da Bruxa[/b]\nToque em 'Equipar' para colocar na hotbar, ou compre +2 sementes por 8✦"
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bag_box.add_child(header)

	var sep := HSeparator.new()
	bag_box.add_child(sep)

	# Sementes
	var sec1 := Label.new()
	sec1.text = "[b]— Sementes —[/b]"
	bag_box.add_child(sec1)

	for cid in GameState.CROP_DATA.keys():
		var data: Dictionary = GameState.CROP_DATA[cid]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text = "%s\nSementes: %d  |  Colhidos: %d  |  Valor: %d✦" % [data["name"], GameState.seeds[cid], GameState.crops[cid], data["sell_value"]]
		row.add_child(lbl)

		var equip_btn := Button.new()
		equip_btn.text = "Equipar"
		equip_btn.custom_minimum_size = Vector2(80, 36)
		equip_btn.pressed.connect(func():
			var slot := 3 if cid == "sun_tomato" or cid == "mana_herb" else (1 if cid == "lunar_root" else 2)
			GameState.set_slot_seed(slot, cid)
			_show_toast("Equipado: %s" % data["seed_name"], data["color"])
		)
		row.add_child(equip_btn)

		var buy_btn := Button.new()
		buy_btn.text = "+2 (8✦)"
		buy_btn.custom_minimum_size = Vector2(80, 36)
		buy_btn.pressed.connect(func(): GameState.buy_seed(cid, 8))
		row.add_child(buy_btn)

		var sell_btn := Button.new()
		sell_btn.text = "Vender (%d✦)" % data["sell_value"]
		sell_btn.disabled = GameState.crops[cid] <= 0
		sell_btn.custom_minimum_size = Vector2(100, 36)
		sell_btn.pressed.connect(func(): GameState.sell_crop(cid))
		row.add_child(sell_btn)

		bag_box.add_child(row)

	# Poções
	var sep2 := HSeparator.new()
	bag_box.add_child(sep2)

	var sec2 := Label.new()
	sec2.text = "[b]— Poções —[/b]"
	bag_box.add_child(sec2)

	for pid in GameState.potions.keys():
		var count: int = GameState.potions[pid]
		if count <= 0:
			continue
		var recipe_idx: int = GameState.POTION_RECIPES.find({"id": pid})
		var recipe: Dictionary = GameState.POTION_RECIPES[recipe_idx] if recipe_idx >= 0 else {}
		var pname: String = recipe["name"] if recipe else pid
		var pcol: Color = recipe["color"] if recipe else Color.WHITE
		
		var prow := HBoxContainer.new()
		prow.add_theme_constant_override("separation", 8)
		var plbl := Label.new()
		plbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plbl.text = "%s  x%d" % [pname, count]
		plbl.add_theme_color_override("font_color", pcol)
		prow.add_child(plbl)
		bag_box.add_child(prow)

func _play_cottage_rest() -> void:
	fade_rect.visible = true
	var tw := create_tween()
	tw.tween_property(fade_rect, "modulate:a", 1.0, 0.45)
	tw.tween_callback(func():
		GameState.day_count += 1
		rest_transition_finished.emit()
		_refresh_hud()
		_show_toast("Você descansou na cabana aconchegante! O jardim cresceu.", Color(1.0, 0.85, 0.45))
	)
	tw.tween_interval(0.35)
	tw.tween_property(fade_rect, "modulate:a", 0.0, 0.55)
	tw.tween_callback(func(): fade_rect.visible = false)
