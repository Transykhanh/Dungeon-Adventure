extends Control

const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://MobileControls/MobileControls.tscn")

var settings_panel: Control
var music_setting_button: Button


func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.025, 0.055, 0.28)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var menu := VBoxContainer.new()
	menu.name = "Menu"
	menu.custom_minimum_size = Vector2(480, 470)
	menu.set_anchors_preset(Control.PRESET_CENTER)
	menu.position = Vector2(-240, -235)
	menu.size = Vector2(480, 470)
	menu.alignment = BoxContainer.ALIGNMENT_CENTER
	menu.add_theme_constant_override("separation", 17)
	add_child(menu)

	var title := Label.new()
	title.text = "DUNGEON\nGAME"
	title.custom_minimum_size = Vector2(480, 180)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 68)
	title.add_theme_color_override("font_color", Color("a9a23e"))
	title.add_theme_color_override("font_outline_color", Color("160f20"))
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_shadow_color", Color(0.1, 0.025, 0.12, 0.95))
	title.add_theme_constant_override("shadow_offset_x", 6)
	title.add_theme_constant_override("shadow_offset_y", 8)
	menu.add_child(title)

	var play_button := _make_button("PLAY")
	play_button.pressed.connect(_on_btn_play_pressed)
	menu.add_child(play_button)

	var quit_button := _make_button("EXIT")
	quit_button.pressed.connect(_on_btn_quit_pressed)
	menu.add_child(quit_button)

	var settings_button := Button.new()
	settings_button.text = "⚙"
	settings_button.tooltip_text = "Bật / tắt nhạc nền"
	settings_button.custom_minimum_size = Vector2(54, 50)
	settings_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	settings_button.add_theme_font_size_override("font_size", 26)
	settings_button.add_theme_color_override("font_color", Color.WHITE)
	settings_button.add_theme_stylebox_override("normal", _button_style(Color("765145")))
	settings_button.add_theme_stylebox_override("hover", _button_style(Color("94705b")))
	settings_button.add_theme_stylebox_override("pressed", _button_style(Color("5a3b36")))
	settings_button.tooltip_text = "Settings"
	settings_button.pressed.connect(_show_settings)
	menu.add_child(settings_button)


func _make_button(label_text: String) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(210, 72)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 28)
	button.add_theme_color_override("font_color", Color("fff5e9"))
	button.add_theme_color_override("font_hover_color", Color("fff0c8"))
	button.add_theme_stylebox_override("normal", _button_style(Color("795447")))
	button.add_theme_stylebox_override("hover", _button_style(Color("98705b")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("5b3d37")))
	return button


func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("32222b")
	style.set_border_width_all(5)
	style.set_corner_radius_all(5)
	style.shadow_color = Color(0.05, 0.025, 0.08, 0.8)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 4)
	return style


func _on_settings_pressed() -> void:
	var music := get_node_or_null("/root/Music") as AudioStreamPlayer
	if music != null:
		music.stream_paused = not music.stream_paused
	_update_music_setting_label()


func _show_settings() -> void:
	if settings_panel != null and is_instance_valid(settings_panel):
		settings_panel.show()
		_update_music_setting_label()
		return

	settings_panel = Control.new()
	settings_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_panel.z_index = 10
	add_child(settings_panel)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.02, 0.03, 0.75)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	settings_panel.add_child(shade)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(380, 290)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-190, -145)
	panel.size = Vector2(380, 290)
	panel.add_theme_stylebox_override("panel", _button_style(Color("28252f")))
	settings_panel.add_child(panel)
	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 14)
	panel.add_child(content)
	var title := Label.new()
	title.text = "SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("f3d28d"))
	content.add_child(title)

	music_setting_button = _make_button("")
	music_setting_button.custom_minimum_size = Vector2(280, 58)
	music_setting_button.pressed.connect(_on_settings_pressed)
	content.add_child(music_setting_button)
	_update_music_setting_label()

	var layout_button := _make_button("CUSTOM MOBILE LAYOUT")
	layout_button.custom_minimum_size = Vector2(280, 58)
	layout_button.pressed.connect(_open_main_menu_layout_editor)
	content.add_child(layout_button)

	var close_button := _make_button("CLOSE")
	close_button.custom_minimum_size = Vector2(200, 52)
	close_button.pressed.connect(settings_panel.hide)
	content.add_child(close_button)


func _update_music_setting_label() -> void:
	if not is_instance_valid(music_setting_button):
		return
	var music := get_node_or_null("/root/Music") as AudioStreamPlayer
	var music_enabled := music == null or not music.stream_paused
	music_setting_button.text = "MUSIC: ON" if music_enabled else "MUSIC: OFF"


func _open_main_menu_layout_editor() -> void:
	settings_panel.hide()
	var mobile_controls := MOBILE_CONTROLS_SCENE.instantiate()
	add_child(mobile_controls)
	mobile_controls.connect("layout_edit_finished", _on_main_menu_layout_editor_finished)
	mobile_controls.call_deferred("begin_layout_edit", false)


func _on_main_menu_layout_editor_finished() -> void:
	var mobile_controls := get_node_or_null("MobileControls")
	if mobile_controls != null:
		mobile_controls.queue_free()
	if is_instance_valid(settings_panel):
		settings_panel.show()


func _on_btn_quit_pressed() -> void:
	get_tree().quit()


func _on_btn_play_pressed() -> void:
	get_tree().change_scene_to_file("res://world.tscn")
