# Todo List

A todo list inside the Godot editor, with nested subtasks, tags, and a shortcut for adding tasks from anywhere. Made for and tested with Godot 4.8.

## Setting it up

1. Copy the `todo_list` folder into your project's `addons` folder.
2. Open **Project > Project Settings > Plugins** and turn on **Todo List**.

A **Todo** tab appears beside 2D, 3D and Script.

**Updating:** copy the new files over the old ones, then use **Project > Reload Current Project**. Without the reload, the open editor mixes old and new files and shows errors.

## Using it

### Adding tasks

Press **Ctrl+Alt+N**, or **Add task** in the Todo tab.

| In the popup | What it does |
|---|---|
| **Enter** | Adds the task and stays open for the next one |
| **×** in the tag box | Clears the tag, which otherwise stays for the next task |
| **Escape** | Closes the popup |

The tag is optional. To change the shortcut, open **Editor > Editor Settings > Shortcuts** and search for "todo".

### Working with the list

| To | Do this |
|---|---|
| Finish a task | Tick its checkbox. A task with subtasks can only be ticked once they're all done. |
| Add subtasks | Press **+** on the task |
| Turn a task into a subtask | Drag it onto another task |
| Move a subtask back to the top level | Drag it onto empty space in the list |
| Edit a task | Press the pencil, or double-click the title. The popup closes when you save. |
| Delete a task and its subtasks | Press the bin |
| Hide or show subtasks | Press the arrow beside the task |
| Show one tag | Pick it in the dropdown. Parents of matching tasks stay visible, dimmed. |
| Hide finished tasks | Turn on **Hide finished** |
| Undo or redo | **Ctrl+Z** / **Ctrl+Shift+Z** |

In a narrow sidebar, the **+**, edit and delete buttons are in the **⋮** menu on each task.

As you scroll, the parents of the task at the top stay pinned above the list.

### Moving the dock

Right-click the **Todo** tab, or use the **⋮** menu at the top of a sidebar, to move it to another sidebar, the bottom panel, or its own window (**Make Floating**). Godot remembers where you put it.

## Good to know

- **Undo is shared with the editor.** Ctrl+Z in another tab can undo a recent todo change.
- **Unticking a subtask reopens its parents.** So does adding an unfinished subtask.
- **New tasks can be hidden by the tag filter.** If a task you added doesn't show up, set the dropdown back to **All tags**.
- **The shortcut needs the main editor window or the floating Todo window.** It may not work from other floating windows, such as a separate script editor.

## How it works

### Where things are saved

- **Tasks** are in `todo_list.txt`, in the project's folder. Commit it to share the list through Git. Exports skip `.txt` files, so it doesn't ship with the game unless an export preset's filter includes it.
- **Which tasks are collapsed** is saved in the editor's own settings on your computer, so it doesn't affect anyone else.

The file is plain JSON text:

```json
{
	"version": 2,
	"tasks": [
		{
			"id": "59db2b83d019cafb",
			"title": "Main menu",
			"tag": "ui",
			"done": false,
			"subtasks": []
		}
	]
}
```

Changes made outside the editor, such as a Git pull, are loaded when you come back to the window. If the file can't be read, for example because of a merge conflict, the tab shows an error and won't save over it until it's fixed.

### The files

| File | Job |
|---|---|
| `plugin.gd` | Connects everything: the dock, popup, shortcut, saving and undo |
| `todo_store.gd` | Holds the list, enforces the rules, loads and saves the file |
| `todo_task.gd` | One task and its subtasks |
| `todo_filter.gd` | Decides which tasks are shown |
| `todo_dock.tscn` | The dock: its title, starting place and where it may go |
| `todo_tab.tscn` / `.gd` | What the dock shows: the toolbar and list |
| `todo_row.tscn` / `.gd` | One task in the list |
| `task_popup.tscn` / `.gd` | The popup |
| `tests/test_todo_store.gd` | Tests for the rules and the filter |

Every change follows the same path:

1. The list or popup sends a signal saying what was clicked or typed.
2. `plugin.gd` asks `TodoStore` to make the change, saves the file, and adds an undo step.
3. `TodoStore` sends `changed`, and the list redraws.

### Changing how it looks

Edit the `.tscn` files in the editor, then reload the project. Settings such as the indent and the width at which rows become compact are in the Inspector on the root of `todo_row.tscn`. The rows are created by code, one per task, and their icons come from the editor's theme.

### Using it from your own code

`TodoStore` works in any editor script:

```gdscript
var store := TodoStore.new()
store.load_file()
var menu_id := store.add_task("Main menu", "ui")
store.add_task("Draw the logo", "art", menu_id) # A subtask of "Main menu".
store.save_file()
```

The open list picks up the change when you come back to the editor window or open the Todo tab. These changes can't be undone with Ctrl+Z. Everything your code can use is in the "For your code" section of each script.

### Changing the file format

Saved lists need to keep opening, so when you change what's saved:

1. Raise `_FILE_VERSION` in `todo_store.gd` by one.
2. Add a function to `_migration_steps` that upgrades the previous version.
3. Give any new field a default in `TodoTask._from_data`.

### Running the tests

From a project that has the addon and has been opened in Godot once:

```
godot --headless --script res://addons/todo_list/tests/test_todo_store.gd
```
