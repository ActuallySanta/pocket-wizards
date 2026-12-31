extends SpellComponent
class_name RepeatingComponent


func on_hit(spell: RuntimeSpellParent, _target: Node2D) -> void:
	_repeat_spell(spell)


func on_expired(_spell: RuntimeSpellParent) -> void:
	_repeat_spell(_spell)


func _repeat_spell(spell: RuntimeSpellParent) -> void:
	var copy_components: Array[SpellComponent] = []
	for component in spell.components:
		if component is not RepeatingComponent:
			copy_components.append(component)

	spell.spawn_copy(copy_components)
