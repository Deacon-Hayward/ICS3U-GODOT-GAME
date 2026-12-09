extends CharacterBody2D
const SPEED = 300.0


var last_direction: Vector2 = Vector2.RIGHT
var is_attacking: bool = false
var hitbox_offset: Vector2

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox

func _ready() -> void:
	hitbox_offset = hitbox.position
	hitbox.monitoring = false
	
func _physics_process(_collidelta: float) -> void:
	if Input.is_action_just_pressed("attack") and not is_attacking:
		attack()
		
	process_movement()
	move_and_slide()

# Movement & Animation
func process_movement() -> void:
	hitbox.monitoring = false
	var direction := Input.get_vector("left", "right", "up", "down")
	
	if is_attacking:
		velocity = Vector2.ZERO
		return

	if direction != Vector2.ZERO:
		velocity = direction * SPEED
		last_direction = direction
		update_hitbox_offset()
	else:
		velocity = Vector2.ZERO
	
	process_animation(last_direction)
	
func process_animation(direction) -> void:
	if is_attacking:
		return
	if velocity != Vector2.ZERO:
		play_animation("Run", direction)
	else:
		play_animation("Idle", direction)
	
func play_animation(prefix: String, dir: Vector2) -> void:
	if dir.x > 0:
		animated_sprite_2d.play(prefix + "_Right")
	elif dir.y < 0:
		animated_sprite_2d.play(prefix + "_Up")
	elif dir.y > 0:
		animated_sprite_2d.play(prefix + "_Down")
	elif dir.x < 0:
		animated_sprite_2d.play(prefix + "_Left")
		
# Attacking
func attack() -> void:
	var current_dir := Input.get_vector("left", "right", "up", "down")
	if current_dir != Vector2.ZERO:
		last_direction = current_dir
		update_hitbox_offset()
		
	is_attacking = true
	hitbox.monitoring = true
	play_animation("Attack", last_direction)
	
func _on_animated_sprite_2d_animation_finished() -> void: 
	if is_attacking:
		is_attacking = false
		hitbox.monitoring = false
	
func update_hitbox_offset() -> void:
	var x := hitbox_offset.x
	var y := hitbox_offset.y
	
	match last_direction:
		Vector2.LEFT:
			hitbox.position = Vector2(-x, y)
		Vector2.RIGHT:
			hitbox.position = Vector2(x, y)
		Vector2.UP:
			hitbox.position = Vector2(y, -x)
		Vector2.DOWN:
			hitbox.position = Vector2(-y, x)
			
func _on_hitbox_body_entered(body: Node2D) -> void:
	if is_attacking and body.name.begins_with("Slime"):
		print("hit")
