class_name SpellCard
extends Button
## A card for one spell. The player taps it to pick or unpick the spell.
##
## [codeblock]
## var card: SpellCard = spell_card_scene.instantiate()
## add_child(card)
## card.show_spell(spell)
## print(card.button_pressed)     # whether the spell is picked
## [/codeblock]

#region For your code

## The spell on the card. Change it with [method show_spell].
var spell: SpellResource


## Puts [param new_spell] on the card: its name, cost and sprite.
## Call it once the card is in the scene.
func show_spell(new_spell: SpellResource) -> void:
	spell = new_spell
	_name_label.text = spell.name
	_cost_label.text = str(spell.cost)
	_sprite.texture = SpellPreview.get_sprite(spell.base_spell_scene)

#endregion

#region Internal

@onready var _name_label: Label = %NameLabel
@onready var _cost_label: Label = %CostLabel
@onready var _sprite: TextureRect = %Sprite

#endregion
