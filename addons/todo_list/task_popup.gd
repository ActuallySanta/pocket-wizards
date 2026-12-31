@tool
class_name TaskPopup
extends ConfirmationDialog
## The popup for adding or editing a task: a title and an optional tag.
##
## It only collects what was typed; whoever opens it saves the result, then calls
## [method start_next] to keep adding. Restyle it in task_popup.tscn.
## [codeblock]
## popup.submitted.connect(func(task_id, title, tag, parent_id):
##     store.add_task(title, tag, parent_id)
##     popup.start_next(title))
## popup.open_to_add()
## [/codeblock]

#region For your code

## Emitted when Enter or the Add/Save button is pressed. [param task_id] is the
## task being edited, or "" for a new one. [param parent_id] is the task a new
## one goes under, or "" for the top level.
signal submitted(task_id: String, title: String, tag: String, parent_id: String)

## The popup's size, before the editor's display scale is applied.
@export var popup_size: Vector2i = Vector2i(440, 150)


## Opens the popup to add tasks. It stays open after each one, until Escape or
## Close. [param parent] is the task they become subtasks of (null for top level).
func open_to_add(parent: TodoTask = null) -> void:
	_edited_task_id = ""
	_parent_id = parent.id if parent else ""
	title = 'Add subtasks to "%s"' % parent.title if parent else "Add tasks"
	ok_button_text = "Add"
	cancel_button_text = "Close"
	dialog_hide_on_ok = false
	_hint_label.text = "Press Enter to add, Escape to close."
	_open("", "")


## Opens the popup to edit an existing task. It closes after saving.
func open_to_edit(task: TodoTask) -> void:
	_edited_task_id = task.id
	_parent_id = ""
	title = "Edit task"
	ok_button_text = "Save"
	cancel_button_text = "Cancel"
	dialog_hide_on_ok = true
	_hint_label.text = "Press Enter to save, Escape to cancel."
	_open(task.title, task.tag)


## Clears the title for another task and says that the last one was added. The
## tag stays, so several tasks can share it; the x in its box clears it.
func start_next(added_title: String) -> void:
	_hint_label.text = "Added: " + added_title
	_fill_fields("", _tag_edit.text)

#endregion

#region Internal

var _edited_task_id := ""
var _parent_id := ""

@onready var _title_edit: LineEdit = %TitleEdit
@onready var _tag_edit: LineEdit = %TagEdit
@onready var _hint_label: Label = %HintLabel


func _ready() -> void:
	register_text_enter(_title_edit)
	register_text_enter(_tag_edit)


func _open(task_title: String, tag: String) -> void:
	popup_centered(Vector2i(popup_size * EditorInterface.get_editor_scale()))
	_fill_fields(task_title, tag)


func _fill_fields(task_title: String, tag: String) -> void:
	_title_edit.text = task_title
	_tag_edit.text = tag
	_update_ok_button()
	_title_edit.edit()
	_title_edit.select_all()


func _update_ok_button() -> void:
	get_ok_button().disabled = _title_edit.text.strip_edges().is_empty()


func _on_confirmed() -> void:
	submitted.emit(_edited_task_id, _title_edit.text, _tag_edit.text, _parent_id)


func _on_title_edit_text_changed(_new_text: String) -> void:
	_update_ok_button()

#endregion
