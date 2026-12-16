extends Area2D
# MAIN DE MONSTRE (et braise) : avance vers la bougie du centre.
# Pour une main, un anneau se resserre : clic quand il se ferme = parfait.

signal clique(cible)
signal expire(cible)   # l'objet a atteint la bougie

## Temps de trajet jusqu'à la bougie, en secondes.
@export var duree_vie := 2.5
## Moment du trajet (0 à 1) où l'anneau se ferme.
@export var p_ferme := 0.7
## Marge autour de ce moment pour un clic parfait.
@export var tolerance := 0.10
## Recul d'une main après un clic imparfait.
@export var recul := 0.3
@export var avec_anneau := true
## Rayon du cercle quand il est fermé (taille du cercle "parfait").
@export var rayon_ferme := 36.0
## Points de vie d'une main (la braise lui en retire 1).
@export var pv := 2
@onready var image = get_node_or_null("Image")
var tween_impact: Tween

var centre := Vector2(480, 360)
var depart := Vector2.ZERO
var p := 0.0


func _ready():
	depart = position
	if avec_anneau:
		var dir = (centre - depart).angle()
		if cos(dir) < 0.0:
			# Vient de la droite : on retourne la main pour qu'elle ne soit pas à l'envers.
			scale.x = -1.0
			rotation = dir - PI
		else:
			rotation = dir
	input_pickable = true
	input_event.connect(_on_input_event)
	if avec_anneau:
		add_to_group("mains")


func _process(delta):
	p += delta / duree_vie
	position = depart.lerp(centre, clamp(p, 0.0, 1.0))
	queue_redraw()
	if p >= 1.0:
		expire.emit(self)
		queue_free()


func _draw():
	if not avec_anneau:
		return
	var r = rayon_ferme + 90.0 * max(0.0, (p_ferme - p) / p_ferme)
	if est_parfaite():
		# C'est le moment : cercle blanc et épais.
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(1, 1, 1, 0.7), 4.0)
	elif p < p_ferme:
		# Trop tôt : cercle ambre discret.
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(0.95, 0.65, 0.1, 0.4), 3.0)
	# Trop tard : plus de cercle.


func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clique.emit(self)


func est_parfaite() -> bool:
	return abs(p - p_ferme) <= tolerance


func repousser(valeur := -1.0):
	p = max(0.0, p - (recul if valeur < 0.0 else valeur))
	
	# La main est touchée : elle flashe en rouge puis revient à la normale.
func flasher(couleur := Color(1.0, 0.25, 0.25), duree := 0.4):
	if image == null:
		return
	if tween_impact:
		tween_impact.kill()
	image.modulate = couleur
	tween_impact = create_tween()
	tween_impact.tween_interval(0.1)
	tween_impact.tween_property(image, "modulate", Color.WHITE, duree)


# La main perd 1 PV ; à zéro, elle disparaît.
func blesser():
	pv -= 1
	flasher()
	if pv <= 0:
		queue_free()
