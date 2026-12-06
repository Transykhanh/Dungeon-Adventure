extends AnimatedSprite2D

@export var damage: int = 2

@onready var damage_area: Area2D = $DamageArea


func _ready() -> void:
	animation_finished.connect(_on_animation_finished)
	play("explode")
	damage_area.collision_layer = 0
	damage_area.collision_mask = 5 # Player uses layer 1 normally and layer 4 while jumping.
	damage_area.monitoring = true
	_damage_overlapping_player.call_deferred()


func _damage_overlapping_player() -> void:
	await get_tree().create_timer(0.1).timeout
	if not is_instance_valid(damage_area):
		return

	for body in damage_area.get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("take_damage"):
			body.call("take_damage", damage)

	damage_area.monitoring = false


func _on_animation_finished() -> void:
	queue_free()
