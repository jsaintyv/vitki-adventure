extends RigidBody2D

var game_manager: Node
@onready var pickup_sound: AudioStreamPlayer2D = $PickupSound
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var collision_gravity: CollisionShape2D = $CollisionGravity

func _ready() -> void:
	# %GameManager does not resolve on scenes instantiated at runtime (e.g. dropped by the boss)
	var scene = get_tree().current_scene
	if scene == null:
		scene = get_tree().root
	game_manager = scene.find_child("GameManager", true, false)

func _on_pickup_sound_finished() -> void:
	queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if game_manager == null:
		var scene = get_tree().current_scene
		if scene == null:
			scene = get_tree().root
		game_manager = scene.find_child("GameManager", true, false)
	if game_manager != null and sprite.visible and body.name == "Player":
		print("1 mana!")
		game_manager.add_mana()
		pickup_sound.play()
		sprite.visible = false
		collision_gravity.queue_free()
		
