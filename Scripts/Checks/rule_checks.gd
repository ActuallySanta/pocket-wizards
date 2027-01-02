class_name RuleChecks
extends Node
## Runs every rule check in the game, then reports pass or fail.
##
## This is the root of Scenes/Checks/rule_checks.tscn. Each child node is one
## [RuleCheckGroup], such as costs or lanes. To add a group, add a node with its
## script to that scene. To run everything from PowerShell:
## [codeblock]
## powershell -ExecutionPolicy Bypass -File Tools/run_rule_checks.ps1
## [/codeblock]
## In the editor, open the scene and press F6, then read the Output panel.

#region For your code

## Every group has finished. [param passed_count] and [param failed_count] count
## single checks, not groups.
signal on_checks_finished(passed_count: int, failed_count: int)

## Whether the game closes once the checks finish, with exit code 0 if they all
## passed and 1 if not. The command needs this on.
@export var quits_when_finished: bool = true


## Runs every [RuleCheckGroup] child from top to bottom and prints each failure,
## then one PASSED or FAILED line. Runs by itself when the scene starts. An engine
## or script error during a group counts as a failure, and so does a group that
## checks nothing or whose script didn't load. Emits [signal on_checks_finished]
## at the end.
func run_all_checks() -> void:
	var passed_count: int = 0
	var failed_count: int = 0

	if (get_child_count() == 0):
		print("FAILED: the scene has no check groups")
		failed_count += 1

	for child: Node in get_children():
		var group := child as RuleCheckGroup
		# A script that doesn't compile leaves a plain node behind.
		if (group == null):
			print("FAILED: %s isn't a RuleCheckGroup, or its script has an error" % child.name)
			failed_count += 1
			continue

		await _run_group(group)
		passed_count += group._passed_count
		failed_count += group._failed_count

	var result: String = "PASSED" if (failed_count == 0) else "FAILED"
	print("%s: %d checks passed, %d failed" % [result, passed_count, failed_count])
	on_checks_finished.emit(passed_count, failed_count)

	if (quits_when_finished):
		get_tree().quit(0 if (failed_count == 0) else 1)

#endregion

#region Internal

var _error_counter := ErrorCounter.new()


func _enter_tree() -> void:
	OS.add_logger(_error_counter)


func _exit_tree() -> void:
	OS.remove_logger(_error_counter)


func _ready() -> void:
	run_all_checks()


func _run_group(group: RuleCheckGroup) -> void:
	group._passed_count = 0
	group._failed_count = 0
	var errors_before: int = _error_counter.error_count

	await group.run_checks()

	for leftover: Node in group.get_children():
		leftover.queue_free()

	# A script error stops run_checks early, so the rest of its checks never ran.
	group.check(_error_counter.error_count == errors_before, "runs without errors")
	# The check above is always counted, so a group with no others has just one.
	group.check(group._passed_count + group._failed_count > 1, "checks at least one rule")


# Counts the errors that Godot logs. Warnings don't count.
class ErrorCounter:
	extends Logger

	var error_count: int = 0


	func _log_error(
		_function: String, _file: String, _line: int, _code: String, _rationale: String,
		_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]
	) -> void:
		if (error_type != ERROR_TYPE_WARNING):
			error_count += 1

#endregion
