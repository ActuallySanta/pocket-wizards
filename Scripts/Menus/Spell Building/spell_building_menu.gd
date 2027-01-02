class_name SpellBuildingMenu
extends Control
## The screen where the player names a spell and picks its components.
##
## The stats, effects and sprite update as the player picks. The component buttons
## are authored in the scene: see [ComponentButton] to add one. A spell whose cost
## isn't allowed shows a warning and can't be saved.
## [codeblock]
## spell_building_menu.spell_saved.connect(write_spell_to_disk)
## var spell := spell_building_menu.build_spell()     # what's on screen right now
## [/codeblock]

#region For your code

## The player pressed Save Spell. [param spell] is a new resource. Nothing writes it
## to disk yet, so it's gone once the game closes.
signal spell_saved(spell: SpellResource)
## The player pressed Go Back. The spell on screen is kept until the game closes.
signal back_pressed

## The kind of spell being built, such as the ball.
@export var base: SpellBase


## Returns a new spell with the name and components that are on screen.
func build_spell() -> SpellResource:
	var spell := SpellResource.new()
	spell.name = _name_edit.text.strip_edges()
	spell.base = base
	for button in _get_picked_buttons():
		spell.components.append(button.component)
	return spell


## Empties the name, unpicks every component and updates the panels.
func clear_spell() -> void:
	_name_edit.clear()
	for button in _get_picked_buttons():
		button.set_pressed_no_signal(false)
	_refresh()

#endregion

#region Internal

# Shown in the Effects panel while no picked component has an effect text.
const NO_EFFECTS_TEXT: String = "No effects yet"

@onready var _name_edit: LineEdit = %NameEdit
@onready var _spell_sprite: TextureRect = %SpellSprite
@onready var _component_buttons: GridContainer = %ComponentButtons
@onready var _effects_label: Label = %EffectsLabel
@onready var _save_button: Button = %SaveButton
@onready var _saved_label: Label = %SavedLabel
@onready var _cost_warning_label: Label = %CostWarningLabel

@onready var _cost_value: Label = %CostValue
@onready var _damage_value: Label = %DamageValue
@onready var _speed_value: Label = %SpeedValue
@onready var _start_delay_value: Label = %StartDelayValue
@onready var _lifetime_value: Label = %LifetimeValue
@onready var _pierce_value: Label = %PierceValue
@onready var _health_value: Label = %HealthValue


func _ready() -> void:
	for button: ComponentButton in _component_buttons.get_children():
		button.toggled.connect(_on_component_toggled)
	DragScroll.fix_tree(self)
	_spell_sprite.texture = SpellPreview.get_sprite(base.scene)
	# The label's text in the scene has a %d for each limit.
	var fight_settings := FightSettings.get_shared()
	_cost_warning_label.text %= [fight_settings.min_spell_cost, fight_settings.max_spell_cost]
	_refresh()


func _get_picked_buttons() -> Array[ComponentButton]:
	var picked_buttons: Array[ComponentButton] = []
	for button: ComponentButton in _component_buttons.get_children():
		if button.button_pressed:
			picked_buttons.append(button)
	return picked_buttons


# Updates everything that depends on the name or the picked components.
func _refresh() -> void:
	var spell := build_spell()
	var stats := SpellPreview.get_stats(spell)
	_cost_value.text = str(spell.cost)
	_damage_value.text = str(stats.on_hit_damage)
	_speed_value.text = "%.1f" % stats.move_speed
	_start_delay_value.text = "%.1f s" % stats.start_duration
	_lifetime_value.text = "%.1f s" % stats.lifetime if stats.lifetime > 0.0 else "Forever"
	_pierce_value.text = str(stats.pierce_count)
	_health_value.text = str(stats.spell_health)

	var effect_lines := PackedStringArray()
	for button in _get_picked_buttons():
		if button.effect_text:
			effect_lines.append("%s: %s" % [button.component.name, button.effect_text])
	_effects_label.text = "\n".join(effect_lines) if effect_lines else NO_EFFECTS_TEXT

	var is_cost_allowed: bool = FightSettings.get_shared().is_spell_cost_allowed(spell)
	_cost_warning_label.visible = not is_cost_allowed
	_save_button.disabled = spell.name.is_empty() or not is_cost_allowed


func _on_component_toggled(_is_picked: bool) -> void:
	_saved_label.hide()
	_refresh()


func _on_name_edit_text_changed(_new_text: String) -> void:
	_saved_label.hide()
	_refresh()


func _on_save_button_pressed() -> void:
	var spell := build_spell()
	clear_spell()
	_saved_label.show()
	spell_saved.emit(spell)


func _on_back_button_pressed() -> void:
	_saved_label.hide()
	back_pressed.emit()

#endregion
