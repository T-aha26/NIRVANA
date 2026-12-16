@tool
extends Node2D
## One piece of walkable floor. The course builds the walls around it.
## Editor: flat preview. Game: isometric. Give "Sprite" a texture to replace the grey box.

@export var taille := Vector2(240, 240):
	set(value):
		taille = value
		queue_redraw()

var rect_plat: Rect2


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	rect_plat = Rect2(position - taille / 2.0, taille)
	position = Iso.project(position)
	z_index = -2


func _draw() -> void:
	if $Sprite.texture != null:
		return
	var couleur := Color(0.28, 0.28, 0.28)
	if Engine.is_editor_hint():
		draw_rect(Rect2(-taille / 2.0, taille), couleur)
	else:
		draw_colored_polygon(Iso.diamond(Rect2(-taille / 2.0, taille)), couleur)
