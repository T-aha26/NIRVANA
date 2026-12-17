extends Node2D
## The 720 x 720 floor and its walls, seen in isometric view.

const TAILLE := Vector2(720, 720)


func _ready() -> void:
	z_index = -2
	position = Iso.ORIGIN
	var mur := CollisionPolygon2D.new()
	mur.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
	mur.polygon = Iso.diamond(Rect2(Vector2.ZERO, TAILLE))
	$Murs.add_child(mur)


func _draw() -> void:
	for x in 4:
		for y in 4:
			var teinte := 0.26 if (x + y) % 2 == 0 else 0.30
			draw_colored_polygon(Iso.diamond(Rect2(x * 180, y * 180, 180, 180)),
					Color(teinte, teinte, teinte))
