extends CharacterBody2D

var launchingStatus = false
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var foot_collision: CollisionShape2D = $FootCollision

const KNIFE_SCENE = preload("res://scenes/knife.tscn")

var dir = Vector2(-1, 0)
var killed = false

func setKilled() -> void:
	if killed:
		return
	killed = true
	velocity = Vector2.ZERO
	animated_sprite_2d.play("dead")
	foot_collision.queue_free()
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if not launchingStatus and animated_sprite_2d.animation != "default":
		animated_sprite_2d.play("default")
	elif launchingStatus and animated_sprite_2d.animation != "launch":
		animated_sprite_2d.play("launch")

	move_and_slide()


func _on_animated_sprite_2d_animation_finished() -> void:
	if launchingStatus == true and  animated_sprite_2d.animation == "launch":
		launchingStatus = false
		print("End launchings")
	if killed:
		queue_free()


func _on_animated_sprite_2d_frame_changed() -> void:
	if animated_sprite_2d != null and animated_sprite_2d.frame == 3 and animated_sprite_2d.animation == "launch":
		print("Cast fireball")
		var fireball = KNIFE_SCENE.instantiate()
		fireball.global_position = global_position + dir * 40.0
		fireball.launch(dir)
		get_parent().add_child(fireball)


func _on_see_zone_left_body_entered(body: Node2D) -> void:
	if not killed and body.name == "Player":
		print("Gobelin seen player")
		
		if not launchingStatus:
			launchingStatus = true
			animated_sprite_2d.play("launch")
