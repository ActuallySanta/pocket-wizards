extends Resource
class_name SpellDeck

@export var deck_name: String
@export var cards: Array[SpellResource]
var total_cost: int:
	get:
		var _cost: int = 0
		for card in cards:
			_cost += card.cost
		return _cost

var active_cards: Array[SpellResource]


func load_cards():
	active_cards = cards.duplicate()
	active_cards.shuffle()


func draw_card() -> SpellResource:
	return active_cards.pop_front()


func return_card_to_deck(_spell: SpellResource) -> bool:
	if (!cards.has(_spell)):
		return false

	active_cards.append(_spell)
	return true
