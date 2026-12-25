extends AnimatedSprite2D

const NEXT_LEVEL_SCENE := "res://Level2.tscn"
@export var interaction_range: float = 72.0

var player: Node2D
var interaction_prompt: Label


func _ready() -> void:
	add_to_group("interactables")
	play("portal")
	interaction_prompt = Label.new()
	interaction_prompt.text = "Press E to enter Level 2"
	interaction_prompt.position = Vector2(-74.0, -66.0)
	interaction_prompt.add_theme_font_size_override("font_size", 12)
	interaction_prompt.add_theme_color_override("font_color", Color("fff0bd"))
	interaction_prompt.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	interaction_prompt.add_theme_constant_override("shadow_offset_x", 1)
	interaction_prompt.add_theme_constant_override("shadow_offset_y", 1)
	interaction_prompt.hide()
	add_child(interaction_prompt)


func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
	var is_nearby := is_instance_valid(player) and global_position.distance_to(player.global_position) <= interaction_range
	interaction_prompt.visible = is_nearby


func can_interact() -> bool:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
	return is_instance_valid(player) and global_position.distance_to(player.global_position) <= interaction_range


func interact() -> void:
	if can_interact():
		get_tree().call_deferred("change_scene_to_file", NEXT_LEVEL_SCENE)
