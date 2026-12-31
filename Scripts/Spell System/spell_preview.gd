class_name SpellPreview
## Reads what a menu needs to show about a spell, without casting it.
##
## [codeblock]
## var stats := SpellPreview.get_stats(spell)
## sprite.texture = SpellPreview.get_sprite(spell.base_spell_scene)
## [/codeblock]

#region For your code

## Returns the stats [param spell] would have when cast: its base's stats plus the
## bonuses of every component. The result is a copy, so changing it is safe.
static func get_stats(spell: SpellResource) -> SpellStatBlock:
	var base_spell: RuntimeSpellParent = spell.base_spell_scene.instantiate()
	var stats: SpellStatBlock = base_spell.stats.duplicate()
	base_spell.free()

	for component in spell.components:
		if component.stat_mods:
			stats.add(component.stat_mods)
	return stats


## Returns the sprite of [param base_spell_scene], taken from its node called
## "Visual". Returns null if the scene has no Sprite2D with that name.
static func get_sprite(base_spell_scene: PackedScene) -> Texture2D:
	var base_spell := base_spell_scene.instantiate()
	var visual := base_spell.get_node_or_null(^"Visual") as Sprite2D
	var texture: Texture2D = visual.texture if visual else null
	base_spell.free()
	return texture

#endregion
