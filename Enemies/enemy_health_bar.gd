extends Node2D

const BAR_SIZE := Vector2(20.0, 3.0)
const BAR_OFFSET := Vector2(-10.0, -25.0)

var current_health: int = 1
var max_health: int = 1

func configure(current_value: int, maximum_value: int) -> void:
	z_index = 10
	max_health = maxi(1, maximum_value)
	current_health = clampi(current_value, 0, max_health)
	queue_redraw()

func set_health(current_value: int) -> void:
	current_health = clampi(current_value, 0, max_health)
	queue_redraw()

func _draw() -> void:
	var outer := Rect2(BAR_OFFSET, BAR_SIZE)
	var inner := Rect2(BAR_OFFSET + Vector2(1.0, 1.0), BAR_SIZE - Vector2(2.0, 2.0))
	draw_rect(outer, Color(0.08, 0.07, 0.09, 0.95))
	draw_rect(inner, Color(0.28, 0.12, 0.14, 0.95))
	if current_health <= 0:
		return
	inner.size.x *= float(current_health) / float(max_health)
	draw_rect(inner, Color("e44d55"))
