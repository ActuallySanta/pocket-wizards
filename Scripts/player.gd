extends Node2D
class_name Player

@export var equipped_spells: Array[SpellResource]

var health: int = FightSettings.get_shared().wizard_health
var mana: int = FightSettings.get_shared().starting_mana
signal on_take_damage(_amount: int)
signal on_die
signal on_cast_spell(_spell: SpellResource)
signal on_mana_refill


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	on_die.connect(player_die)
	%"Mana Refill Timer".timeout.connect(refill_mana)


func _input(event: InputEvent) -> void:
	if (event.is_action_pressed("DEBUG_cast_spell")):
		cast_spell(equipped_spells.pick_random())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (%"Mana Refill Timer".is_stopped() && mana < FightSettings.get_shared().max_mana):
		%"Mana Refill Timer".wait_time = FightSettings.get_shared().seconds_per_mana
		%"Mana Refill Timer".start()
	pass


func cast_spell(_spell: SpellResource):
	if (mana < _spell.cost):
		return

	mana -= _spell.cost

	on_cast_spell.emit(_spell)

	print(name + " MANA: " + str(mana))

	var _instance: RuntimeSpellParent = _spell.base.scene.instantiate()
	if _instance is not RuntimeSpellParent:
		_instance.queue_free()
		push_error("Passed scene is not a spell!")
		return

	_instance.setup(sign(scale.x), _spell.base, _spell.components, self)

	add_child(_instance)
	_instance.position = %Spawnpoint.position

	pass


func player_die():
	print(name + " died!")


func refill_mana():
	mana += 1
	on_mana_refill.emit(null)


func take_damage(_amount: int):
	health -= _amount
	if (health <= 0):
		on_die.emit()
	else:
		on_take_damage.emit(_amount)
