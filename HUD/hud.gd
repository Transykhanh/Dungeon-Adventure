extends Control

const COIN_TEXTURE: Texture2D = preload("res://Godot/PNG/native/items/coin.png")
const GEM_TEXTURE: Texture2D = preload("res://Godot/PNG/native/items/gem.png")

var player
var hp_value: Label
var health_bar: ProgressBar
var gold_value: Label
var gem_value: Label
var pause_layer: Control
var skill_cooldown_labels: Dictionary = {}
var skill_key_labels: Dictionary = {}
var boss_panel: PanelContainer
var boss_title: Label
var boss_hp_value: Label
var boss_health_bar: ProgressBar



func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_hud()
	_build_boss_health_bar()
	call_deferred("_connect_player")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if event is InputEventKey and event.is_echo():
			return
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	_update_boss_health_bar()
	if player == null:
		return
	for skill_id in range(1, 5):
		var remaining: float = player.skill_cooldowns.get(skill_id, 0.0)
		var cooldown_label: Label = skill_cooldown_labels[skill_id]
		var key_label: Label = skill_key_labels[skill_id]
		if remaining <= 0.05:
			cooldown_label.text = "READY"
			cooldown_label.add_theme_color_override("font_color", Color("a8d59a"))
			key_label.add_theme_color_override("font_color", Color("f0cf88"))
		else:
			cooldown_label.text = "%.1fs" % remaining
			cooldown_label.add_theme_color_override("font_color", Color("c4c8ce"))
			key_label.add_theme_color_override("font_color", Color("9599a0"))


func _build_hud() -> void:
	var status_panel := PanelContainer.new()
	status_panel.position = Vector2(16, 14)
	status_panel.custom_minimum_size = Vector2(220, 76)
	status_panel.size = Vector2(220, 76)
	status_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(status_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 7)
	margin.add_theme_constant_override("margin_bottom", 7)
	status_panel.add_child(margin)

	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	margin.add_child(rows)

	var hp_row := HBoxContainer.new()
	hp_row.add_theme_constant_override("separation", 7)
	rows.add_child(hp_row)

	var hp_title := _label("HP", 14, Color("f1d9c0"))
	hp_title.custom_minimum_size.x = 28
	hp_row.add_child(hp_title)

	hp_value = _label("0 / 0", 14, Color("fff1dc"))
	hp_value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hp_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hp_row.add_child(hp_value)

	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size = Vector2(0, 17)
	health_bar.show_percentage = false
	health_bar.add_theme_stylebox_override("background", _bar_style(Color("382a30")))
	health_bar.add_theme_stylebox_override("fill", _bar_style(Color("ce514c")))
	rows.add_child(health_bar)

	var gold_panel := PanelContainer.new()
	gold_panel.custom_minimum_size = Vector2(172, 48)
	gold_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	gold_panel.position = Vector2(-238, 14)
	gold_panel.size = Vector2(172, 48)
	gold_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(gold_panel)

	var gold_row := HBoxContainer.new()
	gold_row.add_theme_constant_override("separation", 7)
	gold_panel.add_child(gold_row)

	var coin_icon := TextureRect.new()
	coin_icon.texture = COIN_TEXTURE
	coin_icon.custom_minimum_size = Vector2(24, 24)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gold_row.add_child(coin_icon)

	gold_value = _label("0", 16, Color("fff0b9"))
	gold_value.custom_minimum_size.x = 30
	gold_row.add_child(gold_value)

	var gem_icon := TextureRect.new()
	gem_icon.texture = GEM_TEXTURE
	gem_icon.custom_minimum_size = Vector2(22, 22)
	gem_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gem_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gold_row.add_child(gem_icon)

	gem_value = _label("0", 16, Color("d9eaff"))
	gem_value.custom_minimum_size.x = 28
	gold_row.add_child(gem_value)

	var menu_button := Button.new()
	menu_button.text = "||"
	menu_button.tooltip_text = "Menu (Esc)"
	menu_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu_button.position = Vector2(-64, 14)
	menu_button.size = Vector2(50, 48)
	menu_button.add_theme_font_size_override("font_size", 22)
	menu_button.add_theme_color_override("font_color", Color("f5e6cd"))
	menu_button.add_theme_stylebox_override("normal", _button_style(Color(0.07, 0.08, 0.11, 0.9)))
	menu_button.add_theme_stylebox_override("hover", _button_style(Color("5e4a42")))
	menu_button.add_theme_stylebox_override("pressed", _button_style(Color("382d32")))
	menu_button.pressed.connect(_toggle_pause)
	add_child(menu_button)

	_build_skill_bar()
	_build_pause_menu()


func _build_skill_bar() -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(260, 54)
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.position = Vector2(0, -70)
	panel.size = Vector2(260, 54)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.offset_left = -130
	panel.offset_right = 130
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	panel.add_child(margin)

	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 5)
	slots.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(slots)

	for skill_id in range(1, 5):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(55, 42)
		slot.add_theme_stylebox_override("panel", _button_style(Color(0.10, 0.12, 0.16, 0.95)))
		slots.add_child(slot)

		var labels := VBoxContainer.new()
		labels.add_theme_constant_override("separation", 0)
		slot.add_child(labels)

		var key_label := _label(str(skill_id), 15, Color("f0cf88"))
		key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		key_label.custom_minimum_size.y = 18
		labels.add_child(key_label)
		skill_key_labels[skill_id] = key_label

		var cooldown_label := _label("READY", 9, Color("a8d59a"))
		cooldown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cooldown_label.custom_minimum_size.y = 12
		labels.add_child(cooldown_label)
		skill_cooldown_labels[skill_id] = cooldown_label


func _build_pause_menu() -> void:
	pause_layer = Control.new()
	pause_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_layer.hide()
	add_child(pause_layer)

	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.02, 0.03, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_layer.add_child(shade)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(360, 300)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-180, -150)
	panel.size = Vector2(360, 300)
	panel.add_theme_stylebox_override("panel", _panel_style())
	pause_layer.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	margin.add_child(content)

	var title := _label("PAUSED", 24, Color("f3d28d"))
	content.add_child(title)

	var resume_button := _menu_action("RESUME")
	resume_button.pressed.connect(_resume_game)
	content.add_child(resume_button)
	var layout_button := _menu_action("CUSTOM MOBILE LAYOUT")
	layout_button.pressed.connect(_open_mobile_layout_editor)
	content.add_child(layout_button)

	var main_button := _menu_action("MAIN MENU")
	main_button.pressed.connect(_return_to_main_menu)
	content.add_child(main_button)


func _connect_player() -> void:
	player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	player.health_changed.connect(_on_health_changed)
	player.gold_changed.connect(_on_gold_changed)
	player.gems_changed.connect(_on_gems_changed)
	_on_health_changed(player.health, player.max_health)
	_on_gold_changed(player.gold)
	_on_gems_changed(player.gems)


func _on_health_changed(current: int, maximum: int) -> void:
	hp_value.text = "%d / %d" % [current, maximum]
	health_bar.max_value = maximum
	health_bar.value = current


func _on_gold_changed(total: int) -> void:
	gold_value.text = str(total)


func _on_gems_changed(total: int) -> void:
	gem_value.text = str(total)


func _toggle_pause() -> void:
	if pause_layer.visible:
		_resume_game()
	else:
		pause_layer.show()
		get_tree().paused = true


func _resume_game() -> void:
	get_tree().paused = false
	pause_layer.hide()


func _open_mobile_layout_editor() -> void:
	var controls := get_tree().get_first_node_in_group("mobile_controls")
	if controls != null and controls.has_method("begin_layout_edit"):
		pause_layer.hide()
		controls.call("begin_layout_edit")


func _return_to_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main.tscn")


func _label(text_value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _menu_action(text_value: String) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size.y = 48
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color("fff0d7"))
	button.add_theme_stylebox_override("normal", _button_style(Color("705044")))
	button.add_theme_stylebox_override("hover", _button_style(Color("98705b")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("49343a")))
	return button


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.065, 0.91)
	style.border_color = Color("93704d")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 3)
	return style


func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("35262c")
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	return style


func _bar_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(4)
	return style

func _build_boss_health_bar() -> void:
	boss_panel = PanelContainer.new()
	boss_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boss_panel.position = Vector2(-190, 72)
	boss_panel.size = Vector2(380, 62)
	boss_panel.custom_minimum_size = Vector2(380, 62)
	boss_panel.add_theme_stylebox_override("panel", _panel_style())
	boss_panel.hide()
	add_child(boss_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	boss_panel.add_child(margin)

	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 3)
	margin.add_child(rows)

	var title_row := HBoxContainer.new()
	rows.add_child(title_row)

	boss_title = _label("BOSS", 14, Color("f3d28d"))
	title_row.add_child(boss_title)

	boss_hp_value = _label("0 / 0", 13, Color("fff1dc"))
	boss_hp_value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boss_hp_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title_row.add_child(boss_hp_value)

	boss_health_bar = ProgressBar.new()
	boss_health_bar.custom_minimum_size = Vector2(0, 17)
	boss_health_bar.show_percentage = false
	boss_health_bar.add_theme_stylebox_override("background", _bar_style(Color("382a30")))
	boss_health_bar.add_theme_stylebox_override("fill", _bar_style(Color("b82d3c")))
	rows.add_child(boss_health_bar)


func _update_boss_health_bar() -> void:
	if not is_instance_valid(player):
		boss_panel.hide()
		return

	var nearest_boss: Node2D
	var nearest_distance := INF
	for candidate in get_tree().get_nodes_in_group("bosses"):
		if not is_instance_valid(candidate) or not candidate is Node2D:
			continue
		var distance: float = player.global_position.distance_to(candidate.global_position)
		var aggro_range_value: Variant = candidate.get("aggro_range")
		var visible_range: float = float(aggro_range_value) if aggro_range_value != null else 320.0
		if distance <= visible_range and distance < nearest_distance:
			nearest_boss = candidate
			nearest_distance = distance

	if not is_instance_valid(nearest_boss):
		boss_panel.hide()
		return

	var current_health: int = int(nearest_boss.get("health"))
	var maximum_health: int = int(nearest_boss.get("max_health"))
	if maximum_health <= 0:
		boss_panel.hide()
		return

	boss_title.text = str(nearest_boss.name)
	boss_hp_value.text = "%d / %d" % [current_health, maximum_health]
	boss_health_bar.max_value = maximum_health
	boss_health_bar.value = current_health
	boss_panel.show()
