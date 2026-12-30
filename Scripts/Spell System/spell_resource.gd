extends Resource
class_name SpellResource

@export var components: Array[SpellComponent]
@export var name: String
@export var base_spell_scene: PackedScene

var cost: int:
	get:
		var _cost: int = 0
		for component in components:
			_cost += component.cost
		return _cost
