extends Area2D

@export var speed: float = 650.0
@export var lifetime:float = 2.0

var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	rotation = direction.angle()
	get_tree().create_timer(lifetime).timeout.connect(queue_free)	

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
