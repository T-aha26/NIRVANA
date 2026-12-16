extends Minijeu
# MAIN — commun aux quatre genres.
# Il tient le score, les vies, le temps et la fin de partie.
# Les règles propres à votre genre sont dans regles.gd.

## Durée d'une partie, en secondes.
@export var duree_partie := 60.0
## Nombre de vies au départ.
@export var vies_depart := 4

var score := 0
var vies := 0


func _ready():
	vies = vies_depart
	_adapter_ecran()
	$Chrono.timeout.connect(fin_partie)
	$Chrono.start(duree_partie)
	maj_hud()


func _process(_delta):
	$HUD/Temps.text = str(ceili($Chrono.time_left))
	# Partie finie : Entrée pour rejouer.
	


# Appelée par regles.gd quand le joueur réussit.
func gagner(points, pos):
	score += points
	maj_hud()
	retour_succes(pos)


# Appelée par regles.gd quand le joueur échoue.
func perdre_vie(pos):
	vies -= 1
	maj_hud()
	retour_echec(pos)
	if vies <= 0:
		fin_partie()


func fin_partie():
	if _termine:
		return
	$Musique.stop()
	retour_fin()
	for noeud in [$Elements, $Regles, $Chrono]:
		noeud.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	terminer(vies > 0, score)


# The game is 960 px wide and the project 1280 px: center it with black bars.
func _adapter_ecran():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	$HUD.offset = Vector2(160, 0)
	for x in [-160, 960]:
		var bande = ColorRect.new()
		bande.color = Color.BLACK
		bande.position = Vector2(x, 0)
		bande.size = Vector2(160, 720)
		bande.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$HUD.add_child(bande)
		$HUD.move_child(bande, 0)


func maj_hud():
	$HUD/Score.text = "Score : " + str(score)
	$HUD/Vies.text = "Vies : " + str(vies)


# ===== SÉANCE 7 — RETOURS AU JOUEUR =====
# Ajoutez ici vos sons, Tweens, « +1 » et secousses (voir séance 4).
# pos = position de l'événement à l'écran.
const POLICE = preload("res://minijeux/tanana/polices/alagard.ttf")
const ACCENT = Color("F2A71B")

func retour_succes(pos):
	$SonSucces.pitch_scale = randf_range(0.9, 1.2)
	$SonSucces.play()
	afficher_texte("PARFAIT", pos, Color.WHITE)
	eclabousser(pos, Color.WHITE)

func retour_echec(pos):
	$SonEchec.pitch_scale = 1.0
	$SonEchec.play()
	afficher_texte("-1 PV", pos, Color.WHITE)
	secouer(10)

func retour_repousse(pos):
	$SonEchec.pitch_scale = 1.4
	$SonEchec.play()
	afficher_texte("RATÉ", pos, Color(0.7, 0.7, 0.7))

func retour_braise(pos):
	$SonSucces.pitch_scale = 0.6
	$SonSucces.play()
	afficher_texte("BRAISE", pos, ACCENT)
	eclabousser(pos, ACCENT)

func retour_fin():
	$SonFin.play()
	
# Un texte apparaît à l'endroit de l'événement, monte et s'efface.
func afficher_texte(texte, pos, couleur):
	var l = Label.new()
	l.text = texte
	l.add_theme_font_override("font", POLICE)
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	l.modulate = couleur
	l.position = pos + Vector2(-30, -70)
	add_child(l)
	var t = create_tween().set_parallel(true)
	var haut = l.position.y - 50
	t.tween_property(l, "position:y", haut, 0.6)
	t.tween_property(l, "modulate:a", 0.0, 0.6)
	t.chain().tween_callback(l.queue_free)


# L'écran tremble brièvement. force = amplitude en pixels.
func secouer(force):
	var t = create_tween()
	var cam = $Camera
	for i in 6:
		var dx = randf_range(-force, force)
		var dy = randf_range(-force, force)
		t.tween_property(cam, "offset", Vector2(dx, dy), 0.03)
	t.tween_property(cam, "offset", Vector2.ZERO, 0.03)


# Des particules jaillissent de pos, puis disparaissent.
func eclabousser(pos, couleur):
	var p = CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 16
	p.lifetime = 0.5
	p.spread = 180.0
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 240.0
	p.gravity = Vector2(0, 400)
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = couleur
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
