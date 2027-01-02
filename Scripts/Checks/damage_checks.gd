class_name DamageChecks
extends RuleCheckGroup
## Checks what a spell damages, and which spells react to each other. It runs as
## part of Scenes/Checks/rule_checks.tscn.
##
## Pierce and spell health aren't checked yet, because the rule for spells damaging
## each other is about to change.

#region For your code

## The wizard scene the checks use. Its root must be a [Player].
@export var wizard_scene: PackedScene
## The spell scene the checks use. Its root must be a [RuntimeSpellParent].
@export var spell_scene: PackedScene

#endregion

#region Internal

# High enough that no wizard dies during a check.
const WIZARD_HEALTH: int = 100
const BASE_DAMAGE: int = 3
const COMPONENT_DAMAGE: int = 4


func run_checks() -> void:
	_check_wizard_damage()
	_check_touching()


func _check_wizard_damage() -> void:
	var caster: Player = _add_wizard()
	var target: Player = _add_wizard()
	var component := StatComponent.new()
	component.stat_mods = SpellStatBlock.new()
	component.stat_mods.on_hit_damage = COMPONENT_DAMAGE
	var spell: RuntimeSpellParent = _add_spell(caster, SpellLanes.Lane.MIDDLE, [component])

	spell.on_player_collision(caster)
	check_equal(caster.health, WIZARD_HEALTH, "a spell doesn't damage its caster")
	check(not spell.is_queued_for_deletion(), "a spell passes through its caster")

	spell.on_player_collision(target)
	check_equal(target.health, WIZARD_HEALTH - BASE_DAMAGE - COMPONENT_DAMAGE,
			"a wizard loses the damage of the base and its components")
	check(spell.is_queued_for_deletion(), "a spell ends when it hits a wizard")

	spell.on_player_collision(target)
	check_equal(target.health, WIZARD_HEALTH - BASE_DAMAGE - COMPONENT_DAMAGE,
			"a spell only damages a wizard once")


func _check_touching() -> void:
	var first_wizard: Player = _add_wizard()
	var second_wizard: Player = _add_wizard()
	var middle_spell: RuntimeSpellParent = _add_spell(first_wizard, SpellLanes.Lane.MIDDLE)
	var friendly_spell: RuntimeSpellParent = _add_spell(first_wizard, SpellLanes.Lane.MIDDLE)
	var high_spell: RuntimeSpellParent = _add_spell(second_wizard, SpellLanes.Lane.HIGH)
	var enemy_spell: RuntimeSpellParent = _add_spell(second_wizard, SpellLanes.Lane.MIDDLE)

	middle_spell.touch_spell(friendly_spell)
	check(not middle_spell.is_queued_for_deletion() and not friendly_spell.is_queued_for_deletion(),
			"spells from the same caster ignore each other")

	middle_spell.touch_spell(high_spell)
	check(not middle_spell.is_queued_for_deletion() and not high_spell.is_queued_for_deletion(),
			"spells with no lane in common ignore each other")

	# These two are equal and have no health, so neither should survive.
	middle_spell.touch_spell(enemy_spell)
	check(middle_spell.is_queued_for_deletion() and enemy_spell.is_queued_for_deletion(),
			"equal enemy spells in the same lane destroy each other")


func _add_wizard() -> Player:
	var wizard: Player = wizard_scene.instantiate()
	wizard.health = WIZARD_HEALTH
	# A wizard draws its hand as soon as it's added. These checks never cast from it, so
	# the deck can stay empty.
	wizard.spell_deck = SpellDeck.new()
	add_child(wizard)
	return wizard


func _add_spell(
	caster: Player, starting_lanes: SpellLanes.Lane, components: Array[SpellComponent] = []
) -> RuntimeSpellParent:
	var base := SpellBase.new()
	base.scene = spell_scene
	base.stats = SpellStatBlock.new()
	base.stats.on_hit_damage = BASE_DAMAGE
	base.starting_lanes = starting_lanes

	var spell: RuntimeSpellParent = spell_scene.instantiate()
	spell.setup(1, base, components, caster)
	add_child(spell)
	return spell

#endregion
