extends CharacterBody2D

const LOOT_DROP := preload("res://Items/Coin/coin_drop.gd")
const HEALTH_BAR_SCRIPT := preload("res://Enemies/enemy_health_bar.gd")

@export var move_speed: float = 50.0
@export var max_health: int = 3
@export var aggro_range: float = 180.0
@export var attack_range: float = 22.0
@export var attack_damage: int = 1
@export var attack_cooldown: float = 1.2

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var player: Node2D
var health: int
var attack_timer := 0.0
var hurt_timer := 0.0
var dead := false
var health_bar: Node2D


func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	health_bar = Node2D.new()
	health_bar.set_script(HEALTH_BAR_SCRIPT)
	add_child(health_bar)
	health_bar.call("configure", health, max_health)
	anim.play("move")


func _physics_process(delta: float) -> void:
	if dead:
		return

	attack_timer = maxf(0.0, attack_timer - delta)
	if hurt_timer > 0.0:
		hurt_timer = maxf(0.0, hurt_timer - delta)
		if hurt_timer == 0.0:
			anim.modulate = Color.WHITE

	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var to_player := player.global_position - global_position
	var distance := to_player.length()
	if absf(to_player.x) > 1.0:
		# Snake artwork faces right by default; flip when the player is to its left.
		anim.flip_h = to_player.x < 0.0

	if distance > aggro_range:
		velocity = Vector2.ZERO
	elif distance <= attack_range:
		velocity = Vector2.ZERO
		if attack_timer <= 0.0:
			_attack_player()
	else:
		velocity = to_player.normalized() * move_speed

	move_and_slide()


func _attack_player() -> void:
	attack_timer = attack_cooldown
	if is_instance_valid(player) and global_position.distance_to(player.global_position) <= attack_range:
		if player.has_method("take_damage"):
			player.call("take_damage", attack_damage)


func take_damage(amount: int = 1) -> void:
	if dead:
		return
	health = maxi(0, health - maxi(1, amount))
	health_bar.call("set_health", health)
	anim.modulate = Color(1.0, 0.35, 0.35)
	hurt_timer = 0.12
	if health <= 0:
		dead = true
		velocity = Vector2.ZERO
		remove_from_group("enemies")
		LOOT_DROP.try_drop_loot(self)
		queue_free()
