class_name DeckChecks
extends RuleCheckGroup
## Checks deck costs and the fewest entries a deck may have, using made-up numbers
## so balance changes don't matter. It runs as part of
## Scenes/Checks/rule_checks.tscn.

#region Internal

func run_checks() -> void:
	_check_deck_cost()
	_check_min_deck_entries()


func _check_deck_cost() -> void:
	var deck := DeckResource.new()
	check_equal(deck.cost, 0, "an empty deck costs nothing")

	var cheap_spell: SpellResource = _make_spell([2])
	deck.spells.append(cheap_spell)
	deck.spells.append(_make_spell([3, 1]))
	check_equal(deck.cost, 6, "the costs of a deck's spells add up")

	deck.spells.append(cheap_spell)
	check_equal(deck.cost, 8, "each copy of a spell adds its cost again")


func _check_min_deck_entries() -> void:
	var fight_settings := FightSettings.new()
	fight_settings.mana_per_deck_entry = 4
	var game_mode := GameMode.new()

	game_mode.max_deck_cost = 20
	check_equal(fight_settings.get_min_deck_entries(game_mode), 5,
			"a deck needs one entry for each 4 mana of its limit")
	game_mode.max_deck_cost = 21
	check_equal(fight_settings.get_min_deck_entries(game_mode), 6,
			"the fewest entries round up")

#endregion
