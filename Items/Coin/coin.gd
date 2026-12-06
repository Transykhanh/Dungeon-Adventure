extends Area2D

@export var gold_value: int = 1


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("add_gold"):
		body.call("add_gold", gold_value)
		queue_free()
