@tool
extends StaticBody2D
## A fixed obstacle.
## Editor: flat preview. Game: isometric. Give "Sprite" a texture to replace the grey box.

@export var taille := Vector2(90, 60):
	set(value):
		taille = value
		queue_redraw()
@export var hauteur := 45.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	position = Iso.project(position)
	var forme := ConvexPolygonShape2D.new()
	forme.points = Iso.diamond(Rect2(-taille / 2.0, taille))
	$Forme.shape = forme
	queue_redraw()


func _draw() -> void:
	if $Sprite.texture != null:
		return
	var couleur := Color(0.55, 0.55, 0.55)
	if Engine.is_editor_hint():
		draw_rect(Rect2(-taille / 2.0, taille), couleur)
		return
	var bas := Iso.diamond(Rect2(-taille / 2.0, taille))
	var haut := bas.duplicate()
	for i in haut.size():
		haut[i] += Vector2(0, -hauteur)
	draw_colored_polygon(PackedVector2Array([bas[3], bas[2], haut[2], haut[3]]), couleur.darkened(0.25))
	draw_colored_polygon(PackedVector2Array([bas[2], bas[1], haut[1], haut[2]]), couleur.darkened(0.45))
	draw_colored_polygon(haut, couleur)
