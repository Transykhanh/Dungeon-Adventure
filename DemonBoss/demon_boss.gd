extends CharacterBody2D

const LOOT_DROP = preload("res://Items/Coin/coin_drop.gd")
const BOSS_MUSIC: AudioStreamMP3 = preload("res://DemonBoss/Orbital Colossus.mp3")

@export var max_health: int = 30
@export var move_speed: float = 60.0
@export var aggro_range: float = 320.0
@export var attack_range: float = 80.0
@export var attack_damage: int = 2
@export var attack_cooldown: float = 1.6
@export var attack_windup: float = 0.45

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var health: int
var player: Node2D
var attack_timer: float = 0.0
var attack_windup_timer: float = 0.0
var attacking: bool = false
var attack_hit_done: bool = false
var hurt_timer: float = 0.0
var dead: bool = false
var boss_music_stream: AudioStreamMP3
var previous_music_stream: AudioStream
var previous_music_paused: bool = false
var boss_music_active: bool = false

func _ready() -> void:
	add_to_group("enemies")
	add_to_group("bosses")
	health = max_health
	boss_music_stream = BOSS_MUSIC.duplicate() as AudioStreamMP3
	boss_music_stream.loop = true
	anim.animation_finished.connect(_on_animation_finished)
	_play_if_changed("idle")

func _physics_process(delta: float) -> void:
	if dead:
		return
	attack_timer = maxf(0.0, attack_timer - delta)
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var offset: Vector2 = player.global_position - global_position
	var distance: float = offset.length()
	if distance <= aggro_range:
		_start_boss_music()
	else:
		_stop_boss_music()
	if absf(offset.x) > 1.0:
		anim.flip_h = offset.x > 0.0
	if hurt_timer > 0.0:
		hurt_timer = maxf(0.0, hurt_timer - delta)
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if attacking:
		velocity = Vector2.ZERO
		attack_windup_timer -= delta
		if attack_windup_timer <= 0.0 and not attack_hit_done:
			attack_hit_done = true
			if is_instance_valid(player) and global_position.distance_to(player.global_position) <= attack_range and player.has_method("take_damage"):
				player.call("take_damage", attack_damage)
		move_and_slide()
		return
	if distance > aggro_range:
		velocity = Vector2.ZERO
		_play_if_changed("idle")
	elif distance <= attack_range:
		velocity = Vector2.ZERO
		if attack_timer <= 0.0:
			_start_attack()
		else:
			_play_if_changed("idle")
	else:
		velocity = offset.normalized() * move_speed
		_play_if_changed("walk")
	move_and_slide()

func _start_attack() -> void:
	attacking = true
	attack_hit_done = false
	attack_timer = attack_cooldown
	attack_windup_timer = attack_windup
	velocity = Vector2.ZERO
	_play_if_changed("cleave")

func take_damage(amount: int = 1) -> void:
	if dead:
		return
	health = maxi(0, health - maxi(1, amount))
	attacking = false
	velocity = Vector2.ZERO
	if health <= 0:
		dead = true
		_stop_boss_music()
		remove_from_group("enemies")
		remove_from_group("bosses")
		LOOT_DROP.try_drop_loot(self, 0.8, 0.3)
		_play_if_changed("death")
	else:
		hurt_timer = 0.35
		_play_if_changed("take_hit")

func _play_if_changed(animation_name: StringName) -> void:
	if anim.sprite_frames.has_animation(animation_name) and anim.animation != animation_name:
		anim.play(animation_name)

func _on_animation_finished() -> void:
	if dead and anim.animation == "death":
		var player_node := get_tree().get_first_node_in_group("player")
		if player_node != null:
			get_tree().set_meta("run_gold", int(player_node.get("gold")))
			get_tree().set_meta("run_gems", int(player_node.get("gems")))
		get_tree().change_scene_to_file("res://Victory.tscn")
	elif attacking and anim.animation == "cleave":
		attacking = false
	elif not dead and anim.animation == "take_hit":
		_play_if_changed("idle")


func _start_boss_music() -> void:
	if boss_music_active:
		return
	var music := get_node_or_null("/root/Music") as AudioStreamPlayer
	if music == null:
		return
	previous_music_stream = music.stream
	previous_music_paused = music.stream_paused
	music.stop()
	music.stream = boss_music_stream
	music.play()
	music.stream_paused = previous_music_paused
	boss_music_active = true


func _stop_boss_music() -> void:
	if not boss_music_active:
		return
	var music := get_node_or_null("/root/Music") as AudioStreamPlayer
	if music != null and music.stream == boss_music_stream:
		music.stop()
		music.stream = previous_music_stream
		if previous_music_stream != null:
			music.play()
		music.stream_paused = previous_music_paused
	boss_music_active = false


func _exit_tree() -> void:
	_stop_boss_music()
