extends Node
class_name FightManager

@onready var player: Player = $Player
@onready var player_2: Player = $Player2


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.on_cast_spell.connect(update_mana_ui)
	player_2.on_cast_spell.connect(update_mana_ui)
	player.on_mana_refill.connect(update_mana_ui)
	player_2.on_mana_refill.connect(update_mana_ui)
	update_mana_ui(null)

	$"CanvasLayer/Game UI/FightDisplay".show_hand(player.spell_hand)
	player.on_hand_changed.connect($"CanvasLayer/Game UI/FightDisplay".show_hand)
	pass # Replace with function body.


func update_mana_ui(_spell: SpellResource):
	%"P1 Mana".text = "P1 MANA: " + str(player.mana)
	%"P2 Mana".text = "P2 MANA: " + str(player_2.mana)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
