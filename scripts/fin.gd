extends Node2D
## Ecran de fin : dialogue, puis titre et bouton pour recommencer.

const TITRES := {"survie": "Victoire", "amere": "Une victoire amere", "defaite": "Game over"}


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color.BLACK)
	while Transition.occupe:
		await get_tree().process_frame
	await Dialogue.jouer("fin_" + GameState.fin)
	var boite := VBoxContainer.new()
	boite.position = Vector2(340, 240)
	boite.size = Vector2(600, 200)
	boite.add_theme_constant_override("separation", 40)
	add_child(boite)
	var titre := Label.new()
	titre.text = TITRES[GameState.fin]
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 56)
	boite.add_child(titre)
	var bouton := Button.new()
	bouton.text = "Recommencer"
	bouton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bouton.pressed.connect(func() -> void:
		GameState.reinitialiser()
		Transition.aller_vers("res://scenes/couloir.tscn"))
	boite.add_child(bouton)
