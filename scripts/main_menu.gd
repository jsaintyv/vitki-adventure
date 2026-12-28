extends Control

@onready var chapter_1_button: Button = $CenterContainer/VBox/Chapter1Button
@onready var settings_button: Button = $CenterContainer/VBox/SettingsButton

func _ready() -> void:
	chapter_1_button.pressed.connect(_on_chapter_1_pressed)
	settings_button.pressed.connect(_on_settings_pressed)

func _on_chapter_1_pressed() -> void:
	Settings.saved_mana = 3
	if not Settings.is_completed("introduction.tscn"):
		get_tree().change_scene_to_file("res://scenes/introduction.tscn")
	else:	 
		get_tree().change_scene_to_file("res://scenes/map.tscn")

func _on_chapter_test_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")


func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings_menu.tscn")
