extends Minijeu
## Rules of the boss fight: lives, hits, phases and order of the attacks.

@export_group("Combat")
@export var vies := 3
@export var coups_pour_gagner := 10
@export var coups_avant_phase_2 := 5
@export var duree_invincible := 1.2
@export var portee_attaque := 190.0

@export_group("Bonus")
@export var duree_bonus := 10.0
@export var degats_bonus := 3

@export_group("Salves")
@export var salves_min := 2
@export var salves_max := 3
@export var intervalle := 1.5

var _coups := 0
var _invincible := 0.0
var _salves := 0
var _attente := 1.0
var _bonus_utilise := false
var _bonus_reste := 0.0
var _vitesse_normale := 0.0

@onready var _joueur: CharacterBody2D = $Joueur
@onready var _lanceur := $Lanceur
@onready var _poing := $Poing
@onready var _camera: Camera2D = $Camera
@onready var _flash: ColorRect = $HUD/Flash

# Joue un son de la scene (SonPillier, SonImpact...). Rien si le noeud manque.
func _jouer_son(nom: String) -> void:
	var son := get_node_or_null(nom) as AudioStreamPlayer
	if son:
		son.play()



func _ready() -> void:
	RenderingServer.set_default_clear_color(Color.BLACK)

	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame

	if not GameState.a_drapeau("confrontation_finale_vue"):
		GameState.poser_drapeau("confrontation_finale_vue")
		await Dialogue.jouer("confrontation_finale")

	_creer_touche_attaque()
	_vitesse_normale = _joueur.vitesse
	_joueur.position = Iso.project(Vector2(360, 600))
	_lanceur.touche.connect(_perdre_vie)
	_poing.touche.connect(_perdre_vie)
	_poing.impact.connect(_jouer_son.bind("SonImpact"))
	_poing.termine.connect(_preparer_salves)
	_poing.impact.connect(_arreter_son_charge)

	_preparer_salves()
	_maj_hud()



func _physics_process(delta: float) -> void:
	if _termine or Transition.occupe or Dialogue.actif:
		return
	var joueur_plat := _vers_plat(_joueur.position)
	if Input.is_physical_key_pressed(KEY_P):
		_boire()
	if _bonus_reste > 0.0:
		_bonus_reste -= delta
		if _bonus_reste <= 0.0:
			_joueur.vitesse = _vitesse_normale
			_joueur.modulate = Color.WHITE
			_maj_hud()
	_invincible = maxf(0.0, _invincible - delta)
	_joueur.visible = _invincible <= 0.0 or int(_invincible * 12.0) % 2 == 0
	_lanceur.avancer(delta, joueur_plat)
	_poing.avancer(delta, joueur_plat)
	if _termine:
		return
	if Input.is_action_just_pressed("attaquer"):
		_attaquer(joueur_plat)
	_enchainer(delta, joueur_plat)


# 2 or 3 waves, then the fist once the arena is clear.
func _enchainer(delta: float, joueur_plat: Vector2) -> void:
	if _poing.etat != _poing.Etat.CACHE:
		return
	_attente -= delta
	if _salves > 0:
		if _attente <= 0.0 and _lanceur.est_vide():
			if _phase_2():
				_lanceur.salve_double()
			else:
				_lanceur.salve_simple()
			_salves -= 1
			_attente = intervalle
	elif _lanceur.est_vide():
		_poing.frapper(joueur_plat)
		_jouer_son("SonEnergyCharge")
		if _phase_2():
			_lanceur.projectile_seul()


func _preparer_salves() -> void:
	_salves = randi_range(salves_min, salves_max)
	_attente = 1.0


func _phase_2() -> bool:
	return _coups >= coups_avant_phase_2


func _attaquer(joueur_plat: Vector2) -> void:
	if _poing.etat != _poing.Etat.AU_SOL:
		return
	if joueur_plat.distance_to(_poing.centre_plat) > portee_attaque:
		return

	_jouer_son("SonAttaque")

	_coups += degats_bonus if _bonus_reste > 0.0 else 1
	_maj_hud()
	_poing.relever()

	if _coups >= coups_pour_gagner:
		_finir(true)


func _boire() -> void:
	if _bonus_utilise or not GameState.minijeu_reussi("course"):
		return
	_bonus_utilise = true
	_bonus_reste = duree_bonus
	_joueur.vitesse = _vitesse_normale * 1.5
	_joueur.modulate = Color(1.0, 0.85, 0.3)
	_maj_hud()



func retour() -> void:
	$SonFond.stop()
	$SonVictoire.stop()
	$SonFin.stop()

	GameState.minijeu_en_cours = ""

	if vies <= 0:
		GameState.aller_a_la_fin("defaite")
	elif _bonus_utilise:
		GameState.aller_a_la_fin("sacrifice")
	else:
		GameState.aller_a_la_fin("victoire")


func _perdre_vie() -> void:
	if _termine or _invincible > 0.0:
		return

	_jouer_son("SonPunch")
	_flash_degats()
	_secouer_camera()

	_invincible = duree_invincible
	vies -= 1
	_maj_hud()

	if vies <= 0:
		_finir(false)


func _finir(reussi: bool) -> void:
	if _termine:
		return

	$SonFond.stop()
	_jouer_son("SonVictoire" if reussi else "SonFin")

	_joueur.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	terminer(reussi, _coups)

func _maj_hud() -> void:
	$HUD/Infos.text = "Vies : %d    Boss : %d / %d    (L : frapper)" % [
			vies, maxi(0, coups_pour_gagner - _coups), coups_pour_gagner]
	if not _bonus_utilise and GameState.minijeu_reussi("course"):
		$HUD/Infos.text += "    (P : utiliser le bonus)"


# Screen position back to flat position (inverse of Iso.project).
func _vers_plat(p: Vector2) -> Vector2:
	var d := (p - Iso.ORIGIN) / Iso.SCALE
	return Vector2(d.x + 2.0 * d.y, 2.0 * d.y - d.x) / 2.0


func _creer_touche_attaque() -> void:
	if InputMap.has_action("attaquer"):
		return
	InputMap.add_action("attaquer")
	var touche := InputEventKey.new()
	touche.physical_keycode = KEY_L
	InputMap.action_add_event("attaquer", touche)
	
func _arreter_son_charge() -> void:
	var son = get_node_or_null("SonEnergyCharge")
	if son:
		son.stop()


func _flash_degats() -> void:
	var tween := create_tween()
	tween.tween_property(_flash, "color:a", 0.35, 0.05)
	tween.tween_property(_flash, "color:a", 0.0, 0.2)


func _secouer_camera() -> void:
	var origine := _camera.offset
	var tween := create_tween()
	tween.tween_property(_camera, "offset", origine + Vector2(9, 6), 0.04)
	tween.tween_property(_camera, "offset", origine + Vector2(-9, -6), 0.04)
	tween.tween_property(_camera, "offset", origine + Vector2(5, -4), 0.04)
	tween.tween_property(_camera, "offset", origine, 0.06)
