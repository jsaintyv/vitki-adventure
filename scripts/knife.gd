extends Node2D

const SPEED = 300.0
const MAX_LIFETIME = 3.0

var direction := Vector2.RIGHT

@onready var sprite: Sprite2D = $KnifeSprites
@onready var area: Area2D = $FireballArea
@onready var cast_fire: AudioStreamPlayer2D = $CastFire
@onready var touch_fire: AudioStreamPlayer2D = $TouchFire
@onready var timer: Timer = $Timer


func launch(dir: Vector2) -> void:
	direction = dir.normalized()
	rotation = direction.angle()	
	
func _physics_process(delta: float) -> void:
	position += direction * SPEED * delta

func _ready() -> void:
	timer.start()
	cast_fire.play()


func _on_timer_timeout() -> void:
	queue_free()
	print("Remove knife")
