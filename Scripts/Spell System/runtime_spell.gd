@abstract class_name RuntimeSpellParent
extends CharacterBody2D

var caster: Player

var base: SpellBase
var stats: SpellStatBlock

var player_direction: int = 0


func setup(
	_player_dir: int, _base: SpellBase, _components: Array[SpellComponent], _caster: Player
) -> void:
	player_direction = _player_dir
	caster = _caster
	base = _base
	components = _components
	stats = base.get_stats(components)


var components: Array[SpellComponent]
var _active_components: Array[SpellComponent] = []

# Instance IDs of the spells this one has already touched.
var _touched_spell_ids: Array[int] = []


func _ready() -> void:
	if (base == null):
		push_error("Call setup before adding a spell to the scene.")
		return

	for component: SpellComponent in base.behaviors + components:
		var copy: SpellComponent = component.duplicate()
		_active_components.append(copy)

	get_tree().create_timer(stats.start_duration).timeout.connect(start_spell)

	pass # Replace with function body.


func start_spell():
	move_spell(Vector2i.RIGHT * player_direction)
	for component in _active_components:
		component.on_cast(self)

	# A lifetime of 0 or less means the spell never expires.
	if stats.lifetime > 0.0:
		get_tree().create_timer(stats.lifetime).timeout.connect(expire_spell)


func move_spell(_move_vector: Vector2i):
	velocity = _move_vector * stats.move_speed


func _physics_process(delta: float) -> void:
	print(velocity)
	move_and_slide()


#region For your code

## The lanes the spell covers right now, counting its components. Read only. It
## follows [member stats], and compares with [method SpellLanes.share_lane].
var lanes: SpellLanes.Lane:
	get:
		return SpellLanes.get_lanes(base.starting_lanes, stats.lane_shift, stats.lane_reach)


## Ends the spell without a hit: runs every component's on_expired, then removes
## the spell. Runs by itself once [member SpellStatBlock.lifetime] seconds have
## passed since launch. Does nothing if the spell has already ended.
func expire_spell():
	if is_queued_for_deletion():
		return

	for component in _active_components:
		component.on_expired(self)
	queue_free()


## Makes this spell and [param other_spell] both react to touching each other, by
## running on_spell_collision on each. Call this when a hitbox detects a spell.
## A spell that is standing still notices a frame late, when the other may already
## be gone, so whichever spell notices first tells the other. Each pair of spells
## only reacts once. Spells from the same caster, or with no lane in common, ignore
## each other.
func touch_spell(other_spell: RuntimeSpellParent) -> void:
	if (
		is_queued_for_deletion() or other_spell.is_queued_for_deletion()
		or other_spell.caster == caster or _touched_spell_ids.has(other_spell.get_instance_id())
		or not SpellLanes.share_lane(lanes, other_spell.lanes)
	):
		return

	_touched_spell_ids.append(other_spell.get_instance_id())
	other_spell._touched_spell_ids.append(get_instance_id())

	on_spell_collision(other_spell)
	other_spell.on_spell_collision(self)


## Uses up one pierce, or else one health, because of touching [param _spell].
## With neither left, the spell triggers and is removed.
func on_spell_collision(_spell: RuntimeSpellParent):
	if (stats.pierce_count > 0):
		stats.pierce_count -= 1
	else:
		if (stats.spell_health > 0):
			stats.spell_health -= 1
		else:
			trigger_spell(_spell)


func on_player_collision(_player: Player):
	print(_player.name)
	if (_player != caster):
		trigger_spell(_player)
	pass


## Ends the spell because it hit [param _target]: runs every component's on_hit,
## then removes the spell. Does nothing if the spell has already ended.
func trigger_spell(_target: Node2D):
	if is_queued_for_deletion():
		return

	for component in _active_components:
		component.on_hit(self, _target)

	if (_target is Player):
		_target.take_damage(stats.on_hit_damage)

	queue_free()
	pass


## Spawns a fresh copy of this spell at its current position and returns it.
## The copy gets [param copy_components], and the same caster and direction.
## It enters the scene at the end of the frame, so this is safe to call from
## any component method.
func spawn_copy(copy_components: Array[SpellComponent]) -> RuntimeSpellParent:
	var copy: RuntimeSpellParent = base.scene.instantiate()
	copy.setup(player_direction, base, copy_components, caster)
	copy.position = position
	# Hits arrive during physics callbacks, where adding a body directly fails.
	get_parent().add_child.call_deferred(copy)
	return copy

#endregion
