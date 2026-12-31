@tool
class_name TaskPopup
extends ConfirmationDialog
## The popup for adding or editing a task.
##
## It only collects what was typed; whoever opens it saves the result. Restyle it
## in task_popup.tscn.
## [codeblock]
## popup.submitted.connect(func(task_id, title, notes, parent_id): print(title))
## popup.open_to_add(store)
## [/codeblock]

#region For your code

## Emitted when the task is confirmed. [param task_id] is the task being edited,
## or "" for a new one. [param parent_id] is "" for the top level.
signal submitted(task_id: String, title: String, notes: String, parent_id: String)

## The popup's size, before the editor's display scale is applied.
@export var popup_size: Vector2i = Vector2i(460, 300)


## Opens the popup to add a task. [param parent_id] fills in "Subtask of".
func open_to_add(store: TodoStore, parent_id: String = "") -> void:
	_open(store, null, parent_id)


## Opens the popup to edit an existing task.
func open_to_edit(store: TodoStore, task: TodoTask) -> void:
	_open(store, task, store.get_parent_id(task.id))

#endregion

#region Internal

const _TOP_LEVEL_TEXT := "Nothing (top level)"

var _store: TodoStore
var _edited_task_id := ""

@onready var _title_edit: LineEdit = %TitleEdit
@onready var _notes_edit: TextEdit = %NotesEdit
@onready var _parent_option: OptionButton = %ParentOption
@onready var _hint_label: Label = %HintLabel


func _ready() -> void:
	register_text_enter(_title_edit)


func _open(store: TodoStore, edited_task: TodoTask, parent_id: String) -> void:
	_store = store
	_edited_task_id = edited_task.id if edited_task else ""
	title = "Edit task" if edited_task else "Add task"
	ok_button_text = "Save" if edited_task else "Add"
	_hint_label.visible = edited_task == null
	_title_edit.text = edited_task.title if edited_task else ""
	_notes_edit.text = edited_task.notes if edited_task else ""
	_fill_parent_options(parent_id)
	_update_ok_button()
	popup_centered(Vector2i(popup_size * EditorInterface.get_editor_scale()))
	_title_edit.grab_focus()
	_title_edit.select_all()


func _fill_parent_options(selected_parent_id: String) -> void:
	_parent_option.clear()
	_parent_option.add_item(_TOP_LEVEL_TEXT)
	_parent_option.set_item_metadata(0, "")
	_parent_option.select(0)
	_add_parent_options(_store.tasks, 0, selected_parent_id)


# Lists the open tasks, plus the current parent even if it's done. A task being
# edited is left out along with its subtasks, since it can't go inside itself.
func _add_parent_options(tasks: Array[TodoTask], depth: int, selected_parent_id: String) -> void:
	for task in tasks:
		if task.id == _edited_task_id:
			continue
		if not task.done or task.id == selected_parent_id:
			_parent_option.add_item("    ".repeat(depth) + task.title)
			var item_index := _parent_option.item_count - 1
			_parent_option.set_item_metadata(item_index, task.id)
			if task.id == selected_parent_id:
				_parent_option.select(item_index)
		_add_parent_options(task.subtasks, depth + 1, selected_parent_id)


func _submit() -> void:
	submitted.emit(
		_edited_task_id, _title_edit.text, _notes_edit.text, _parent_option.get_selected_metadata()
	)


func _update_ok_button() -> void:
	get_ok_button().disabled = _title_edit.text.strip_edges().is_empty()


# Shift+Enter adds the task and leaves the popup open for the next one. This runs
# before the text boxes, which would treat it as a plain Enter.
func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or not key.shift_pressed:
		return
	if key.keycode != KEY_ENTER and key.keycode != KEY_KP_ENTER:
		return
	if not _edited_task_id.is_empty():
		return
	set_input_as_handled()
	if get_ok_button().disabled:
		return
	var parent_id: String = _parent_option.get_selected_metadata()
	_submit()
	_title_edit.clear()
	_notes_edit.clear()
	_fill_parent_options(parent_id)
	_update_ok_button()
	_title_edit.grab_focus()


func _on_confirmed() -> void:
	_submit()


func _on_title_edit_text_changed(_new_text: String) -> void:
	_update_ok_button()

#endregion
