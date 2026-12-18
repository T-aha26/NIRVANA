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
	_creer_flash_overlay()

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
	$SonFond.stop()
	retour_fin()
	for noeud in [$Elements, $Regles, $Chrono]:
		noeud.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	terminer(vies > 0, score)


# Fin du minijeu : si toutes les vies sont perdues, c'est le game over.
func retour():
	if vies > 0:
		super()
	else:
		GameState.aller_a_la_fin("defaite")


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

# ===== RETOURS AU JOUEUR =====

const POLICE = preload("res://minijeux/tanana/polices/alagard.ttf")
const ACCENT = Color("F2A71B")
var flash_overlay: ColorRect
var tween_flash: Tween
var tween_camera: Tween

# Flash
func _creer_flash_overlay():
	flash_overlay = ColorRect.new()
	flash_overlay.position = Vector2(-160, 0)
	flash_overlay.size = Vector2(1280, 720)
	flash_overlay.color = Color(1, 1, 1, 0)
	flash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_overlay.z_index = 100

	$HUD.add_child(flash_overlay)

func flash_ecran(couleur: Color, intensite := 0.18, duree := 0.15):
	if flash_overlay == null:
		return

	if tween_flash and tween_flash.is_running():
		tween_flash.kill()

	flash_overlay.color = Color(
		couleur.r,
		couleur.g,
		couleur.b,
		intensite
	)

	tween_flash = create_tween()

	tween_flash.tween_property(
		flash_overlay,
		"color:a",
		0.0,
		duree
	).set_trans(Tween.TRANS_SINE)

# Pour les clics parfaits
func retour_succes(pos):
	$SonSucces.pitch_scale = randf_range(0.9, 1.2)
	$SonSucces.play()

	# Texte de réussite.
	afficher_texte("PARFAIT !", pos, Color.WHITE)
	# Explosion de particules.
	eclabousser(pos, Color.WHITE)
	# Flash blanc discret.
	flash_ecran(Color.WHITE, 0.12, 0.12)
	# Petite secousse pour renforcer l'impact.
	secouer(2.5)

# perte de vie
func retour_echec(pos):
	$SonEchec.pitch_scale = 1.0
	$SonEchec.play()
	afficher_texte("-1 PV", pos, Color("FF5A5F"))
	flash_ecran(Color("FF3030"), 0.22, 0.20)
	secouer(8.0)

# clics non precis
func retour_repousse(pos):
	$SonEchec.pitch_scale = 1.4
	$SonEchec.play()
	afficher_texte("RATÉ", pos, Color("D0D0D0"))
	flash_ecran(Color("E8A33B"), 0.07, 0.10)


# Braise
func retour_braise(pos):
	$SonSucces.pitch_scale = 0.6
	$SonSucces.play()
	afficher_texte("BRAISE", pos, ACCENT)
	eclabousser(pos, ACCENT)
	flash_ecran(ACCENT, 0.16, 0.18)
	secouer(3.0)
	
# Fin
func retour_fin():$SonFin.play()

# texte flottant 
func afficher_texte(texte, pos, couleur):
	var l = Label.new()
	l.text = texte
	l.add_theme_font_override("font", POLICE)
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_color_override(
		"font_outline_color",
		Color.BLACK
	)
	l.add_theme_constant_override("outline_size", 8)
	l.modulate = couleur
	l.position = pos + Vector2(-30, -70)
	add_child(l)
	var t = create_tween()
	t.set_parallel(true)
	t.tween_property(l,"position:y",l.position.y - 50,0.6)
	t.tween_property(l,"modulate:a",0.0,0.6)
	t.chain().tween_callback(l.queue_free)

# secousses 
func secouer(force):
	if tween_camera and tween_camera.is_running():
		tween_camera.kill()
	var cam = $Camera
	var position_initiale = Vector2.ZERO
	tween_camera = create_tween()
	for i in range(6):
		var decalage = Vector2(
			randf_range(-force, force),
			randf_range(-force, force)
		)
		tween_camera.tween_property(cam,"offset",position_initiale + decalage,0.025)
	tween_camera.tween_property(cam,"offset",position_initiale,0.08).set_trans(Tween.TRANS_SINE)
	
# Particules 
func eclabousser(pos, couleur):
	var particules = CPUParticles2D.new()
	particules.position = pos
	particules.one_shot = true
	particules.explosiveness = 1.0
	particules.amount = 20
	particules.lifetime = 0.45
	particules.spread = 180.0
	particules.initial_velocity_min = 100.0
	particules.initial_velocity_max = 220.0
	particules.gravity = Vector2(0, 250)
	particules.scale_amount_min = 2.0
	particules.scale_amount_max = 5.0
	particules.color = couleur
	add_child(particules)
	particules.emitting = true
	particules.finished.connect(particules.queue_free)
