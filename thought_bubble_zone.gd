extends Area2D

func _on_body_entered(body: Node2D) -> void:	
	print(body)
	if body.name == "Player": 		
		print("Thought...")
		if not body.killed:
			var message = get_meta("message", "plz complete metadata 'message'")
			body.displayThoughtBubble(message)
			  
