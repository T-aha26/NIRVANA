@tool
extends Node2D
## One piece of walkable floor. The course builds the walls around it.
## Editor: flat preview. Game: isometric. Give "tuile" an isometric tile to texture it.

@export var taille := Vector2(240, 240):
	set(value):
		taille = value
		queue_redraw()
@export var tuile: Texture2D:
	set(value):
		tuile = value
		queue_redraw()

var rect_plat: Rect2


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	rect_plat = Rect2(position - taille / 2.0, taille)
	position = Iso.project(position)
	z_index = -2
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _draw() -> void:
	if $Sprite.texture != null:
		return
	if tuile != null and not Engine.is_editor_hint():
		_dessiner_tuiles()
		return
	var couleur := Color(0.28, 0.28, 0.28)
	if Engine.is_editor_hint():
		draw_rect(Rect2(-taille / 2.0, taille), couleur)
	else:
		draw_colored_polygon(Iso.diamond(Rect2(-taille / 2.0, taille)), couleur)


func _dessiner_tuiles() -> void:
	# Une tuile iso de largeur L correspond a un carre plat de L / (2 * SCALE)
	var pas := tuile.get_width() / (2.0 * Iso.SCALE)
	var nx := ceili(taille.x / pas)
	var ny := ceili(taille.y / pas)
	for i in nx:
		for j in ny:
			var u := -taille.x / 2.0 + (i + 0.5) * pas
			var v := -taille.y / 2.0 + (j + 0.5) * pas
			var centre := Iso.offset(Vector2(u, v))
			draw_texture(tuile, centre - tuile.get_size() / 2.0)
