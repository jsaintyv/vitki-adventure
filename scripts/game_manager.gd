extends Node

var golds = 0
var mana = 3

# Currently selected spell (Settings.Spell)
var current_spell := Settings.Spell.CRATE

var exitKey = false

@onready var game_ux: CanvasLayer = %GameUX

var goldScore: Label
var manaSphere: AnimatedSprite2D

var keyUx : Sprite2D

func _ready() -> void:
	mana = clampi(Settings.saved_mana, 0, 7)
	if(mana < 3):
		# Player start with minimum of 3 mana
		mana = 3
	print("Restored mana:" + str(mana))
	# Defer: GameUX/ManaSphere may not be ready yet (GameManager precedes GameUX in the scene tree)
	call_deferred("updateMana")
	

func add_gold():
	golds += 1
	print(golds)
	
	if goldScore == null:
		goldScore = game_ux.get_node_or_null("GoldScore")
	
	if goldScore != null:	
		goldScore.text = "Gold " + str(golds)

func updateMana():	
	mana = clampi(mana, 0, 7)	
	print(mana)
	if manaSphere == null:
		manaSphere = game_ux.get_node_or_null("ManaSphere")
	
	if manaSphere != null:
		var animation = "load" + str(mana)
		print(animation)		
		manaSphere.play(animation)
		
func add_mana():
	if(mana < 7):
		mana += 1	
	updateMana()


func dec_mana():
	if(mana > 0):
		mana -= 1
	updateMana()

func save_mana() -> void:
	Settings.saved_mana = clampi(mana, 0, 7)
	print("Saved mana:" + str(mana))


func take_key() -> void:
	exitKey = true
	if keyUx == null:
		keyUx = game_ux.get_node_or_null("Key")
		
	if keyUx != null:	
		keyUx.visible = true
		
