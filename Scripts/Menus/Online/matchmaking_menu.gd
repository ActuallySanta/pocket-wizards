class_name MatchmakingMenu
extends Control
## The screen where the player hosts a match or joins one with a code.
##
## Same layout as Find a Match in Robot Autobattler, but with no network code:
## it asks for a connection through signals, and your network code answers.
## [codeblock]
## matchmaking_menu.host_requested.connect(tube_client.create_session)
## matchmaking_menu.join_requested.connect(tube_client.join_session)
## matchmaking_menu.show_join_code(tube_client.session_id)
## matchmaking_menu.show_status("Could not connect")
## [/codeblock]

#region For your code

## The player pressed Host Match. Answer with [method show_join_code].
signal host_requested
## The player entered [param join_code] and pressed Join.
signal join_requested(join_code: String)
## The player pressed Next. Placeholder: it moves on without a connection.
signal next_pressed
## The player pressed Back. Leave the session here once there is one.
signal back_pressed


## Shows [param join_code] for the player to share. Call it after hosting starts.
func show_join_code(join_code: String) -> void:
	_join_code_label.text = join_code


## Shows [param message] under the title, for example a connection error.
func show_status(message: String) -> void:
	_status_label.text = message

#endregion

#region Internal

@onready var _status_label: Label = %StatusLabel
@onready var _join_code_label: Label = %JoinCodeLabel
@onready var _join_code_edit: LineEdit = %JoinCodeEdit


func _on_host_button_pressed() -> void:
	host_requested.emit()


func _on_join_session_button_pressed() -> void:
	join_requested.emit(_join_code_edit.text.strip_edges())


func _on_next_button_pressed() -> void:
	next_pressed.emit()


func _on_back_button_pressed() -> void:
	back_pressed.emit()

#endregion
