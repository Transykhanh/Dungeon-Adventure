extends Area2D

@export_range(1, 10) var heal_amount: int = 2

var has_been_picked_up := false


func _ready() -> void:
	$AnimatedSprite2D.play("idle")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if has_been_picked_up or not body.is_in_group("player") or not body.has_method("heal"):
		return
	var healed_amount: int = int(body.call("heal", heal_amount))
	if healed_amount > 0:
		has_been_picked_up = true
		queue_free()
