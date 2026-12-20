extends Node

const SETTINGS_PATH := "user://settings.cfg"
const MUSIC_BUS_NAME := "Music"

var music_volume: float = 1.0

# Mana persistant entre les chapitres (autoload = jamais libéré par change_scene_to_file)
var saved_mana: int = 3

func _ready() -> void:
	load_settings()
	apply_music_volume()

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		music_volume = clampf(float(config.get_value("audio", "music_volume", 1.0)), 0.0, 1.0)
	else:
		music_volume = 1.0

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "music_volume", music_volume)
	config.save(SETTINGS_PATH)

func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	apply_music_volume()
	save_settings()

func apply_music_volume() -> void:
	var bus_index := AudioServer.get_bus_index(MUSIC_BUS_NAME)
	if bus_index == -1:
		return
	if music_volume <= 0.0:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(music_volume))
