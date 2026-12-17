extends Node2D
## Creates the projectile waves. Side: 0 = top, 1 = bottom, 2 = left, 3 = right.

signal touche

const PROJECTILE := preload("res://minijeux/boss/scenes/projectile_boss.tscn")
const VOIES := [90.0, 270.0, 450.0, 630.0]

@export var vitesse := 550.0
@export var avertissement := 0.4


func _ready() -> void:
	y_sort_enabled = true


## Phase 1: 1 to 3 projectiles (3 maximum) coming from a single side.
func salve_simple() -> void:
	_tirer(randi_range(0, 3), 3)


## Phase 2: 5 projectiles on one vertical and one horizontal side.
func salve_double() -> void:
	var vertical := randi_range(0, 1)
	var horizontal := randi_range(2, 3)
	var nombre := 3 if randf() < 0.5 else 2
	_tirer(vertical, nombre)
	_tirer(horizontal, 5 - nombre)


func projectile_seul() -> void:
	_tirer(randi_range(0, 3), 1)


func avancer(delta: float, joueur_plat: Vector2) -> void:
	for projectile in get_children():
		projectile.avancer(delta, joueur_plat)


func est_vide() -> bool:
	return get_child_count() == 0


func _tirer(cote: int, nombre: int) -> void:
	var voies := VOIES.duplicate()
	voies.shuffle()
	for i in nombre:
		var depart: Vector2
		var fin: Vector2
		var taille := Vector2(100, 150)
		match cote:
			0:
				depart = Vector2(voies[i], 75)
				fin = Vector2(voies[i], 645)
			1:
				depart = Vector2(voies[i], 645)
				fin = Vector2(voies[i], 75)
			2:
				depart = Vector2(75, voies[i])
				fin = Vector2(645, voies[i])
				taille = Vector2(150, 100)
			3:
				depart = Vector2(645, voies[i])
				fin = Vector2(75, voies[i])
				taille = Vector2(150, 100)
		var projectile := PROJECTILE.instantiate()
		add_child(projectile)
		projectile.lancer(depart, fin, taille, vitesse, avertissement)
		projectile.touche.connect(func() -> void: touche.emit())
