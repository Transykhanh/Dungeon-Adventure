extends Control

const COIN_TEXTURE: Texture2D = preload("res://Godot/PNG/native/items/coin.png")
const GEM_TEXTURE: Texture2D = preload("res://Godot/PNG/native/items/gem.png")


func _ready() -> void:
	_build_screen()


func _build_screen() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.02, 0.035, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 470)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-230, -235)
	panel.size = Vector2(460, 470)
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 38)
	margin.add_theme_constant_override("margin_right", 38)
	margin.add_theme_constant_override("margin_top", 25)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 11)
	margin.add_child(content)

	var eyebrow := _label("DUNGEON ADVENTURE", 12, Color("c9a96d"))
	content.add_child(eyebrow)

	var title := _label("GAME OVER", 42, Color("f2d6bc"))
	title.add_theme_color_override("font_outline_color", Color("22151a"))
	title.add_theme_constant_override("outline_size", 5)
	content.add_child(title)

	var message := _label("Your journey ends here", 15, Color("c3c6cb"))
	content.add_child(message)

	var divider := ColorRect.new()
	divider.color = Color("80603d")
	divider.custom_minimum_size.y = 2
	content.add_child(divider)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	stats.add_child(_make_stat(COIN_TEXTURE, "COINS", int(get_tree().get_meta("run_gold", 0)), Color("f5dc94")))
	stats.add_child(_make_stat(GEM_TEXTURE, "GEMS", int(get_tree().get_meta("run_gems", 0)), Color("d7e7ff")))
	content.add_child(stats)

	var restart_button := _make_button("PLAY AGAIN", true)
	restart_button.pressed.connect(_restart_game)
	content.add_child(restart_button)

	var menu_button := _make_button("MAIN MENU", false)
	menu_button.pressed.connect(_return_to_main_menu)
	content.add_child(menu_button)

	var quit_button := _make_button("QUIT GAME", false)
	quit_button.pressed.connect(_quit_game)
	content.add_child(quit_button)


func _make_stat(icon_texture: Texture2D, title_text: String, value: int, value_color: Color) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(170, 62)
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
	labels.add_theme_constant_override("separation", 0)
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(labels)

	var title_label := _label(title_text, 10, Color("a9adb5"))
	labels.add_child(title_label)

	var value_label := _label(str(value), 18, value_color)
	labels.add_child(value_label)
	return card


func _make_button(button_text: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 48)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("21170f") if primary else Color("f0dfc9"))
	button.add_theme_color_override("font_hover_color", Color("17120d") if primary else Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(primary, false))
	button.add_theme_stylebox_override("hover", _button_style(primary, true))
	button.add_theme_stylebox_override("pressed", _button_style(primary, true))
	return button


func _label(text_value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.065, 0.94)
	style.border_color = Color("956d48")
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.shadow_color = Color(0, 0, 0, 0.6)
	style.shadow_size = 16
	style.shadow_offset = Vector2(0, 7)
	return style


func _stat_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.12, 0.15, 0.92)
	style.border_color = Color("55483e")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	return style


func _button_style(primary: bool, highlighted: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("d4a45b") if primary else Color(0.11, 0.13, 0.17, 0.94)
	if highlighted:
		style.bg_color = Color("edc373") if primary else Color("29262a")
	style.border_color = Color("f0ce8d") if primary else Color("765d44")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	return style


func _clear_run_stats() -> void:
	if get_tree().has_meta("run_gold"):
		get_tree().remove_meta("run_gold")
	if get_tree().has_meta("run_gems"):
		get_tree().remove_meta("run_gems")


func _restart_game() -> void:
	_clear_run_stats()
	get_tree().change_scene_to_file("res://world.tscn")


func _return_to_main_menu() -> void:
	_clear_run_stats()
	get_tree().change_scene_to_file("res://main.tscn")


func _quit_game() -> void:
	get_tree().quit()
