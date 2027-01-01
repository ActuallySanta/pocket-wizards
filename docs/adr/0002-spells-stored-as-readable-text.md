# Spells are stored as readable text

Saves, import strings and online play all use one text format: the spell's name, its base and its components, such as `Zap: bolt + speedy x2 + high`. A subspell goes in brackets, as in `Nest: spawner[ball + speedy] + sturdy`. Players can read, edit and share it. Godot's own resource files were rejected because loading one from a stranger can run code.

## Consequences

- Each base and component has an ID, and changing one breaks every saved or shared spell that uses it.
- Costs and stats are never in the text. They're looked up when a spell is read, so a balance change also changes existing decks.
- All imported text is checked as untrusted input, including text from an online opponent.
