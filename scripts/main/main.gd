extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy/enemy.tscn")
const XP_ORB_SCENE: PackedScene = preload("res://scenes/pickups/xp_orb.tscn")

const ARENA_HALF_SIZE := Vector2(1100.0, 750.0)
const ATTACK_INTERVAL := 0.72
const ATTACK_RANGE := 290.0

var player: CharacterBody2D
var enemies: Array[Node2D] = []
var elapsed_time := 0.0
var spawn_timer := 0.0
var attack_timer := 0.0
var defeated_count := 0
var experience := 0
var player_level := 1
var experience_to_next := 5
var player_health := 100
var hud_label: Label
var status_label: Label
var xp_label: Label


func _ready() -> void:
	player = PLAYER_SCENE.instantiate() as CharacterBody2D
	add_child(player)
	_create_hud()
	queue_redraw()


func _process(delta: float) -> void:
	elapsed_time += delta
	spawn_timer += delta
	attack_timer += delta

	if spawn_timer >= max(1.65 - elapsed_time * 0.008, 0.72):
		spawn_timer = 0.0
		_spawn_enemy()

	if attack_timer >= ATTACK_INTERVAL:
		attack_timer = 0.0
		_auto_attack()

	_update_hud()


func _draw() -> void:
	draw_rect(Rect2(-ARENA_HALF_SIZE, ARENA_HALF_SIZE * 2.0), Color(0.035, 0.055, 0.075), true)
	var grid_color := Color(0.10, 0.15, 0.18, 0.55)
	for x in range(-1100, 1101, 80):
		draw_line(Vector2(x, -750), Vector2(x, 750), grid_color, 1.0)
	for y in range(-750, 751, 80):
		draw_line(Vector2(-1100, y), Vector2(1100, y), grid_color, 1.0)
	draw_rect(Rect2(-ARENA_HALF_SIZE, ARENA_HALF_SIZE * 2.0), Color(0.22, 0.55, 0.68, 0.8), false, 4.0)


func _spawn_enemy() -> void:
	if not is_instance_valid(player):
		return
	var enemy := ENEMY_SCENE.instantiate() as Node2D
	var angle := randf() * TAU
	var spawn_distance := randf_range(520.0, 680.0)
	enemy.position = player.position + Vector2.RIGHT.rotated(angle) * spawn_distance
	enemy.position.x = clampf(enemy.position.x, -ARENA_HALF_SIZE.x + 30.0, ARENA_HALF_SIZE.x - 30.0)
	enemy.position.y = clampf(enemy.position.y, -ARENA_HALF_SIZE.y + 30.0, ARENA_HALF_SIZE.y - 30.0)
	add_child(enemy)
	enemies.append(enemy)
	enemy.defeated.connect(_on_enemy_defeated)


func _auto_attack() -> void:
	var target: Node2D
	var best_distance := ATTACK_RANGE
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var distance := player.global_position.distance_to(enemy.global_position)
		if distance < best_distance:
			best_distance = distance
			target = enemy
	if target != null:
		target.take_damage(1)


func _on_enemy_defeated(world_position: Vector2, xp_value: int) -> void:
	defeated_count += 1
	var orb := XP_ORB_SCENE.instantiate() as Area2D
	orb.global_position = world_position
	add_child(orb)
	orb.collected.connect(_on_xp_collected)
	enemies = enemies.filter(func(item): return is_instance_valid(item))


func _on_xp_collected(value: int) -> void:
	experience += value
	if experience >= experience_to_next:
		experience -= experience_to_next
		player_level += 1
		experience_to_next = 5 + player_level * 3
		player_health = mini(player_health + 12, 100)
		status_label.text = "SEVIYE ATLADIN!  SEVIYE %d  |  +12 CAN" % player_level
		status_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.68))


func _update_hud() -> void:
	if not is_instance_valid(hud_label):
		return
	var minutes := int(elapsed_time) / 60
	var seconds := int(elapsed_time) % 60
	hud_label.text = "OKAN: ASCENSION     %02d:%02d     CAN %d/100" % [minutes, seconds, player_health]
	xp_label.text = "SEVIYE %d     XP %d / %d     YENILENEN DUSMAN %d" % [player_level, experience, experience_to_next, defeated_count]


func _create_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "HUD"
	add_child(canvas)

	hud_label = Label.new()
	hud_label.position = Vector2(24, 18)
	hud_label.add_theme_font_size_override("font_size", 22)
	hud_label.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0))
	canvas.add_child(hud_label)

	xp_label = Label.new()
	xp_label.position = Vector2(24, 54)
	xp_label.add_theme_font_size_override("font_size", 15)
	xp_label.add_theme_color_override("font_color", Color(0.85, 0.9, 0.96))
	canvas.add_child(xp_label)

	status_label = Label.new()
	status_label.position = Vector2(24, 88)
	status_label.text = "WASD / OK TUSLARI: HAREKET  |  SALDIRI: OTOMATIK"
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", Color(0.62, 0.72, 0.8))
	canvas.add_child(status_label)
