@tool
extends Area2D
## Goes from its position to the "Fin" marker, again and again.

@export var duree := 3.0
@export_range(0.0, 1.0) var phase := 0.0

var _depart: Vector2
var _fin: Vector2
var _temps := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_depart = position
	_fin = position + $Fin.position
	_avancer()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		queue_redraw()
		return
	if Transition.occupe:
		return
	_temps += delta
	_avancer()
	for corps in get_overlapping_bodies():
		if corps.has_method("toucher"):
			corps.toucher()


func _avancer() -> void:
	var avance := fposmod(_temps / duree + phase, 1.0)
	position = Iso.project(_depart.lerp(_fin, avance))


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_line(Vector2.ZERO, $Fin.position, Color(1, 0.6, 0.2), 4.0)
	if $Sprite.texture != null:
		return
	draw_circle(Vector2(0, -16), 13.0, Color(0.9, 0.9, 0.9))
