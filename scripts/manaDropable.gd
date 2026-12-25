extends RigidBody2D

@onready var game_manager: Node = %GameManager
@onready var pickup_sound: AudioStreamPlayer2D = $PickupSound
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
		
func _on_pickup_sound_finished() -> void:
	queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if sprite.visible:
		print("1 mana!")
		game_manager.add_mana()
		pickup_sound.play()
		sprite.visible = false
		
