
extends Node2D

signal room_activated

@onready var open_sprite: Sprite2D = $open
@onready var closed_sprite: Sprite2D = $closed
@onready var blocker: CollisionShape2D = $StaticBody2D/CollisionShape2D
@onready var area: Area2D = $Area2D

var is_locked := false


func _ready() -> void:
	open_door()
	area.body_entered.connect(_on_body_entered)
	call_deferred("_watch_room_enemies")


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_locked:
		close_door()
		room_activated.emit()
		call_deferred("_check_enemies_after_removal")


func close_door() -> void:
	is_locked = true
	open_sprite.hide()
	closed_sprite.show()
	blocker.set_deferred("disabled", false)
	print("Cửa đã đóng")


func open_door() -> void:
	is_locked = false
	open_sprite.show()
	closed_sprite.hide()
	blocker.set_deferred("disabled", true)
	print("Cửa đã mở")


func _watch_room_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("room_enemies"):
		if not enemy.tree_exiting.is_connected(_check_enemies):
			enemy.tree_exiting.connect(_check_enemies)


func _check_enemies() -> void:
	call_deferred("_check_enemies_after_removal")


func _check_enemies_after_removal() -> void:
	if is_locked and get_tree().get_nodes_in_group("room_enemies").is_empty():
		open_door()
