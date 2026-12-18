extends Node
# RÈGLES — DOMINGO EN FUEGO
# Main cliquée au bon moment : éliminée (+1). Trop tôt ou trop tard : repoussée.
# Main arrivée à la bougie : -1 PV. Braise cliquée : -1 PV.
# Braise arrivée à la bougie : toutes les mains sont repoussées.

@export var cible: PackedScene   # la main
@export var piege: PackedScene   # la braise
@export var part_braises := 0.15
@export var delai_depart := 1.2
@export var delai_min := 0.6
@export var vie_depart := 2.5
@export var vie_min := 1.4
## Nombre maximum de mains à l'écran en même temps.
@export var max_mains := 6

const CENTRE := Vector2(480, 360)
const RAYON_APPARITION := 400.0
const LARGEUR_BARRE := 400.0

@onready var main = get_parent()
var duree_vie := 0.0

var obscurite: ColorRect
var mat_obscurite: ShaderMaterial
var rayon_actuel := 700.0
var base_actuel := 0.0

var flash := 0.0
var tween_barre: Tween

func creer_obscurite():
	var sh = Shader.new()
	sh.code = """
shader_type canvas_item;
uniform vec2 centre = vec2(480.0, 360.0);
uniform float rayon = 700.0;
uniform float douceur = 220.0;
uniform float opacite = 0.92;
uniform float base = 0.0;
void fragment() {
	float d = distance(UV * vec2(960.0, 720.0), centre);
	float a = smoothstep(rayon, rayon + douceur, d) * opacite;
	COLOR = vec4(0.0, 0.0, 0.0, max(a, base));
}
"""
	mat_obscurite = ShaderMaterial.new()
	mat_obscurite.shader = sh
	obscurite = ColorRect.new()
	obscurite.size = Vector2(960, 720)
	obscurite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	obscurite.material = mat_obscurite
	main.add_child.call_deferred(obscurite)
	
func _ready():
	duree_vie = vie_depart
	$Apparition.wait_time = delai_depart
	$Apparition.timeout.connect(faire_apparaitre)
	$Apparition.start()
	creer_obscurite()


func _process(delta):
	maj_barre()
	flash = max(0.0, flash - delta * 1.2)
	if obscurite:
		var ratio_pv = clamp(float(main.vies) / main.vies_depart, 0.0, 1.0)
		var temps_ecoule = 1.0 - main.get_node("Chrono").time_left / main.duree_partie
		var lumiere = ratio_pv * lerp(1.0, 0.4, clamp(temps_ecoule, 0.0, 1.0))
		lumiere = clamp(lumiere + flash * 0.8, 0.0, 1.0)
		var rayon_voulu = lerp(120.0, 700.0, lumiere) + sin(Time.get_ticks_msec() / 130.0) * 8.0
		var base_voulue = (1.0 - lumiere) * 0.45
		rayon_actuel = lerp(rayon_actuel, rayon_voulu, 0.08)
		base_actuel = lerp(base_actuel, base_voulue, 0.08)
		mat_obscurite.set_shader_parameter("rayon", rayon_actuel)
		mat_obscurite.set_shader_parameter("base", base_actuel)


func faire_apparaitre():
	var est_braise = randf() < part_braises
	if not est_braise and get_tree().get_nodes_in_group("mains").size() >= max_mains:
		return
	var e = (piege if est_braise else cible).instantiate()
	e.position = CENTRE + Vector2.from_angle(randf() * TAU) * RAYON_APPARITION
	e.duree_vie = duree_vie
	if est_braise:
		e.clique.connect(_on_braise_cliquee)
		e.expire.connect(_on_braise_arrivee)
	else:
		e.clique.connect(_on_main_cliquee)
		e.expire.connect(_on_main_arrivee)
	main.get_node("Elements").add_child(e)
	duree_vie = max(vie_min, duree_vie - 0.03)
	$Apparition.wait_time = max(delai_min, $Apparition.wait_time - 0.02)


func _on_main_cliquee(e):
	if e.est_parfaite():
		main.gagner(1, e.position)
		e.queue_free()
	else:
		e.repousser()
		e.flasher()
		main.retour_repousse(e.position)


func _on_main_arrivee(e):
	main.perdre_vie(e.position)
	maj_barre()


func _on_braise_cliquee(e):
	main.perdre_vie(e.position)
	maj_barre()
	e.queue_free()


func _on_braise_arrivee(e):
	for m in get_tree().get_nodes_in_group("mains"):
		m.repousser(1.0)
		m.blesser()
		flash = 1.0
	main.retour_braise(e.position)
	
	
func maj_barre():
	var barre = main.get_node_or_null("HUD/BarrePV")
	if barre == null:
		return

	var ratio = clamp(
		float(main.vies) / main.vies_depart,
		0.0,
		1.0
	)

	# Largeur correspondant aux PV restants.
	var largeur = LARGEUR_BARRE * ratio

	# Couleur selon les PV restants.
	var couleur = Color("8B526F")

	if ratio <= 0.25:
		couleur = Color("E53935") # Rouge : danger
	elif ratio <= 0.50:
		couleur = Color("F2A71B") # Orange : attention

	# Évite plusieurs animations simultanées.
	if tween_barre and tween_barre.is_running():
		tween_barre.kill()

	# Animation fluide de la barre.
	tween_barre = create_tween()
	tween_barre.set_parallel(true)

	tween_barre.tween_property(
		barre,
		"size",
		Vector2(largeur, barre.size.y),
		0.3
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween_barre.tween_property(
		barre,
		"color",
		couleur,
		0.3
	)
