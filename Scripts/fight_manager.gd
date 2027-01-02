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

	%FightDisplay.show_hand(player.spell_hand)
	%FightDisplay.on_card_tapped.connect(send_cast_request)
	player.on_hand_changed.connect($%FightDisplay.show_hand)
	pass # Replace with function body.


func update_mana_ui(_spell: SpellResource):
	%FightDisplay.show_mana(player.mana)
	%FightDisplay.show_opponent_mana(player_2.mana)
	%"P1 Mana".text = "P1 MANA: " + str(player.mana)
	%"P2 Mana".text = "P2 MANA: " + str(player_2.mana)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func send_cast_request(hand_position: int, spell: SpellResource):
	player.cast_spell(hand_position)
