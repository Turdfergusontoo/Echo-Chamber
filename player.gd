extends CharacterBody2D

@export var speed: float = 260.0
@export var fire_cooldown:float = 0.0
@export var dash_speed: float = 990.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.75
@export var max_hp: int = 5

const BULLET_SCENE := preload("res://player_bullet.tscn")

var _fire_timer: float = 0.0
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _dash_dir:Vector2 = Vector2.RIGHT
var is_invulnerable: bool = false
var hp: int = 5

@onready var hurtbox:Area2D = $Hurtbox

func _ready() -> void:
	hp = max_hp
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)

func _physics_process(delta: float) -> void:
	#Get 8 -dirextion input vector and normalize so diagonal movement isnt faster
	var input_dir := Input.get_vector("move_left","move_right", "move_up", "move_down")
	var aim_dir := (get_global_mouse_position() - global_position).normalized()
	if aim_dir == Vector2.ZERO:
		aim_dir = Vector2.RIGHT.rotated(rotation)
		
	if _dash_cooldown_timer > 0.0:
		_dash_cooldown_timer -= delta
	#start dash if pressed and off cooldown
	if Input.is_action_just_pressed("dash") and _dash_cooldown_timer <= 0.0 and _dash_timer  <= 0.0:
		_dash_dir = input_dir.normalized() if input_dir != Vector2.ZERO else aim_dir
		_dash_timer = dash_duration
		_dash_cooldown_timer = dash_cooldown
		is_invulnerable = true
		
	if _dash_timer > 0.0:
		_dash_timer -= delta
		velocity = _dash_dir * dash_speed
		if _dash_timer <= 0.0:
			is_invulnerable = false
			
	else:
		velocity = input_dir.normalized() * speed
	
	move_and_slide()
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

func _on_hurtbox_area_entered(area: Area2D) -> void:
	if is_invulnerable:
		return
	
	if area.is_in_group("enemy_bullets"):
		area.queue_free()
		take_damage(1)
		
func take_damage(amount: int = 1) -> void:
	if is_invulnerable:
		return
	
	hp -= amount
	if hp <= 0:
		get_tree().reload_current_scene()
