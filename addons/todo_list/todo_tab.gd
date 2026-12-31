@tool
class_name TodoTab
extends MarginContainer
## What the Todo dock shows: a toolbar and the indented list of tasks.
##
## Dragging a task onto another makes it a subtask; dragging it onto empty space
## moves it to the top level. While scrolling, the parents of the topmost task
## stay pinned above the list.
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
## Emitted when a task is dropped on another one, or on empty space
## ([param parent_id] is then "").
signal move_requested(task_id: String, parent_id: String)
## Emitted when the list comes into view, for example when its tab is picked.
signal shown
## Emitted when a task is collapsed or expanded, with the ids of every collapsed
## task, so they can be remembered.
signal collapsed_changed(collapsed_ids: PackedStringArray)

## The scene used for each task.
@export var row_scene: PackedScene
## The most of the list's height that pinned parents may cover (0 to 1).
@export_range(0.0, 1.0) var max_pinned_share: float = 0.5


## Shows this list, and keeps up with its changes from now on. The tasks in
## [param collapsed_ids] start collapsed.
func show_store(store: TodoStore, collapsed_ids: PackedStringArray = []) -> void:
	_store = store
	for collapsed_id in collapsed_ids:
		_collapsed_ids[collapsed_id] = true
	_store.changed.connect(_queue_rebuild)
	_rebuild()


## Collapses a task, hiding its subtasks, or expands it.
func set_task_collapsed(task_id: String, collapsed: bool) -> void:
	if collapsed == _collapsed_ids.has(task_id):
		return
	if collapsed:
		_collapsed_ids[task_id] = true
	else:
		_collapsed_ids.erase(task_id)
	collapsed_changed.emit(PackedStringArray(_collapsed_ids.keys()))
	_queue_rebuild()


## Shows only tasks with this tag, along with the tasks above them. "" shows all.
func filter_by_tag(tag: String) -> void:
	_tag_filter = tag
	_rebuild()


## Sets the editor shortcut that adds a task, by its path in Editor Settings. It's
## shown on the Add task button, and works here while the dock floats.
func set_add_shortcut(shortcut_path: String) -> void:
	_add_shortcut_path = shortcut_path
	_update_shortcut_text()

#endregion

#region Internal

const _DRAG_KEY := "todo_task_id"
const _WHEEL_STEP := 40

var _store: TodoStore
var _is_rebuild_queued := false
var _add_shortcut_path := ""
var _tag_filter := ""
# Used as a set: the keys are the ids of collapsed tasks.
var _collapsed_ids: Dictionary[String, bool] = {}
# For each row, the tasks from the top level down to that row's own task.
var _row_paths: Array[Array] = []
var _pinned_ids: PackedStringArray = []

@onready var _add_button: Button = %AddButton
@onready var _tag_option: OptionButton = %TagOption
@onready var _hide_done_check: CheckButton = %HideDoneCheck
@onready var _summary_label: Label = %SummaryLabel
@onready var _error_label: Label = %ErrorLabel
@onready var _empty_label: Label = %EmptyLabel
@onready var _scroll: ScrollContainer = %Scroll
@onready var _row_list: VBoxContainer = %RowList
@onready var _pinned_panel: PanelContainer = %PinnedPanel
@onready var _pinned_list: VBoxContainer = %PinnedList


func _enter_tree() -> void:
	if _store:
		_queue_rebuild()


func _ready() -> void:
	_scroll.get_v_scroll_bar().value_changed.connect(_update_pinned.unbind(1))
	_match_pinned_background()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_node_ready():
		_match_pinned_background()
		if _store:
			_queue_rebuild() # Rows take their icons from the theme.


# The main window's keys don't reach a floating dock, so it checks its own.
func _input(event: InputEvent) -> void:
	if get_window() == get_tree().root or _add_shortcut_path.is_empty():
		return
	if not event is InputEventKey or not event.is_pressed() or event.is_echo():
		return
	if EditorInterface.get_editor_settings().is_shortcut(_add_shortcut_path, event):
		get_viewport().set_input_as_handled()
		add_requested.emit("")


func _update_shortcut_text() -> void:
	var shortcut := EditorInterface.get_editor_settings().get_shortcut(_add_shortcut_path)
	_add_button.tooltip_text = "Add a task (%s)" % shortcut.get_as_text()


# The pinned rows cover the list, so they need the editor theme's solid color.
func _match_pinned_background() -> void:
	var background: StyleBoxFlat = _pinned_panel.get_theme_stylebox(&"panel")
	background.bg_color = get_theme_color(&"base_color", &"Editor")


# Waits until the current click is over, since rebuilding frees the clicked row.
func _queue_rebuild() -> void:
	if not _is_rebuild_queued:
		_is_rebuild_queued = true
		_rebuild.call_deferred()


func _rebuild() -> void:
	_is_rebuild_queued = false
	if not is_inside_tree():
		return # The dock is being moved; _enter_tree redraws it when it arrives.
	_fill_tag_options()
	_clear_rows(_row_list)
	_row_paths.clear()
	_add_rows(_store.tasks, [])
	_pinned_ids.clear()
	_clear_rows(_pinned_list)
	_pinned_panel.hide()
	_update_labels()
	# Pinning needs the new rows' positions, which are set during the next frame.
	await get_tree().process_frame
	if is_inside_tree():
		_update_pinned()


func _update_labels() -> void:
	var total_count := _count_tasks(_store.tasks, false)
	_summary_label.text = "%d of %d done" % [_count_tasks(_store.tasks, true), total_count]
	_summary_label.visible = total_count > 0
	_error_label.text = _store.load_error
	_error_label.visible = not _store.load_error.is_empty()
	_empty_label.visible = _row_paths.is_empty() and _store.load_error.is_empty()
	if total_count == 0:
		_empty_label.text = "Nothing to do yet."
	elif _tag_filter.is_empty():
		_empty_label.text = "Everything is done."
	else:
		_empty_label.text = 'Everything tagged "%s" is done.' % _tag_filter
	_add_button.disabled = not _store.load_error.is_empty()


# Lists the tags in use. A filter whose tag is gone goes back to showing all.
func _fill_tag_options() -> void:
	var tags := TodoFilter.get_tags(_store.tasks)
	if not _tag_filter in tags:
		_tag_filter = ""
	_tag_option.clear()
	_tag_option.add_item("All tags")
	for tag in tags:
		_tag_option.add_item(tag)
	_tag_option.select(tags.find(_tag_filter) + 1)
	_tag_option.visible = not tags.is_empty()


func _clear_rows(list: VBoxContainer) -> void:
	for old_row in list.get_children():
		list.remove_child(old_row)
		old_row.queue_free()


func _add_rows(tasks: Array[TodoTask], parent_path: Array) -> void:
	for task in tasks:
		if not TodoFilter.is_shown(task, _tag_filter, _hide_done_check.button_pressed):
			continue
		_add_row(_row_list, task, parent_path.size())
		var path := parent_path + [task]
		_row_paths.append(path)
		if not _is_collapsed(task):
			_add_rows(task.subtasks, path)


func _add_row(list: VBoxContainer, task: TodoTask, depth: int) -> void:
	var row: TodoRow = row_scene.instantiate()
	list.add_child(row)
	# While filtering, everything is expanded so no match stays hidden.
	var can_collapse := _tag_filter.is_empty() and not task.subtasks.is_empty()
	row.show_task(task, depth, can_collapse, _is_collapsed(task))
	row.set_dimmed(task.done or not TodoFilter.matches_tag(task, _tag_filter))
	row.set_drag_forwarding(
		_get_row_drag_data.bind(row, task), _can_drop_on_row.bind(task.id), _drop_on_row.bind(task.id)
	)
	row.collapse_toggled.connect(_on_row_collapse_toggled)
	row.done_toggled.connect(done_toggled.emit)
	row.add_subtask_requested.connect(_on_row_add_subtask_requested)
	row.edit_requested.connect(edit_requested.emit)
	row.delete_requested.connect(delete_requested.emit)


func _is_collapsed(task: TodoTask) -> bool:
	return _tag_filter.is_empty() and _collapsed_ids.has(task.id)


# Pins the parents of the topmost visible task that have scrolled out of view.
func _update_pinned() -> void:
	if _is_rebuild_queued:
		return
	var pinned_path := _find_pinned_path()
	var new_ids := PackedStringArray(pinned_path.map(func(task: TodoTask) -> String: return task.id))
	if new_ids == _pinned_ids:
		return
	_pinned_ids = new_ids
	_clear_rows(_pinned_list)
	for depth in pinned_path.size():
		_add_row(_pinned_list, pinned_path[depth], depth)
	_pinned_panel.visible = not pinned_path.is_empty()


# Goes down one level at a time: each pinned parent covers part of the list, so
# the next one is looked up just below it.
func _find_pinned_path() -> Array:
	var pinned_path := []
	var covered_height := 0.0
	var separation := _row_list.get_theme_constant(&"separation")
	while covered_height < _scroll.size.y * max_pinned_share:
		var edge := _scroll.scroll_vertical + covered_height
		var row_index := _find_row_at(edge)
		var depth := pinned_path.size()
		if row_index < 0 or _row_paths[row_index].size() <= depth:
			break
		var path := _row_paths[row_index]
		var parent_index := _find_ancestor_row(row_index, depth)
		var parent_row: Control = _row_list.get_child(parent_index)
		var has_rows_below := parent_index + 1 < _row_paths.size() \
				and _row_paths[parent_index + 1].size() > depth + 1
		if path.slice(0, depth) != pinned_path or not has_rows_below or parent_row.position.y >= edge:
			break
		pinned_path.append(path[depth])
		covered_height += parent_row.size.y + separation
	return pinned_path


# Returns the first row that reaches below this height, or -1.
func _find_row_at(height: float) -> int:
	for row_index in _row_paths.size():
		var row: Control = _row_list.get_child(row_index)
		if row.position.y + row.size.y > height:
			return row_index
	return -1


# Returns the row of the task at this depth above (or at) the given row.
func _find_ancestor_row(row_index: int, depth: int) -> int:
	while _row_paths[row_index].size() > depth + 1:
		row_index -= 1
	return row_index


# The "_position" parameters below are required by Godot's drag and drop.
func _get_row_drag_data(_position: Vector2, row: TodoRow, task: TodoTask) -> Variant:
	var preview := Label.new()
	preview.text = task.title
	row.set_drag_preview(preview)
	return {_DRAG_KEY: task.id}


func _can_drop_on_row(_position: Vector2, data: Variant, parent_id: String) -> bool:
	return data is Dictionary and data.has(_DRAG_KEY) and _store.can_move_task(data[_DRAG_KEY], parent_id)


func _drop_on_row(_position: Vector2, data: Variant, parent_id: String) -> void:
	set_task_collapsed(parent_id, false)
	move_requested.emit(data[_DRAG_KEY], parent_id)


# Drops on the empty space around the rows.
func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	return _can_drop_on_row(at_position, data, "")


func _drop_data(at_position: Vector2, data: Variant) -> void:
	_drop_on_row(at_position, data, "")


func _count_tasks(tasks: Array[TodoTask], only_done: bool) -> int:
	var count := 0
	for task in tasks:
		if task.done or not only_done:
			count += 1
		count += _count_tasks(task.subtasks, only_done)
	return count


func _on_row_collapse_toggled(task_id: String, collapsed: bool) -> void:
	set_task_collapsed(task_id, collapsed)
	# Collapsing a pinned parent removes the rows in view, so go to the parent
	# once the rebuilt rows have their positions.
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree():
		return
	for row: TodoRow in _row_list.get_children():
		if row.task_id == task_id and row.position.y < _scroll.scroll_vertical:
			_scroll.scroll_vertical = int(row.position.y)


func _on_row_add_subtask_requested(task_id: String) -> void:
	set_task_collapsed(task_id, false)
	add_requested.emit(task_id)


func _on_visibility_changed() -> void:
	if is_visible_in_tree() and not _add_shortcut_path.is_empty():
		_update_shortcut_text()
		shown.emit()


func _on_add_button_pressed() -> void:
	add_requested.emit("")


func _on_hide_done_check_toggled(_toggled_on: bool) -> void:
	_rebuild()


func _on_tag_option_item_selected(index: int) -> void:
	filter_by_tag("" if index == 0 else _tag_option.get_item_text(index))


# Titles need their final width before their height is known, so the panel first
# grows too tall. This shrinks it back each time its contents settle.
func _on_pinned_panel_minimum_size_changed() -> void:
	_pinned_panel.set_deferred(&"offset_bottom", 0.0)


# The pinned rows sit on top of the list, so pass the mouse wheel through.
func _on_pinned_panel_gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_UP:
		_scroll.scroll_vertical -= _WHEEL_STEP
	elif click and click.pressed and click.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_scroll.scroll_vertical += _WHEEL_STEP

#endregion
