@tool
extends CharacterBody2D
## The player in the course: movement and short invincibility after a hit.

signal touche

@export var vitesse := 190.0
@export var duree_invincible := 1.2

@export var acceleration := 900.0
@export var deceleration := 1100.0

var _invincible := 0.0
var tween_degats: Tween
var couleur_originale: Color
var tween_secousse: Tween
var offset_camera: Vector2
var _sens := "back"
var _cote := "right"

@export var nb_avelo := 5
@export var ambiance_sombre := true
@export var couleur_ambiance := Color(0.42, 0.42, 0.42, 1.0)  # plus bas = plus sombre
@export var halo_zana := 0.8
@export var taille_halo := 2.5

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	couleur_originale = modulate
	position = Iso.project(position)
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	offset_camera = $Camera.offset

	# Fluidite de la camera
	$Camera.position_smoothing_enabled = true
	$Camera.position_smoothing_speed = 6.0

	# Halo, ambiance sombre et Avelo
	add_to_group("joueur")
	_creer_halo()
	_creer_ambiance.call_deferred()
	_creer_avelo.call_deferred()
	if $Sprite is AnimatedSprite2D:
		$Sprite.light_mask = 2   # Zana ne recoit pas la lumiere de son propre halo


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or Transition.occupe:
		return
	var saisie := Input.get_vector("gauche", "droite", "haut", "bas")
	var direction := Vector2(saisie.x, saisie.y * 0.5).normalized()
	var vitesse_cible = direction * vitesse * saisie.length()

	if saisie.length() > 0.0:
		velocity = velocity.move_toward(
		vitesse_cible,
		acceleration * delta
	)
	else:
		velocity = velocity.move_toward(
		Vector2.ZERO,
		deceleration * delta
	)

	move_and_slide()
	_animer(saisie)

	if velocity.length() > 10.0:
		if not $"../SonPas".playing: $"../SonPas".play()
	elif $"../SonPas".playing:
		$"../SonPas".stop()

	_invincible = maxf(0.0, _invincible - delta)
	# Blink while invincible
	visible = _invincible <= 0.0 or int(_invincible * 12.0) % 2 == 0


# Joueur desactive (fin de course) : on coupe le bruit de pas.
func _notification(what: int) -> void:
	if what == NOTIFICATION_DISABLED and not Engine.is_editor_hint() and has_node("../SonPas"):
		$"../SonPas".stop()


func toucher() -> void:
	if _invincible > 0.0:
		return
	_invincible = duree_invincible
	effet_degats()
	effet_secousse()
	touche.emit()


func _draw() -> void:
	if $Sprite is AnimatedSprite2D:
		return
	if $Sprite.texture != null:
		return
	draw_rect(Rect2(-9, -30, 18, 30), Color("76B729"))
	draw_circle(Vector2(0, -36), 11.0, Color("76B729"))
	
func effet_degats() -> void:
	if tween_degats and tween_degats.is_running():
		tween_degats.kill()

	modulate = Color(0.806, 0.0, 0.107, 1.0)

	tween_degats = create_tween()
	tween_degats.tween_property(
		self,
		"modulate",
		couleur_originale,
		0.35
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func effet_secousse() -> void:
	if tween_secousse and tween_secousse.is_running(): tween_secousse.kill()
	$Camera.offset = offset_camera
	tween_secousse = create_tween()
	tween_secousse.tween_property($Camera, "offset", offset_camera + Vector2(6, -4), 0.04)
	tween_secousse.tween_property($Camera, "offset", offset_camera + Vector2(-5, 3), 0.04)
	tween_secousse.tween_property($Camera, "offset", offset_camera + Vector2(3, -2), 0.04)
	tween_secousse.tween_property($Camera, "offset", offset_camera, 0.08)


func _animer(saisie: Vector2) -> void:
	var sprite := $Sprite as AnimatedSprite2D
	if sprite == null:
		return
	if absf(saisie.x) > 0.1:
		_cote = "right" if saisie.x > 0.0 else "left"
	if absf(saisie.y) > 0.1:
		_sens = "back" if saisie.y < 0.0 else "front"
	var nom := ("walk_" if velocity.length() > 10.0 else "idle_") + _sens + "_" + _cote
	if sprite.animation != nom:
		sprite.play(nom)


func _creer_halo() -> void:
	if halo_zana <= 0.0 or not ambiance_sombre:
		return
	var halo := PointLight2D.new()
	halo.name = "Halo"
	halo.texture = LumierePixel.creer(64, 4)
	halo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	halo.color = Color.WHITE
	halo.energy = halo_zana
	halo.texture_scale = taille_halo
	halo.scale = Vector2(1.0, 0.5)
	halo.range_item_cull_mask = 1
	add_child(halo)


func _creer_ambiance() -> void:
	if ambiance_sombre and not get_parent().has_node("Ambiance"):
		var modulation := CanvasModulate.new()
		modulation.name = "Ambiance"
		modulation.color = couleur_ambiance
		get_parent().add_child(modulation)


func _creer_avelo() -> void:
	var precedent: Node2D = self
	for i in nb_avelo:
		var avelo := Avelo.new()
		avelo.joueur = self
		avelo.indice = i
		avelo.total = nb_avelo
		avelo.premier = (i == 0)
		avelo.precedent = precedent
		avelo.position = global_position + Vector2(0, -70)
		get_parent().add_child(avelo)
		precedent = avelo


func direction_regard() -> Vector2:
	return Vector2(1.0 if _cote == "right" else -1.0, 0.5 if _sens == "front" else -0.5).normalized()
