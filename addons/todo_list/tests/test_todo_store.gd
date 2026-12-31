extends SceneTree
## Headless tests for [TodoStore] and [TodoFilter]. Prints each failure, and exits with code 1 if
## there are any. Run it in a scratch copy of the project, after --import:
## [codeblock]
## godot --headless --script res://addons/todo_list/tests/test_todo_store.gd
## [/codeblock]

const _TEST_PATH := "user://todo_store_test.txt"

var _check_count := 0
var _failure_count := 0


func _initialize() -> void:
	_test_adding()
	_test_done_rules()
	_test_editing_and_moving()
	_test_deleting()
	_test_saving_and_loading()
	_test_old_files()
	_test_unreadable_files()
	_test_undo_snapshots()
	_test_filtering()
	DirAccess.remove_absolute(_TEST_PATH)
	print("Todo store: %d checks, %d failed" % [_check_count, _failure_count])
	quit(1 if _failure_count > 0 else 0)


func _check(passed: bool, description: String) -> void:
	_check_count += 1
	if not passed:
		_failure_count += 1
		printerr("FAILED: ", description)


func _make_store(file_text: String = "") -> TodoStore:
	var file := FileAccess.open(_TEST_PATH, FileAccess.WRITE)
	file.store_string(file_text)
	file.close()
	var store := TodoStore.new()
	store.file_path = _TEST_PATH
	store.load_file()
	return store


func _test_adding() -> void:
	var store := _make_store()
	var parent := store.add_task("  Menu  ", " ui ")
	var child := store.add_task("Logo", "", parent)
	var grandchild := store.add_task("Sketch", "", child)
	_check(store.find_task(parent).title == "Menu", "titles are trimmed")
	_check(store.find_task(parent).tag == "ui", "tags are trimmed")
	_check(store.get_parent_id(grandchild) == child, "subtasks nest to any depth")
	_check(store.get_parent_id(parent) == "", "top-level tasks have no parent")
	_check(store.add_task("   ") == "", "blank titles are refused")
	_check(store.add_task("Lost", "", "missing") == "", "missing parents are refused")
	_check(store.tasks.size() == 1, "refused tasks aren't added")


func _test_done_rules() -> void:
	var store := _make_store()
	var parent := store.add_task("Parent")
	var first := store.add_task("First", "", parent)
	var second := store.add_task("Second", "", parent)
	_check(not store.set_task_done(parent, true), "a parent can't be done before its subtasks")
	store.set_task_done(first, true)
	_check(store.find_task(parent).count_done_subtasks() == 1, "finished subtasks are counted")
	_check(not store.set_task_done(parent, true), "one open subtask still blocks the parent")
	store.set_task_done(second, true)
	_check(not store.find_task(parent).done, "the parent isn't ticked by itself")
	_check(store.set_task_done(parent, true), "the parent can be done after its subtasks")
	store.set_task_done(first, false)
	_check(not store.find_task(parent).done, "unticking a subtask reopens the parent")
	store.set_task_done(first, true)
	store.set_task_done(parent, true)
	store.add_task("Third", "", first)
	_check(not store.find_task(first).done and not store.find_task(parent).done,
			"adding a subtask reopens every task above it")


func _test_editing_and_moving() -> void:
	var store := _make_store()
	var first := store.add_task("First")
	var child := store.add_task("Child", "", first)
	var second := store.add_task("Second")
	_check(not store.move_task(first, child), "a task can't move inside its own subtask")
	_check(not store.move_task(first, first), "a task can't move inside itself")
	_check(not store.edit_task(first, " ", ""), "a title can't be edited to blank")
	store.set_task_done(second, true)
	_check(not store.can_move_task(child, first), "a task can't move to where it already is")
	_check(store.edit_task(child, "Renamed", "art"), "a title and tag can be edited")
	_check(store.find_task(child).tag == "art", "the new tag is kept")
	_check(store.move_task(child, second), "a task can move to another parent")
	_check(store.get_parent_id(child) == second and store.find_task(child).title == "Renamed",
			"moving keeps the id and title")
	_check(not store.find_task(second).done, "receiving an open subtask reopens the parent")
	_check(store.find_task(first).subtasks.is_empty(), "the old parent loses the task")
	_check(store.move_task(child, ""), "a subtask can move to the top level")
	_check(store.tasks.size() == 3, "the top level gains the task")


func _test_deleting() -> void:
	var store := _make_store()
	var parent := store.add_task("Parent")
	var child := store.add_task("Child", "", parent)
	_check(store.delete_task(parent), "tasks can be deleted")
	_check(store.find_task(child) == null, "deleting a task deletes its subtasks")
	_check(not store.delete_task(parent), "deleting a missing task returns false")


func _test_saving_and_loading() -> void:
	var store := _make_store()
	var parent := store.add_task("Hechizo ñ \"quoted\"", "ui")
	var child := store.add_task("Child", "", parent)
	store.set_task_done(child, true)
	_check(store.save_file(), "the file saves")
	var other := TodoStore.new()
	other.file_path = _TEST_PATH
	other.load_file()
	_check(other.to_data() == store.to_data(), "loading gives back what was saved")
	_check(not store.reload_if_file_changed(), "the store's own save isn't an outside change")
	other.add_task("From elsewhere")
	other.save_file()
	_check(store.reload_if_file_changed() and store.tasks.size() == 2, "outside changes are loaded")
	store = _make_store('{"tasks": [{"title": "A", "done": true, "subtasks": [{}]}]}')
	_check(store.load_error.is_empty() and store.tasks[0].id != "", "missing fields get defaults")
	_check(not store.tasks[0].done, "a done task with open subtasks loads as open")


func _test_old_files() -> void:
	var store := _make_store('{"version": 1, "tasks": [{"id": "a", "title": "Old", "notes": "n", "done": true}]}')
	_check(store.load_error.is_empty() and store.find_task("a").done, "version 1 files still load")
	_check(store.save_file(), "version 1 files can be saved")
	_check(store.to_data().version == 2 and not "notes" in FileAccess.get_file_as_string(_TEST_PATH),
			"saving writes the current version")


func _test_unreadable_files() -> void:
	for text: String in ["<<<<<<< HEAD\n{}", "[]", '{"tasks": 3}', '{"version": 99, "tasks": []}']:
		var store := _make_store(text)
		_check(not store.load_error.is_empty(), "reports an unreadable file: " + text)
		store.add_task("New")
		_check(not store.save_file(), "refuses to save over: " + text)
		_check(FileAccess.get_file_as_string(_TEST_PATH) == text, "leaves the file alone: " + text)


func _test_filtering() -> void:
	var store := _make_store()
	var menu := store.add_task("Menu", "ui")
	var logo := store.add_task("Logo", "art", menu)
	var music := store.add_task("Music")
	_check(TodoFilter.get_tags(store.tasks) == PackedStringArray(["art", "ui"]), "tags are listed once, sorted")
	_check(TodoFilter.is_shown(store.find_task(music), "", false), "no filter shows untagged tasks")
	_check(TodoFilter.is_shown(store.find_task(menu), "art", false), "parents of a match are shown")
	_check(not TodoFilter.is_shown(store.find_task(logo), "ui", false), "subtasks need the tag themselves")
	_check(not TodoFilter.is_shown(store.find_task(music), "art", false), "other tasks are hidden")
	store.set_task_done(logo, true)
	_check(not TodoFilter.is_shown(store.find_task(menu), "art", true), "hiding finished tasks also hides matches")


func _test_undo_snapshots() -> void:
	var store := _make_store()
	var before := store.to_data()
	store.add_task("Task")
	store.restore_data(before, store.history_token)
	_check(store.tasks.is_empty(), "undo puts the old list back")
	var old_token := store.history_token
	store.add_task("Kept")
	store.load_file()
	store.add_task("Kept")
	store.restore_data(before, old_token)
	_check(store.tasks.size() == 1, "undo steps from before a reload are ignored")
