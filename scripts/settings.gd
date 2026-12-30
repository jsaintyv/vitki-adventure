extends Node

const SETTINGS_PATH := "user://settings.cfg"
const MUSIC_BUS_NAME := "Music"

# Available spells; the selected one is stored in GameManager.current_spell
enum Spell { CRATE, FIREBALL }

var music_volume: float = 1.0

# Touch controls display: 0 = auto (mobile/touchscreen only), 1 = always, 2 = never
const CONTROLS_AUTO := 0
const CONTROLS_ALWAYS := 1
const CONTROLS_NEVER := 2
var controls_display: int = CONTROLS_AUTO

# Mana persistant entre les chapitres (autoload = jamais libéré par change_scene_to_file)
var saved_mana: int = 3

var completed_level: Dictionary[String, bool] ={}

var mapPos : Vector2i


func _ready() -> void:
	load_settings()
	apply_music_volume()
	setup_input_actions()

# Custom gameplay actions, registered at runtime so touch buttons can feed
# the same actions as the keyboard (see DOCS/inputs.md).
func setup_input_actions() -> void:
	_add_key_action(&"move_left", [KEY_A, KEY_LEFT])
	_add_key_action(&"move_right", [KEY_D, KEY_RIGHT])
	_add_key_action(&"jump", [KEY_SPACE, KEY_W, KEY_UP])
	_add_key_action(&"move_down", [KEY_S, KEY_DOWN])
	_add_key_action(&"cast_spell", [KEY_E])
	_add_key_action(&"switch_spell", [KEY_T])
	_add_key_action(&"ui_cancel", [KEY_ESCAPE, KEY_M])

func _add_key_action(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		music_volume = clampf(float(config.get_value("audio", "music_volume", 1.0)), 0.0, 1.0)
		controls_display = clampi(int(config.get_value("controls", "display", CONTROLS_AUTO)), CONTROLS_AUTO, CONTROLS_NEVER)
	else:
		music_volume = 1.0
		controls_display = CONTROLS_AUTO
	
	for scene in ["introduction.tscn", "chapter1.tscn", "chapter2.tscn", "chapter3.tscn", "chapter4.tscn", "chapter5.tscn"]:
		completed_level.set(scene, bool(config.get_value("game", scene, false)))
	

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("controls", "display", controls_display)
	for key in completed_level.keys():
		config.set_value("game", key, completed_level.get(key))
	config.save(SETTINGS_PATH)

func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	apply_music_volume()
	save_settings()

func set_controls_display(value: int) -> void:
	controls_display = clampi(value, CONTROLS_AUTO, CONTROLS_NEVER)
	save_settings()

# Whether the on-screen touch controls should be visible in game.
func is_touch_controls_visible() -> bool:
	match controls_display:
		CONTROLS_ALWAYS:
			return true
		CONTROLS_NEVER:
			return false
	return OS.has_feature("mobile") or DisplayServer.has_feature(DisplayServer.FEATURE_TOUCHSCREEN)

func apply_music_volume() -> void:
	var bus_index := AudioServer.get_bus_index(MUSIC_BUS_NAME)
	if bus_index == -1:
		return
	if music_volume <= 0.0:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(music_volume))

func is_completed(_name: String) -> bool:
	return completed_level.get(_name, false)
	

func set_completed(_name: String) -> void:
	completed_level.set(_name, true)
	save_settings()

func reset_completed() -> void:
	completed_level.clear()
	save_settings()

func saveMapPosition(pos: Vector2i) -> void:
	mapPos = pos
	print("Save position")
	print(pos)
	
func getMapPosition() -> Vector2i:
	return mapPos
	
	
	
