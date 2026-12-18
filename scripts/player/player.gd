extends CharacterBody2D

@export var move_speed: float = 300.0
var facing_direction: Vector2 = Vector2.DOWN


func _ready() -> void:
	add_to_group("player")


func _physics_process(_delta: float) -> void:
	var direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 1.0
	if direction.length_squared() > 0.0:
		facing_direction = direction.normalized()
	velocity = direction.normalized() * move_speed
	move_and_slide()
	global_position.x = clampf(global_position.x, -1070.0, 1070.0)
	global_position.y = clampf(global_position.y, -720.0, 720.0)
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2(0, 3), 21.0, Color(0.0, 0.0, 0.0, 0.28))
	draw_circle(Vector2.ZERO, 18.0, Color(0.12, 0.62, 0.92))
	draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 48, Color(0.62, 0.9, 1.0), 2.5)
	draw_line(Vector2.ZERO, facing_direction * 25.0, Color(0.95, 0.98, 1.0), 3.0, true)
