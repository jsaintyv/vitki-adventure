extends Area2D

@export var button: Button
@onready var icon: AnimatedSprite2D = $Icon

var enabled = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var level = get_meta("level", null)
	var previous_level = get_meta("previous_level", null)
	if Settings.is_completed(level):
		icon.play("Completed")
	elif previous_level == null or Settings.is_completed(previous_level):
		icon.play("Open")
	else:	
		icon.play("NotAvailable")
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	button.visible = true



func _on_body_exited(body: Node2D) -> void:
	button.visible = false


func _on_button_pressed() -> void:
	var level = get_meta("level")
	var player : Node2D = get_tree().root.get_node_or_null("/root/Map/PlayerOnMap")
	if player != null:
		Settings.saveMapPosition(player.position)	
	get_tree().change_scene_to_file("res://scenes/" + level )
