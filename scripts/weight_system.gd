extends Node2D

@onready var rope: Sprite2D = $Rope
@onready var weight_body: RigidBody2D = $WeightBody





func _on_rope_area_body_entered(body: Node2D) -> void:
	print("Rope")
	print(body)
	if body.name == "FireballArea":
		rope.queue_free()
		weight_body.freeze = false
		
