extends CanvasLayer

signal layout_edit_finished

const LAYOUT_PATH := "user://mobile_layout.cfg"
const MOVABLE_CONTROL_PATHS := [
	"DPadContainer/VirtualJoystick",
	"DPadContainer/nhay",
	"DPadContainer/E",
	"ActionContainer/btnThuong",
	"ActionContainer/btn1",
	"ActionContainer/btn2",
	"ActionContainer/btn3",
	"ActionContainer/btn4",
]

@onready var interact_button: TouchScreenButton = $DPadContainer/E
@onready var movement_joystick: Node = $DPadContainer/VirtualJoystick

var layout_overlay: Control
var save_layout_button: Button
var layout_controls: Array[CanvasItem] = []
var layout_actions: Dictionary = {}
var default_layout_positions: Dictionary = {}
var dragged_control: CanvasItem
var drag_offset := Vector2.ZERO
var editing_layout := false
var pause_game_for_layout := true
var save_button_pressed := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("mobile_controls")
	movement_joystick.add_to_group("mobile_movement_joystick")
	for node_path in MOVABLE_CONTROL_PATHS:
		var control := get_node_or_null(node_path) as CanvasItem
		if control != null:
			layout_controls.append(control)
	for control in layout_controls:
		var viewport_size := get_viewport().get_visible_rect().size
		var position := _control_local_position(control)
		default_layout_positions[str(get_path_to(control))] = Vector2(position.x / viewport_size.x, position.y / viewport_size.y)
	_load_mobile_layout()
	_build_layout_overlay()
	if not InputMap.has_action("interact"):
		InputMap.add_action("interact")
	interact_button.hide()


func _process(_delta: float) -> void:
	var should_show := false
	for target in get_tree().get_nodes_in_group("interactables"):
		if is_instance_valid(target) and target.has_method("can_interact") and target.can_interact():
			should_show = true
			break
	interact_button.visible = should_show


func begin_layout_edit(should_pause_game: bool = true) -> void:
	if editing_layout:
		return
	editing_layout = true
	pause_game_for_layout = should_pause_game
	if pause_game_for_layout:
		get_tree().paused = true
	layout_overlay.show()
	for control in layout_controls:
		if control is TouchScreenButton:
			layout_actions[control] = (control as TouchScreenButton).action
			(control as TouchScreenButton).action = ""
	if movement_joystick.has_method("release"):
		movement_joystick.call("release")
	if movement_joystick is Control:
		(movement_joystick as Control).set_process_input(false)


func _build_layout_overlay() -> void:
	layout_overlay = Control.new()
	layout_overlay.name = "MobileLayoutEditor"
	layout_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	layout_overlay.hide()
	layout_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layout_overlay)

	var toolbar := PanelContainer.new()
	toolbar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	toolbar.offset_bottom = 84.0
	toolbar.mouse_filter = Control.MOUSE_FILTER_STOP
	layout_overlay.add_child(toolbar)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	toolbar.add_child(row)
	var hint := Label.new()
	hint.text = "Drag controls to move them"
	hint.add_theme_color_override("font_color", Color.WHITE)
	row.add_child(hint)
	var reset_button := Button.new()
	reset_button.text = "Reset"
	reset_button.pressed.connect(_reset_mobile_layout)
	row.add_child(reset_button)
	save_layout_button = Button.new()
	save_layout_button.text = "Save layout"
	save_layout_button.pressed.connect(_finish_layout_edit)
	row.add_child(save_layout_button)


func _input(event: InputEvent) -> void:
	if not editing_layout:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if _is_over_save_button(event.position):
				save_button_pressed = true
				get_viewport().set_input_as_handled()
			else:
				_begin_control_drag(event.position)
		else:
			if save_button_pressed:
				save_button_pressed = false
				if _is_over_save_button(event.position):
					_finish_layout_edit()
			dragged_control = null
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and dragged_control != null:
		_move_dragged_control(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _is_over_save_button(event.position):
				save_button_pressed = true
				get_viewport().set_input_as_handled()
			else:
				_begin_control_drag(event.position)
		else:
			if save_button_pressed:
				save_button_pressed = false
				if _is_over_save_button(event.position):
					_finish_layout_edit()
			dragged_control = null
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and dragged_control != null:
		_move_dragged_control(event.position)
		get_viewport().set_input_as_handled()


func _begin_control_drag(screen_position: Vector2) -> void:
	var toolbar := layout_overlay.get_child(0) as Control
	if toolbar.get_global_rect().has_point(screen_position):
		return
	var nearest_distance := 110.0
	for control in layout_controls:
		var center := control.get_global_transform_with_canvas().origin
		var distance := center.distance_to(screen_position)
		if distance < nearest_distance:
			nearest_distance = distance
			dragged_control = control
	if dragged_control != null:
		drag_offset = _control_global_position(dragged_control) - screen_position
		get_viewport().set_input_as_handled()


func _is_over_save_button(screen_position: Vector2) -> bool:
	return is_instance_valid(save_layout_button) and save_layout_button.get_global_rect().has_point(screen_position)


func _move_dragged_control(screen_position: Vector2) -> void:
	var parent := dragged_control.get_parent() as CanvasItem
	var local_position := parent.get_global_transform_with_canvas().affine_inverse() * (screen_position + drag_offset)
	if dragged_control is Control:
		(dragged_control as Control).position = local_position
	elif dragged_control is Node2D:
		(dragged_control as Node2D).position = local_position


func _control_global_position(control: CanvasItem) -> Vector2:
	return control.get_global_transform_with_canvas().origin


func _finish_layout_edit() -> void:
	_save_mobile_layout()
	_edit_layout_state(false)


func _edit_layout_state(enabled: bool) -> void:
	editing_layout = enabled
	layout_overlay.visible = enabled
	if enabled:
		return
	for control in layout_actions:
		if is_instance_valid(control):
			(control as TouchScreenButton).action = layout_actions[control]
	layout_actions.clear()
	if movement_joystick is Control:
		(movement_joystick as Control).set_process_input(true)
	if pause_game_for_layout:
		get_tree().paused = false
	layout_edit_finished.emit()


func _reset_mobile_layout() -> void:
	for control in layout_controls:
		var path := str(get_path_to(control))
		_set_control_position(control, default_layout_positions[path])
	_save_mobile_layout()


func _set_control_position(control: CanvasItem, value: Vector2) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var local_position := Vector2(value.x * viewport_size.x, value.y * viewport_size.y)
	if control is Control:
		(control as Control).position = local_position
	elif control is Node2D:
		(control as Node2D).position = local_position


func _save_mobile_layout() -> void:
	var config := ConfigFile.new()
	var viewport_size := get_viewport().get_visible_rect().size
	for control in layout_controls:
		var local_position := _control_local_position(control)
		config.set_value("positions", str(get_path_to(control)), Vector2(local_position.x / viewport_size.x, local_position.y / viewport_size.y))
	var error := config.save(LAYOUT_PATH)
	if error != OK:
		push_warning("Could not save mobile layout: %s" % error_string(error))


func _load_mobile_layout() -> void:
	var config := ConfigFile.new()
	if config.load(LAYOUT_PATH) != OK:
		return
	for control in layout_controls:
		var path := str(get_path_to(control))
		if config.has_section_key("positions", path):
			_set_control_position(control, config.get_value("positions", path, Vector2.ZERO))


func _control_local_position(control: CanvasItem) -> Vector2:
	if control is Control:
		return (control as Control).position
	return (control as Node2D).position
