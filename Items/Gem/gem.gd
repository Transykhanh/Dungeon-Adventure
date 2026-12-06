extends Area2D

@export var gem_value: int = 1


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("add_gem"):
		body.call("add_gem", gem_value)
		queue_free()
