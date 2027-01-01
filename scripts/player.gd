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
var jump_was_pressed = false
var cast_was_pressed = false
var switch_was_pressed = false
var cast_timer: Timer
var pending_crate: RigidBody2D

@onready var thought_bubble: Sprite2D = $ThoughtBubble
@onready var thought_bubble_text: RichTextLabel = $ThoughtBubble/ThoughtBubbleLabel
@onready var thought_bubble_timer: Timer = $ThoughtBubbleTimer


func _ready() -> void:
	cast_timer = Timer.new()
	cast_timer.wait_time = 0.5
	cast_timer.one_shot = true
	add_child(cast_timer)
	call_deferred("_update_spell_label")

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

func spawn_crate(dir: Vector2) -> void:
	var casted := get_casted_node()
	# Only one casted crate at a time: despawn existing ones
	for child in casted.get_children():
		despawn_crate(child)
	var crate = CRATE_SCENE.instantiate()
	crate.position = global_position + dir * 40.0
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

func spawn_fireball(dir: Vector2) -> void:
	game_manager.dec_mana()
	var fireball = FIREBALL_SCENE.instantiate()
	fireball.global_position = global_position + dir * 40.0
	fireball.launch(dir)
	get_parent().add_child(fireball)

# Cast the currently selected spell toward a world position (key E or screen tap)
func cast_selected_spell(target: Vector2) -> void:
	if killed or game_manager.mana <= 0:
		return
	var dir := (target - global_position).normalized()
	if game_manager.current_spell == Settings.Spell.CRATE:
		if casting:
			return
		casting = true
		sprite.play("cast")
		cast_timer.start()
		spawn_crate(dir)
		game_manager.dec_mana()
	else:
		spawn_fireball(dir)

func switch_spell() -> void:
	if game_manager.current_spell == Settings.Spell.CRATE:
		game_manager.current_spell = Settings.Spell.FIREBALL
	else:
		game_manager.current_spell = Settings.Spell.CRATE
	_update_spell_label()

func _update_spell_label() -> void:
	if game_manager.game_ux != null:
		game_manager.game_ux.set_spell_label(game_manager.current_spell)

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				cast_selected_spell(get_global_mouse_position())
			# On PC, the mouse wheel and middle button switch the current spell.
			# Handled here instead of the switch_spell action because wheel ticks
			# leave the action "pressed", which would break edge detection.
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_MIDDLE:
				switch_spell()
	elif event is InputEventScreenTouch and event.pressed:
		cast_selected_spell(get_canvas_transform().affine_inverse() * event.position)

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

	# Handle jump (edge-detected so on-screen buttons work via Input.action_press).
	var jump_pressed := Input.is_action_pressed("jump")
	if jump_pressed and not jump_was_pressed and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump_sound.play()
	jump_was_pressed = jump_pressed

	# Handle cast (key E): cast the selected spell toward the mouse cursor
	var cast_pressed := Input.is_action_pressed("cast_spell")
	if cast_pressed and not cast_was_pressed:
		cast_selected_spell(get_global_mouse_position())
	cast_was_pressed = cast_pressed

	# Handle spell selection (key T or Spell button): toggle crate / fireball
	var switch_pressed := Input.is_action_pressed("switch_spell")
	if switch_pressed and not switch_was_pressed:
		switch_spell()
	switch_was_pressed = switch_pressed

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
	var direction := Input.get_axis("move_left", "move_right")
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


func  displayThoughtBubble(text: String) -> void:
	thought_bubble_text.text = text
	thought_bubble.show()
	thought_bubble_timer.start()

func _on_thought_bubbles_timer_timeout() -> void:
	thought_bubble.hide()
