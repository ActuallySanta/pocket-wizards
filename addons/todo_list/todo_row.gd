@tool
class_name TodoRow
extends PanelContainer
## One task in the Todo tab: checkbox, title, notes and buttons.
##
## Restyle it in todo_row.tscn. [TodoTab] creates one per task:
## [codeblock]
## row.show_task(task, 0)
## row.edit_requested.connect(func(task_id): print("Edit ", task_id))
## [/codeblock]

#region For your code

## Emitted when the checkbox is clicked. [param done] is the new state.
signal done_toggled(task_id: String, done: bool)
## Emitted when "+" is pressed, to add a subtask to this task.
signal add_subtask_requested(task_id: String)
## Emitted when Edit is pressed or the title is double-clicked.
signal edit_requested(task_id: String)
## Emitted when Delete is pressed.
signal delete_requested(task_id: String)

## How far each level of subtasks is pushed to the right, in pixels.
@export var indent_per_level: float = 28.0
## How see-through the text of a finished task is (0 invisible, 1 solid).
@export_range(0.0, 1.0) var finished_opacity: float = 0.5

## The id of the task shown, or "" before [method show_task].
var task_id: String = ""


## Fills the row in from a task. [param depth] is how many tasks it's nested
## under. Call it after the row is in the scene tree.
func show_task(task: TodoTask, depth: int) -> void:
	task_id = task.id
	_indent.custom_minimum_size.x = depth * indent_per_level * EditorInterface.get_editor_scale()
	_indent.visible = depth > 0
	_done_check.set_pressed_no_signal(task.done)
	_done_check.disabled = not task.done and task.has_open_subtasks()
	_done_check.tooltip_text = "Finish its subtasks first" if _done_check.disabled else ""
	_title_label.text = task.title
	_notes_label.text = task.notes.replace("\n", "  ")
	_notes_label.tooltip_text = task.notes
	_notes_label.visible = not task.notes.is_empty()
	_progress_label.text = "%d/%d" % [task.count_done_subtasks(), task.subtasks.size()]
	_progress_label.visible = not task.subtasks.is_empty()
	_text_box.modulate.a = finished_opacity if task.done else 1.0

#endregion

#region Internal

@onready var _indent: Control = %Indent
@onready var _done_check: CheckBox = %DoneCheck
@onready var _text_box: Control = %TextBox
@onready var _title_label: Label = %TitleLabel
@onready var _notes_label: Label = %NotesLabel
@onready var _progress_label: Label = %ProgressLabel


func _on_done_check_toggled(toggled_on: bool) -> void:
	done_toggled.emit(task_id, toggled_on)


func _on_add_subtask_button_pressed() -> void:
	add_subtask_requested.emit(task_id)


func _on_edit_button_pressed() -> void:
	edit_requested.emit(task_id)


func _on_delete_button_pressed() -> void:
	delete_requested.emit(task_id)


func _on_text_box_gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.double_click and click.button_index == MOUSE_BUTTON_LEFT:
		edit_requested.emit(task_id)

#endregion
