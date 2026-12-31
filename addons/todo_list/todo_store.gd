@tool
class_name TodoStore
extends RefCounted
## Holds the todo list, enforces its rules, and saves it to a text file.
##
## It has no UI, so it also works from tests and editor scripts:
## [codeblock]
## var store := TodoStore.new()
## store.load_file()
## var menu_id := store.add_task("Main menu")
## store.add_task("Draw the logo", "art", menu_id)
## store.save_file()
## [/codeblock]
## Changes stay in memory until [method save_file] is called.

#region For your code

## Emitted after the list changes or is loaded.
signal changed

## Where the list is saved. It's a .txt file because exports skip those, so the
## list never ships with the game.
const DEFAULT_PATH := "res://todo_list.txt"

## The file this store reads and writes. Set it before [method load_file].
var file_path: String = DEFAULT_PATH
## The top-level tasks, in order.
var tasks: Array[TodoTask] = []
## Why the file couldn't be read, or empty if it's fine. While this is set,
## [method save_file] refuses to write, so a damaged file is never overwritten.
var load_error: String = ""


## Adds an unfinished task at the end of its list and returns its id, or "" if
## [param title] is blank or the parent doesn't exist. [param tag] is optional.
## [param parent_id] is the task it's a subtask of ("" for top level). Reopens the
## tasks above it.
func add_task(title: String, tag: String = "", parent_id: String = "") -> String:
	var clean_title := title.strip_edges()
	if clean_title.is_empty() or (parent_id != "" and find_task(parent_id) == null):
		return ""
	var task := TodoTask.new()
	task.id = TodoTask._make_id()
	task.title = clean_title
	task.tag = tag.strip_edges()
	_get_siblings(parent_id).append(task)
	_reopen_from(parent_id)
	changed.emit()
	return task.id


## Changes a task's title and tag. Returns false, changing nothing, if the title
## is blank or the task doesn't exist.
func edit_task(task_id: String, title: String, tag: String) -> bool:
	var task := find_task(task_id)
	var clean_title := title.strip_edges()
	if task == null or clean_title.is_empty():
		return false
	task.title = clean_title
	task.tag = tag.strip_edges()
	changed.emit()
	return true


## Makes a task a subtask of [param parent_id] ("" for the top level), at the end
## of its list. An unfinished task reopens the tasks above its new place. Returns
## false, changing nothing, if [method can_move_task] says no.
func move_task(task_id: String, parent_id: String) -> bool:
	if not can_move_task(task_id, parent_id):
		return false
	var task := find_task(task_id)
	_get_siblings(get_parent_id(task_id)).erase(task)
	_get_siblings(parent_id).append(task)
	if not task.done:
		_reopen_from(parent_id)
	changed.emit()
	return true


## Ticks or unticks a task. Returns false, changing nothing, if it doesn't exist
## or still has unfinished subtasks. Unticking also reopens the tasks above it.
func set_task_done(task_id: String, done: bool) -> bool:
	var task := find_task(task_id)
	if task == null or (done and task.has_open_subtasks()):
		return false
	task.done = done
	if not done:
		_reopen_from(get_parent_id(task_id))
	changed.emit()
	return true


## Deletes a task and all its subtasks. Returns false if it doesn't exist.
func delete_task(task_id: String) -> bool:
	var task := find_task(task_id)
	if task == null:
		return false
	_get_siblings(get_parent_id(task_id)).erase(task)
	changed.emit()
	return true


## Returns the task with this id, at any depth, or null.
func find_task(task_id: String) -> TodoTask:
	var path := _find_path(task_id, tasks)
	return null if path.is_empty() else path[-1]


## Returns the id of the task this one is a subtask of, or "" for top level.
func get_parent_id(task_id: String) -> String:
	var path := _find_path(task_id, tasks)
	return "" if path.size() < 2 else path[-2].id


## Returns whether a task can move under [param parent_id] ("" for the top
## level). It can't go inside itself or its own subtasks, or where it already is.
func can_move_task(task_id: String, parent_id: String) -> bool:
	if find_task(task_id) == null or get_parent_id(task_id) == parent_id:
		return false
	if parent_id == "":
		return true
	var parent_path := _find_path(parent_id, tasks)
	return not parent_path.is_empty() and not parent_path.any(
		func(task: TodoTask) -> bool: return task.id == task_id
	)


## Reads the list from [member file_path], replacing what's in memory. A missing
## file is an empty list. Returns false and sets [member load_error] on failure.
func load_file() -> bool:
	_last_file_text = _read_text()
	load_error = _replace_from_text(_last_file_text)
	history_token += 1
	changed.emit()
	return load_error.is_empty()


## Reloads the list if the file was changed outside this store, for example by a
## Git pull. Returns whether it reloaded.
func reload_if_file_changed() -> bool:
	if _read_text() == _last_file_text:
		return false
	load_file()
	return true


## Writes the list to [member file_path]. Returns false if the write failed or
## the file on disk couldn't be read earlier (see [member load_error]).
func save_file() -> bool:
	if not load_error.is_empty():
		return false
	var text := JSON.stringify(to_data(), "\t", false) + "\n"
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		return false
	if not file.store_string(text):
		return false
	file.close()
	_last_file_text = text
	return true


## Returns the whole list as plain data, in the form the file uses.
func to_data() -> Dictionary:
	return {
		"version": _FILE_VERSION,
		"tasks": tasks.map(func(task: TodoTask) -> Dictionary: return task._to_data()),
	}


## Goes up each time the list is loaded from disk. Undo steps remember it, so an
## old step can't wipe out tasks that arrived from outside.
var history_token: int = 0


## Puts back a list from [method to_data] and saves it. Used by undo and redo.
## Does nothing if [param token] isn't the current [member history_token].
func restore_data(data: Dictionary, token: int) -> void:
	if token != history_token:
		push_warning("Todo List: the file changed outside the editor, so that step can't be undone.")
		return
	_replace_from_data(data)
	if not save_file():
		push_error("Todo List: couldn't save %s." % file_path)
	changed.emit()

#endregion

#region Internal

# Raise this by one whenever the saved format changes, and add a step below.
const _FILE_VERSION := 2

# Step 0 turns version 1 data into version 2, step 1 turns 2 into 3, and so on.
# Each step takes the file's Dictionary and returns the upgraded one.
static var _migration_steps: Array[Callable] = [_upgrade_to_version_2]

var _last_file_text: String = ""


# Version 2 replaced notes with an optional tag. Notes are dropped, and the tag
# gets its default when the task is read.
static func _upgrade_to_version_2(data: Dictionary) -> Dictionary:
	data["version"] = 2
	return data


func _read_text() -> String:
	return FileAccess.get_file_as_string(file_path) if FileAccess.file_exists(file_path) else ""


# Returns an error message, or "" if it worked. Keeps the old list on failure.
func _replace_from_text(text: String) -> String:
	if text.strip_edges().is_empty():
		tasks.clear()
		return ""
	var json := JSON.new()
	if json.parse(text) != OK:
		return "%s can't be read (line %d: %s). Fix the file, then come back to this window." % [
			file_path, json.get_error_line() + 1, json.get_error_message()
		]
	if not json.data is Dictionary or not json.data.get("tasks", []) is Array:
		return "%s isn't a todo list file." % file_path
	var data: Dictionary = json.data
	var version := int(data.get("version", 1))
	if version > _FILE_VERSION:
		return "%s was saved by a newer version of the Todo List addon." % file_path
	for step_index in range(maxi(version, 1) - 1, _FILE_VERSION - 1):
		data = _migration_steps[step_index].call(data)
	_replace_from_data(data)
	return ""


func _replace_from_data(data: Dictionary) -> void:
	tasks.clear()
	for saved_task: Variant in data.get("tasks", []):
		if saved_task is Dictionary:
			tasks.append(TodoTask._from_data(saved_task))


func _get_siblings(parent_id: String) -> Array[TodoTask]:
	return tasks if parent_id == "" else find_task(parent_id).subtasks


# Marks a task and everything above it as unfinished.
func _reopen_from(task_id: String) -> void:
	for task in _find_path(task_id, tasks):
		task.done = false


# Returns the tasks from the top level down to this one, or [] if not found.
func _find_path(task_id: String, search_in: Array[TodoTask]) -> Array[TodoTask]:
	for task in search_in:
		if task.id == task_id:
			return [task]
		var path_below := _find_path(task_id, task.subtasks)
		if not path_below.is_empty():
			path_below.push_front(task)
			return path_below
	return []

#endregion
