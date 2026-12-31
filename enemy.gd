extends  Area2D

@export var bullet_count: int = 12
@export var ring_interval: float = 1.6
@export var bullet_speed: float = 210.0
@export var hp: int = 3

const ENEMY_BULLET_SCENE := preload("res://enemy_bullet.tscn")

var _ring_timer: float = 0.8
var _angle_offset:float = 0.0

func _physics_process(delta: float) -> void:
	_ring_timer -= delta
	if _ring_timer <= 0.0:
		_fire_bullet_ring()
		_ring_timer = ring_interval
		
func _fire_bullet_ring() -> void:
	for i in range(bullet_count):
		var angle := _angle_offset + (TAU / bullet_count) * i
		var dir := Vector2.RIGHT.rotated(angle)
		var bullet := ENEMY_BULLET_SCENE.instantiate()
		bullet.direction = dir
		bullet.speed = bullet_speed
		bullet.global_position = global_position + dir * 20.0
		get_parent().add_child(bullet)
	_angle_offset += 0.25
	
func take_damage(amount: int = 1) -> void:
	hp -= amount
	if hp <= 0:
		queue_free()
	


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_bullets"):
		take_damage(1)
		area.queue_free()
		
