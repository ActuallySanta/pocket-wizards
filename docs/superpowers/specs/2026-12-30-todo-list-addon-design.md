# Todo list addon: design

## Executive summary

- **Problem:** there's no way to track tasks inside the Godot editor, and no existing addon combines an editor tab, nested subtasks with a "done" state, and a popup shortcut for adding tasks.
- **Goal:** a "Todo" tab beside 2D, 3D and Script, plus a shortcut that opens an "Add task" popup.
- **Phases:** one. The addon is small enough to build in one go.
- **Out of scope:** due dates, tags, priorities, kanban columns, drag and drop, collapsing subtasks, dependencies between unrelated tasks.

## Behaviour

- **Subtasks:** any task can have subtasks, to any depth. A task can't be ticked until all its subtasks are done. Unticking a subtask, or adding an unfinished one, reopens the tasks above it.
- **Popup:** Ctrl+Alt+N by default, changeable in Editor Settings > Shortcuts. Fields: title, notes, "Subtask of". Enter adds and closes; Shift+Enter adds and starts another.
- **Tab:** an indented list. Each row has a checkbox, "+" (add a subtask), Edit and Delete. Finished tasks can be hidden.
- **Undo:** every change goes through the editor's own undo history.
- **Saving:** `res://todo_list.txt`, JSON text with a version number and a list of migration steps. It's a `.txt` file so exports skip it. Changes made outside the editor (such as a Git pull) are picked up. A file that can't be read is never overwritten.

## Approaches

1. **New addon (picked).** Does exactly what's needed, and its scenes can be restyled in the editor.
2. **Extend GDTask.** Has subtasks, but no "done" state, and it's one 1,600-line script that saves inside its own addon folder.
3. **Use Godoban or Kanban Tasks.** Main-screen tabs, but kanban boards without nested subtasks.

## Parts

| File | Job |
|---|---|
| `plugin.gd` | Connects the tab, popup, shortcut and undo history |
| `todo_store.gd`, `todo_task.gd` | Task rules, saving and loading; no UI |
| `todo_tab.tscn` / `.gd` | The tab |
| `todo_row.tscn` / `.gd` | One task in the list |
| `task_popup.tscn` / `.gd` | The add/edit popup |
| `tests/test_todo_store.gd` | Headless tests for the rules |
