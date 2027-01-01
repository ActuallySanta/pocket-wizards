class_name GameMode
extends Resource
## One preset for how big a deck may be in a fight.
##
## The game modes are listed in Game Modes on the fight settings, and edited there.
## [codeblock]
## for game_mode in FightSettings.get_shared().game_modes:
##     print(game_mode.name, " allows decks up to ", game_mode.max_deck_cost)
## [/codeblock]
## The fewest entries a deck may have comes from
## [method FightSettings.get_min_deck_entries].

#region For your code

## The name players see when they choose a game mode.
@export var name: String
## The highest deck cost allowed. A deck that costs exactly this much is allowed.
@export var max_deck_cost: int

#endregion
