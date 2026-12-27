extends Node2D

@onready var player_on_map: CharacterBody2D = $PlayerOnMap


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var v = Settings.getMapPosition()
	print("Restore position")
	print(v)
	if v != null:
		
		player_on_map.position = v

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
