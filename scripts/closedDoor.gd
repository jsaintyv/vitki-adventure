extends Node2D

@onready var game_manager: Node = %GameManager
@onready var area: Area2D = $Area2D
@onready var door_sprite: AnimatedSprite2D = $DoorSprite
@onready var timer: Timer = $Timer
@onready var door_open: AudioStreamPlayer2D = $DoorOpen

var exitInProgress = false

func _ready() -> void:
	area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if game_manager.exitKey and not exitInProgress and body.name == "Player":		
		exitInProgress = true		
		%GameManager.save_mana()
		door_sprite.play("default")
		door_open.play()
		timer.start()
		

func _on_timer_timeout() -> void:
	Settings.set_completed(get_meta("scene", get_tree().current_scene.name))
	get_tree().change_scene_to_file("res://scenes/map.tscn")	
