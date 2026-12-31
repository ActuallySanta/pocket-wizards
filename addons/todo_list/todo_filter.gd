@tool
class_name TodoFilter
extends RefCounted
## Decides which tasks the Todo tab shows. It has no UI and changes nothing.
## [codeblock]
## for tag in TodoFilter.get_tags(store.tasks):
##     print(tag)
## var is_shown := TodoFilter.is_shown(task, "art", true)
## [/codeblock]

#region For your code

## Returns every tag used in these tasks and their subtasks, once each, sorted.
static func get_tags(tasks: Array[TodoTask]) -> PackedStringArray:
	var tags: PackedStringArray = []
	for task in tasks:
		for tag in PackedStringArray([task.tag]) + get_tags(task.subtasks):
			if not tag.is_empty() and not tag in tags:
				tags.append(tag)
	tags.sort()
	return tags


## Returns whether a task has this tag. Every task matches "" (no filter).
static func matches_tag(task: TodoTask, tag: String) -> bool:
	return tag.is_empty() or task.tag == tag


## Returns whether a task should be listed: it matches [param tag], or something
## under it does, so a match always appears below its parents.
static func is_shown(task: TodoTask, tag: String, hide_done: bool) -> bool:
	if task.done and hide_done:
		return false # A done task has no open subtasks, so nothing open is hidden.
	return matches_tag(task, tag) or task.subtasks.any(
		func(subtask: TodoTask) -> bool: return is_shown(subtask, tag, hide_done)
	)

#endregion
