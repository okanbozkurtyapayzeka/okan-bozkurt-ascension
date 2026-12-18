extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

var player: CharacterBody2D


func _ready() -> void:
	player = PLAYER_SCENE.instantiate() as CharacterBody2D
	player.position = Vector2.ZERO
	add_child(player)
	_create_hud()


func _create_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "HUD"
	add_child(canvas)

	var title := Label.new()
	title.position = Vector2(24, 18)
	title.text = "OKAN: ASCENSION  |  PROTOTYPE 01"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0))
	canvas.add_child(title)

	var controls := Label.new()
	controls.position = Vector2(24, 54)
	controls.text = "HAREKET: WASD / OK TUSLARI"
	controls.add_theme_font_size_override("font_size", 14)
	controls.add_theme_color_override("font_color", Color(0.78, 0.83, 0.9))
	canvas.add_child(controls)

	var note := Label.new()
	note.position = Vector2(24, 82)
	note.text = "Ilk hedef: karakter hareketi ve temel oyun altyapisi"
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color(0.55, 0.63, 0.72))
	canvas.add_child(note)
