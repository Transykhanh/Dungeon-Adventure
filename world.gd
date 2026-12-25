extends Node2D

const STONE_WALL_SOURCE_ID := 6
const CRATE_SOURCE_ID := 4
const ROOM_RECT := Rect2(944.0, 320.0, 400.0, 304.0)
const BOSS_ROOM_RECT := Rect2(944.0, 320.0, 400.0, 304.0)
const HUD_SCRIPT := preload("res://HUD/hud.gd")
const BOSS_PORTAL_SCENE: PackedScene = preload("res://Items/portal/portal.tscn")

func _ready() -> void:
	var floor_map := $floors as TileMap
	var wall_map := $walls as TileMap
	var prop_map := $props as TileMap
	if floor_map == null or wall_map == null or prop_map == null:
		return

	# Divide the large eastern chamber into connected upper, middle, and lower rooms.
	# The gaps in each wall are intentional doorways.
	_add_horizontal_wall(floor_map, wall_map, 10, 59, 81, [62, 78])
	_add_horizontal_wall(floor_map, wall_map, 19, 59, 81, [63, 77])
	_add_vertical_wall(floor_map, wall_map, 70, 11, 18, [14, 15])
	_add_vertical_wall(floor_map, wall_map, 70, 5, 9, [7])
	_add_vertical_wall(floor_map, wall_map, 70, 20, 24, [22])

	# Add a pair of breakable crates as small rewards in the lower room.
	_add_crate(floor_map, prop_map, Vector2i(66, 22))
	_add_crate(floor_map, prop_map, Vector2i(78, 22))
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if ROOM_RECT.has_point(enemy.global_position) and not enemy.is_in_group("bosses"):
			enemy.add_to_group("room_enemies")

	var hud_layer := CanvasLayer.new()
	hud_layer.name = "HUDLayer"
	hud_layer.layer = 10
	add_child(hud_layer)
	var hud := Control.new()
	hud.name = "HUD"
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.set_script(HUD_SCRIPT)
	hud_layer.add_child(hud)


func is_enemy_aggro_enabled(enemy: Node2D) -> bool:
	if not enemy.is_in_group("bosses"):
		return true
	var player := get_tree().get_first_node_in_group("player") as Node2D
	return is_instance_valid(player) and BOSS_ROOM_RECT.has_point(player.global_position)


func on_boss_defeated() -> void:
	if has_node("BossPortal"):
		return
	var portal := BOSS_PORTAL_SCENE.instantiate() as Node2D
	if portal == null:
		return
	portal.name = "BossPortal"
	add_child(portal)
	portal.global_position = BOSS_ROOM_RECT.get_center()


func _add_horizontal_wall(floors: TileMap, walls: TileMap, y: int, x_start: int, x_end: int, doorways: Array) -> void:
	for x in range(x_start, x_end + 1):
		if doorways.has(x):
			continue
		_add_wall_if_floor_exists(floors, walls, Vector2i(x, y))


func _add_vertical_wall(floors: TileMap, walls: TileMap, x: int, y_start: int, y_end: int, doorways: Array) -> void:
	for y in range(y_start, y_end + 1):
		if doorways.has(y):
			continue
		_add_wall_if_floor_exists(floors, walls, Vector2i(x, y))


func _add_wall_if_floor_exists(floors: TileMap, walls: TileMap, cell: Vector2i) -> void:
	if floors.get_cell_source_id(0, cell) != -1 and walls.get_cell_source_id(0, cell) == -1:
		walls.set_cell(0, cell, STONE_WALL_SOURCE_ID)


func _add_crate(floors: TileMap, props: TileMap, cell: Vector2i) -> void:
	if floors.get_cell_source_id(0, cell) != -1 and props.get_cell_source_id(0, cell) == -1:
		props.set_cell(0, cell, CRATE_SOURCE_ID)
