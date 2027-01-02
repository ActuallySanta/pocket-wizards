extends Node
## A scene for trying the fight display by hand. Nothing in the game uses it.
##
## Open Scenes/Checks/fight_display_tryout.tscn and press F6. Each slider and switch
## is connected to one method of [FightDisplay], and a label shows the last card tap.

#region For your code

## The display to try out.
@export var fight_display: FightDisplay
## The hand to show. An empty entry shows as an empty space.
@export var spells: Array[SpellResource]

#endregion

#region Internal

var _tap_count: int = 0

@onready var _tap_label: Label = %TapLabel


func _ready() -> void:
	fight_display.on_card_tapped.connect(_on_card_tapped)
	fight_display.show_hand(spells)
	for slider: HSlider in get_tree().get_nodes_in_group(&"tryout_sliders"):
		slider.value_changed.emit(slider.value)


func _on_card_tapped(hand_position: int, spell: SpellResource) -> void:
	_tap_count += 1
	_tap_label.text = "Tap %d: position %d, %s" % [_tap_count, hand_position, spell.name]


func _on_dim_first_card_toggled(is_dimmed: bool) -> void:
	fight_display.set_card_dimmed(0, is_dimmed)

#endregion
