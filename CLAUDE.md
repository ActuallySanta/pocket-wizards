# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Project

"Pocket Wizards", a Godot **4.8** GDScript game (GL Compatibility, portrait 720x1280, phone-first). The main scene is `Scenes/Menus/menus.tscn`, `Scenes/main.tscn` is the spell test scene, and there are no autoloads yet.

Folder layout: see the table in `README.md`.

## Running and testing

There's no test framework yet. Godot 4.8 is the Steam copy:

```bash
"/c/Program Files (x86)/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe"
```

Run headless checks in a scratch copy of the project, so `--import` and `.uid` changes don't land in the repo.

## Conventions

- File names are `snake_case`; folder names are Title Case.
- Reach files by `uid://` or `class_name`, not hard-coded paths. Commit `.uid` and `.import` files.
- Build visible content in scenes and resources, not from code at runtime.
- `GODOT_VERSION` in `.github/workflows/deploy-web.yml` must match the editor version.
