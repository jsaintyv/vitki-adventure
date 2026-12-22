extends RigidBody2D

@onready var game_manager: Node = %GameManager
@onready var pickup_sound: AudioStreamPlayer2D = $"PickupSound"
@onready var sprite: AnimatedSprite2D = $"AnimatedSprite2D"
@onready var area: Area2D = $Area2D

func _ready() -> void:
	area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	print(game_manager)
	print(sprite)
	print(pickup_sound)
	if game_manager != null and  sprite.visible and body.name == "Player":		
		game_manager.take_key()
		pickup_sound.play()
		sprite.visible = false	
		
func _on_pickup_sound_finished() -> void:
	queue_free()
