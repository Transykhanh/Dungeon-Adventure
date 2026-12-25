extends Node2D

signal room_activated

@onready var open_sprite: Sprite2D = $open
@onready var closed_sprite: Sprite2D = $closed
@onready var blocker: CollisionShape2D = $StaticBody2D/CollisionShape2D
@onready var area: Area2D = $Area2D

var is_locked := false
var has_activated_room := false


func _ready() -> void:
	open_door()
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if has_activated_room and is_locked:
		_check_room_clear()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or has_activated_room:
		return
	has_activated_room = true
	is_locked = true
	room_activated.emit()
	_check_room_clear()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and is_locked:
		close_door()


func close_door() -> void:
	is_locked = true
	open_sprite.hide()
	closed_sprite.show()
	blocker.set_deferred("disabled", false)


func open_door() -> void:
	is_locked = false
	open_sprite.show()
	closed_sprite.hide()
	blocker.set_deferred("disabled", true)


func _check_room_clear() -> void:
	for enemy in get_tree().get_nodes_in_group("room_enemies"):
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion():
			continue
		var dead_state: Variant = enemy.get("dead")
		if dead_state == true:
			continue
		var health_state: Variant = enemy.get("health")
		if health_state != null and int(health_state) <= 0:
			continue
		return
	open_door()
