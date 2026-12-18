extends Node2D
## The boss fist: countdown on the ground, impact, then the hand stays a moment.
## Give "Sprite" a texture to replace the grey box of the hand.

signal touche
signal termine
signal impact

enum Etat { CACHE, COMPTE, AU_SOL }

const RAYON := 127.5  # 255 px wide hit zone

@export var compte_a_rebours := 1.5
@export var duree_main := 2.0

var etat := Etat.CACHE
var centre_plat: Vector2
var _temps := 0.0
var _echelle_sprite := Vector2.ONE
var _son_charge: AudioStreamPlayer
var _charge_audio_lancee := false

func _ready() -> void:
	_echelle_sprite = $Sprite.scale
	visible = false
	$Sprite.visible = false
	_son_charge = get_node_or_null("../SonEnergyCharge") as AudioStreamPlayer

## Aims at a flat position. The zone does not move afterwards.
func frapper(cible: Vector2) -> void:
	centre_plat = cible
	position = Iso.project(cible)
	etat = Etat.COMPTE
	_temps = compte_a_rebours
	visible = true
	if _son_charge:
		_son_charge.volume_db = -20.0
		_son_charge.play()
		_charge_audio_lancee = true

	queue_redraw()


func avancer(delta: float, joueur_plat: Vector2) -> void:
	if etat == Etat.CACHE:
		return
	_temps -= delta
	
	if etat == Etat.COMPTE and _son_charge:
		var progression = 1.0 - clampf(_temps / compte_a_rebours, 0.0, 1.0)

		_son_charge.volume_db = lerpf(-20.0, 0.0, progression)
	
	queue_redraw()
	if _temps > 0.0:
		return
	if etat == Etat.COMPTE:
		etat = Etat.AU_SOL
		_temps = duree_main
		$Sprite.visible = true
		# La main s'ecrase : elle est ecrasee puis reprend sa forme.
		$Sprite.scale = _echelle_sprite * Vector2(1.4, 0.6)
		$Sprite.create_tween().tween_property($Sprite, "scale", _echelle_sprite, 0.25) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if _son_charge:
			_son_charge.stop()
			_charge_audio_lancee = false
		
		
		effet_impact()
		impact.emit()
		if joueur_plat.distance_to(centre_plat) <= RAYON: touche.emit()
	else:
		relever()


func relever() -> void:
	etat = Etat.CACHE
	visible = false
	$Sprite.visible = false
	termine.emit()


func _zone(r: float) -> PackedVector2Array:
	var zone := PackedVector2Array()
	for i in 48:
		zone.append(Iso.offset(Vector2.from_angle(TAU * i / 48.0) * r))
	return zone


func _draw() -> void:
	# f : 0 au debut du compte a rebours, 1 a l'impact.
	var f := 1.0 - clampf(_temps / compte_a_rebours, 0.0, 1.0) if etat == Etat.COMPTE else 1.0
	var alerte := 0.12 * sin(Time.get_ticks_msec() / 55.0) if f > 0.65 and etat == Etat.COMPTE else 0.0
	draw_colored_polygon(_zone(RAYON), Color(0.98, 0.23, 0.0, 0.15 + 0.25 * f + alerte))
	if etat == Etat.COMPTE:
		# La zone se remplit : quand elle est pleine, la main tombe.
		draw_colored_polygon(_zone(RAYON * f), Color(1.0, 0.1, 0.0, 0.45))
		var contour := _zone(RAYON)
		contour.append(contour[0])
		draw_polyline(contour, Color(1, 1, 1, 0.5 + f * 0.4), 3.0)
		var couleur := Color(1, 0.25, 0.2) if _temps < 0.5 else Color.WHITE
		draw_string(ThemeDB.fallback_font, Vector2(-24, -20), "%.1f" % maxf(_temps, 0.0),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 40, couleur)
		return
	if $Sprite.texture != null:
		return
	var bas := Iso.diamond(Rect2(-70, -70, 140, 140))
	var haut := bas.duplicate()
	for i in haut.size():
		haut[i] += Vector2(0, -50)
	draw_colored_polygon(PackedVector2Array([bas[3], bas[2], haut[2], haut[3]]), Color(0.5, 0.5, 0.5))
	draw_colored_polygon(PackedVector2Array([bas[2], bas[1], haut[1], haut[2]]), Color(0.4, 0.4, 0.4))
	draw_colored_polygon(haut, Color(0.65, 0.65, 0.65))
	
func effet_impact() -> void:
	var particules := CPUParticles2D.new()
	get_tree().current_scene.add_child(particules)

	var image := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	particules.texture = ImageTexture.create_from_image(image)

	particules.global_position = global_position
	particules.z_index = 100
	particules.amount = 35
	particules.lifetime = 0.5
	particules.one_shot = true
	particules.explosiveness = 1.0
	particules.direction = Vector2.RIGHT
	particules.spread = 180.0
	particules.gravity = Vector2(0, 180)
	particules.initial_velocity_min = 60.0
	particules.initial_velocity_max = 150.0
	particules.scale_amount_min = 2.0
	particules.scale_amount_max = 6.0
	particules.color = Color(0.75, 0.65, 0.5, 0.8)
	particules.emitting = true

	await particules.finished
	particules.queue_free()
