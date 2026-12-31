class_name ComponentButton
extends Button
## A toggle button for one spell component in the spell building menu.
##
## To add a component to the menu, set [member component] on its button in
## spell_building_menu.tscn. The button's text and icon are set there too.
## A button without a component is disabled, because there is nothing to add yet.
## [codeblock]
## if component_button.button_pressed:
##     spell.components.append(component_button.component)
## [/codeblock]

#region For your code

## The component this button adds to the spell. Empty means it isn't made yet.
@export var component: SpellComponent
## What the component does, shown in the Effects panel while it's picked.
@export_multiline var effect_text: String

#endregion

#region Internal


func _ready() -> void:
	disabled = component == null

#endregion
