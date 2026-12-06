extends AnimatedSprite2D

@export var animation_name: StringName = &"slash"


func _ready() -> void:
	if not sprite_frames.has_animation(animation_name):
		queue_free()
		return
	play(animation_name)
	animation_finished.connect(_on_animation_finished)


func _on_animation_finished() -> void:
	queue_free()
