# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Project

"Pocket Wizards", a Godot **4.8** GDScript game (GL Compatibility, portrait 720x1280, phone-first). The main scene is `Scenes/Menus/menus.tscn`, `Scenes/main.tscn` is the spell test scene, and there are no autoloads yet.

Folder layout: see the table in `README.md`.

## Running and testing

Run every rule check (costs, lanes, damage and decks) after changing a rule. It makes its own scratch copy, and exits with 0 for pass or 1 for fail:

```bash
powershell -ExecutionPolicy Bypass -File Tools/run_rule_checks.ps1
```

When a rule is added or changed on purpose, update its group in `Scripts/Checks/`. A new group extends `RuleCheckGroup` and needs a node in `Scenes/Checks/rule_checks.tscn`.

Godot 4.8 is the Steam copy:

```bash
"/c/Program Files (x86)/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe"
```

Run headless checks in a scratch copy of the project, so `--import` and `.uid` changes don't land in the repo.

## Conventions

- File names are `snake_case`; folder names are Title Case.
- Reach files by `uid://` or `class_name`, not hard-coded paths. Commit `.uid` and `.import` files.
- Build visible content in scenes and resources, not from code at runtime.
- `GODOT_VERSION` in `.github/workflows/deploy-web.yml` must match the editor version.
