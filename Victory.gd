extends Control

const COIN_TEXTURE: Texture2D = preload("res://Godot/PNG/native/items/coin.png")
const GEM_TEXTURE: Texture2D = preload("res://Godot/PNG/native/items/gem.png")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_screen()


func _build_screen() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.035, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 430)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-260, -215)
	panel.size = Vector2(520, 430)
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 38)
	margin.add_theme_constant_override("margin_right", 38)
	margin.add_theme_constant_override("margin_top", 25)
	margin.add_theme_constant_override("margin_bottom", 25)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	var eyebrow := _label("DUNGEON ADVENTURE  |  LEVEL 2", 12, Color("8ed8c2"))
	content.add_child(eyebrow)

	var title := _label("VICTORY!", 48, Color("f3ce79"))
	title.add_theme_color_override("font_outline_color", Color("332315"))
	title.add_theme_constant_override("outline_size", 5)
	content.add_child(title)

	var message := _label("The Demon has fallen.\nYou conquered the dungeon.", 16, Color("e3e5e2"))
	content.add_child(message)

	var divider := ColorRect.new()
	divider.color = Color("638d7c")
	divider.custom_minimum_size.y = 2
	content.add_child(divider)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	stats.add_child(_make_stat(COIN_TEXTURE, "COINS", int(get_tree().get_meta("run_gold", 0)), Color("f5dc94")))
	stats.add_child(_make_stat(GEM_TEXTURE, "GEMS", int(get_tree().get_meta("run_gems", 0)), Color("d7e7ff")))
	content.add_child(stats)

	var replay_button := _make_button("PLAY LEVEL 2 AGAIN", true)
	replay_button.pressed.connect(_play_again)
	content.add_child(replay_button)

	var menu_button := _make_button("MAIN MENU", false)
	menu_button.pressed.connect(_return_to_main_menu)
	content.add_child(menu_button)


func _make_stat(icon_texture: Texture2D, title_text: String, value: int, value_color: Color) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(180, 62)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _stat_style())

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 9)
	card.add_child(row)

	var icon := TextureRect.new()
	icon.texture = icon_texture
	icon.custom_minimum_size = Vector2(27, 27)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon)

	var labels := VBoxContainer.new()
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(labels)
	labels.add_child(_label(title_text, 10, Color("a9b8b5")))
	labels.add_child(_label(str(value), 18, value_color))
	return card


func _make_button(button_text: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size.y = 46
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("21170f") if primary else Color("f0dfc9"))
	button.add_theme_stylebox_override("normal", _button_style(primary, false))
	button.add_theme_stylebox_override("hover", _button_style(primary, true))
	button.add_theme_stylebox_override("pressed", _button_style(primary, true))
	return button


func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.065, 0.96)
	style.border_color = Color("79a995")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.62)
	style.shadow_size = 18
	style.shadow_offset = Vector2(0, 7)
	return style


func _stat_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.15, 0.16, 0.94)
	style.border_color = Color("466257")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	return style


func _button_style(primary: bool, highlighted: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("d4b36b") if primary else Color(0.10, 0.15, 0.16, 0.96)
	if highlighted:
		style.bg_color = Color("ecd18b") if primary else Color("253638")
	style.border_color = Color("f0d99c") if primary else Color("6f9989")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	return style


func _clear_run_stats() -> void:
	if get_tree().has_meta("run_gold"):
		get_tree().remove_meta("run_gold")
	if get_tree().has_meta("run_gems"):
		get_tree().remove_meta("run_gems")


func _play_again() -> void:
	_clear_run_stats()
	get_tree().change_scene_to_file("res://Level2.tscn")


func _return_to_main_menu() -> void:
	_clear_run_stats()
	get_tree().change_scene_to_file("res://main.tscn")
