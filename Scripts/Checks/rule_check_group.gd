@abstract class_name RuleCheckGroup
extends Node
## A set of checks for one kind of rule, such as costs or lanes.
##
## Extend this, write the checks in [method run_checks], and add a node with your
## script to Scenes/Checks/rule_checks.tscn.
## [codeblock]
## extends RuleCheckGroup
##
## func run_checks() -> void:
##     var high := SpellLanes.get_lanes(SpellLanes.Lane.MIDDLE, 1, 0)
##     check_equal(high, SpellLanes.Lane.HIGH, "High moves a middle spell up")
##     check(not SpellLanes.share_lane(high, SpellLanes.Lane.LOW), "High misses low")
## [/codeblock]

#region For your code

## Holds this group's checks. Write your own version in each group. It can use
## await, for example to let a spell appear. [RuleChecks] calls it once per run.
## Nodes added as children of the group are removed when the group finishes.
@abstract func run_checks() -> void


## Records a pass if [param is_passing] is true, or else a failure that prints
## [param description]. Write the description as the rule that should hold. The
## checks after a failure still run.
func check(is_passing: bool, description: String) -> void:
	if (is_passing):
		_passed_count += 1
	else:
		_failed_count += 1
		print("FAILED: %s: %s" % [name, description])


## Records a pass if [param actual_value] equals [param expected_value], or else a
## failure that prints [param description] and both values. Decimal numbers only
## need to be almost equal.
func check_equal(actual_value: Variant, expected_value: Variant, description: String) -> void:
	var is_equal: bool
	if (actual_value is float and expected_value is float):
		is_equal = is_equal_approx(actual_value, expected_value)
	else:
		is_equal = actual_value == expected_value
	check(is_equal, "%s (expected %s, got %s)" % [description, expected_value, actual_value])

#endregion

#region Internal

var _passed_count: int = 0
var _failed_count: int = 0


# Returns a made-up spell with one component for each cost.
func _make_spell(component_costs: Array[int]) -> SpellResource:
	var spell := SpellResource.new()
	spell.base = SpellBase.new()
	for component_cost: int in component_costs:
		var component := StatComponent.new()
		component.cost = component_cost
		spell.components.append(component)
	return spell

#endregion
