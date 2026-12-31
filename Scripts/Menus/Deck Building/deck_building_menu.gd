class_name DeckBuildingMenu
extends Control
## The screen where the player names a deck and picks its spells.
##
## Importing and exporting are up to your code: this menu asks through signals.
## [codeblock]
## deck_building_menu.add_spell(spell)
## deck_building_menu.import_requested.connect(import_spells)
## deck_building_menu.export_requested.connect(export_deck)
## deck_building_menu.show_status("Imported 5 spells")
## [/codeblock]

#region For your code

## The player pasted [param import_text] and pressed Import. Not connected yet.
## Call [method add_spell] for each spell found in the text.
signal import_requested(import_text: String)
## The player pressed Export Deck with [param deck] on screen. Not connected yet.
signal export_requested(deck: DeckResource)
## The player pressed Go Back. The deck on screen is kept until the game closes.
signal back_pressed

## The most a deck can cost. 0 means there is no limit. Change it before the menu
## opens to use a different limit for each game mode.
@export var max_deck_cost: int = 0


## Adds [param spell] to the spells the player can put in the deck.
func add_spell(spell: SpellResource) -> void:
	_spell_grid.add_spell(spell)


## Returns a new deck with the name and spells that are on screen.
func build_deck() -> DeckResource:
	var deck := DeckResource.new()
	deck.name = _name_edit.text.strip_edges()
	deck.spells = _spell_grid.get_picked_spells()
	return deck


## Shows [param message] above the buttons, for example the result of an import.
func show_status(message: String) -> void:
	_status_label.text = message

#endregion

#region Internal

@onready var _name_edit: LineEdit = %NameEdit
@onready var _cost_label: Label = %CostLabel
@onready var _spell_grid: SpellGrid = %SpellGrid
@onready var _status_label: Label = %StatusLabel
@onready var _export_button: Button = %ExportButton
@onready var _import_window: Control = %ImportWindow
@onready var _import_text_edit: TextEdit = %ImportTextEdit


func _ready() -> void:
	_refresh()


func _on_visibility_changed() -> void:
	if is_node_ready() and visible:
		show_status("")
		_refresh()


# Updates the cost, and lets the player export only a named deck within the limit.
func _refresh() -> void:
	var deck := build_deck()
	var is_over_limit := max_deck_cost > 0 and deck.cost > max_deck_cost
	_cost_label.text = "Cost %d" % deck.cost
	if max_deck_cost > 0:
		_cost_label.text += " / %d" % max_deck_cost
	_export_button.disabled = deck.name.is_empty() or deck.spells.is_empty() or is_over_limit


func _on_name_edit_text_changed(_new_text: String) -> void:
	_refresh()


func _on_open_import_button_pressed() -> void:
	_import_text_edit.clear()
	_import_window.show()


func _on_confirm_import_button_pressed() -> void:
	_import_window.hide()
	import_requested.emit(_import_text_edit.text)


func _on_export_button_pressed() -> void:
	export_requested.emit(build_deck())


func _on_back_button_pressed() -> void:
	back_pressed.emit()

#endregion
