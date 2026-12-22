extends Area2D

@onready var timer: Timer = $Timer



func _on_body_entered(body: Node2D) -> void:
	
	if body.name == "Player": 
		
		if not body.killed:
			body.setKilled()		
			timer.start()
			
			var sound = get_meta("sound")			
			print("kz sound")
			print(sound)
			if sound != null:
				var nodeSound = get_node(sound)
				print(nodeSound)
				if nodeSound != null:
					nodeSound.play()
		
	  
func _on_timer_timeout() -> void:
	get_tree().reload_current_scene()	
	
