class_name PracticeOpponent
extends Node
## Plays one wizard's spells on a timer, so a player can fight without another person.
##
## It casts through [method Player.cast_spell], the same as a card tap, so its spells
## cost mana and its hand refills from its deck. The deck is Spell Deck on the
## wizard. The time between casts is
## [member FightSettings.practice_opponent_seconds_per_cast].
## Add Scenes/Fight/practice_opponent.tscn to the fight, and set its wizard.
## [codeblock]
## practice_opponent.start_casting() # when the fight starts
## practice_opponent.stop_casting()  # when the fight ends
## [/codeblock]
## To react to its casts, connect to [signal Player.on_cast_spell] on the wizard.

#region For your code

## The wizard this opponent plays. Its deck is the one the opponent casts from.
@export var wizard: Player


## Starts casting. The first cast comes after one full wait, and then one cast per
## wait until [method stop_casting]. Each cast plays the card that has been in the
## wizard's hand the longest, out of those it can afford. If it can't afford any,
## nothing is cast until a later wait ends. Calling this while it's already casting
## restarts the current wait. With no wizard set, it logs an error and doesn't start.
func start_casting() -> void:
	if (wizard == null):
		push_error("Set the practice opponent's wizard in the Inspector.")
		return
	_cast_timer.start(FightSettings.get_shared().practice_opponent_seconds_per_cast)


## Stops casting until [method start_casting] is called again. Call it when the fight
## ends, for any reason. Spells already on the battlefield stay there, and the
## wizard's mana and hand don't change. Calling it twice is safe.
func stop_casting() -> void:
	_cast_timer.stop()

#endregion

#region Internal

@onready var _cast_timer: Timer = %CastTimer


# New cards join the end of the hand, so the first one has been there the longest.
func _cast_next_spell() -> void:
	for hand_position: int in wizard.spell_hand.size():
		var spell: SpellResource = wizard.spell_hand[hand_position]
		# A deck smaller than the hand leaves empty places in it.
		if (spell != null and spell.cost <= wizard.mana):
			wizard.cast_spell(hand_position)
			return

#endregion
