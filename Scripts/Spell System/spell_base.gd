class_name SpellBase
extends Resource
## One kind of spell, such as the Ball: its scene, stats, lanes and behaviors.
##
## Every spell with this base shares one file from Resources/Bases, so a change
## here reaches all of them. To change a single spell, add components to it.
## The scene holds only what the spell looks like and its collision shapes.
## [codeblock]
## var ball: RuntimeSpellParent = spell.base.scene.instantiate()
## ball.setup(1, spell.base, spell.components, caster)
## add_child(ball)
## [/codeblock]

#region For your code

## The scene put on the battlefield. Its root must be a [RuntimeSpellParent].
@export var scene: PackedScene
## The mana this base adds to a spell's cost, before its components are added. The
## whole spell must still fit [method FightSettings.is_spell_cost_allowed].
@export var cost: int
## The stats a spell with this base has before its components are added.
@export var stats: SpellStatBlock
## The lanes this base covers with no components.
@export var starting_lanes: SpellLanes.Lane = SpellLanes.Lane.MIDDLE
## What this base always does, written as components. They run before the spell's
## own components, and they add nothing to its cost.
@export var behaviors: Array[SpellComponent]


## Returns the stats of a spell with this base and [param components], counting
## [member behaviors] too. The result is a copy, so changing it is safe.
func get_stats(components: Array[SpellComponent]) -> SpellStatBlock:
	var total_stats: SpellStatBlock = stats.duplicate()
	for component: SpellComponent in behaviors + components:
		if (component.stat_mods):
			total_stats.add(component.stat_mods)
	return total_stats

#endregion
