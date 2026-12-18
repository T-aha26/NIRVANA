extends Node
## Etat global du jeu (autoload 'GameState').
## Il memorise l'avancement : drapeaux, objets, resultats des minijeux.
## Il definit aussi les touches du jeu (voir _creer_actions).

signal drapeau_pose(nom: String)
signal objet_ajoute(nom: String)

## Drapeaux : petites informations vrai/faux (ex. "parle_rado").
var drapeaux: Dictionary = {}
## Objets collectes, dans l'ordre d'obtention.
var inventaire: Array[String] = []
## Resultats des minijeux : nom -> { "reussi": bool, "score": int }
var minijeux: Dictionary = {}
var fin := "defaite"

## Repere (Marker2D) ou le joueur apparait dans la prochaine scene.
var point_arrivee := ""
## Scene a rejoindre a la fin d'un minijeu.
var lieu_retour := ""
## Nom du minijeu en cours (fixe par le lieu avant le lancement).
var minijeu_en_cours := ""


func _ready() -> void:
	_creer_actions()


# --- Drapeaux ---------------------------------------------------------------

func poser_drapeau(nom: String, valeur: bool = true) -> void:
	drapeaux[nom] = valeur
	drapeau_pose.emit(nom)


func a_drapeau(nom: String) -> bool:
	return drapeaux.get(nom, false)


# --- Objets -----------------------------------------------------------------

func ajouter_objet(nom: String) -> void:
	if nom in inventaire:
		return
	inventaire.append(nom)
	objet_ajoute.emit(nom)


func a_objet(nom: String) -> bool:
	return nom in inventaire


# --- Minijeux ---------------------------------------------------------------

func aller_a_la_fin(type: String) -> void:
	fin = type
	Transition.aller_vers("res://scenes/fin.tscn")

## Appelee par un minijeu a sa fin. Pose aussi le drapeau
## "minijeu_<nom>_reussi" quand le defi est reussi.
func enregistrer_minijeu(nom: String, reussi: bool, score: int) -> void:
	var deja_reussi := minijeu_reussi(nom)
	minijeux[nom] = {"reussi": reussi or deja_reussi, "score": score}
	if reussi:
		poser_drapeau(drapeau_minijeu(nom))


func minijeu_tente(nom: String) -> bool:
	return minijeux.has(nom)


func minijeu_reussi(nom: String) -> bool:
	if not minijeux.has(nom):
		return false
	return minijeux[nom]["reussi"]


func drapeau_minijeu(nom: String) -> String:
	return "minijeu_" + nom + "_reussi"


# --- Divers -----------------------------------------------------------------

func reinitialiser() -> void:
	drapeaux.clear()
	inventaire.clear()
	minijeux.clear()
	point_arrivee = ""
	lieu_retour = ""
	minijeu_en_cours = ""


## Definit les touches par code : fleches, ZQSD/WASD (position physique des
## touches, donc valable en AZERTY et en QWERTY), E / Espace / Entree.
func _creer_actions() -> void:
	var touches := {
		"haut": [KEY_UP, KEY_W],
		"bas": [KEY_DOWN, KEY_S],
		"gauche": [KEY_LEFT, KEY_A],
		"droite": [KEY_RIGHT, KEY_D],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
	}
	for action in touches:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in touches[action]:
			var evenement := InputEventKey.new()
			evenement.physical_keycode = code as Key
			InputMap.action_add_event(action, evenement)
