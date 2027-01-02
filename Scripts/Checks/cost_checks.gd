class_name CostChecks
extends RuleCheckGroup
## Checks what a spell costs, using made-up costs so balance changes don't matter.
## It runs as part of Scenes/Checks/rule_checks.tscn.

#region Internal

func run_checks() -> void:
	check_equal(_make_spell([2, 3]).cost, 5, "component costs add up")
	check_equal(_make_spell([2, -1]).cost, 1, "a drawback lowers the cost")

	var stacked_spell: SpellResource = _make_spell([2])
	stacked_spell.components.append(stacked_spell.components[0])
	check_equal(stacked_spell.cost, 4, "a second copy of a component costs mana too")

#endregion
