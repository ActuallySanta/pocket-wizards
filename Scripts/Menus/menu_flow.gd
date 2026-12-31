class_name MenuFlow
extends CanvasLayer
## Shows one menu at a time. The menus are the children of this layer.
##
## [codeblock]
## menu_flow.show_menu(^"DeckBuildingMenu")     # open any menu by its node name
## [/codeblock]
## Which button leads where is set by the signal connections in menus.tscn.

#region For your code

## Shows the menu at [param menu_path] (relative to this node) and hides the rest.
func show_menu(menu_path: NodePath) -> void:
	var menu_to_show: Control = get_node(menu_path)
	for menu: Control in get_children():
		menu.visible = menu == menu_to_show


## Returns whether the menu at [param menu_path] (relative to this node) is on screen.
func is_menu_open(menu_path: NodePath) -> bool:
	return (get_node(menu_path) as Control).visible

#endregion
