extends Node2D

@onready var game_manager: Node = %GameManager
@onready var area: Area2D = $Area2D
@onready var door_sprite: AnimatedSprite2D = $DoorSprite
@onready var timer: Timer = $Timer

var exitInProgress = false

func _ready() -> void:
	area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if game_manager.exitKey and not exitInProgress:		
		exitInProgress = true
		door_sprite.sprite_frames.set_animation_loop("default", false)
		door_sprite.play()
		timer.start()
		%GameManager.save_mana()

func _on_timer_timeout() -> void:
	var scene = get_meta("next_scene")
	print("Next scene:")
	print(scene)
	get_tree().change_scene_to_file("res://scenes/" + scene)	
