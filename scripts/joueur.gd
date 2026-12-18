class_name Joueur
extends CharacterBody2D
## Personnage controle par le joueur (vue isometrique).
## Deplacement : fleches ou ZQSD. Interaction : E, Espace ou Entree.

@export var vitesse := 240.0
@export var couleur := Color("76B729") # plus utilise, garde pour les scenes existantes
@export var nb_avelo := 5
@export var ambiance_sombre := true
@export var couleur_ambiance := Color(0.58, 0.58, 0.58, 1.0)
@export var halo_zana := 0.6
@export var taille_halo := 3.0

# Direction du regard : "front"/"back" et "left"/"right"
var _sens := "front"
var _cote := "right"

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var _son_pas: AudioStreamPlayer = get_node_or_null("SonPas")


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)
	_creer_halo()
	_creer_ambiance.call_deferred()
	_creer_avelo.call_deferred()
	sprite.light_mask = 2   # Zana ne recoit pas la lumiere de son propre halo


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
	halo.scale = Vector2(1.0, 0.5)   # halo a plat, comme sur le sol
	halo.position = Vector2(0, 0)    # centre sur les pieds
	halo.range_item_cull_mask = 1    # eclaire le sol et le mur, pas Zana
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


func _physics_process(_delta: float) -> void:
	var saisie := Vector2.ZERO
	if not (Dialogue.actif or Transition.occupe):
		saisie = Input.get_vector("gauche", "droite", "haut", "bas")

	var bouge := saisie.length() > 0.1
	if bouge:
		_mettre_a_jour_direction(saisie)
		# Halve the vertical axis to match the 2:1 isometric ratio
		var direction := Vector2(saisie.x, saisie.y * 0.5).normalized()
		velocity = direction * vitesse * 0.75 * saisie.length()
	else:
		velocity = Vector2.ZERO

	move_and_slide()
	_mettre_a_jour_animation(bouge)
	_mettre_a_jour_pas(bouge)


# Bruit de pas : joue tant que le personnage marche, s'arrete des qu'il s'immobilise.
func _mettre_a_jour_pas(bouge: bool) -> void:
	if _son_pas == null:
		return
	if bouge:
		if not _son_pas.playing:
			_son_pas.play()
	elif _son_pas.playing:
		_son_pas.stop()


# Personnage desactive (cinematique) : plus de pas.
func _notification(what: int) -> void:
	if what == NOTIFICATION_DISABLED and _son_pas != null:
		_son_pas.stop()


func _mettre_a_jour_direction(saisie: Vector2) -> void:
	# Si l'axe est a 0, on garde l'ancienne valeur
	if absf(saisie.x) > 0.1:
		_cote = "right" if saisie.x > 0.0 else "left"
	if absf(saisie.y) > 0.1:
		_sens = "back" if saisie.y < 0.0 else "front"


func _mettre_a_jour_animation(bouge: bool) -> void:
	var nom := ("walk_" if bouge else "idle_") + _sens + "_" + _cote
	# On ne relance pas l'animation si elle joue deja
	if sprite.animation != nom:
		sprite.play(nom)


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if event.is_action_pressed("interagir"):
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir"):
				get_viewport().set_input_as_handled()
				cible.interagir()
				return


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)
