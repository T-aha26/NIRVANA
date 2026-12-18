extends Minijeu
## Rules of the course only: walls, lives, win and lose.

@export var vies := 3


var flash_arrivee: ColorRect
var camera: Camera2D
var offset_camera: Vector2
var tween_camera: Tween
var lecteur_audio: AudioStreamPlayer
var fin_en_cours := false

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color.BLACK)
	$Joueur.touche.connect(_on_joueur_touche)
	$Arrivee.atteinte.connect(_on_arrivee)
	camera = $Joueur/Camera
	offset_camera = camera.offset
	_creer_effets_arrivee()
	_creer_murs()
	_maj_vies()
	if has_node("StartSound"):
		$StartSound.play()


func _on_joueur_touche() -> void:
	if _termine:
		return
	if has_node("SonPunch"):
		$SonPunch.play()
	vies -= 1
	_maj_vies()
	if vies <= 0:
		_finir(false)


func _on_arrivee() -> void:
	_finir(true)


func _finir(reussi: bool) -> void:
	if _termine or fin_en_cours: return
	fin_en_cours = true

	for noeud in [$Joueur, $Projectiles]:
		noeud.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)

	if has_node("SonFond"):
		$SonFond.stop()

	if reussi:
		effet_arrivee()
		if has_node("SonVictoire"):
			$SonVictoire.play()
		await get_tree().create_timer(0.45).timeout
	else:
		if has_node("SonFin"):
			$SonFin.play()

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


func _creer_effets_arrivee():
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)

	flash_arrivee = ColorRect.new()
	flash_arrivee.color = Color(1, 1, 1, 0)
	flash_arrivee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_arrivee.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	couche.add_child(flash_arrivee)


func effet_arrivee():
	# Flash blanc
	var flash := create_tween()
	flash.tween_property(flash_arrivee, "color:a", 0.35, 0.05)
	flash.tween_property(flash_arrivee, "color:a", 0.0, 0.3)

	# Secousse de caméra
	if tween_camera and tween_camera.is_running(): tween_camera.kill()
	camera.offset = offset_camera
	tween_camera = create_tween()
	tween_camera.tween_property(camera, "offset", offset_camera + Vector2(8, -5), 0.04)
	tween_camera.tween_property(camera, "offset", offset_camera + Vector2(-6, 4), 0.04)
	tween_camera.tween_property(camera, "offset", offset_camera + Vector2(3, -2), 0.04)
	tween_camera.tween_property(camera, "offset", offset_camera, 0.12)
