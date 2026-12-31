class_name SpellStatBlock
extends Resource
## The numbers that describe a spell, or the changes a component makes to them.
##
## A spell holds one block as its stats, and each component can hold one as its
## bonuses. To add a stat, add one exported number below: [method add] includes it.
## [codeblock]
## spell.stats.on_hit_damage += 5
## spell.stats.add(component.stat_mods)
## [/codeblock]

#region For your code

## How fast the spell travels, in pixels per second.
@export var move_speed: float = 0.0
## Seconds between the spell appearing and its components' on_cast running.
@export var start_duration: float = 0.0
## Damage dealt when the spell hits.
@export var on_hit_damage: int = 0
## What the spell costs to cast.
@export var cast_cost: int = 0
## How long the spell lasts, in seconds.
@export var lifetime: float = 0.0


## Adds every stat in [param other] to this block, changing this block only.
## Every variable in this script must be a number.
func add(other: SpellStatBlock) -> void:
	for property in get_script().get_script_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			set(property.name, get(property.name) + other.get(property.name))

#endregion
