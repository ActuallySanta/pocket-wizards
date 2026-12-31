@tool
class_name TodoTab
extends MarginContainer
## The Todo tab: a toolbar and the indented list of tasks.
##
## It shows a [TodoStore] and reports what was clicked, but never changes the
## list itself. Restyle it in todo_tab.tscn.
## [codeblock]
## tab.show_store(store)
## tab.add_requested.connect(func(parent_id): print("Add under ", parent_id))
## [/codeblock]

#region For your code

## Emitted when a task should be added. [param parent_id] is the task it goes
## under, or "" for the top level.
signal add_requested(parent_id: String)
## Emitted when a task's Edit button is pressed or its title double-clicked.
signal edit_requested(task_id: String)
## Emitted when a task's Delete button is pressed.
signal delete_requested(task_id: String)
## Emitted when a task's checkbox is clicked.
signal done_toggled(task_id: String, done: bool)

## The scene used for each task.
@export var row_scene: PackedScene


## Shows this list, and keeps up with its changes from now on.
func show_store(store: TodoStore) -> void:
	_store = store
	_store.changed.connect(_queue_rebuild)
	_rebuild()


## Shows the shortcut that opens the popup, for example "Ctrl+Alt+N", on the
## Add task button.
func set_shortcut_text(shortcut_text: String) -> void:
	_add_button.tooltip_text = "Add a task (%s)" % shortcut_text

#endregion

#region Internal

var _store: TodoStore
var _is_rebuild_queued := false

@onready var _add_button: Button = %AddButton
@onready var _hide_done_check: CheckButton = %HideDoneCheck
@onready var _summary_label: Label = %SummaryLabel
@onready var _error_label: Label = %ErrorLabel
@onready var _empty_label: Label = %EmptyLabel
@onready var _row_list: VBoxContainer = %RowList


# Waits until the current click is over, since rebuilding frees the clicked row.
func _queue_rebuild() -> void:
	if not _is_rebuild_queued:
		_is_rebuild_queued = true
		_rebuild.call_deferred()


func _rebuild() -> void:
	_is_rebuild_queued = false
	for old_row in _row_list.get_children():
		_row_list.remove_child(old_row)
		old_row.queue_free()
	_add_rows(_store.tasks, 0)
	var total_count := _count_tasks(_store.tasks, false)
	_summary_label.text = "%d of %d done" % [_count_tasks(_store.tasks, true), total_count]
	_summary_label.visible = total_count > 0
	_error_label.text = _store.load_error
	_error_label.visible = not _store.load_error.is_empty()
	_empty_label.visible = _row_list.get_child_count() == 0 and _store.load_error.is_empty()
	_empty_label.text = "Nothing to do yet." if total_count == 0 else "Everything is done."
	_add_button.disabled = not _store.load_error.is_empty()


func _add_rows(tasks: Array[TodoTask], depth: int) -> void:
	for task in tasks:
		if task.done and _hide_done_check.button_pressed:
			continue # A done task has no open subtasks, so nothing open is hidden.
		var row: TodoRow = row_scene.instantiate()
		_row_list.add_child(row)
		row.show_task(task, depth)
		row.done_toggled.connect(done_toggled.emit)
		row.add_subtask_requested.connect(add_requested.emit)
		row.edit_requested.connect(edit_requested.emit)
		row.delete_requested.connect(delete_requested.emit)
		_add_rows(task.subtasks, depth + 1)


func _count_tasks(tasks: Array[TodoTask], only_done: bool) -> int:
	var count := 0
	for task in tasks:
		if task.done or not only_done:
			count += 1
		count += _count_tasks(task.subtasks, only_done)
	return count


func _on_add_button_pressed() -> void:
	add_requested.emit("")


func _on_hide_done_check_toggled(_toggled_on: bool) -> void:
	_rebuild()

#endregion
