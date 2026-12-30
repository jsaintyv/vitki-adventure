extends CharacterBody2D

@export var vitesse: float = 250.0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(_delta: float) -> void:
	# Récupère la direction sous forme de vecteur normalisé (évite d'aller plus vite en diagonale)
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "jump", "move_down")
	
	# Applique la vitesse (sans gravité ni saut)
	velocity = direction * vitesse 
	
	if Input.is_action_pressed("jump"):
		animated_sprite_2d.play("jump")
	elif Input.is_action_pressed("move_left"):
		animated_sprite_2d.play("move_left")
	elif Input.is_action_pressed("move_right"):
		animated_sprite_2d.play("move_right")
	elif Input.is_action_pressed("move_down"):
		animated_sprite_2d.play("move_down")
	else: 
		animated_sprite_2d.stop()
	
	# Déplace le personnage et gère les collisions avec les murs
	move_and_slide()
