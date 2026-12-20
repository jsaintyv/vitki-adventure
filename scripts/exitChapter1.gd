extends Area2D

func _on_body_entered(body: Node2D) -> void:
	print("Enter exit")
	%GameManager.save_mana()
	get_tree().change_scene_to_file("res://scenes/chapter2.tscn")
