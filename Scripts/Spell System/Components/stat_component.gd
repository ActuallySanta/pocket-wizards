class_name StatComponent
extends SpellComponent
## A spell component that only changes stats, with no behavior of its own.
##
## Don't write a new script for each stat change. Create a StatComponent resource
## (.tres), fill in [member SpellComponent.stat_mods] in the Inspector, and add it
## to a spell's components. [method RuntimeSpellParent.setup] adds the bonuses.
## [codeblock]
## var speedy := StatComponent.new()
## speedy.stat_mods = SpellStatBlock.new()
## speedy.stat_mods.move_speed = 3.0
## spell_resource.components.append(speedy)
## [/codeblock]
## For a component that also does something, extend [SpellComponent] instead.
