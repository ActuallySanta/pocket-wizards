class_name SpellGrid
extends ScrollContainer
## A scrolling grid of spell cards that the player picks from.
##
## The cards are created while the game runs, because they show the spells the
## player made. Their look is authored in spell_card.tscn.
## [codeblock]
## spell_grid.add_spell(spell)
## spell_grid.picks_changed.connect(update_cost)
## var picked := spell_grid.get_picked_spells()
## [/codeblock]

#region For your code

## The player picked or unpicked a spell, or [method clear_picks] ran.
signal picks_changed

## The most spells the player can pick. 0 means there is no limit.
@export var max_picks: int = 0
## The scene used for each card. Its root must be a [SpellCard].
@export var spell_card_scene: PackedScene


## Adds a card for [param spell] to the end of the grid, unpicked.
func add_spell(spell: SpellResource) -> void:
	var card: SpellCard = spell_card_scene.instantiate()
	_cards.add_child(card)
	card.show_spell(spell)
	card.toggled.connect(_on_card_toggled)
	DragScroll.fix_tree(self)
	_empty_label.hide()
	_update_pick_limit()


## Returns the picked spells, in the order their cards appear.
func get_picked_spells() -> Array[SpellResource]:
	var picked_spells: Array[SpellResource] = []
	for card: SpellCard in _cards.get_children():
		if card.button_pressed:
			picked_spells.append(card.spell)
	return picked_spells


## Unpicks every spell and emits [signal picks_changed].
func clear_picks() -> void:
	for card: SpellCard in _cards.get_children():
		card.set_pressed_no_signal(false)
	_on_card_toggled(false)

#endregion

#region Internal

@onready var _cards: GridContainer = %Cards
@onready var _empty_label: Label = %EmptyLabel


func _on_card_toggled(_is_picked: bool) -> void:
	_update_pick_limit()
	picks_changed.emit()


# Once the limit is reached, only the picked cards can still be tapped.
func _update_pick_limit() -> void:
	var is_full := max_picks > 0 and get_picked_spells().size() >= max_picks
	for card: SpellCard in _cards.get_children():
		card.disabled = is_full and not card.button_pressed

#endregion
