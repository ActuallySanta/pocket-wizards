# Pocket Wizards

A game made in Godot 4.8. The project is an empty starting point for now.

## Running it from source

1. Install **Godot 4.8**, the standard build (not .NET).
2. Clone the repo:

   ```bash
   git clone https://github.com/ActuallySanta/pocket-wizards.git
   ```

3. Open Godot, choose **Import**, and select `project.godot`.
4. Press **F5** (Run Project). The main scene is `Scenes/Menus/menus.tscn`. To test spells, open `Scenes/main.tscn` and press **F6**.

The window starts in portrait (720 x 1280), like a phone.

## Folders

| Folder | What goes in it |
|---|---|
| `Globals/` | Autoload scripts |
| `Scenes/` | Scenes, with reusable pieces in `Components/` and menus in `Menus/` |
| `Scripts/` | Scripts, in folders that match `Scenes/` |
| `Resources/` | Custom resources and data (`.tres`) |
| `Themes/` | UI themes |
| `Visual/` | Sprites, icons and other art |
| `Audio/` | Music and sound effects |
| `addons/` | Editor plugins |

Empty folders hold a `.gitkeep` file so Git keeps them. Delete it once the folder has real files.

## Web build

`.github/workflows/deploy-web.yml` exports the game with the **Web** preset and publishes it to GitHub Pages. It runs only by hand, from the **Actions** tab. Pages needs a paid GitHub plan while the repo is private.
