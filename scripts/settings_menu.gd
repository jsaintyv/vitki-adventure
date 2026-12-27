extends Control

@onready var slider: HSlider = %MusicVolumeSlider
@onready var value_label: Label = %VolumeValue
@onready var controls_option: OptionButton = %ControlsOption
@onready var back_button: Button = $CenterContainer/VBox/BackButton

func _ready() -> void:
	slider.value = Settings.music_volume
	_update_value_label(slider.value)
	slider.value_changed.connect(_on_volume_changed)
	controls_option.add_item("Auto (mobile only)", Settings.CONTROLS_AUTO)
	controls_option.add_item("Always", Settings.CONTROLS_ALWAYS)
	controls_option.add_item("Never", Settings.CONTROLS_NEVER)
	controls_option.select(Settings.controls_display)
	controls_option.item_selected.connect(_on_controls_display_changed)
	back_button.pressed.connect(_on_back_pressed)

func _on_volume_changed(value: float) -> void:
	Settings.set_music_volume(value)
	_update_value_label(value)

func _update_value_label(value: float) -> void:
	value_label.text = "%d%%" % int(round(value * 100.0))

func _on_controls_display_changed(index: int) -> void:
	Settings.set_controls_display(controls_option.get_item_id(index))

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_reset_completed_level_pressed() -> void:
	reset_confirmation()

func reset_confirmation() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "Confirmation"
	dialog.dialog_text = "Do you really want to reset your progressing ?"
	dialog.ok_button_text = "Yes"
	dialog.cancel_button_text = "No"
	
	# Connecter la validation
	dialog.confirmed.connect(_on_reset_confirmed)
	# Nettoyer le nœud de la mémoire une fois fermé
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	
	add_child(dialog)
	dialog.popup_centered()

func _on_reset_confirmed() -> void:
	Settings.reset_completed()
