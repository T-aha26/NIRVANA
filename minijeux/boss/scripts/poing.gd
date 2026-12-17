extends Node2D
## The boss fist: countdown on the ground, impact, then the hand stays a moment.
## Give "Sprite" a texture to replace the grey box of the hand.

signal touche
signal termine

enum Etat { CACHE, COMPTE, AU_SOL }

const RAYON := 127.5  # 255 px wide hit zone

@export var compte_a_rebours := 1.5
@export var duree_main := 2.0

var etat := Etat.CACHE
var centre_plat: Vector2
var _temps := 0.0


func _ready() -> void:
	visible = false
	$Sprite.visible = false


## Aims at a flat position. The zone does not move afterwards.
func frapper(cible: Vector2) -> void:
	centre_plat = cible
	position = Iso.project(cible)
	etat = Etat.COMPTE
	_temps = compte_a_rebours
	visible = true
	queue_redraw()


func avancer(delta: float, joueur_plat: Vector2) -> void:
	if etat == Etat.CACHE:
		return
	_temps -= delta
	queue_redraw()
	if _temps > 0.0:
		return
	if etat == Etat.COMPTE:
		etat = Etat.AU_SOL
		_temps = duree_main
		$Sprite.visible = true
		if joueur_plat.distance_to(centre_plat) <= RAYON:
			touche.emit()
	else:
		relever()


func relever() -> void:
	etat = Etat.CACHE
	visible = false
	$Sprite.visible = false
	termine.emit()


func _draw() -> void:
	var zone := PackedVector2Array()
	for i in 48:
		zone.append(Iso.offset(Vector2.from_angle(TAU * i / 48.0) * RAYON))
	draw_colored_polygon(zone, Color(0.98, 0.23, 0.0, 0.35))
	if etat == Etat.COMPTE:
		draw_string(ThemeDB.fallback_font, Vector2(-24, -20), "%.1f" % maxf(_temps, 0.0),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 40)
		return
	if $Sprite.texture != null:
		return
	var bas := Iso.diamond(Rect2(-70, -70, 140, 140))
	var haut := bas.duplicate()
	for i in haut.size():
		haut[i] += Vector2(0, -50)
	draw_colored_polygon(PackedVector2Array([bas[3], bas[2], haut[2], haut[3]]), Color(0.5, 0.5, 0.5))
	draw_colored_polygon(PackedVector2Array([bas[2], bas[1], haut[1], haut[2]]), Color(0.4, 0.4, 0.4))
	draw_colored_polygon(haut, Color(0.65, 0.65, 0.65))
