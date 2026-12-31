class_name MainMenu
extends Control
## The first screen. Its buttons lead to the other menus.
##
## [codeblock]
## main_menu.play_online_pressed.connect(open_matchmaking)
## [/codeblock]
## menus.tscn connects these signals to the menus they open.

#region For your code

## The player pressed Play Online.
signal play_online_pressed
## The player pressed Create Spell.
signal create_spell_pressed
## The player pressed Build Deck.
signal build_deck_pressed

#endregion

#region Internal: button handlers connected in the scene


func _on_play_online_button_pressed() -> void:
	play_online_pressed.emit()


func _on_create_spell_button_pressed() -> void:
	create_spell_pressed.emit()


func _on_build_deck_button_pressed() -> void:
	build_deck_pressed.emit()

#endregion
