extends Node2D

const SPEED = 600.0
const MAX_LIFETIME = 3.0

var direction := Vector2.RIGHT

@onready var sprite: AnimatedSprite2D = $FireballSprite
@onready var area: Area2D = $Area2D

func _ready() -> void:
	sprite.play("default")
	area.body_entered.connect(_on_body_entered)
	var lifetime := Timer.new()
	lifetime.wait_time = MAX_LIFETIME
	lifetime.one_shot = true
	lifetime.timeout.connect(queue_free)
	add_child(lifetime)
	lifetime.start()

func launch(dir: Vector2) -> void:
	direction = dir.normalized()
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		return
	if body is CharacterBody2D:
		if body.has_method("setKilled"):
			body.setKilled()
		else:
			body.queue_free()
	queue_free()
