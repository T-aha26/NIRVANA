class_name Interactif
extends Area2D
## Objet avec lequel le joueur interagit en appuyant sur E.
## Le signal 'active' permet de brancher n'importe quelle action
## (la borne d'un minijeu, par exemple).

signal active

@export var libelle := "Borne"

## Vrai quand le joueur est a portee (mis a jour par le joueur).
var proche := false


func interagir() -> void:
	active.emit()


func set_proche(valeur: bool) -> void:
	proche = valeur
	queue_redraw()


func _draw() -> void:
	# A small cube: left face, right face, top face
	var jaune := Color("F5B700")
	draw_colored_polygon(PackedVector2Array([Vector2(-28, 0), Vector2(0, 14),
			Vector2(0, -18), Vector2(-28, -32)]), jaune.darkened(0.25))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 14), Vector2(28, 0),
			Vector2(28, -32), Vector2(0, -18)]), jaune.darkened(0.4))
	draw_colored_polygon(PackedVector2Array([Vector2(-28, -32), Vector2(0, -46),
			Vector2(28, -32), Vector2(0, -18)]), jaune)
	_dessiner_texte(libelle, Vector2(0, -58))
	_dessiner_invite(-90.0)


func _dessiner_texte(texte: String, position_texte: Vector2) -> void:
	draw_string(ThemeDB.fallback_font, position_texte - Vector2(60, 0), texte,
			HORIZONTAL_ALIGNMENT_CENTER, 120, 18, Color("222E76"))


func _dessiner_invite(y: float = -66.0) -> void:
	if proche:
		draw_circle(Vector2(0, y), 14, Color("222E76"))
		draw_string(ThemeDB.fallback_font, Vector2(-14, y + 6), "E",
				HORIZONTAL_ALIGNMENT_CENTER, 28, 18, Color.WHITE)
