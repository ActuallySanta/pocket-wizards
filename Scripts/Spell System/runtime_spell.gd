@abstract class_name RuntimeSpellParent
extends CharacterBody2D

var can_pierce: bool = false

var pierce_count: int = 0

var caster: Player

@export var stats: SpellStatBlock

var player_direction: int = 0


func setup(_player_dir: int, _components: Array[SpellComponent], _caster: Player) -> void:
	player_direction = _player_dir
	caster = _caster
	components = _components

	# Resources are shared between instances, so copy before adding the bonuses.
	stats = stats.duplicate()
	for component in components:
		if component.stat_mods:
			stats.add(component.stat_mods)


@export var components: Array[SpellComponent]
var _active_components: Array[SpellComponent] = []


func _ready() -> void:
	for component in components:
		var copy: SpellComponent = component.duplicate()
		_active_components.append(copy)

	await get_tree().create_timer(stats.start_duration).timeout
	move_spell(Vector2i.RIGHT * player_direction)
	for component in _active_components:
		component.on_cast(self)
	pass # Replace with function body.


func move_spell(_move_vector: Vector2i):
	velocity = _move_vector * stats.move_speed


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

#endregion
