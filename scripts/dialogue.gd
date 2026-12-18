extends CanvasLayer
## Boite de dialogue globale (autoload 'Dialogue').
##
## Usage :
##   await Dialogue.jouer("id_du_dialogue")        # lit res://dialogues/dialogues.json
##   await Dialogue.dire("Nom", "Une replique")    # replique rapide, sans fichier
##
## Les repliques se modifient dans dialogues/dialogues.json, sans toucher au code.

signal dialogue_fini

const FICHIER := "res://dialogues/dialogues.json"

## Vrai pendant qu'un dialogue est affiche : le joueur ne peut pas bouger.
var actif := false

var _donnees: Dictionary = {}
var _lignes: Array = []
var _index := 0
var _effets: Dictionary = {}
var _panneau: Control
var _plaque: TextureRect
var _label_nom: Label
var _label_texte: Label
var _tween: Tween
var _portrait: TextureRect


func _ready() -> void:
	layer = 50
	_charger()
	_construire()
	_panneau.visible = false


func jouer(id: String) -> void:
	if not _donnees.has(id):
		push_warning("Dialogue introuvable : " + id)
		return
	var d: Dictionary = _donnees[id]
	await _jouer_donnees(d.get("nom", ""), d.get("lignes", []), d)


func dire(nom: String, texte: String) -> void:
	await _jouer_donnees(nom, [texte], {})


func _jouer_donnees(nom: String, lignes: Array, effets: Dictionary) -> void:
	if actif or lignes.is_empty():
		return
	actif = true
	_lignes = lignes
	_effets = effets
	_index = 0
	_label_nom.text = nom
	_plaque.visible = nom != ""
	_actualiser_portrait(nom)
	_panneau.visible = true
	_afficher_ligne()
	await dialogue_fini


func _afficher_ligne() -> void:
	# Une replique est un texte, ou ["Nom", "texte"] pour changer de personnage.
	var ligne = _lignes[_index]
	if ligne is Array:
		_label_nom.text = str(ligne[0])
		_label_nom.visible = true
		_actualiser_portrait(str(ligne[0]))
		ligne = ligne[1]
	var texte := str(ligne)
	_label_texte.text = texte
	_label_texte.visible_ratio = 0.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_label_texte, "visible_ratio", 1.0, maxf(0.2, texte.length() * 0.02))


func _input(event: InputEvent) -> void:
	if not actif:
		return
	if event.is_action_pressed("interagir"):
		get_viewport().set_input_as_handled()
		if _label_texte.visible_ratio < 1.0:
			_tween.kill()
			_label_texte.visible_ratio = 1.0
		else:
			_index += 1
			if _index >= _lignes.size():
				_terminer()
			else:
				_afficher_ligne()


func _terminer() -> void:
	_panneau.visible = false
	actif = false
	# Effets facultatifs decrits dans le fichier JSON.
	if _effets.has("pose_drapeau"):
		GameState.poser_drapeau(str(_effets["pose_drapeau"]))
	if _effets.has("donne_objet"):
		GameState.ajouter_objet(str(_effets["donne_objet"]))
	dialogue_fini.emit()


func _charger() -> void:
	if not FileAccess.file_exists(FICHIER):
		push_warning("Fichier de dialogues introuvable : " + FICHIER)
		return
	var fichier := FileAccess.open(FICHIER, FileAccess.READ)
	var resultat = JSON.parse_string(fichier.get_as_text())
	if resultat is Dictionary:
		_donnees = resultat
	else:
		push_error("dialogues.json est invalide : verifiez les virgules et les guillemets.")

func _actualiser_portrait(nom: String) -> void:
	var personnage := nom.strip_edges().to_upper()

	match personnage:
		"ZANA":
			_portrait.texture = preload("res://assets/portraits/zana.png")

		"AVELO":
			_portrait.texture = preload("res://assets/portraits/avelo.png")

		"KINAOLY":
			_portrait.texture = preload("res://assets/portraits/kinaoly.png")

		_:
			_portrait.texture = null

	_portrait.visible = _portrait.texture != null

func _construire() -> void:
	# Root: invisible control covering the whole screen
	_panneau = Control.new()
	_panneau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panneau)
	_panneau.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Dialogue box: the 1280 x 720 image, as it is
	var cadre := TextureRect.new()
	cadre.texture = preload("res://assets/interface/dialogue.png")
	cadre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cadre.position = Vector2(0, 0)
	_panneau.add_child(cadre)
	
	# Grand portrait derrière la boite de dialogue
	_portrait = TextureRect.new()
	_portrait.position = Vector2(915, 160)
	_portrait.size = Vector2(330, 530)

	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.visible = false

	# Derrière le cadre de dialogue
	_portrait.z_index = -1

	_panneau.add_child(_portrait)
	   
	# Text zone inside the box
	_label_texte = Label.new()
	_label_texte.position = Vector2(140, 552)
	_label_texte.size = Vector2(1000, 100)
	_label_texte.add_theme_font_size_override("font_size", 26)
	_label_texte.add_theme_color_override("font_color", Color.WHITE)
	_label_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panneau.add_child(_label_texte)

	# Name plate, above the box on the left
	_plaque = TextureRect.new()
	_plaque.texture = preload("res://assets/interface/nom.png")
	_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plaque.position = Vector2(92, 432)
	_panneau.add_child(_plaque)

	_label_nom = Label.new()
	_label_nom.position = Vector2(34, 33)    # left part of the plate, before the ornament
	_label_nom.size = Vector2(160, 71)
	_label_nom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_nom.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label_nom.add_theme_font_size_override("font_size", 22)
	_label_nom.add_theme_color_override("font_color", Color("222222"))
	_plaque.add_child(_label_nom)
