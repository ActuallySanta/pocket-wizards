@abstract class_name RuntimeSpellParent
extends CharacterBody2D

enum SpellStats {
	MOVESPEED,
	START_DURATION,
	ON_HIT_DAMAGE,
	CAST_COST,
	LIFETIME,
}

var can_pierce: bool = false

var pierce_count: int = 0

var caster: Player

@export var stats: Dictionary[SpellStats, Variant] = {
	SpellStats.MOVESPEED: 0.0,
	SpellStats.START_DURATION: 0.0,
	SpellStats.ON_HIT_DAMAGE: 0,
	SpellStats.CAST_COST: 0,
	SpellStats.LIFETIME: 0.0,
}

var player_direction: int = 0


func setup(_player_dir: int, _components: Array[SpellComponent], _caster: Player) -> void:
	player_direction = _player_dir
	caster = _caster
	components = _components
	move_spell(Vector2i.RIGHT * player_direction)


@export var components: Array[SpellComponent]
var _active_components: Array[SpellComponent] = []


func _ready() -> void:
	for component in components:
		var copy: SpellComponent = component.duplicate()
		_active_components.append(copy)
	await get_tree().create_timer(stats[SpellStats.START_DURATION]).timeout
	for component in _active_components:
		component.on_cast(self)
	pass # Replace with function body.


func move_spell(_move_vector: Vector2i):
	velocity = _move_vector * stats[SpellStats.MOVESPEED]


func _physics_process(delta: float) -> void:
	print(velocity)
	move_and_slide()


#region For your code

func on_spell_collision(_spell: RuntimeSpellParent):
	if (can_pierce):
		if (pierce_count > 0):
			pierce_count -= 1
		else:
			trigger_spell(_spell)
	else:
		trigger_spell(_spell)


func on_player_collision(_player: Player):
	print(_player.name)
	if (_player != caster):
		trigger_spell(_player)
	pass


func trigger_spell(_target: Node2D):
	for component in _active_components:
		component.on_hit(self, _target)

	queue_free()
	pass


## Adds [param amount] to [param stat], using the function that matches the type
## the stat has in [member stats]. Use a negative amount to subtract.
## Returns the new value, or null (with an error, stat unchanged) if it can't be changed.
## [codeblock]
## spell.change_stats(SpellParent.SpellStats.ON_HIT_DAMAGE, 5)
## spell.change_stats(SpellParent.SpellStats.LIFETIME, -0.5)
## [/codeblock]
func change_stats(stat: SpellStats, amount: Variant) -> Variant:
	var stat_type: int = typeof(stats.get(stat))
	var amount_type: int = typeof(amount)

	# A whole number can be added to a float stat, but a float added to an int
	# stat would silently lose its decimals, so that is an error.
	var amount_fits: bool = amount_type == stat_type \
			or (stat_type == TYPE_FLOAT and amount_type == TYPE_INT)
	if not amount_fits:
		push_error(
			"Can't add a %s to %s, which is a %s."
			% [type_string(amount_type), SpellStats.find_key(stat), type_string(stat_type)]
		)
		return null

	match stat_type:
		TYPE_INT:
			return change_int_stat(stat, amount)
		TYPE_FLOAT:
			return change_float_stat(stat, amount)
		_:
			push_error(
				"%s is a %s, which has no change function."
				% [SpellStats.find_key(stat), type_string(stat_type)]
			)
			return null


## Adds [param amount] to a whole-number [param stat], such as ON_HIT_DAMAGE or CAST_COST.
## Returns the new value, or 0 (with an error, stat unchanged) if the stat isn't an int.
func change_int_stat(stat: SpellStats, amount: int) -> int:
	if not _stat_has_type(stat, TYPE_INT):
		return 0
	var new_value: int = stats[stat] + amount
	stats[stat] = new_value
	return new_value


## Adds [param amount] to a decimal [param stat], such as MOVESPEED or LIFETIME.
## Returns the new value, or 0.0 (with an error, stat unchanged) if the stat isn't a float.
func change_float_stat(stat: SpellStats, amount: float) -> float:
	if not _stat_has_type(stat, TYPE_FLOAT):
		return 0.0
	var new_value: float = stats[stat] + amount
	stats[stat] = new_value
	return new_value

#endregion


#region Internal

## Returns true if [param stat] holds a value of [param expected_type]; otherwise logs an error.
func _stat_has_type(stat: SpellStats, expected_type: int) -> bool:
	var stat_type: int = typeof(stats.get(stat))
	if stat_type == expected_type:
		return true
	push_error(
		"%s is a %s, not a %s."
		% [SpellStats.find_key(stat), type_string(stat_type), type_string(expected_type)]
	)
	return false

#endregion
