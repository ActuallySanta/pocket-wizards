extends Node2D
class_name Player

@export var spell_deck: SpellDeck

var spell_hand: Array[SpellResource]
var health: int = FightSettings.get_shared().wizard_health
var mana: int = FightSettings.get_shared().starting_mana
signal on_take_damage(_amount: int)
signal on_die
signal on_cast_spell(_spell: SpellResource)
signal on_mana_refill
## A cast card left the hand and the next one was drawn. [param _hand] is the whole new
## hand. Not emitted for the opening hand, so read [member spell_hand] for that.
signal on_hand_changed(_hand: Array[SpellResource])


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spell_deck.load_cards()
	on_die.connect(player_die)
	%"Mana Refill Timer".timeout.connect(refill_mana)

	for i in FightSettings.get_shared().hand_size:
		spell_hand.append(spell_deck.draw_card())

	print(spell_hand)


func _input(event: InputEvent) -> void:
	if (event.is_action_pressed("DEBUG_cast_spell")):
		cast_spell(randi_range(0, spell_hand.size() - 1))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (%"Mana Refill Timer".is_stopped() && mana < FightSettings.get_shared().max_mana):
		%"Mana Refill Timer".wait_time = FightSettings.get_shared().seconds_per_mana
		%"Mana Refill Timer".start()
	pass


func cast_spell(_hand_position: int):
	var _spell: SpellResource = spell_hand[_hand_position]
	if (mana < _spell.cost):
		return

	mana -= _spell.cost

	on_cast_spell.emit(_spell)

	print(name + " MANA: " + str(mana))

	var _instance: RuntimeSpellParent = _spell.base.scene.instantiate()
	if _instance is not RuntimeSpellParent:
		_instance.queue_free()
		push_error("Passed scene is not a spell!")
		return

	_instance.setup(sign(scale.x), _spell.base, _spell.components, self)

	add_child(_instance)
	_instance.position = %Spawnpoint.position

	spell_hand.remove_at(_hand_position)
	#Draw a new card to replace it
	spell_hand.append(spell_deck.draw_card())

	var _succeeded: bool = spell_deck.return_card_to_deck(_spell)
	if (!_succeeded):
		push_error("Tried to return a card that wasn't in the original deck")

	on_hand_changed.emit(spell_hand)


func player_die():
	print(name + " died!")


func refill_mana():
	if (mana >= FightSettings.get_shared().max_mana):
		return
	mana += 1
	on_mana_refill.emit(null)


func take_damage(_amount: int):
	health -= _amount
	if (health <= 0):
		on_die.emit()
	else:
		on_take_damage.emit(_amount)
