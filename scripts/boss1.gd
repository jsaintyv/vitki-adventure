extends CharacterBody2D

enum State { IDLE, WALK, ATTACK, DAMAGE, RAGE, DEAD }

const SPEED = 60
const MAX_LIFE = 9
const KEY_SCENE = preload("res://scenes/key.tscn")
const MANA_SCENE = preload("res://scenes/manaDropable.tscn")
const MANA_DROP_HEIGHT = 150.0 # mana spawns above the boss and falls from the ceiling
const CAMERA_SHAKE_STRENGTH = 8.0
const ATTACK_RANGE = 100.0
const STATE_TIME_MAX = 2.0 # state timer at full life
const STATE_TIME_MIN = 0.4 # state timer at 1 life

var life = MAX_LIFE
var direction = 1
var killed = false
var state: State = State.IDLE
var player: Node2D

@onready var rage_animated: AnimatedSprite2D = $RageAnimated
@onready var boss_animated: AnimatedSprite2D = $BossAnimated
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var kz_collisiion_left: CollisionShape2D = $KillZone/KZCollisiionLeft
@onready var kz_collisiion_right: CollisionShape2D = $KillZone/KZCollisiionRight
@onready var hit_kill_zone_left: CollisionShape2D = $KillZone/HitKillZoneLeft
@onready var hit_kill_zone_right: CollisionShape2D = $KillZone/HitKillZoneRight
@onready var state_timer: Timer = $StateTimer

@onready var attack_sound: AudioStreamPlayer2D = $AttackSound
@onready var rage_sound: AudioStreamPlayer2D = $RageSound
@onready var hurt_sound: AudioStreamPlayer2D = $HurtSound

func _ready() -> void:
	player = _find_player()
	state_timer.timeout.connect(_on_state_timer_timeout)
	state_timer.wait_time = _state_time_for_life()
	state_timer.start()
	boss_animated.animation_finished.connect(_on_boss_animation_finished)
	boss_animated.frame_changed.connect(_on_boss_frame_changed)
	rage_animated.animation_finished.connect(_on_rage_animation_finished)
	# Play the rage animation only once so animation_finished fires
	rage_animated.sprite_frames = rage_animated.sprite_frames.duplicate()
	rage_animated.sprite_frames.set_animation_loop("default", false)
	boss_animated.play("default")
	_update_kill_zones()

# The fireball damages enemies through setKilled(): one hit = one damage point
func setKilled() -> void:
	take_damage(1)

func take_damage(amount: int = 1) -> void:
	if killed or state == State.DAMAGE or state == State.RAGE:
		return
	life = maxi(0, life - amount)
	hurt_sound.play()
	if life <= 0:
		_die()
		return
	state = State.DAMAGE
	velocity.x = 0
	state_timer.stop()
	boss_animated.play("damage")
	_update_kill_zones()

func _die() -> void:
	killed = true
	state = State.DEAD
	velocity = Vector2.ZERO
	state_timer.stop()
	boss_animated.play("dead")
	# A dying boss must not hurt the player anymore
	collision_shape.set_deferred("disabled", true)
	_update_kill_zones()
	_drop_key()

func _drop_key() -> void:
	var key = KEY_SCENE.instantiate()
	key.global_position = global_position
	get_parent().add_child(key)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if killed or state == State.ATTACK or state == State.DAMAGE or state == State.RAGE:
		velocity.x = 0
		move_and_slide()
		return

	if state == State.WALK:
		velocity.x = direction * SPEED
	else:
		velocity.x = 0

	move_and_slide()

func _on_state_timer_timeout() -> void:
	if killed or (state != State.IDLE and state != State.WALK):
		return
	_update_direction()
	if _is_near_player():
		_enter_attack()
	else:
		state = State.WALK
		boss_animated.play("walk")
		_update_kill_zones()

func _enter_attack() -> void:
	state = State.ATTACK
	velocity.x = 0
	boss_animated.play("attack")	
	_update_kill_zones()

func _on_boss_animation_finished() -> void:
	if killed and boss_animated.animation == "dead":
		queue_free()
	elif state == State.ATTACK and boss_animated.animation == "attack":
		state = State.IDLE
		boss_animated.play("default")
		_update_kill_zones()
		state_timer.start()
	elif state == State.DAMAGE and boss_animated.animation == "damage":
		state = State.RAGE
		boss_animated.visible = false
		rage_animated.visible = true
		rage_animated.play("default")
		rage_sound.play()

func _on_rage_animation_finished() -> void:
	if state != State.RAGE:
		return
	rage_animated.visible = false
	boss_animated.visible = true
	state = State.IDLE
	boss_animated.play("default")
	_update_kill_zones()
	# Lower life = shorter timer = more aggressive reactions
	state_timer.wait_time = _state_time_for_life()
	state_timer.start()

func _state_time_for_life() -> float:
	return lerp(STATE_TIME_MIN, STATE_TIME_MAX, float(life) / MAX_LIFE)

func _update_direction() -> void:
	if player == null or not is_instance_valid(player):
		player = _find_player()
	if player == null:
		return
	var to_player = player.global_position.x - global_position.x
	if to_player != 0:
		direction = 1 if to_player > 0 else -1
	boss_animated.flip_h = direction < 0
	rage_animated.flip_h = direction < 0

func _is_near_player() -> bool:
	return player != null and global_position.distance_to(player.global_position) <= ATTACK_RANGE

func _update_kill_zones() -> void:
	kz_collisiion_left.disabled = true
	kz_collisiion_right.disabled = true
	hit_kill_zone_left.disabled = true
	hit_kill_zone_right.disabled = true
	if killed:
		return
	if state != State.WALK and state != State.ATTACK:
		return
	if direction < 0:
		kz_collisiion_left.disabled = false
	else:
		kz_collisiion_right.disabled = false

func _on_boss_frame_changed() -> void:
	if state == State.ATTACK:
		_update_hit_kill_zones()

# Hit kill zones are only active on frames 5 and 6 of the attack animation
func _update_hit_kill_zones() -> void:
	var active = boss_animated.animation == "attack" and (boss_animated.frame == 5 or boss_animated.frame == 6)
	if active:
		_shake_player_camera()
	if boss_animated.frame == 5:
		attack_sound.play()
		_drop_mana()

	hit_kill_zone_left.disabled = not (active and direction < 0)
	hit_kill_zone_right.disabled = not (active and direction > 0)

func _shake_player_camera() -> void:
	if player == null or not is_instance_valid(player):
		return
	var camera: Camera2D = player.get_node_or_null("Camera2D")
	if camera == null:
		return
	var tween = create_tween()
	for i in range(6):
		tween.tween_property(camera, "offset", Vector2(randf_range(-CAMERA_SHAKE_STRENGTH, CAMERA_SHAKE_STRENGTH), randf_range(-CAMERA_SHAKE_STRENGTH, CAMERA_SHAKE_STRENGTH)), 0.05)
	tween.tween_property(camera, "offset", Vector2.ZERO, 0.05)

func _drop_mana() -> void:
	var mana = MANA_SCENE.instantiate()
	mana.global_position = global_position + Vector2(0, -MANA_DROP_HEIGHT)
	get_parent().add_child(mana)

func _find_player() -> Node2D:
	var current_scene = get_tree().current_scene
	if current_scene == null:
		current_scene = get_tree().root
	return _find_node_by_name(current_scene, "Player")

func _find_node_by_name(node: Node, node_name: String) -> Node2D:
	if node.name == node_name and node is Node2D:
		return node
	for child in node.get_children():
		var found = _find_node_by_name(child, node_name)
		if found != null:
			return found
	return null
