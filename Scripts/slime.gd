extends CharacterBody2D

@export var speed := 60.0
@export var health := 3
var direction := -1.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	velocity.x = direction * speed
	move_and_slide()

	if is_on_wall():
		direction *= -1.0
