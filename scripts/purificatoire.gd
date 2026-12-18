extends Lieu
## Salle d'eau : rencontre avec l'antagoniste, puis sa fuite.


func _sequence_arrivee() -> void:
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	if GameState.minijeu_reussi(minijeu_nom):
		if GameState.a_drapeau("mechant_parti"):
			$PnjRado.queue_free()
			$Borne.queue_free()
		else:
			await _cinematique()
	elif not GameState.a_drapeau("vu_" + nom_lieu):
		# Le defi ne demarre seul que la premiere fois (ensuite : borne).
		GameState.poser_drapeau("vu_" + nom_lieu)
		await Dialogue.jouer(dialogue_arrivee)
		lancer_minijeu()


func _cinematique() -> void:
	$Joueur.process_mode = Node.PROCESS_MODE_DISABLED
	$Borne.queue_free()
	var bandes := CanvasLayer.new()
	bandes.layer = 20
	add_child(bandes)
	for y in [0, 640]:
		var bande := ColorRect.new()
		bande.color = Color.BLACK
		bande.position = Vector2(0, y)
		bande.size = Vector2(1280, 80)
		bandes.add_child(bande)
	await Dialogue.jouer("salle_apres")
	$PnjRado/Sprite.play("walk_back_right")
	var fuite := create_tween().set_parallel(true)
	fuite.tween_property($PnjRado, "position", Iso.project(Vector2(480, 0)), 1.6)
	fuite.tween_property($PnjRado, "modulate:a", 0.0, 1.6)
	await fuite.finished
	await Dialogue.jouer("salle_fuite")
	GameState.poser_drapeau("mechant_parti")
	# Fin de la cinematique : Zana reprend la main, la porte du haut mene a la salle des portes.
	$PnjRado.queue_free()
	bandes.queue_free()
	$Joueur.process_mode = Node.PROCESS_MODE_INHERIT
