class_name Joueur
extends CharacterBody2D
## Personnage controle par le joueur (vue de dessus).
## Deplacement : fleches ou ZQSD. Interaction : E, Espace ou Entree.
## Remplacez le dessin (_draw) par un AnimatedSprite2D pour habiller le personnage.

@export var vitesse := 240.0
@export var couleur := Color("76B729")


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
	else:
		var saisie := Input.get_vector("gauche", "droite", "haut", "bas")
		# Halve the vertical axis to match the 2:1 isometric ratio
		var direction := Vector2(saisie.x, saisie.y * 0.5).normalized()
		velocity = direction * vitesse * 0.75 * saisie.length()
	move_and_slide()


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


func _draw() -> void:
	# The node origin is at the feet; the body is drawn above it.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, 18, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-11, -30, 22, 30), couleur.darkened(0.2))
	draw_circle(Vector2(0, -36), 16, couleur)
	draw_circle(Vector2(-5, -39), 3, Color("222E76"))
	draw_circle(Vector2(5, -39), 3, Color("222E76"))
