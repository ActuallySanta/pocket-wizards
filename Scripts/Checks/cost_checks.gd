class_name CostChecks
extends RuleCheckGroup
## Checks what a spell costs and which costs are allowed, using made-up numbers so
## balance changes don't matter. It runs as part of Scenes/Checks/rule_checks.tscn.

#region Internal

func run_checks() -> void:
	_check_spell_cost()
	_check_cost_limits()


func _check_spell_cost() -> void:
	check_equal(_make_spell([2, 3]).cost, 5, "component costs add up")
	check_equal(_make_spell([2, -1]).cost, 1, "a drawback lowers the cost")

	var stacked_spell: SpellResource = _make_spell([2])
	stacked_spell.components.append(stacked_spell.components[0])
	check_equal(stacked_spell.cost, 4, "a second copy of a component costs mana too")

	var plain_spell: SpellResource = _make_spell([])
	plain_spell.base.cost = 3
	check_equal(plain_spell.cost, 3, "a spell with no components costs what its base does")

	var built_spell: SpellResource = _make_spell([2, -1])
	built_spell.base.cost = 3
	check_equal(built_spell.cost, 4, "the base and component costs add up")

	built_spell.base.behaviors.append(built_spell.components[0])
	check_equal(built_spell.cost, 4, "a base's own behaviors cost nothing extra")

	check_equal(SpellResource.new().cost, 0, "a spell with no base yet costs nothing")


func _check_cost_limits() -> void:
	var fight_settings := FightSettings.new()
	fight_settings.min_spell_cost = 1
	fight_settings.max_spell_cost = 10

	var allowed_by_cost: Dictionary[int, bool] = {
		-1: false, 0: false, 1: true, 10: true, 11: false,
	}
	for spell_cost: int in allowed_by_cost:
		var spell: SpellResource = _make_spell([])
		spell.base.cost = spell_cost
		check_equal(fight_settings.is_spell_cost_allowed(spell), allowed_by_cost[spell_cost],
				"whether a spell that costs %d is allowed from 1 to 10" % spell_cost)

#endregion
