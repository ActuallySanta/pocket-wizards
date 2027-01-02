class_name PracticeOpponentChecks
extends RuleCheckGroup
## Checks which card the practice opponent casts, and when it starts and stops. It
## runs as part of Scenes/Checks/rule_checks.tscn.

#region For your code

## The wizard scene the checks use. Its root must be a [Player].
@export var wizard_scene: PackedScene
## The spell scene the checks use. Its root must be a [RuntimeSpellParent].
@export var spell_scene: PackedScene
## The practice opponent scene to check.
@export var opponent_scene: PackedScene

#endregion

#region Internal

const SECONDS_PER_CAST: float = 0.2
const MANA: int = 5

var _cast_spells: Array[SpellResource] = []


func run_checks() -> void:
	var fight_settings := FightSettings.get_shared()
	check(fight_settings.practice_opponent_seconds_per_cast > 0.0,
			"the saved time between casts is above 0")

	var saved_seconds: float = fight_settings.practice_opponent_seconds_per_cast
	fight_settings.practice_opponent_seconds_per_cast = SECONDS_PER_CAST
	await _check_casting()
	fight_settings.practice_opponent_seconds_per_cast = saved_seconds


func _check_casting() -> void:
	var too_expensive: SpellResource = _make_castable_spell(MANA + 1)
	var affordable: SpellResource = _make_castable_spell(MANA)
	var cheap: SpellResource = _make_castable_spell(1)
	var wizard: Player = _add_wizard([too_expensive, affordable, cheap])
	var opponent: PracticeOpponent = opponent_scene.instantiate()
	opponent.wizard = wizard
	add_child(opponent)

	await _wait(1.5)
	check_equal(_cast_spells.size(), 0, "nothing is cast before the opponent starts")

	opponent.start_casting()
	check_equal(_cast_spells.size(), 0, "the first cast waits for the timer")
	await _wait(1.5)
	check_equal(_cast_spells, [affordable] as Array[SpellResource],
			"it casts the longest-held card it can afford")
	check_equal(wizard.mana, 0, "its casts cost mana")

	await _wait(1.0)
	check_equal(_cast_spells.size(), 1, "it casts nothing when it can't afford a card")

	wizard.mana = MANA
	opponent.stop_casting()
	await _wait(1.5)
	check_equal(_cast_spells.size(), 1, "it casts nothing after it's stopped")


func _wait(casts: float) -> void:
	await get_tree().create_timer(SECONDS_PER_CAST * casts).timeout


func _make_castable_spell(cost: int) -> SpellResource:
	var spell: SpellResource = _make_spell([cost])
	spell.base.scene = spell_scene
	spell.base.stats = SpellStatBlock.new()
	return spell


# The deck is shuffled when the wizard is added, so the hand is put in order after.
func _add_wizard(hand: Array[SpellResource]) -> Player:
	var wizard: Player = wizard_scene.instantiate()
	wizard.spell_deck = SpellDeck.new()
	wizard.spell_deck.cards = hand
	add_child(wizard)
	wizard.spell_hand = hand.duplicate()
	wizard.mana = MANA
	wizard.on_cast_spell.connect(func(spell: SpellResource) -> void: _cast_spells.append(spell))
	return wizard

#endregion
