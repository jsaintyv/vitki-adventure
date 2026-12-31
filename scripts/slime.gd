extends CharacterBody2D

const SPEED = 60
var direction = 1
var killed = false

@onready var ray_cast_right: RayCast2D = $RayCastRight
@onready var ray_cast_left: RayCast2D = $RayCastLeft
@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var kill_zone_shape: CollisionShape2D = $KillZone/KZCollisiion
@onready var axe_damage_sound: AudioStreamPlayer2D = $AxeDamageSound
@onready var ray_cast_right_fall: RayCast2D = $RayCastRightFall
@onready var ray_cast_left_fall: RayCast2D = $RayCastLeftFall

func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)

func setKilled() -> void:
	if killed:
		return
	killed = true
	velocity = Vector2.ZERO
	sprite.play("dead")
	# A dying enemy must not hurt the player anymore
	collision_shape.set_deferred("disabled", true)
	kill_zone_shape.set_deferred("disabled", true)

func _on_animation_finished() -> void:
	if killed and sprite.animation == "dead":
		queue_free()

# Called every physics frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if killed:
		velocity.x = 0
		move_and_slide()		
		return

	if ray_cast_right.is_colliding() or not ray_cast_right_fall.is_colliding():
		direction = -1
		sprite.flip_h = true
	elif ray_cast_left.is_colliding() or not ray_cast_left_fall.is_colliding():
		direction = 1
		sprite.flip_h = false

	velocity.x = direction * SPEED

	move_and_slide()
