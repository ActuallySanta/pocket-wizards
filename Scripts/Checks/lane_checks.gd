class_name LaneChecks
extends RuleCheckGroup
## Checks which lanes a spell covers, and which spells can meet. It runs as part of
## Scenes/Checks/rule_checks.tscn.

#region Internal

const Lane = SpellLanes.Lane


func run_checks() -> void:
	_check_shift()
	_check_reach()
	_check_sharing()


func _check_shift() -> void:
	_check_lanes(Lane.MIDDLE, 0, 0, Lane.MIDDLE, "no components keep the starting lanes")
	_check_lanes(Lane.MIDDLE, 1, 0, Lane.HIGH, "High moves a middle spell up")
	_check_lanes(Lane.MIDDLE, -1, 0, Lane.LOW, "Low moves a middle spell down")
	_check_lanes(Lane.MIDDLE, 5, 0, Lane.HIGH, "moving up stops at the high lane")
	_check_lanes(Lane.MIDDLE, -5, 0, Lane.LOW, "moving down stops at the low lane")
	_check_lanes(Lane.LOW_AND_MIDDLE, 2, 0, Lane.MIDDLE_AND_HIGH,
			"a two-lane spell keeps both lanes at the edge")
	_check_lanes(Lane.ALL, 1, 0, Lane.ALL, "a spell in every lane can't move")


func _check_reach() -> void:
	_check_lanes(Lane.MIDDLE, 0, 1, Lane.ALL, "Bigger reaches one lane up and down")
	_check_lanes(Lane.LOW, 0, 1, Lane.LOW_AND_MIDDLE, "Bigger stays inside the low edge")
	_check_lanes(Lane.HIGH, 0, 1, Lane.MIDDLE_AND_HIGH, "Bigger stays inside the high edge")
	_check_lanes(Lane.LOW, 0, 2, Lane.ALL, "two Bigger reach across every lane")
	_check_lanes(Lane.ALL, 0, -1, Lane.MIDDLE, "Smaller leaves only the middle of three lanes")
	_check_lanes(Lane.MIDDLE_AND_HIGH, 0, -1, Lane.MIDDLE, "Smaller keeps the lowest of two lanes")
	_check_lanes(Lane.HIGH, 0, -5, Lane.HIGH, "a spell always keeps one lane")
	_check_lanes(Lane.MIDDLE, 1, 1, Lane.MIDDLE_AND_HIGH, "a spell moves before it grows")


func _check_sharing() -> void:
	check(SpellLanes.share_lane(Lane.MIDDLE, Lane.MIDDLE), "spells in the same lane meet")
	check(SpellLanes.share_lane(Lane.MIDDLE, Lane.LOW_AND_MIDDLE), "one shared lane is enough")
	check(not SpellLanes.share_lane(Lane.HIGH, Lane.LOW_AND_MIDDLE),
			"a high spell clears one in low and middle")


func _check_lanes(
	starting_lanes: Lane, lane_shift: int, lane_reach: int, expected_lanes: Lane,
	description: String
) -> void:
	check_equal(
			SpellLanes.get_lanes(starting_lanes, lane_shift, lane_reach), expected_lanes, description)

#endregion
