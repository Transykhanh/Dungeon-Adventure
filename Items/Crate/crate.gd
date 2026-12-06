extends StaticBody2D

const LOOT_DROP := preload("res://Items/Coin/coin_drop.gd")
const DEFAULT_EXPLOSION_SCENE: PackedScene = preload("res://Items/Explosion/ExplosionEffect.tscn")

@export var health: int = 3
@export var explosion_scene: PackedScene = DEFAULT_EXPLOSION_SCENE
@export_range(0.0, 1.0) var explosion_chance: float = 0.3

var broken := false


func _ready() -> void:
	add_to_group("crates")


func take_damage(amount: int = 1) -> void:
	if broken:
		return
	health -= maxi(1, amount)
	if health <= 0:
		break_crate()


func break_crate() -> void:
	if broken:
		return
	broken = true
	LOOT_DROP.try_drop_loot(self, 0.9, 0.25)

	if explosion_scene != null and randf() < clampf(explosion_chance, 0.0, 1.0):
		var explosion := explosion_scene.instantiate() as Node2D
		if explosion != null:
			get_tree().current_scene.add_child(explosion)
			explosion.global_position = global_position

	queue_free()
