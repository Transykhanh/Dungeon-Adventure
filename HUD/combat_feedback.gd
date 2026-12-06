extends RefCounted


static func show_damage(target: Node2D, damage: int, color: Color) -> void:
	if not is_instance_valid(target):
		return
	var world := target.get_tree().current_scene as Node2D
	if world == null:
		return

	var label := Label.new()
	label.text = str(damage)
	label.position = world.to_local(target.global_position) + Vector2(-8, -24)
	label.z_index = 100
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color("17131b"))
	label.add_theme_constant_override("outline_size", 4)
	world.add_child(label)

	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position", label.position + Vector2(0, -18), 0.55)
	tween.tween_property(label, "modulate:a", 0.0, 0.55)
	tween.chain().tween_callback(label.queue_free)
