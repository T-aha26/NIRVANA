class_name Feel
extends RefCounted
## Petits effets de gamefeel reutilisables (secousse, flash, texte, particules...).

const POLICE := preload("res://minijeux/tanana/polices/alagard.ttf")
static var gel := false


## Arret sur image : le jeu "fige" une fraction de seconde au moment d'un impact.
static func hitstop(arbre: SceneTree, duree := 0.06) -> void:
	if gel:
		return
	gel = true
	Engine.time_scale = 0.05
	await arbre.create_timer(duree, true, false, true).timeout
	Engine.time_scale = 1.0
	gel = false


static func secouer(cam: Camera2D, force: float, duree := 0.25) -> void:
	if cam.has_meta("sh") and cam.get_meta("sh").is_valid():
		cam.get_meta("sh").kill()
	var t := cam.create_tween()
	cam.set_meta("sh", t)
	var n := maxi(1, int(duree / 0.03))
	for i in n:
		var v := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * force * (1.0 - float(i) / n)
		t.tween_property(cam, "offset", v, 0.03)
	t.tween_property(cam, "offset", Vector2.ZERO, 0.03)


## Petit "coup de zoom" rapide, puis retour.
static func zoom_punch(cam: Camera2D, force := 0.05) -> void:
	if not cam.has_meta("zoom0"):
		cam.set_meta("zoom0", cam.zoom)
	var base: Vector2 = cam.get_meta("zoom0")
	if cam.has_meta("zp") and cam.get_meta("zp").is_valid():
		cam.get_meta("zp").kill()
	var t := cam.create_tween()
	cam.set_meta("zp", t)
	t.tween_property(cam, "zoom", base * (1.0 + force), 0.05)
	t.tween_property(cam, "zoom", base, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func flash(parent: Node, couleur: Color, alpha := 0.3, duree := 0.2) -> void:
	var couche := CanvasLayer.new()
	couche.layer = 30
	parent.add_child(couche)
	var r := ColorRect.new()
	r.color = Color(couleur, alpha)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	couche.add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var t := r.create_tween()
	t.tween_property(r, "color:a", 0.0, duree)
	t.tween_callback(couche.queue_free)


## Texte qui apparait avec un "pop", monte et s'efface.
static func texte(parent: Node, txt: String, pos: Vector2, couleur: Color, taille := 34) -> void:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_override("font", POLICE)
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	l.modulate = couleur
	l.z_index = 50
	l.position = pos - Vector2(40, 70)
	l.pivot_offset = Vector2(40, 20)
	l.scale = Vector2(1.7, 1.7)
	parent.add_child(l)
	var t := l.create_tween().set_parallel(true)
	t.tween_property(l, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "position:y", l.position.y - 55, 0.8)
	t.tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.4)
	t.chain().tween_callback(l.queue_free)


static func eclat(parent: Node, pos: Vector2, couleur: Color, n := 20, vmax := 220.0, gravite := 250.0) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = n
	p.lifetime = 0.6
	p.spread = 180.0
	p.initial_velocity_min = vmax * 0.4
	p.initial_velocity_max = vmax
	p.gravity = Vector2(0, gravite)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 6.0
	p.color = couleur
	p.z_index = 40
	parent.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


## Bandes noires de cinematique : glissent depuis le haut et le bas.
static func bandes(parent: Node, h := 80.0) -> CanvasLayer:
	var couche := CanvasLayer.new()
	couche.layer = 20
	parent.add_child(couche)
	for haut in [true, false]:
		var b := ColorRect.new()
		b.color = Color.BLACK
		b.size = Vector2(1280, h)
		b.position = Vector2(0, -h if haut else 720.0)
		couche.add_child(b)
		b.create_tween().tween_property(b, "position:y", 0.0 if haut else 720.0 - h, 0.6) \
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return couche


static func bandes_sortir(couche: CanvasLayer) -> void:
	var t := couche.create_tween().set_parallel(true)
	var b := couche.get_children()
	t.tween_property(b[0], "position:y", -b[0].size.y, 0.5)
	t.tween_property(b[1], "position:y", 720.0, 0.5)
	await t.finished
	couche.queue_free()
