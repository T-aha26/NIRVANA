@tool
extends Area2D
## Hidden until a pressure plate calls lancer(). Flies once to "Fin", then disappears.

@export var vitesse := 400.0
@export var taille := Vector2(150, 100):
	set(value):
		taille = value
		queue_redraw()
@export var hauteur := 40.0

var _actif := false
var _depart: Vector2
var _fin: Vector2
var _plat: Vector2


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_depart = position
	_fin = position + $Fin.position
	_plat = position
	position = Iso.project(_plat)
	visible = false
	var forme := ConvexPolygonShape2D.new()
	forme.points = Iso.diamond(Rect2(-taille / 2.0, taille))
	$Forme.shape = forme
	queue_redraw()


func lancer() -> void:
	_actif = true
	visible = true


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		queue_redraw()
		return
	if not _actif or Transition.occupe:
		return
	_plat = _plat.move_toward(_fin, vitesse * delta)
	position = Iso.project(_plat)
	for corps in get_overlapping_bodies():
		if corps.has_method("toucher"):
			corps.toucher()
	if _plat == _fin:
		_actif = false
		visible = false


func _draw() -> void:
	var rect := Rect2(-taille / 2.0, taille)
	if Engine.is_editor_hint():
		if $Sprite.texture == null:
			draw_rect(rect, Color(0.9, 0.2, 0.2, 0.8))
		draw_line(Vector2.ZERO, $Fin.position, Color.BLACK, 4.0)
		draw_circle($Fin.position, 10.0, Color.BLACK)
		draw_string(ThemeDB.fallback_font, Vector2(-20, 10), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 32)
		return
	if $Sprite.texture != null:
		return
	var bas := Iso.diamond(rect)
	var haut := bas.duplicate()
	for i in haut.size():
		haut[i] += Vector2(0, -hauteur)
	draw_colored_polygon(PackedVector2Array([bas[3], bas[2], haut[2], haut[3]]), Color(0.7, 0.7, 0.7))
	draw_colored_polygon(PackedVector2Array([bas[2], bas[1], haut[1], haut[2]]), Color(0.55, 0.55, 0.55))
	draw_colored_polygon(haut, Color(0.9, 0.9, 0.9))
