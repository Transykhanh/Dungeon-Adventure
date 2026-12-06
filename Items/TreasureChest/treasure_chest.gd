extends Area2D

@export var coin_scene: PackedScene
@export var gem_scene: PackedScene
@export var heart_scene: PackedScene
@export_range(0, 30) var coin_count: int = 10
@export_range(0, 20) var gem_count: int = 5
@export_range(0.0, 1.0) var heart_drop_chance: float = 0.5
@export var chest_open: Texture2D
@export var chest_closed: Texture2D

var is_opened := false
var player_nearby := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var interaction_area: Area2D = $InteractionArea


func _ready() -> void:
	interaction_area.body_entered.connect(_on_player_enter)
	interaction_area.body_exited.connect(_on_player_exit)
	sprite.texture = chest_closed


func _input(event: InputEvent) -> void:
	if not player_nearby or is_opened:
		return
	if event is InputEventKey and event.pressed and not event.is_echo() and event.physical_keycode == KEY_E:
		open_chest()
		get_viewport().set_input_as_handled()


func _on_player_enter(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true


func _on_player_exit(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false


func open_chest() -> void:
	if is_opened:
		return
	is_opened = true
	sprite.texture = chest_open
	interaction_area.monitoring = false
	_spawn_loot(coin_scene, coin_count)
	_spawn_loot(gem_scene, gem_count)
	if heart_scene != null and randf() < clampf(heart_drop_chance, 0.0, 1.0):
		_spawn_loot(heart_scene, 1)


func _spawn_loot(loot_scene: PackedScene, amount: int) -> void:
	if loot_scene == null:
		return
	for index in range(amount):
		var loot := loot_scene.instantiate() as Node2D
		if loot == null:
			continue
		get_parent().add_child(loot)
		var direction := Vector2.from_angle(randf_range(0.0, TAU))
		var distance := randf_range(12.0, 38.0)
		loot.global_position = global_position + direction * distance
