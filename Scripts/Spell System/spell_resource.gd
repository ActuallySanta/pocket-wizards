extends Resource
class_name SpellResource

@export var components: Array[SpellComponent]
@export var name: String
## The kind of spell this is. Its stats, lanes and behaviors are edited in here, and
## every spell with the same base shares them.
@export var base: SpellBase

var cost: int:
	get:
		var _cost: int = base.cost if (base != null) else 0
		for component in components:
			_cost += component.cost
		return _cost
