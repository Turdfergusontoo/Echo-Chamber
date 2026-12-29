extends CharacterBody2D

@export var speed: float = 260.0
@export var fire_cooldown:float = 0.0

const BULLET_SCENE := preload("res://player_bullet.tscn")
var _fire_timer: float = 0.0

func _physics_process(delta: float) -> void:
	#Get 8 -dirextion input vector and normalize so diagonal movement isnt faster
	var input_dir := Input.get_vector("move_left","move_right", "move_up", "move_down")
	velocity = input_dir.normalized() * speed
	move_and_slide()
	
	#Aim toward the cursor
	look_at(get_global_mouse_position())
	
	if _fire_timer > 0.0:
		_fire_timer -= delta
	
	if Input.is_action_just_pressed("shoot") and _fire_timer <= 0.0:
		_shoot_bullet()
		_fire_timer = fire_cooldown

func _shoot_bullet() -> void:
	var bullet := BULLET_SCENE.instantiate()
	var aim_dir := (get_global_mouse_position() - global_position).normalized()
	if aim_dir == Vector2.ZERO:
		aim_dir = Vector2.RIGHT.rotated(rotation)
	
	bullet.direction = aim_dir
	bullet.global_position = global_position + aim_dir * 24.0
	get_parent().add_child(bullet)
