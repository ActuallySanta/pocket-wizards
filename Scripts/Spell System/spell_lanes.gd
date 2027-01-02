class_name SpellLanes
## The lane rules: which lanes a spell covers, and whether two spells can meet.
##
## [enum Lane] names every set of lanes a spell can cover, so an exported one shows
## as a dropdown in the Inspector.
## [codeblock]
## var wall_lanes := SpellLanes.Lane.LOW_AND_MIDDLE
## var high_ball_lanes := SpellLanes.get_lanes(SpellLanes.Lane.MIDDLE, 1, 0)
## if (SpellLanes.share_lane(high_ball_lanes, wall_lanes)):
##     print("They meet")
## [/codeblock]
## Wizards are in every lane, so hitting one never needs a lane check.

#region For your code

## The lanes a spell can cover: one lane, two next to each other, or all three.
## Each lane has its own bit, so a combined value is its lanes added together.
enum Lane {
	LOW = 1,
	MIDDLE = 2,
	HIGH = 4,
	LOW_AND_MIDDLE = 3,
	MIDDLE_AND_HIGH = 6,
	ALL = 7,
}


## Returns the lanes a spell covers once its components are counted. Changes
## nothing. The result always has at least one lane.
## [br][br]
## [param starting_lanes] is what the base covers with no components.
## [br]
## [param lane_shift] moves every lane up by this many, or down if negative. It
## stops at the high and low lanes. High adds 1 and Low takes 1 away.
## [br]
## [param lane_reach] is applied after the shift. Each 1 covers one lane further up
## and down. Each -1 gives up the highest and lowest lane, but a spell with one or
## two lanes keeps its lowest. Bigger adds 1 and Smaller takes 1 away, so one of
## each cancels out.
static func get_lanes(starting_lanes: Lane, lane_shift: int, lane_reach: int) -> Lane:
	var lanes: int = starting_lanes

	# Move one lane at a time, stopping once the spell touches the edge.
	for step in mini(absi(lane_shift), LANE_COUNT):
		if (lane_shift > 0 and lanes & Lane.HIGH == 0):
			lanes <<= 1
		elif (lane_shift < 0 and lanes & Lane.LOW == 0):
			lanes >>= 1

	for step in mini(absi(lane_reach), LANE_COUNT):
		if (lane_reach > 0):
			lanes = (lanes | lanes << 1 | lanes >> 1) & Lane.ALL
		elif (lanes == Lane.ALL):
			lanes = Lane.MIDDLE
		else:
			# A number and its negative share only their lowest bit: the lowest lane.
			lanes = lanes & -lanes

	return lanes as Lane


## Returns true if [param first_lanes] and [param second_lanes] have at least one
## lane in common, which is what lets two spells meet. Changes nothing.
static func share_lane(first_lanes: Lane, second_lanes: Lane) -> bool:
	return first_lanes & second_lanes != 0

#endregion

#region Internal

const LANE_COUNT: int = 3

#endregion
