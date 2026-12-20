extends Node

var golds = 0
var mana = 3

@onready var game_ux: CanvasLayer = %GameUX

var goldScore: Label
var manaSphere: AnimatedSprite2D

func add_gold():
	golds += 1
	print(golds)
	
	if goldScore == null:
		goldScore = game_ux.get_node_or_null("GoldScore")
	
	if goldScore != null:	
		goldScore.text = "Gold " + str(golds)

func updateMana():	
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
