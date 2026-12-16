@tool
extends Area2D
## The finish zone.
## Editor: flat preview. Game: isometric. Give "Sprite" a texture to replace the grey box.

@export var taille := Vector2(240, 160):
	set(value):
		taille = value
		queue_redraw()

signal atteinte


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	position = Iso.project(position)
	z_index = -1
	var forme := ConvexPolygonShape2D.new()
	forme.points = Iso.diamond(Rect2(-taille / 2.0, taille))
	$Forme.shape = forme
	#body_entered.connect(func(_corps: Node2D) -> void: atteinte.emit())
	#queue_redraw()
	body_entered.connect(func(corps: Node2D) -> void:
		if corps.has_method("toucher"):
			atteinte.emit())
	queue_redraw()
func _draw() -> void:
	if $Sprite.texture != null:
		return
	var couleur := Color(0.6, 0.6, 0.6)
	if Engine.is_editor_hint():
		draw_rect(Rect2(-taille / 2.0, taille), couleur)
	else:
		draw_colored_polygon(Iso.diamond(Rect2(-taille / 2.0, taille)), couleur)
