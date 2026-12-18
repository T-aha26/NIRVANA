
@tool
extends Area2D

@export var vitesse := 400.0
@export var taille := Vector2(150, 100):
	set(value):
		taille = value
		queue_redraw()
@export var hauteur := 40.0

var _actif := false
var _depart: Vector2
var _fin: Vector2
var _plat: Vector2
var _temps_avant_depart := 0.0
var tween_arrivee: Tween
var trainee: CPUParticles2D
var _ancienne_position_ecran := Vector2.ZERO


func _ready() -> void:
	if Engine.is_editor_hint(): return
	_depart = position
	_fin = position + $Fin.position
	_plat = position
	position = Iso.project(_plat)
	visible = false
	var forme := ConvexPolygonShape2D.new()
	forme.points = Iso.diamond(Rect2(-taille / 2.0, taille))
	$Forme.shape = forme
	queue_redraw()


func lancer() -> void:
	if _actif: return
	_actif = true
	visible = true
	scale = Vector2.ONE
	_temps_avant_depart = 0.3
	modulate = Color("FFB45C")


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		queue_redraw()
		return
	if not _actif or Transition.occupe: return

	if _temps_avant_depart > 0.0:
		_temps_avant_depart -= delta
		if _temps_avant_depart > 0.0: return
		modulate = Color.WHITE
		get_tree().current_scene.get_node("SonPillier").play()
		_creer_trainee()

	_plat = _plat.move_toward(_fin, vitesse * delta)
	position = Iso.project(_plat)

	if is_instance_valid(trainee):
		var direction = _ancienne_position_ecran - global_position
		if direction.length() > 0.1: trainee.direction = direction.normalized()
		trainee.global_position = global_position
		_ancienne_position_ecran = global_position

	for corps in get_overlapping_bodies():
		if corps.has_method("toucher"): corps.toucher()

	if _plat.distance_to(_fin) <= maxf(1.0, vitesse * delta):
		_plat = _fin
		position = Iso.project(_fin)
		_actif = false
		get_tree().current_scene.get_node("SonImpact").play()
		_arreter_trainee()
		effet_arrivee()
		creer_poussiere()
		await tween_arrivee.finished
		visible = false
		scale = Vector2.ONE


func _creer_trainee() -> void:
	if is_instance_valid(trainee): return
	trainee = CPUParticles2D.new()
	get_tree().current_scene.add_child(trainee)
	trainee.global_position = global_position
	_ancienne_position_ecran = global_position
	trainee.emitting = false
	trainee.amount = 18
	trainee.lifetime = 0.25
	trainee.explosiveness = 0.0
	trainee.one_shot = false
	trainee.direction = Vector2.LEFT
	trainee.spread = 18.0
	trainee.gravity = Vector2.ZERO
	trainee.initial_velocity_min = 25.0
	trainee.initial_velocity_max = 55.0
	trainee.scale_amount_min = 2.0
	trainee.scale_amount_max = 4.0
	trainee.color = Color(0.72, 0.66, 0.57, 0.4)
	trainee.emitting = true


func _arreter_trainee() -> void:
	if not is_instance_valid(trainee): return
	var ancienne_trainee = trainee
	trainee = null
	ancienne_trainee.emitting = false
	_supprimer_trainee(ancienne_trainee)


func _supprimer_trainee(particules: CPUParticles2D) -> void:
	await particules.finished
	if is_instance_valid(particules): particules.queue_free()


func _draw() -> void:
	var rect := Rect2(-taille / 2.0, taille)

	if Engine.is_editor_hint():
		if $Sprite.texture == null: draw_rect(rect, Color(0.9, 0.2, 0.2, 0.8))
		draw_line(Vector2.ZERO, $Fin.position, Color.BLACK, 4.0)
		draw_circle($Fin.position, 10.0, Color.BLACK)
		draw_string(ThemeDB.fallback_font, Vector2(-20, 10), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 32)
		return

	if $Sprite.texture != null: return
	var bas := Iso.diamond(rect)
	var haut := bas.duplicate()
	for i in haut.size(): haut[i] += Vector2(0, -hauteur)

	draw_colored_polygon(PackedVector2Array([bas[3], bas[2], haut[2], haut[3]]), Color(0.7, 0.7, 0.7))
	draw_colored_polygon(PackedVector2Array([bas[2], bas[1], haut[1], haut[2]]), Color(0.55, 0.55, 0.55))
	draw_colored_polygon(haut, Color(0.9, 0.9, 0.9))


func effet_arrivee() -> void:
	if tween_arrivee and tween_arrivee.is_running(): tween_arrivee.kill()
	scale = Vector2.ONE
	tween_arrivee = create_tween()
	tween_arrivee.tween_property(self, "scale", Vector2(1.25, 0.85), 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween_arrivee.tween_property(self, "scale", Vector2(0.9, 1.12), 0.08)
	tween_arrivee.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func creer_poussiere() -> void:
	var poussiere := CPUParticles2D.new()
	get_tree().current_scene.add_child(poussiere)
	poussiere.global_position = global_position + Vector2(0, taille.y * 0.25)
	poussiere.emitting = false
	poussiere.amount = 24
	poussiere.lifetime = 0.45
	poussiere.one_shot = true
	poussiere.explosiveness = 1.0
	poussiere.direction = Vector2(0, -1)
	poussiere.spread = 75.0
	poussiere.gravity = Vector2(0, 180)
	poussiere.initial_velocity_min = 45.0
	poussiere.initial_velocity_max = 110.0
	poussiere.scale_amount_min = 2.0
	poussiere.scale_amount_max = 5.0
	poussiere.color = Color(0.65, 0.57, 0.46, 0.65)
	poussiere.emitting = true
	await poussiere.finished
	poussiere.queue_free()
