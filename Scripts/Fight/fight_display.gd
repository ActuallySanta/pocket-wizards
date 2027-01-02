class_name FightDisplay
extends Control
## Shows the local player's hand, mana and health, the opponent's health and mana,
## and the fight clock. Reports card taps.
##
## The left wizard is always the local player, the one holding this phone. The right
## wizard is always the opponent.
##
## It only shows what it's told. It never reads a wizard's health or mana, runs a
## timer, spends mana or decides whether a spell can be cast.
## Add Scenes/Fight/fight_display.tscn under a CanvasLayer, and call its methods once
## it's in the scene. Until then it shows the sample values authored in that scene.
## [codeblock]
## fight_display.on_card_tapped.connect(_on_card_tapped)
## fight_display.show_hand(spells_in_hand)
## fight_display.show_mana(curr_mana)
## fight_display.show_health(curr_health)
## fight_display.show_opponent_health(opponent_health)
## fight_display.show_opponent_mana(opponent_mana)
## fight_display.show_time_left(seconds_left)
##
## func _on_card_tapped(hand_position: int, spell: SpellResource) -> void:
##     print("Tapped card ", hand_position, ": ", spell.name)
## [/codeblock]

#region For your code

## The local player tapped a card. [param hand_position] is its place in the array last
## given to [method show_hand], starting at 0, which tells copies of a spell apart.
## [param spell] is the spell on it. Dimmed cards are reported too. The tap changes
## nothing on screen.
signal on_card_tapped(hand_position: int, spell: SpellResource)

## The scene used for each card in the hand. Its root must be a [SpellCard].
@export var card_scene: PackedScene
## The color a dimmed card is multiplied by. White leaves it unchanged.
@export var dimmed_card_color: Color
## The left wizard. The local player's health stays on this node on screen, even if it
## or the camera moves. Only its position is read. If this is empty, the health stays
## where it is placed in the display's scene.
@export var local_wizard: Node2D
## The right wizard. The opponent's health and mana stay on this node, in the same way
## as [member local_wizard].
@export var opponent_wizard: Node2D


## Shows [param spells] as the local player's hand, one card each, from left to right.
## Call it again whenever the hand changes. It replaces every card and removes all
## dimming. A null entry shows as an empty space that can't be tapped.
func show_hand(spells: Array[SpellResource]) -> void:
	for old_card: SpellCard in _cards.get_children():
		_cards.remove_child(old_card)
		old_card.queue_free()

	for hand_position in spells.size():
		var spell: SpellResource = spells[hand_position]
		var card: SpellCard = card_scene.instantiate()
		_cards.add_child(card)
		if (spell == null):
			# An invisible card keeps the other cards in their places.
			card.disabled = true
			card.modulate = Color.TRANSPARENT
			continue
		card.show_spell(spell)
		card.pressed.connect(on_card_tapped.emit.bind(hand_position, spell))


## Dims the card at [param hand_position] if [param is_dimmed] is true, or returns it
## to normal if false. Use it for a spell the wizard can't afford. This changes only
## the card's look: a dimmed card still emits [signal on_card_tapped]. A position
## with no card logs an error and changes nothing.
func set_card_dimmed(hand_position: int, is_dimmed: bool) -> void:
	var is_in_hand: bool = hand_position >= 0 and hand_position < _cards.get_child_count()
	if (not is_in_hand or _cards.get_child(hand_position).spell == null):
		push_error("There is no card at hand position %d to dim." % hand_position)
		return
	_cards.get_child(hand_position).modulate = dimmed_card_color if is_dimmed else Color.WHITE


## Fills the local player's mana bar to [param curr_mana] and shows it as a number. A
## full bar is [member FightSettings.max_mana]. Doesn't dim any cards.
func show_mana(curr_mana: int) -> void:
	_show_on_bar(_mana_bar, curr_mana, FightSettings.get_shared().max_mana)


## Shows [param curr_health] on the left wizard, as a bar and a number. A full bar is
## [member FightSettings.wizard_health]. Below 0 shows 0. Reaching 0 doesn't end the
## fight or change anything else.
func show_health(curr_health: int) -> void:
	_show_on_bar(_health_bar, curr_health, FightSettings.get_shared().wizard_health)


## Shows [param curr_health] on the right wizard, in the same way as
## [method show_health].
func show_opponent_health(curr_health: int) -> void:
	_show_on_bar(_opponent_health_bar, curr_health, FightSettings.get_shared().wizard_health)


## Shows [param curr_mana] on the right wizard, as a bar and a number. A full bar is
## [member FightSettings.max_mana].
func show_opponent_mana(curr_mana: int) -> void:
	_show_on_bar(_opponent_mana_bar, curr_mana, FightSettings.get_shared().max_mana)


## Shows [param seconds_left] on the clock as minutes and seconds, such as 2:05.
## Part of a second rounds up, so 0:00 appears only when no time is left. Below 0
## shows 0:00. The clock doesn't count by itself, and this is safe to call every frame.
func show_time_left(seconds_left: float) -> void:
	var whole_seconds: int = maxi(ceili(seconds_left), 0)
	@warning_ignore("integer_division")
	_clock_label.text = "%d:%02d" % [whole_seconds / 60, whole_seconds % 60]


## Shows that mana refills faster if [param is_sped_up] is true, or removes that sign
## if false. Changes only the look, not how fast mana refills. Pass false when a new
## fight starts.
func show_speed_up(is_sped_up: bool) -> void:
	_speed_up_sign.visible = is_sped_up

#endregion

#region Internal

@onready var _cards: HBoxContainer = %Cards
@onready var _mana_bar: ProgressBar = %ManaBar
@onready var _health_bar: ProgressBar = %HealthBar
@onready var _opponent_health_bar: ProgressBar = %OpponentHealthBar
@onready var _opponent_mana_bar: ProgressBar = %OpponentManaBar
@onready var _clock_label: Label = %ClockLabel
@onready var _speed_up_sign: Control = %SpeedUpSign
@onready var _local_status: Control = %LocalStatus
@onready var _opponent_status: Control = %OpponentStatus


func _process(_delta: float) -> void:
	_move_to_wizard(_local_status, local_wizard)
	_move_to_wizard(_opponent_status, opponent_wizard)


# Wizards are drawn through the camera and the display isn't, so the position is
# converted from one to the other.
func _move_to_wizard(status: Control, wizard: Node2D) -> void:
	if (not is_instance_valid(wizard)):
		return
	var screen_position: Vector2 = wizard.get_global_transform_with_canvas().origin
	status.global_position = get_canvas_transform().affine_inverse() * screen_position


func _show_on_bar(bar: ProgressBar, curr_value: int, full_value: int) -> void:
	bar.max_value = full_value
	bar.value = curr_value
	var value_label: Label = bar.get_node(^"ValueLabel")
	value_label.text = str(maxi(curr_value, 0))

#endregion
