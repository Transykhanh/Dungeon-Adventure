extends RefCounted

const COIN_SCENE: PackedScene = preload("res://Items/Coin/Coin.tscn")
const GEM_SCENE: PackedScene = preload("res://Items/Gem/Gem.tscn")


static func try_drop_loot(source: Node2D, drop_chance: float = 0.35, gem_chance: float = 0.25) -> void:
	if not is_instance_valid(source) or randf() >= clampf(drop_chance, 0.0, 1.0):
		return

	var loot_scene: PackedScene = GEM_SCENE if randf() < clampf(gem_chance, 0.0, 1.0) else COIN_SCENE
	var loot := loot_scene.instantiate() as Node2D
	if loot == null:
		return

	var world := source.get_tree().current_scene
	world.add_child(loot)
	loot.global_position = source.global_position
