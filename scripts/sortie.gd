class_name Sortie
extends Area2D
## Passage vers une autre scene. Se declenche quand le joueur entre dans la zone.
##
## destination      : scene a rejoindre (fichier .tscn)
## point_arrivee    : nom du Marker2D ou apparait le joueur dans cette scene
## drapeau_requis   : drapeau a posseder pour passer (vide = toujours ouvert)
## message_bloque   : replique affichee quand le passage est ferme

@export_file("*.tscn") var destination := ""
@export var point_arrivee := "Depart"
@export var libelle := "Sortie"
@export var drapeau_requis := ""
@export var drapeau_a_poser := ""
@export var message_bloque := "Ce passage est ferme pour le moment."
@export var taille := Vector2(160, 160)
## Si la destination est un minijeu : son nom unique.
@export var minijeu_nom := ""
@export var ferme_apres_essai := false
## Porte condamnee en permanence (ex. sortie d'un minijeu) : aucun message.
@export var toujours_ferme := false
## Si la destination est un minijeu : scene ou revenir ensuite (vide = la scene actuelle).
@export_file("*.tscn") var retour_apres_minijeu := ""


func _ready() -> void:
	var forme: CollisionShape2D = $Forme
	var losange := ConvexPolygonShape2D.new()
	losange.points = Iso.diamond(Rect2(-taille / 2.0, taille))
	forme.shape = losange
	z_index = -1
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _on_body_entered(corps: Node2D) -> void:
	if not corps.is_in_group("joueur"):
		return
	if toujours_ferme:
		return
	if drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis):
		Dialogue.dire("", message_bloque)
		return
	if destination == "":
		Dialogue.dire("", "Ce lieu reste a construire.")
		return
	if ferme_apres_essai and GameState.minijeu_tente(minijeu_nom):
		Dialogue.dire("", "Cette porte s'est refermee.")
		return
	if minijeu_nom != "":
		GameState.minijeu_en_cours = minijeu_nom
		GameState.lieu_retour = retour_apres_minijeu if retour_apres_minijeu != "" else get_tree().current_scene.scene_file_path
	if drapeau_a_poser != "":
		GameState.poser_drapeau(drapeau_a_poser)

	GameState.point_arrivee = point_arrivee
	Transition.aller_vers(destination)


func _draw() -> void:
	var points := Iso.diamond(Rect2(-taille / 2.0, taille))
	var couleur := Color("222E76") if not toujours_ferme else Color(0.35, 0.35, 0.4)
	draw_colored_polygon(points, Color(couleur, 0.18))
	points.append(points[0])
	draw_polyline(points, couleur, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(-taille.x / 2.0, 8), libelle,
			HORIZONTAL_ALIGNMENT_CENTER, taille.x, 24, couleur)
