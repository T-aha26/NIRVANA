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
@export var message_bloque := "Ce passage est ferme pour le moment."
@export var taille := Vector2(160, 160)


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
	if drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis):
		Dialogue.dire("", message_bloque)
		return
	if destination == "":
		Dialogue.dire("", "Ce lieu reste a construire.")
		return
	GameState.point_arrivee = point_arrivee
	Transition.aller_vers(destination)


func _draw() -> void:
	var points := Iso.diamond(Rect2(-taille / 2.0, taille))
	draw_colored_polygon(points, Color(0.13, 0.18, 0.46, 0.18))
	points.append(points[0])
	draw_polyline(points, Color("222E76"), 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(-taille.x / 2.0, 8), libelle,
			HORIZONTAL_ALIGNMENT_CENTER, taille.x, 24, Color("222E76"))
