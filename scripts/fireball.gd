extends Node2D

const SPEED = 300.0
const MAX_LIFETIME = 3.0

var direction := Vector2.RIGHT

@onready var sprite: AnimatedSprite2D = $FireballSprite
@onready var area: Area2D = $FireballArea
@onready var cast_fire: AudioStreamPlayer2D = $CastFire
@onready var touch_fire: AudioStreamPlayer2D = $TouchFire


func _ready() -> void:
	sprite.play("default")
	area.body_entered.connect(_on_body_entered)
	var lifetime := Timer.new()
	lifetime.wait_time = MAX_LIFETIME
	lifetime.one_shot = true
	lifetime.timeout.connect(queue_free)
	add_child(lifetime)
	lifetime.start()
	cast_fire.play()

func launch(dir: Vector2) -> void:
	direction = dir.normalized()
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	print(body)
	if body.name == "Player":
		return
	if body is CharacterBody2D:
		touch_fire.play()
		if body.has_method("setKilled"):
			body.setKilled()
		else:
			body.queue_free()
	elif body.get_node_or_null("CuteRopeDetection") != null:
		touch_fire.play()
		# Chapter 2 trap: hitting the rope releases the WeightBoulder
		var target = body.get_meta("Target")
		if target == null:
			target = "../Hook/WeightBoulder"
		else:
			target = "../" + target
				
		print("Cuting rope")		
		print(target)
		
		var boulder: CollisionObject2D = body.get_node_or_null(target)
		print(boulder)
		if boulder != null:
			print("freeing weight")
			# Keep the PinJoint2D: once unfreezed, the boulder swings on it			
			boulder.sleeping = false
			boulder.apply_central_impulse(Vector2(1, 1))
			body.queue_free()
	elif body is RigidBody2D:
		queue_free()


func _on_touch_fire_finished() -> void:
	queue_free()
