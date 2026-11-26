extends CharacterBody2D

## Top-down movement for the dungeon floor.
@export var walk_speed: float = 120.0
@export var run_speed: float = 200.0
@export var acceleration: float = 1000.0
@export var jump_duration: float = 0.45
@export var jump_height: float = 18.0
@export var max_health: int = 5
@export var attack_range: float = 20.0
@export var enemy_attack_range: float = 32.0
@export_range(-1.0, 1.0) var attack_front_dot: float = 0.5
@export_range(0.0, 1.0) var crate_gem_chance: float = 0.15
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
var hurt_time_left := 0.0
var is_dead := false
var facing_direction := Vector2.RIGHT
var footstep_timer := 0.0
var crate_hits: Dictionary = {}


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

	anim.animation_finished.connect(_on_animation_finished)
	visual_base_y = character_visual.position.y
	anim.play("idle")


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	hurt_time_left = maxf(0.0, hurt_time_left - delta)
	footstep_timer = maxf(0.0, footstep_timer - delta)

	var horizontal := float(Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D))
	horizontal -= float(Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A))
	var vertical := float(Input.is_action_pressed("ui_down") or Input.is_physical_key_pressed(KEY_S))
	vertical -= float(Input.is_action_pressed("ui_up") or Input.is_physical_key_pressed(KEY_W))
	var direction := Vector2(horizontal, vertical).normalized()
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


func _on_animation_finished() -> void:
	if anim.animation == "attack":
		is_attacking = false
	elif anim.animation == "death":
		queue_free()


func take_damage(amount: int = 1) -> void:
	if is_dead or hurt_time_left > 0.0 or jump_time_left > 0.0:
		return
	health -= amount
	if health <= 0:
		is_dead = true
		is_attacking = false
		velocity = Vector2.ZERO
		anim.play("death")
	else:
		hurt_time_left = 0.5
		is_attacking = false
		anim.play("hurt")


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
			enemy.call("take_damage")
			attack_sound.play()


func _hit_crate() -> void:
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
		if hits < 2:
			crate_hits[crate_cell] = hits
			crate_sound.play()
			return

		crate_hits.erase(crate_cell)
		props.erase_cell(0, crate_cell)
		var drop_source_id: int = 1 if randf() <= crate_gem_chance else 0
		var crate_world_position: Vector2 = props.to_global(props.map_to_local(crate_cell))
		var item_cell: Vector2i = items.local_to_map(items.to_local(crate_world_position))
		items.set_cell(0, item_cell, drop_source_id)
		crate_break_sound.play()
		return


func _update_facing(direction: Vector2) -> void:
	# The supplied sheet has no separate up/down views. Keep it upright and
	# track a cardinal attack direction even though the art has no vertical views.
	character_visual.rotation = 0.0
	if absf(direction.x) > absf(direction.y):
		facing_direction = Vector2.RIGHT if direction.x > 0.0 else Vector2.LEFT
		anim.flip_h = direction.x < 0.0
	else:
		facing_direction = Vector2.DOWN if direction.y > 0.0 else Vector2.UP
