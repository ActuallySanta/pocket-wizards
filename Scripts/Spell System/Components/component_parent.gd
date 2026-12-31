@abstract class_name SpellComponent
extends Resource

@export var name: String
@export var cost: int

@export var stat_mods: SpellStatBlock


func on_cast(_spell: RuntimeSpellParent) -> void:
	pass


func on_physics_tick(_spell: RuntimeSpellParent, _delta: float) -> void:
	pass


func on_hit(_spell: RuntimeSpellParent, _target: Node2D) -> void:
	pass


func on_expired(_spell: RuntimeSpellParent) -> void:
	pass
