@tool
class_name TodoTask
extends RefCounted
## One task in the todo list, with its subtasks.
##
## Read these fields freely, but change them through [TodoStore], which keeps
## the rules (a task can't be done before its subtasks) and saves the file.
## [codeblock]
## for task in store.tasks:
##     print(task.title, " ", task.count_done_subtasks(), "/", task.subtasks.size())
## [/codeblock]

#region For your code

## Identifies the task. It never changes, even when the task is edited or moved.
var id: String = ""
## The one-line text shown in the list.
var title: String = ""
## An optional word or two for grouping tasks, such as "art" or "bug".
var tag: String = ""
## Whether the task is finished.
var done: bool = false
## The tasks that must be finished before this one can be.
var subtasks: Array[TodoTask] = []


## Returns how many direct subtasks are finished.
func count_done_subtasks() -> int:
	var done_count := 0
	for subtask in subtasks:
		if subtask.done:
			done_count += 1
	return done_count


## Returns whether any direct subtask is unfinished, which stops this task from
## being ticked.
func has_open_subtasks() -> bool:
	return count_done_subtasks() < subtasks.size()

#endregion

#region Internal

func _to_data() -> Dictionary:
	return {
		"id": id,
		"title": title,
		"tag": tag,
		"done": done,
		"subtasks": subtasks.map(func(subtask: TodoTask) -> Dictionary: return subtask._to_data()),
	}


# Every field has a default, so files from older versions still load.
static func _from_data(data: Dictionary) -> TodoTask:
	var task := TodoTask.new()
	task.id = str(data.get("id", ""))
	if task.id.is_empty():
		task.id = _make_id()
	task.title = str(data.get("title", "Untitled"))
	task.tag = str(data.get("tag", ""))
	task.done = data.get("done", false) == true
	var saved_subtasks: Variant = data.get("subtasks", [])
	if saved_subtasks is Array:
		for saved_subtask: Variant in saved_subtasks:
			if saved_subtask is Dictionary:
				task.subtasks.append(_from_data(saved_subtask))
	# A hand edit or a Git merge can leave a done task with open subtasks.
	if task.has_open_subtasks():
		task.done = false
	return task


# Random rather than counted up, so tasks added on two Git branches don't clash.
static func _make_id() -> String:
	return "%08x%08x" % [randi(), randi()]

#endregion
