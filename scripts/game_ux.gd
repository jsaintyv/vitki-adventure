extends CanvasLayer

@onready var touch_controls: Control = $TouchControls
@onready var left_button: Button = $TouchControls/LeftButton
@onready var right_button: Button = $TouchControls/RightButton
@onready var spell_button: Button = $TouchControls/SpellButton
@onready var jump_button: Button = $TouchControls/JumpButton
@onready var spell_label: Label = $TouchControls/SpellLabel

# Display names indexed by Settings.Spell value
const SPELL_NAMES := ["Crate", "Fireball"]

func _ready() -> void:
	touch_controls.visible = Settings.is_touch_controls_visible()
	# Feed the on-screen buttons into the same input actions as the keyboard
	left_button.button_down.connect(func() -> void: Input.action_press("move_left"))
	left_button.button_up.connect(func() -> void: Input.action_release("move_left"))
	right_button.button_down.connect(func() -> void: Input.action_press("move_right"))
	right_button.button_up.connect(func() -> void: Input.action_release("move_right"))
	jump_button.button_down.connect(func() -> void: Input.action_press("jump"))
	jump_button.button_up.connect(func() -> void: Input.action_release("jump"))
	spell_button.button_down.connect(func() -> void: Input.action_press("switch_spell"))
	spell_button.button_up.connect(func() -> void: Input.action_release("switch_spell"))

func set_spell_label(spell: Settings.Spell) -> void:
	spell_label.text = "Spell: " + SPELL_NAMES[clampi(spell, 0, SPELL_NAMES.size() - 1)]
