class_name DeckResource
extends Resource
## A named list of spells that a player takes into a match.
##
## [codeblock]
## var deck := DeckResource.new()
## deck.name = "Fire deck"
## deck.spells.append(spell)
## print(deck.cost)
## [/codeblock]

#region For your code

## The name the player gave the deck.
@export var name: String
## The spells in the deck.
@export var spells: Array[SpellResource]

## The cost of every spell in the deck added together. Read only.
var cost: int:
	get:
		var total_cost: int = 0
		for spell in spells:
			total_cost += spell.cost
		return total_cost

#endregion
