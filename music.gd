extends AudioStreamPlayer

const BACKGROUND_MUSIC: AudioStreamOggVorbis = preload("res://Godot/sound/dungeon.ogg")


func _ready() -> void:
	stream = BACKGROUND_MUSIC
	stream.loop = true
	volume_db = -8.0
	play()
