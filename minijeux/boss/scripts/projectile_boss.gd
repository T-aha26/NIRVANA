extends Node2D
## One projectile: it shows up faded (warning), then crosses the arena once.
## Give "Sprite" a texture to replace the grey box.

signal touche

var _plat: Vector2
var _fin: Vector2
var _taille: Vector2
var _vitesse := 400.0
var _attente := 0.6


## Call this right after adding the projectile. Positions are flat.
func lancer(depart: Vector2, fin: Vector2, taille: Vector2, vitesse: float, attente: float) -> void:
	_plat = depart
	_fin = fin
	_taille = taille
	_vitesse = vitesse
	_attente = attente
	position = Iso.project(_plat)
	modulate.a = 0.35
	queue_redraw()


func avancer(delta: float, joueur_plat: Vector2) -> void:
	if _attente > 0.0:
		_attente -= delta
		return
	modulate.a = 1.0
	_plat = _plat.move_toward(_fin, _vitesse * delta)
	position = Iso.project(_plat)
	if Rect2(_plat - _taille / 2.0, _taille).grow(18.0).has_point(joueur_plat):
		touche.emit()
	if _plat == _fin:
		queue_free()


func _draw() -> void:
	if $Sprite.texture != null:
		return
	var bas := Iso.diamond(Rect2(-_taille / 2.0, _taille))
	var haut := bas.duplicate()
	for i in haut.size():
		haut[i] += Vector2(0, -40)
	draw_colored_polygon(PackedVector2Array([bas[3], bas[2], haut[2], haut[3]]), Color(0.7, 0.7, 0.7))
	draw_colored_polygon(PackedVector2Array([bas[2], bas[1], haut[1], haut[2]]), Color(0.55, 0.55, 0.55))
	draw_colored_polygon(haut, Color(0.9, 0.9, 0.9))
