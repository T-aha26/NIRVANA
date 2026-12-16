extends Node2D
## Draws the isometric floor as a grid of diamond tiles.

const TILE := 80.0

var couleur := Color.WHITE
var taille := Vector2(1280, 720)


func _draw() -> void:
	for x in int(taille.x / TILE):
		for y in int(taille.y / TILE):
			var points := Iso.diamond(Rect2(x * TILE, y * TILE, TILE, TILE))
			for i in points.size():
				points[i] += Iso.ORIGIN
			var teinte := 0.06 if (x + y) % 2 == 0 else 0.11
			draw_colored_polygon(points, couleur.darkened(teinte))
