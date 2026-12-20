extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound
@onready var game_manager: Node = %GameManager

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const CRATE_SCENE = preload("res://scenes/crate.tscn")
const FIREBALL_SCENE = preload("res://scenes/fireball.tscn")
var killed = false
var casting = false
var cast_key_was_pressed = false
var fireball_key_was_pressed = false
var cast_timer: Timer
var pending_crate: RigidBody2D

func _ready() -> void:
	cast_timer = Timer.new()
	cast_timer.wait_time = 0.5
	cast_timer.one_shot = true
	add_child(cast_timer)

func setKilled():
	killed = true

func get_casted_node() -> Node:
	var casted := get_parent().get_node_or_null("casted")
	if casted == null:
		casted = Node.new()
		casted.name = "casted"
		get_parent().add_child(casted)
	return casted

func despawn_crate(crate: Node) -> void:
	var rigid: RigidBody2D = crate.get_node("RigidBody2D")
	rigid.get_node("Sprite2D").visible = false
	var casting_anim: AnimatedSprite2D = rigid.get_node("Casting")
	casting_anim.sprite_frames = casting_anim.sprite_frames.duplicate()
	casting_anim.sprite_frames.set_animation_loop("casting", false)
	casting_anim.visible = true
	casting_anim.play("casting")
	if pending_crate == rigid:
		pending_crate = null
	casting_anim.animation_finished.connect(func() -> void:
		crate.queue_free()
	)

func spawn_crate() -> void:
	var casted := get_casted_node()
	# Only one casted crate at a time: despawn existing ones
	for child in casted.get_children():
		despawn_crate(child)
	var crate = CRATE_SCENE.instantiate()
	var offset = Vector2(40, 0) if not sprite.flip_h else Vector2(-40, 0)
	crate.position = global_position + offset
	casted.add_child(crate)
	var rigid: RigidBody2D = crate.get_node("RigidBody2D")
	rigid.get_node("Sprite2D").visible = false
	var casting_anim: AnimatedSprite2D = rigid.get_node("Casting")
	casting_anim.sprite_frames = casting_anim.sprite_frames.duplicate()
	casting_anim.sprite_frames.set_animation_loop("casting", false)
	casting_anim.visible = true
	casting_anim.play("casting")
	pending_crate = rigid
	casting_anim.animation_finished.connect(func() -> void:
		casting_anim.visible = false
	)

func spawn_fireball() -> void:
	game_manager.dec_mana()
	var fireball = FIREBALL_SCENE.instantiate()
	var dir := (get_global_mouse_position() - global_position).normalized()
	fireball.global_position = global_position + dir * 40.0
	fireball.launch(dir)
	get_parent().add_child(fireball)

func _physics_process(delta: float) -> void:
	if killed:
		velocity = Vector2.ZERO
		sprite.play("dead")
		move_and_slide()
		return

	# Reveal the crate sprite when the casting animation reaches frame 2
	if is_instance_valid(pending_crate):
		var anim: AnimatedSprite2D = pending_crate.get_node("Casting")
		if anim.frame >= 1:
			pending_crate.get_node("Sprite2D").visible = true
			pending_crate = null
	elif pending_crate != null:
		pending_crate = null

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump_sound.play()

	# Handle cast (key T): spawn a crate in front of the player
	var cast_pressed := Input.is_key_pressed(KEY_T)
	if cast_pressed and not cast_key_was_pressed and not casting and game_manager.mana > 0:
		casting = true
		sprite.play("cast")
		cast_timer.start()
		spawn_crate()
		game_manager.dec_mana()
	cast_key_was_pressed = cast_pressed

	# Handle fireball (key E): launch a fireball toward the mouse
	var fireball_pressed := Input.is_key_pressed(KEY_E)
	if fireball_pressed and not fireball_key_was_pressed and game_manager.mana > 0:
		spawn_fireball()
	fireball_key_was_pressed = fireball_pressed

	if casting:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		move_and_slide()
		if cast_timer.is_stopped():
			casting = false
		# Still push crates while casting
		for i in get_slide_collision_count():
			var collision := get_slide_collision(i)
			var collider := collision.get_collider()
			if collider is RigidBody2D:
				var push_direction := -collision.get_normal()
				collider.apply_central_impulse(push_direction * SPEED * 0.5)
		return

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.	
	var direction := Input.get_axis("ui_left", "ui_right")	
	if direction < 0:
		sprite.flip_h = true
		sprite.animation = "walk"
	elif direction > 0:
		sprite.flip_h = false
		sprite.animation = "walk"
	else:
		sprite.animation = "idle"
	
	if not is_on_floor():
		sprite.animation = "jump"
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

	# Push RigidBody2D objects (crates) on collision
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider is RigidBody2D:
			var push_direction := -collision.get_normal()
			collider.apply_central_impulse(push_direction * SPEED * 0.5)
