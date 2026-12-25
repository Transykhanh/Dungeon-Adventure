extends CharacterBody2D

const COMBAT_FEEDBACK := preload("res://HUD/combat_feedback.gd")
const SLASH_EFFECT_SCENE: PackedScene = preload("res://skill/SlashEffect.tscn")
const CRATE_EXPLOSION_SCENE: PackedScene = preload("res://Items/Explosion/ExplosionEffect.tscn")
const SWORD_SLASH_SKILL_SCENE: PackedScene = preload("res://skill/sword/sword_slash_skill.tscn")
const SKILL_CONFIG := {
	1: {"animation": &"slash", "damage": 2, "range": 58.0, "cooldown": 1.0, "aoe": false},
	2: {"animation": &"slash-down", "damage": 4, "range": 82.0, "cooldown": 2.5, "aoe": false},
	3: {"animation": &"slash-spin", "damage": 6, "range": 108.0, "cooldown": 5.0, "aoe": true},
	4: {"animation": &"slash", "damage": 8, "range": 140.0, "cooldown": 8.0, "aoe": false},
}

signal health_changed(current: int, maximum: int)
signal gold_changed(total: int)
signal gems_changed(total: int)

## Top-down movement for the dungeon floor.
@export var walk_speed: float = 120.0
@export var run_speed: float = 200.0
@export var acceleration: float = 1000.0
@export var jump_duration: float = 0.45
@export var jump_height: float = 18.0
@export var max_health: int = 10
@export_range(1, 10) var hits_per_hp: int = 5
@export var attack_range: float = 20.0
@export var enemy_attack_range: float = 48.0
@export var attack_damage: int = 1
@export_range(-1.0, 1.0) var attack_front_dot: float = 0.5
@export_range(0.0, 1.0) var crate_gem_chance: float = 0.15
@export_range(0.0, 1.0) var crate_explosion_chance: float = 0.3
@export var walk_step_interval: float = 0.48
@export var run_step_interval: float = 0.32

@onready var anim: AnimatedSprite2D = $Container/AnimatedSprite2D
@onready var character_visual: Node2D = $Container
@onready var attack_sound: AudioStreamPlayer = $AttackSound
@onready var footstep_sound: AudioStreamPlayer = $FootstepSound
@onready var crate_sound: AudioStreamPlayer = $CrateSound
@onready var slash_sound: AudioStreamPlayer = $SlashSound
@onready var crate_break_sound: AudioStreamPlayer = $CrateBreakSound

var is_attacking := false
var jump_time_left := 0.0
var visual_base_y := 0.0
var health: int
var gold := 0
var gems := 0
var incoming_hit_count := 0
var hurt_time_left := 0.0
var is_dead := false
var facing_direction := Vector2.RIGHT
var footstep_timer := 0.0
var crate_hits: Dictionary = {}
var skill_cooldowns := {1: 0.0, 2: 0.0, 3: 0.0, 4: 0.0}


func _ready() -> void:
	add_to_group("player")
	health = max_health
	# Keep the attack usable even in projects where the action was not added
	# through Project Settings yet. J and left mouse button both attack.
	if not InputMap.has_action("attack"):
		InputMap.add_action("attack")
		var attack_key := InputEventKey.new()
		attack_key.physical_keycode = KEY_J
		InputMap.action_add_event("attack", attack_key)
		var attack_mouse := InputEventMouseButton.new()
		attack_mouse.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("attack", attack_mouse)
	if not InputMap.has_action("interact"):
		InputMap.add_action("interact")
		var interact_key := InputEventKey.new()
		interact_key.physical_keycode = KEY_E
		InputMap.action_add_event("interact", interact_key)
	for skill_id in range(1, 5):
		var mobile_skill_action := "skill_%d" % skill_id
		if not InputMap.has_action(mobile_skill_action):
			InputMap.add_action(mobile_skill_action)

	anim.animation_finished.connect(_on_animation_finished)
	visual_base_y = character_visual.position.y
	anim.play("idle")


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	var skill_id := 0
	match key_event.physical_keycode:
		KEY_1:
			skill_id = 1
		KEY_2:
			skill_id = 2
		KEY_3:
			skill_id = 3
		KEY_4:
			skill_id = 4
	if skill_id > 0 and _use_skill(skill_id):
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if Input.is_action_just_pressed("interact"):
		if _interact_with_nearest_target():
			return
	for skill_id in skill_cooldowns:
		skill_cooldowns[skill_id] = maxf(0.0, skill_cooldowns[skill_id] - delta)
	hurt_time_left = maxf(0.0, hurt_time_left - delta)
	footstep_timer = maxf(0.0, footstep_timer - delta)

	for skill_id in range(1, 5):
		if Input.is_action_just_pressed("skill_%d" % skill_id):
			_use_skill(skill_id)
			break

	var horizontal := float(Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D))
	horizontal -= float(Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A))
	var vertical := float(Input.is_action_pressed("ui_down") or Input.is_physical_key_pressed(KEY_S))
	vertical -= float(Input.is_action_pressed("ui_up") or Input.is_physical_key_pressed(KEY_W))
	var direction := Vector2(horizontal, vertical)
	# Read the joystick vector directly as well as its InputMap actions. This keeps
	# mobile facing in sync even when synthesized ui_* actions are not polled in
	# the same physics frame as the touch input.
	var mobile_joysticks := get_tree().get_nodes_in_group("mobile_movement_joystick")
	if not mobile_joysticks.is_empty():
		var joystick := mobile_joysticks[0] as Node
		if is_instance_valid(joystick) and joystick.has_method("get_value"):
			var joystick_direction: Vector2 = joystick.call("get_value")
			if not joystick_direction.is_zero_approx():
				direction = joystick_direction
	direction = direction.normalized()
	var moving := not direction.is_zero_approx()
	var running := moving and Input.is_key_pressed(KEY_SHIFT)
	var target_speed := run_speed if running else walk_speed

	if moving:
		velocity = velocity.move_toward(direction * target_speed, acceleration * delta)
		_update_facing(direction)
	else:
		# Stop on the exact frame input is released, without sliding on the floor.
		velocity = Vector2.ZERO

	if Input.is_action_just_pressed("ui_accept") and jump_time_left <= 0.0:
		jump_time_left = jump_duration

	if jump_time_left > 0.0:
		jump_time_left = maxf(0.0, jump_time_left - delta)
		var jump_progress := 1.0 - jump_time_left / jump_duration
		character_visual.position.y = visual_base_y - sin(jump_progress * PI) * jump_height
		collision_layer = 4
		collision_mask = 1
	else:
		character_visual.position.y = visual_base_y
		collision_layer = 1
		collision_mask = 3

	if Input.is_action_just_pressed("attack") and not is_attacking:
		is_attacking = true
		anim.play("attack")
		slash_sound.play()
		_hit_nearby_enemies()
		_hit_crate()
	elif not is_attacking:
		if hurt_time_left > 0.0:
			anim.play("hurt")
		elif jump_time_left > 0.0:
			anim.play("jump")
		elif moving:
			anim.play("run")
		else:
			anim.play("idle")

	if moving and jump_time_left <= 0.0 and not is_attacking and footstep_timer <= 0.0:
		footstep_sound.play()
		footstep_timer = run_step_interval if running else walk_step_interval
	elif not moving or jump_time_left > 0.0 or is_attacking:
		footstep_timer = 0.0

	move_and_slide()
	_collect_tile_loot()


func _interact_with_nearest_target() -> bool:
	var closest_target: Node2D
	var closest_distance := INF
	for target in get_tree().get_nodes_in_group("interactables"):
		if not is_instance_valid(target) or not target is Node2D:
			continue
		if not target.has_method("can_interact") or not target.call("can_interact"):
			continue
		if not target.has_method("interact"):
			continue
		var distance := global_position.distance_squared_to(target.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest_target = target
	if is_instance_valid(closest_target):
		closest_target.call("interact")
		return true
	return false


func _use_skill(skill_id: int) -> bool:
	if is_dead or is_attacking or jump_time_left > 0.0 or skill_cooldowns[skill_id] > 0.0:
		return false

	var skill: Dictionary = SKILL_CONFIG[skill_id]
	var animation_name: StringName = skill["animation"]
	var skill_range: float = skill["range"]
	var skill_damage: int = skill["damage"]
	var is_aoe: bool = skill["aoe"]

	is_attacking = true
	anim.play("attack")
	slash_sound.play()
	skill_cooldowns[skill_id] = skill["cooldown"]
	if skill_id == 4:
		_spawn_sword_slash_skill()
	else:
		_spawn_skill_effect(skill_id, animation_name)
	_hit_skill_enemies(skill_damage, skill_range, is_aoe)
	return true


func _spawn_sword_slash_skill() -> void:
	var effect := SWORD_SLASH_SKILL_SCENE.instantiate() as AnimatedSprite2D
	if effect == null:
		return
	var world := get_tree().current_scene as Node2D
	world.add_child(effect)
	effect.scale = Vector2(0.8, 0.8)
	var skill_direction := _get_skill_facing_direction()
	effect.global_position = global_position + skill_direction * 28.0
	_orient_skill_effect(effect, Vector2.RIGHT, skill_direction)

func _spawn_skill_effect(skill_id: int, animation_name: StringName) -> void:
	var effect := SLASH_EFFECT_SCENE.instantiate() as AnimatedSprite2D
	if effect == null:
		return
	effect.set("animation_name", animation_name)
	var world := get_tree().current_scene as Node2D
	world.add_child(effect)
	effect.scale = Vector2(0.8, 0.8)
	if skill_id == 3:
		effect.global_position = global_position
	else:
		var skill_direction := _get_skill_facing_direction()
		effect.global_position = global_position + skill_direction * 18.0
		var base_direction := Vector2.DOWN if skill_id == 2 else Vector2.RIGHT
		_orient_skill_effect(effect, base_direction, skill_direction)


func _get_skill_facing_direction() -> Vector2:
	return facing_direction


func _orient_skill_effect(effect: AnimatedSprite2D, base_direction: Vector2, target_direction: Vector2) -> void:
	effect.flip_h = false
	effect.flip_v = false
	effect.rotation = 0.0
	if target_direction == base_direction:
		return
	if target_direction == -base_direction:
		if base_direction.x != 0.0:
			effect.flip_h = true
		else:
			effect.flip_v = true
		return
	effect.rotation = target_direction.angle() - base_direction.angle()

func _hit_skill_enemies(skill_damage: int, skill_range: float, is_aoe: bool) -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var to_enemy: Vector2 = enemy.global_position - global_position
		if to_enemy.length() > skill_range:
			continue
		if not is_aoe and not to_enemy.is_zero_approx() and _get_skill_facing_direction().dot(to_enemy.normalized()) < attack_front_dot:
			continue
		enemy.call("take_damage", skill_damage)
		COMBAT_FEEDBACK.show_damage(enemy, skill_damage, Color("ffd36b"))
		_spawn_hit_effect(enemy)
		attack_sound.play()


func _on_animation_finished() -> void:
	if anim.animation == "attack":
		is_attacking = false
	elif anim.animation == "death":
		get_tree().set_meta("run_gold", gold)
		get_tree().set_meta("run_gems", gems)
		get_tree().change_scene_to_file("res://GameOver/GameOver.tscn")


func take_damage(amount: int = 1) -> void:
	if is_dead or hurt_time_left > 0.0 or jump_time_left > 0.0:
		return
	incoming_hit_count += maxi(1, amount)
	if incoming_hit_count < hits_per_hp:
		COMBAT_FEEDBACK.show_damage(self, randi_range(20, 180), Color("ff7777"))
		return

	var health_damage := int(incoming_hit_count / hits_per_hp)
	incoming_hit_count %= hits_per_hp
	health = maxi(0, health - health_damage)
	health_changed.emit(health, max_health)
	COMBAT_FEEDBACK.show_damage(self, randi_range(20, 180), Color("ff5c5c"))
	if health <= 0:
		is_dead = true
		is_attacking = false
		velocity = Vector2.ZERO
		anim.play("death")
	else:
		hurt_time_left = 0.5
		is_attacking = false
		anim.play("hurt")


func heal(amount: int = 1) -> int:
	if is_dead or amount <= 0:
		return 0
	var previous_health := health
	health = mini(max_health, health + amount)
	var restored_health := health - previous_health
	if restored_health > 0:
		health_changed.emit(health, max_health)
		COMBAT_FEEDBACK.show_damage(self, restored_health, Color("74e69a"))
	return restored_health

func add_gold(amount: int = 1) -> void:
	if amount <= 0:
		return
	gold += amount
	gold_changed.emit(gold)


func add_gem(amount: int = 1) -> void:
	if amount <= 0:
		return
	gems += amount
	gems_changed.emit(gems)


func _collect_tile_loot() -> void:
	var items := get_parent().get_node_or_null("items") as TileMap
	if items == null:
		return
	var item_cell: Vector2i = items.local_to_map(items.to_local(global_position))
	var item_source_id := items.get_cell_source_id(0, item_cell)
	if item_source_id == 0:
		items.erase_cell(0, item_cell)
		add_gold(1)
	elif item_source_id == 1:
		items.erase_cell(0, item_cell)
		add_gem(1)


func _hit_nearby_enemies() -> void:
	# Damage only enemies that are close and within the direction the player faces.
	# This prevents the sword from hitting targets behind the player or at a distance.
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var to_enemy: Vector2 = enemy.global_position - global_position
		if to_enemy.length() > enemy_attack_range:
			continue
		if to_enemy.is_zero_approx() or facing_direction.dot(to_enemy.normalized()) >= attack_front_dot:
			enemy.call("take_damage", attack_damage)
			COMBAT_FEEDBACK.show_damage(enemy, attack_damage, Color("ffd36b"))
			_spawn_hit_effect(enemy)
			attack_sound.play()


func _spawn_hit_effect(target: Node2D) -> void:
	_spawn_hit_effect_at(target.global_position)


func _spawn_hit_effect_at(world_position: Vector2) -> void:
	var effect := SLASH_EFFECT_SCENE.instantiate() as AnimatedSprite2D
	if effect == null:
		return
	effect.set("animation_name", &"hit")
	effect.scale = Vector2(0.5, 0.5)
	get_tree().current_scene.add_child(effect)
	effect.global_position = world_position


func _spawn_crate_explosion(world_position: Vector2) -> void:
	if randf() >= clampf(crate_explosion_chance, 0.0, 1.0):
		return
	var explosion := CRATE_EXPLOSION_SCENE.instantiate() as Node2D
	if explosion == null:
		return
	get_tree().current_scene.add_child(explosion)
	explosion.global_position = world_position

func _hit_crate() -> void:
	# Scene crates are separate physics objects, not cells in the props TileMap.
	for crate in get_tree().get_nodes_in_group("crates"):
		if not is_instance_valid(crate) or not crate is Node2D:
			continue
		var to_crate: Vector2 = crate.global_position - global_position
		if to_crate.length() > maxf(attack_range, 32.0):
			continue
		if not to_crate.is_zero_approx() and facing_direction.dot(to_crate.normalized()) < attack_front_dot:
			continue
		if crate.has_method("take_damage"):
			crate.call("take_damage", 1)
			_spawn_hit_effect(crate)
			crate_sound.play()
			return

	var props := get_parent().get_node_or_null("props") as TileMap
	var items := get_parent().get_node_or_null("items") as TileMap
	if props == null or items == null:
		return

	# Probe close cells in front of the player so the crate must be within sword reach.
	var checked_cells: Array[Vector2i] = []
	for distance in range(4, int(attack_range) + 1, 4):
		var target_world: Vector2 = global_position + facing_direction * float(distance)
		var crate_cell: Vector2i = props.local_to_map(props.to_local(target_world))
		if checked_cells.has(crate_cell):
			continue
		checked_cells.append(crate_cell)
		if props.get_cell_source_id(0, crate_cell) != 4:
			continue

		var hits: int = int(crate_hits.get(crate_cell, 0)) + 1
		var crate_world_position: Vector2 = props.to_global(props.map_to_local(crate_cell))
		_spawn_hit_effect_at(crate_world_position)
		if hits < 2:
			crate_hits[crate_cell] = hits
			crate_sound.play()
			return

		crate_hits.erase(crate_cell)
		props.erase_cell(0, crate_cell)
		_spawn_crate_explosion(crate_world_position)
		if randf() < 0.85:
			var drop_source_id: int = 1 if randf() <= crate_gem_chance else 0
			var item_cell: Vector2i = items.local_to_map(items.to_local(crate_world_position))
			items.set_cell(0, item_cell, drop_source_id)
		crate_break_sound.play()
		return


func _update_facing(direction: Vector2) -> void:
	character_visual.rotation = 0.0
	if absf(direction.x) > absf(direction.y):
		facing_direction = Vector2.RIGHT if direction.x > 0.0 else Vector2.LEFT
		anim.flip_h = direction.x < 0.0
	else:
		facing_direction = Vector2.DOWN if direction.y > 0.0 else Vector2.UP
