class_name Lieu
extends Node2D
## Scene de base d'un lieu : un ecran fixe de 1280 x 720.
## Chaque lieu du jeu est une scene qui utilise ce script.
##
## Le script gere :
##   - les murs autour de l'ecran ;
##   - le placement du joueur sur le bon repere a l'arrivee ;
##   - le dialogue d'arrivee (joue une seule fois) ;
##   - le lancement automatique du minijeu a la premiere arrivee ;
##   - une petite barre d'information (titre du lieu et objets).
##
## Reperes attendus dans la scene (noeuds nommes) :
##   Joueur  : instance de joueur.tscn
##   Depart  : Marker2D, position par defaut du joueur
##   Borne   : (facultatif) Interactif pour relancer le minijeu

@export var nom_lieu := "lieu"
@export var titre := "Lieu"
@export var couleur_fond := Color("F3EFE6")
@export var couleur_hud := Color("222E76")
@export var dialogue_arrivee := ""
@export_file("*.tscn") var minijeu_scene := ""
@export var minijeu_nom := ""
@export var taille_ecran := Vector2(1280, 720)

var _label_hud: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(couleur_fond)
	y_sort_enabled = true
	_creer_sol()
	_projeter_noeuds()
	_creer_murs()
	_creer_hud()
	_placer_joueur()
	if has_node("Borne"):
		get_node("Borne").active.connect(lancer_minijeu)
	GameState.objet_ajoute.connect(_on_objet_ajoute)
	_sequence_arrivee()


func _sequence_arrivee() -> void:
	# Attend la fin du fondu d'ouverture avant de commencer.
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	if dialogue_arrivee != "" and not GameState.a_drapeau("vu_" + nom_lieu):
		GameState.poser_drapeau("vu_" + nom_lieu)
		await Dialogue.jouer(dialogue_arrivee)
	if minijeu_scene != "" and not GameState.minijeu_tente(minijeu_nom):
		lancer_minijeu()


## Lance le minijeu du lieu (appelee a l'arrivee ou par la borne).
func lancer_minijeu() -> void:
	if minijeu_scene == "" or Dialogue.actif or Transition.occupe:
		return
	if GameState.minijeu_reussi(minijeu_nom):
		Dialogue.dire("", "Ce defi est deja reussi.")
		return
	GameState.minijeu_en_cours = minijeu_nom
	GameState.lieu_retour = scene_file_path
	Transition.aller_vers(minijeu_scene)


func _placer_joueur() -> void:
	var joueur := get_node_or_null("Joueur")
	if joueur == null:
		push_warning("Aucun noeud 'Joueur' dans ce lieu.")
		return
	var repere := GameState.point_arrivee
	if repere != "" and has_node(repere):
		joueur.position = get_node(repere).position
	elif has_node("Depart"):
		joueur.position = get_node("Depart").position
	GameState.point_arrivee = ""


func _creer_murs() -> void:
	var murs := StaticBody2D.new()
	murs.name = "Murs"
	add_child(murs)
	var contour := CollisionPolygon2D.new()
	contour.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
	contour.polygon = Iso.diamond(Rect2(Vector2.ZERO, taille_ecran))
	contour.position = Iso.ORIGIN
	murs.add_child(contour)


func _creer_sol() -> void:
	var sol := preload("res://scripts/sol.gd").new()
	sol.couleur = couleur_fond
	sol.taille = taille_ecran
	sol.z_index = -2
	add_child(sol)


func _projeter_noeuds() -> void:
	for noeud in get_children():
		if noeud is Marker2D or noeud is Area2D or noeud is CharacterBody2D:
			noeud.position = Iso.project(noeud.position)


func _creer_hud() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	_label_hud = Label.new()
	_label_hud.position = Vector2(24, 16)
	_label_hud.add_theme_font_size_override("font_size", 22)
	_label_hud.add_theme_color_override("font_color", couleur_hud)
	couche.add_child(_label_hud)
	_maj_hud()


func _maj_hud() -> void:
	var objets := ", ".join(PackedStringArray(GameState.inventaire))
	var texte := titre
	if objets != "":
		texte += "   |   Objets : " + objets
	_label_hud.text = texte


func _on_objet_ajoute(_nom: String) -> void:
	_maj_hud()
