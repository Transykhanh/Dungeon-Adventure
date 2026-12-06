extends AnimatedSprite2D


func _ready() -> void:
	sprite_frames.set_animation_loop(&"attack", false)
	animation_finished.connect(_on_animation_finished)
	play("attack")


func _on_animation_finished() -> void:
	queue_free()
