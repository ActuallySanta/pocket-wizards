class_name PickSpellsMenu
extends Control
## The screen where the player picks spells after finding an opponent.
##
## Pressing Ready doesn't start the fight. Your code starts it once both players
## are ready.
## [codeblock]
## pick_spells_menu.add_spell(spell)
## pick_spells_menu.spells_confirmed.connect(send_spells_to_opponent)
## pick_spells_menu.show_opponent_ready()
## [/codeblock]
## The most spells a player can pick is Max Picks on the SpellGrid node.

#region For your code

## The player pressed Ready with [param picked_spells]. Not connected yet.
signal spells_confirmed(picked_spells: Array[SpellResource])
## The player pressed Leave Match.
signal back_pressed


## Adds [param spell] to the spells the player can pick from.
func add_spell(spell: SpellResource) -> void:
	_spell_grid.add_spell(spell)


## Tells the player that the opponent is ready. Cleared when the screen opens again.
func show_opponent_ready() -> void:
	_opponent_ready_label.show()

#endregion

#region Internal

@onready var _spell_grid: SpellGrid = %SpellGrid
@onready var _ready_button: Button = %ReadyButton
@onready var _opponent_ready_label: Label = %OpponentReadyLabel
@onready var _waiting_label: Label = %WaitingLabel


# Each time the screen opens, the last match's picks and notices are cleared.
func _on_visibility_changed() -> void:
	if not is_node_ready() or not visible:
		return

	_opponent_ready_label.hide()
	_waiting_label.hide()
	_spell_grid.clear_picks()


func _on_picks_changed() -> void:
	_waiting_label.hide()
	_ready_button.disabled = _spell_grid.get_picked_spells().is_empty()


func _on_ready_button_pressed() -> void:
	_ready_button.disabled = true
	_waiting_label.visible = not _opponent_ready_label.visible
	spells_confirmed.emit(_spell_grid.get_picked_spells())


func _on_back_button_pressed() -> void:
	back_pressed.emit()

#endregion
