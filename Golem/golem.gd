extends CharacterBody2D

const LOOT_DROP := preload("res://Items/Coin/coin_drop.gd")
const BOSS_CHEST_SCENE: PackedScene = preload("res://Items/TreasureChest/TreasureChest.tscn")
const BOSS_MUSIC: AudioStreamMP3 = preload("res://Golem/boss_introduction.mp3")

@export var max_health: int = 20
@export var move_speed: float = 38.0
@export var aggro_range: float = 200.0
@export var attack_range: float = 34.0
@export var attack_damage: int = 2
@export var attack_cooldown: float = 2.0

@onready var anim: AnimatedSprite2D = $Container/AnimatedSprite2D

var health: int
var player: Node2D
var attacking := false
var dead := false
var attack_timer := 0.0
var hurt_timer := 0.0
var boss_music_stream: AudioStreamMP3
var boss_music_player: AudioStreamPlayer
var previous_music_stream: AudioStream
var previous_music_paused: bool = false
var boss_music_active: bool = false


func _ready() -> void:
	add_to_group("enemies")
	add_to_group("bosses")
	health = max_health
	boss_music_stream = BOSS_MUSIC
	boss_music_stream.loop = true
	boss_music_player = AudioStreamPlayer.new()
	boss_music_player.name = "BossMusicPlayer"
	boss_music_player.stream = boss_music_stream
	boss_music_player.bus = "Master"
	boss_music_player.volume_db = 0.0
	add_child(boss_music_player)
	_load_animations()
	anim.animation_finished.connect(_on_animation_finished)
	_play("idle")


func _physics_process(delta: float) -> void:
	if dead:
		return

	attack_timer = maxf(0.0, attack_timer - delta)
	if hurt_timer > 0.0:
		hurt_timer = maxf(0.0, hurt_timer - delta)
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
	if not is_instance_valid(player):
		_stop_boss_music()
		velocity = Vector2.ZERO
		_play("idle")
		return
	if not _room_allows_aggro():
		_stop_boss_music()
		velocity = Vector2.ZERO
		_play("idle")
		move_and_slide()
		return
	var to_player: Vector2 = player.global_position - global_position
	var distance := to_player.length()
	if distance <= aggro_range:
		_start_boss_music()
	else:
		_stop_boss_music()
	if distance > 0.0 and absf(to_player.x) > 2.0:
		# The supplied golem artwork faces left; flip it when the target is right.
		anim.flip_h = to_player.x > 0.0

	if distance > aggro_range:
		velocity = Vector2.ZERO
		if not attacking:
			_play("idle")
	elif distance <= attack_range:
		velocity = Vector2.ZERO
		if not attacking and attack_timer <= 0.0:
			_start_attack()
		elif not attacking:
			_play("idle")
	else:
		velocity = to_player.normalized() * move_speed
		if not attacking:
			_play("walk")

	move_and_slide()


func take_damage(amount: int = 1) -> void:
	if dead:
		return
	_start_boss_music()
	health -= amount
	attacking = false
	velocity = Vector2.ZERO
	if health <= 0:
		dead = true
		_stop_boss_music()
		LOOT_DROP.try_drop_loot(self)
		_play("death")
	else:
		hurt_timer = 0.45
		_play("hurt")


func _start_attack() -> void:
	attacking = true
	attack_timer = attack_cooldown
	_play("attack")
	if is_instance_valid(player) and global_position.distance_to(player.global_position) <= attack_range:
		player.call("take_damage", attack_damage)


func _play(state: String) -> void:
	var animation_name := StringName(state)
	if anim.sprite_frames.has_animation(animation_name) and anim.animation != animation_name:
		anim.play(animation_name)


func _room_allows_aggro() -> bool:
	var world := get_tree().current_scene
	return not world.has_method("is_enemy_aggro_enabled") or world.call("is_enemy_aggro_enabled", self)


func _on_animation_finished() -> void:
	if anim.animation == "attack":
		attacking = false
	elif anim.animation == "death":
		var world := get_tree().current_scene
		if world.has_method("on_boss_defeated"):
			world.call("on_boss_defeated")
		_drop_boss_chest()
		queue_free()


func _drop_boss_chest() -> void:
	var chest := BOSS_CHEST_SCENE.instantiate() as Node2D
	if chest == null:
		return
	var world := get_tree().current_scene
	world.add_child(chest)
	chest.global_position = global_position


func _load_animations() -> void:
	var sprite_frames := SpriteFrames.new()
	if sprite_frames.has_animation("default"):
		sprite_frames.remove_animation("default")

	for state in ["idle", "walk", "attack", "hurt", "death"]:
		var metadata_path := "res://Godot/golem/golem-%s.json" % state
		var sheet_path := "res://Godot/golem/golem-%s.png" % state
		var metadata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(metadata_path))
		var sheet := load(sheet_path) as Texture2D
		if metadata.is_empty() or sheet == null:
			push_error("Could not load golem animation: %s" % state)
			continue

		sprite_frames.add_animation(state)
		sprite_frames.set_animation_speed(state, 10.0)
		sprite_frames.set_animation_loop(state, state == "idle" or state == "walk")
		var frame_names: Array = metadata["frames"].keys()
		frame_names.sort()
		for frame_name in frame_names:
			var frame_data: Dictionary = metadata["frames"][frame_name]
			var rect: Dictionary = frame_data["frame"]
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = sheet
			atlas_frame.region = Rect2(rect["x"], rect["y"], rect["w"], rect["h"])
			sprite_frames.add_frame(state, atlas_frame, float(frame_data["duration"]) / 100.0)

	anim.sprite_frames = sprite_frames


func _start_boss_music() -> void:
	if boss_music_active or not is_instance_valid(boss_music_player):
		return
	var music := get_node_or_null("/root/Music") as AudioStreamPlayer
	if music != null:
		previous_music_stream = music.stream
		previous_music_paused = music.stream_paused
		music.stop()
	boss_music_player.play()
	boss_music_player.stream_paused = false
	boss_music_active = true


func _stop_boss_music() -> void:
	if not boss_music_active:
		return
	if is_instance_valid(boss_music_player):
		boss_music_player.stop()
	var music := get_node_or_null("/root/Music") as AudioStreamPlayer
	if music != null:
		music.stop()
		music.stream = previous_music_stream
		if previous_music_stream != null:
			music.play()
		music.stream_paused = previous_music_paused
	boss_music_active = false

func _exit_tree() -> void:
	_stop_boss_music()
