extends StaticBody2D

const LOOT_DROP := preload("res://Items/Coin/coin_drop.gd")

@export var health: int = 3


func _ready() -> void:
	add_to_group("crates")


func take_damage(damage: int = 1) -> void:
	health -= damage
	if health <= 0:
		break_crate()


func break_crate() -> void:
	LOOT_DROP.try_drop_loot(self, 0.85, 0.15)
	queue_free()
