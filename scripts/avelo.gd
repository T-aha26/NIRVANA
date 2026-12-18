class_name Avelo
extends Node2D
## Petite ame lumineuse (Avelo) qui suit le joueur.
## A l'arret, les Avelo se regroupent derriere Zana et tournent doucement.
## Chaque Avelo eclaire le sol sous lui (reflet).

var joueur: CharacterBody2D
var indice := 0
var total := 1

@export var hauteur := 60.0         # hauteur au-dessus des pieds de Zana
@export var ecart_arriere := 30.0    # distance derriere Zana
@export var rayon_groupe := 15.0     # taille du petit groupe
@export var vitesse_rotation := 0.8  # rotation du groupe
@export var reactivite := 5        # plus grand = suit plus vite
@export var taille_pixel := 2        # taille d'un "pixel" de l'orbe
@export var rayon := 4               # rayon de l'orbe, en pixels
@export var force_reflet := 0.4      # 0 = pas de reflet
@export var taille_reflet := 3    # taille de la tache de lumiere au sol
@export var couleur_lumiere := Color(1.0, 1.0, 1.0, 1.0)
@export var opacite_coeur := 1.0
@export var opacite_milieu := 0.65
@export var opacite_bord := 0.35
@export var distance := 15.0            # espace entre deux Avelo dans la file
@export var vitesse_transition := 1.85   # rapidité du passage groupe <-> file
var precedent: Node2D
var premier := true
var _melange := 0.0   # 0 = groupe (arrêt), 1 = file (marche)

var _pos := Vector2.ZERO
var _t := 0.0
var _lumiere: PointLight2D


func _ready() -> void:
	z_index = 2
	_pos = global_position
	# Compense l'assombrissement du noeud "Ambiance" pour que l'orbe reste blanc
	var ambiance := get_parent().get_node_or_null("Ambiance") as CanvasModulate
	if ambiance:
		self_modulate = Color(1.0 / maxf(ambiance.color.r, 0.1),
				1.0 / maxf(ambiance.color.g, 0.1),
				1.0 / maxf(ambiance.color.b, 0.1), 1.0)
	_creer_lumiere()

func _creer_lumiere() -> void:
	if force_reflet <= 0.0:
		return
	_lumiere = PointLight2D.new()
	_lumiere.texture = LumierePixel.creer(32, 5)
	_lumiere.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lumiere.color = couleur_lumiere
	_lumiere.energy = force_reflet
	_lumiere.texture_scale = taille_reflet
	_lumiere.scale = Vector2(1.0, 0.5)          # ellipse a plat, comme sur le sol
	_lumiere.position = Vector2(0, hauteur - 6) # sur le sol, sous l'orbe
	_lumiere.range_item_cull_mask = 3    # les Avelo éclairent le sol ET Zana
	add_child(_lumiere)


func _process(delta: float) -> void:
	_t += delta
	if is_instance_valid(joueur):
		var marche := joueur.velocity.length() > 10.0
		_melange = move_toward(_melange, 1.0 if marche else 0.0, vitesse_transition * delta)

		# A l'arret : petit groupe qui tourne derriere Zana
		var derriere: Vector2 = -joueur.direction_regard() * ecart_arriere
		var angle := _t * vitesse_rotation + TAU * indice / float(total)
		var orbite := Vector2(cos(angle), sin(angle) * 0.5) * rayon_groupe
		var obj_groupe := joueur.global_position + Vector2(0, -hauteur) + derriere + orbite

		# En marche : file, chacun suit celui qui le precede
		var cible := joueur.global_position + Vector2(0, -hauteur)
		if not premier and is_instance_valid(precedent):
			cible = precedent.global_position
		var obj_file := cible + (_pos - cible).normalized() * distance

		var objectif := obj_groupe.lerp(obj_file, _melange)
		var vitesse_suivi := reactivite * (1.0 - 0.12 * indice)
		_pos = _pos.lerp(objectif, 1.0 - exp(-vitesse_suivi * delta))
	global_position = _pos.round()
	if _lumiere:
		_lumiere.energy = force_reflet * (0.85 + 0.15 * sin(_t * 3.0 + indice * 2.1))
	queue_redraw()


func _draw() -> void:
	var flottement := roundf(sin(_t * 2.0 + indice * 2.1) * 4.0)
	var pulse := 0.93 + 0.07 * sin(_t * 3.0 + indice * 2.1)
	var p := float(taille_pixel)
	for x in range(-rayon, rayon + 1):
		for y in range(-rayon, rayon + 1):
			var d := Vector2(x, y).length() / float(rayon)
			if d > 1.0:
				continue
			var a := opacite_bord
			if d < 0.35:
				a = opacite_coeur
			elif d < 0.65:
				a = opacite_milieu
			draw_rect(Rect2(Vector2(x * p - p / 2.0, y * p - p / 2.0 + flottement), Vector2(p, p)),
					Color(0.97, 0.98, 1.0, a * pulse))
