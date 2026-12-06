extends Area2D

@export var damage: int = 1 # Sát thương gây ra
var can_damage = true      # Biến để tránh trừ máu liên tục

func _ready():
	# Tự động phát animation "fire"
	$AnimatedSprite2D.play("fire")
	
	# Kết nối tín hiệu khi có vật thể đi vào vùng va chạm
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# Nếu vật thể đi vào là Player
	if body.is_in_group("player") and can_damage:
		can_damage = false # Khóa không cho trừ máu liên tục
		
		# Gọi hàm trừ máu của Player (giả sử Player có hàm take_damage)
		if body.has_method("take_damage"):
			body.take_damage(damage)
		
		# Đợi 1 giây rồi mở khóa (tránh Player đứng trong beam bị trừ máu liên tục)
		await get_tree().create_timer(1.0).timeout
		can_damage = true
