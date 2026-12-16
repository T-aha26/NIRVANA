extends Minijeu
## Rules of the course only: walls, lives, win and lose.

@export var vies := 3


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color.BLACK)
	$Joueur.touche.connect(_on_joueur_touche)
	$Arrivee.atteinte.connect(_on_arrivee)
	_creer_murs()
	_maj_vies()


func _on_joueur_touche() -> void:
	if _termine:
		return
	vies -= 1
	_maj_vies()
	if vies <= 0:
		_finir(false)


func _on_arrivee() -> void:
	_finir(true)


func _finir(reussi: bool) -> void:
	if _termine:
		return
	for noeud in [$Joueur, $Projectiles]:
		noeud.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	terminer(reussi, vies)


func _maj_vies() -> void:
	$HUD/Vies.text = "Vies : %d" % vies


# Merges all floor pieces and puts a wall along the outline.
func _creer_murs() -> void:
	var contours: Array[PackedVector2Array] = []
	for sol in $Sols.get_children():
		var r: Rect2 = sol.rect_plat.grow(0.5)
		var forme := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y),
				r.end, Vector2(r.position.x, r.end.y)])
		var i := 0
		while i < contours.size():
			var union := Geometry2D.merge_polygons(contours[i], forme)
			var exterieurs := union.filter(func(p: PackedVector2Array) -> bool:
				return not Geometry2D.is_polygon_clockwise(p))
			if exterieurs.size() == 1:
				forme = exterieurs[0]
				contours.remove_at(i)
				i = 0
			else:
				i += 1
		contours.append(forme)

	var murs := StaticBody2D.new()
	add_child(murs)
	for contour in contours:
		var mur := CollisionPolygon2D.new()
		mur.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
		var points := PackedVector2Array()
		for p in contour:
			points.append(Iso.project(p))
		mur.polygon = points
		murs.add_child(mur)
