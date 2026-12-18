extends Node
## Main menu: the first scene of the game runs behind a dark veil.

const JEU := "res://scenes/couloir.tscn"
const ECART := 68.0            # vertical distance between two options
const CURSEUR_DEPART := Vector2(950, 484)

@onready var _options: Array[Label] = [$UI/Jouer, $UI/Quitter]
@onready var _curseur: TextureRect = $UI/Curseur

var _choix := 0
var _tween: Tween
var _termine := false
var _fond: Node
var _dialogue := ""


func _ready() -> void:
	_creer_fond()
	for i in _options.size():
		_options[i].mouse_entered.connect(_choisir.bind(i))
		_options[i].gui_input.connect(_on_clic.bind(i))
	_placer_curseur(false)


func _unhandled_input(event: InputEvent) -> void:
	if _termine:
		return
	if event.is_action_pressed("ui_down") or event.is_action_pressed("bas"):
		_choisir((_choix + 1) % _options.size())
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("haut"):
		_choisir((_choix - 1 + _options.size()) % _options.size())
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interagir"):
		_valider()


# The first scene is loaded behind the menu, frozen, without its intro.
func _creer_fond() -> void:
	_fond = load(JEU).instantiate()
	_dialogue = _fond.dialogue_arrivee
	_fond.dialogue_arrivee = ""
	_fond.minijeu_scene = ""
	_fond.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_fond)
	move_child(_fond, 0)


func _choisir(index: int) -> void:
	if index == _choix:
		return
	_choix = index
	_placer_curseur(true)


func _placer_curseur(anime: bool) -> void:
	var cible := CURSEUR_DEPART + Vector2(0, ECART * _choix)
	if _tween:
		_tween.kill()
	if anime:
		_tween = create_tween()
		_tween.tween_property(_curseur, "position", cible, 0.12) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		_curseur.position = cible


func _on_clic(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		_choisir(index)
		_valider()


func _valider() -> void:
	if _termine:
		return
	_termine = true
	if _choix == 0:
		_demarrer()
	else:
		get_tree().quit()
		
func _demarrer() -> void:
	$UI.queue_free()
	_fond.process_mode = Node.PROCESS_MODE_INHERIT
	_fond.dialogue_arrivee = _dialogue
	_fond._sequence_arrivee()
