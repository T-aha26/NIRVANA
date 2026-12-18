
extends Node2D
## Ecran de fin : dialogue, titre et bouton pour recommencer.

const TITRES := {
	"defaite": "Game Over",
	"sacrifice": "FIN — LE SACRIFICE",
	"victoire": "FIN — LA VÉRITABLE VICTOIRE"
}

const DIALOGUES := {
	"defaite": "defaite_finale",
	"sacrifice": "fin_sacrifice",
	"victoire": "fin_victoire"
}


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color.BLACK)

	while Transition.occupe:
		await get_tree().process_frame

	var issue: String = GameState.fin
	var dialogue: String = DIALOGUES.get(issue, "defaite_finale")
	await Dialogue.jouer(dialogue)

	var boite := VBoxContainer.new()
	boite.position = Vector2(340, 240)
	boite.size = Vector2(600, 200)
	boite.add_theme_constant_override("separation", 40)
	add_child(boite)

	var titre := Label.new()
	titre.text = TITRES.get(issue, "Game Over")
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 40)
	boite.add_child(titre)

	var bouton := Button.new()
	bouton.text = "Recommencer"
	bouton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bouton.pressed.connect(func() -> void:
		GameState.reinitialiser()
		Transition.aller_vers("res://scenes/couloir.tscn")
	)
	boite.add_child(bouton)
