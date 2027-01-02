class_name FightSettings
extends Resource
## Every number that sets the rules of a fight, edited in one Inspector panel.
##
## The values are saved in Resources/fight_settings.tres. This script holds none.
## They are the same for every fight, so copy what changes during a fight, such as
## a wizard's health, into your own variable.
## [codeblock]
## var fight_settings := FightSettings.get_shared()
## var curr_mana: int = fight_settings.starting_mana
## var can_save: bool = fight_settings.is_spell_cost_allowed(spell)
## var smallest_deck: int = fight_settings.get_min_deck_entries(game_mode)
## [/codeblock]

#region For your code

@export_group("Wizards")
## The health each wizard starts a fight with.
@export var wizard_health: int

@export_group("Mana")
## The mana each wizard starts a fight with.
@export var starting_mana: int
## The most mana a wizard can hold. Refilling stops here.
@export var max_mana: int
## Seconds it takes to refill 1 mana before the speed-up.
@export var seconds_per_mana: float

@export_group("Spells")
## The lowest cost a spell may have. A spell that costs exactly this much is allowed.
@export var min_spell_cost: int
## The highest cost a spell may have. A spell that costs exactly this much is allowed.
@export var max_spell_cost: int

@export_group("Hand")
## How many cards a wizard holds at once.
@export var hand_size: int

@export_group("Fight clock")
## Seconds from the start of the fight until mana refills faster.
@export var speed_up_seconds: float
## How many times faster mana refills after the speed-up. 2 means twice as fast.
@export var speed_up_multiplier: float
## Seconds from the start of the fight until the healthier wizard wins.
@export var decision_seconds: float

@export_group("Decks")
## The game modes a host can pick from, in the order players see them.
@export var game_modes: Array[GameMode]
## A deck needs one entry for each this much mana of its game mode's highest deck
## cost. Raising it allows smaller decks in every game mode.
@export var mana_per_deck_entry: int

@export_group("Practice opponent")
## Seconds between the practice opponent's casts. The speed-up doesn't change it.
@export var practice_opponent_seconds_per_cast: float


## Returns the one set of fight settings that the whole game uses. Every call
## returns the same resource, so changing a value on it changes it everywhere.
static func get_shared() -> FightSettings:
	if (_shared == null):
		_shared = load(SETTINGS_UID)
	return _shared


## Returns true if the cost of [param spell], its base and components together, is
## from [member min_spell_cost] to [member max_spell_cost]. Returns false if the
## spell is too cheap or too expensive. Changes nothing, and doesn't stop the spell
## from being saved or cast.
func is_spell_cost_allowed(spell: SpellResource) -> bool:
	return spell.cost >= min_spell_cost and spell.cost <= max_spell_cost


## Returns the fewest entries a deck may have in [param game_mode], counting each
## copy of a spell. It is the mode's highest deck cost divided by
## [member mana_per_deck_entry], rounded up. Changes nothing.
func get_min_deck_entries(game_mode: GameMode) -> int:
	return ceili(float(game_mode.max_deck_cost) / mana_per_deck_entry)

#endregion

#region Internal

# Resources/fight_settings.tres, where the values are saved.
const SETTINGS_UID: String = "uid://du5k8uklfi6oj"

# Kept here so the resource stays loaded, and changes to it last between calls.
static var _shared: FightSettings

#endregion
