extends RuntimeSpellParent
class_name BallSpell


func _on_hitbox_body_entered(body: Node2D) -> void:
	if (body == self):
		return

	if (body is RuntimeSpellParent):
		on_spell_collision(body as RuntimeSpellParent)
	elif (body.owner is Player):
		on_player_collision(body.owner as Player)
