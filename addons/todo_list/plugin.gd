@tool
extends EditorPlugin
## Adds the Todo tab and the "Add task" popup to the editor.
##
## Nothing here needs calling: turn it on in Project Settings > Plugins. Change
## the popup's shortcut in Editor Settings > Shortcuts (search for "todo"). To
## work with the list from your own editor script, use [TodoStore]:
## [codeblock]
## var store := TodoStore.new()
## store.load_file()
## store.add_task("Added by my script")
## store.save_file()
## [/codeblock]

#region Internal

const _TAB_SCENE := preload("uid://btd8l1stt4b01")
const _POPUP_SCENE := preload("uid://btd8l1stp0p02")
const _SHORTCUT_PATH := "todo_list/add_task"
const _COMMAND_KEY := "todo_list/add_task"
# Collapsed tasks are remembered per computer, not in the shared task file.
const _SETTINGS_SECTION := "todo_list"
const _COLLAPSED_KEY := "collapsed_ids"
const _TAB_ICON := &"CheckBox"

var _store: TodoStore
var _tab: TodoTab
var _popup: TaskPopup


func _enter_tree() -> void:
	_store = TodoStore.new()
	_store.load_file()

	_tab = _TAB_SCENE.instantiate()
	EditorInterface.get_editor_main_screen().add_child(_tab)
	_tab.hide()
	_tab.show_store(_store, EditorInterface.get_editor_settings().get_project_metadata(
		_SETTINGS_SECTION, _COLLAPSED_KEY, PackedStringArray()
	))
	_tab.collapsed_changed.connect(_on_collapsed_changed)
	_tab.add_requested.connect(_open_add_popup)
	_tab.edit_requested.connect(_open_edit_popup)
	_tab.delete_requested.connect(_on_delete_requested)
	_tab.done_toggled.connect(_on_done_toggled)
	_tab.move_requested.connect(_on_move_requested)

	_popup = _POPUP_SCENE.instantiate()
	EditorInterface.get_base_control().add_child(_popup)
	_popup.submitted.connect(_on_popup_submitted)

	_register_shortcut()
	EditorInterface.get_command_palette().add_command(
		"Todo List: Add Task", _COMMAND_KEY, _open_add_popup, _get_shortcut_text()
	)


func _exit_tree() -> void:
	EditorInterface.get_command_palette().remove_command(_COMMAND_KEY)
	_tab.queue_free()
	_popup.queue_free()


func _has_main_screen() -> bool:
	return true


func _get_plugin_name() -> String:
	return "Todo"


func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_editor_theme().get_icon(_TAB_ICON, &"EditorIcons")


func _make_visible(is_tab_visible: bool) -> void:
	if _tab:
		_tab.visible = is_tab_visible
		if is_tab_visible:
			_store.reload_if_file_changed()
			_tab.set_shortcut_text(_get_shortcut_text())


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and _store:
		_store.reload_if_file_changed()


# _input runs before the focused control, so typing in a script can't swallow it.
func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.is_pressed() or event.is_echo():
		return
	if EditorInterface.get_editor_settings().is_shortcut(_SHORTCUT_PATH, event):
		get_viewport().set_input_as_handled()
		_open_add_popup()


# Keeps a shortcut the user already changed in Editor Settings.
func _register_shortcut() -> void:
	var editor_settings := EditorInterface.get_editor_settings()
	if editor_settings.has_shortcut(_SHORTCUT_PATH):
		return
	var key := InputEventKey.new()
	key.keycode = KEY_N
	key.ctrl_pressed = true
	key.alt_pressed = true
	var shortcut := Shortcut.new()
	shortcut.resource_name = "Add Task"
	shortcut.events = [key]
	editor_settings.add_shortcut(_SHORTCUT_PATH, shortcut)


func _get_shortcut_text() -> String:
	return EditorInterface.get_editor_settings().get_shortcut(_SHORTCUT_PATH).get_as_text()


func _open_add_popup(parent_id: String = "") -> void:
	_store.reload_if_file_changed()
	if not _store.load_error.is_empty():
		EditorInterface.get_editor_toaster().push_toast(_store.load_error, EditorToaster.SEVERITY_ERROR)
		return
	if not _popup.visible:
		_popup.open_to_add(_store.find_task(parent_id))


func _open_edit_popup(task_id: String) -> void:
	_store.reload_if_file_changed()
	var task := _store.find_task(task_id)
	if task:
		_popup.open_to_edit(task)


func _on_popup_submitted(task_id: String, title: String, tag: String, parent_id: String) -> void:
	if task_id.is_empty():
		if _change_list("Add Task", func() -> bool: return _store.add_task(title, tag, parent_id) != ""):
			_popup.start_next(title.strip_edges())
	else:
		_change_list("Edit Task", _store.edit_task.bind(task_id, title, tag))


func _on_done_toggled(task_id: String, done: bool) -> void:
	_change_list("Tick Task" if done else "Untick Task", _store.set_task_done.bind(task_id, done))


func _on_delete_requested(task_id: String) -> void:
	_change_list("Delete Task", _store.delete_task.bind(task_id))


func _on_collapsed_changed(collapsed_ids: PackedStringArray) -> void:
	EditorInterface.get_editor_settings().set_project_metadata(
		_SETTINGS_SECTION, _COLLAPSED_KEY, collapsed_ids
	)


func _on_move_requested(task_id: String, parent_id: String) -> void:
	_change_list("Move Task", _store.move_task.bind(task_id, parent_id))


# Runs a change on the store, saves it, and records it in the editor's undo
# history. `change` returns whether it changed anything, and so does this.
func _change_list(action_name: String, change: Callable) -> bool:
	_store.reload_if_file_changed()
	var data_before := _store.to_data()
	if not _store.load_error.is_empty() or not change.call():
		var problem := _store.load_error
		if problem.is_empty():
			problem = "Todo List: that task changed or no longer exists, so nothing was saved."
		EditorInterface.get_editor_toaster().push_toast(problem, EditorToaster.SEVERITY_WARNING)
		_store.changed.emit() # Redraws the row, so its checkbox shows the real state.
		return false
	if not _store.save_file():
		EditorInterface.get_editor_toaster().push_toast(
			"Todo List: couldn't save %s." % _store.file_path, EditorToaster.SEVERITY_ERROR
		)
	var undo_redo := get_undo_redo()
	undo_redo.create_action("Todo: " + action_name, UndoRedo.MERGE_DISABLE, _store, false, false)
	undo_redo.add_do_method(_store, &"restore_data", _store.to_data(), _store.history_token)
	undo_redo.add_undo_method(_store, &"restore_data", data_before, _store.history_token)
	undo_redo.commit_action(false)
	return true

#endregion
