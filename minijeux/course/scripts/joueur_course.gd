@tool
extends CharacterBody2D
## The player in the course: movement and short invincibility after a hit.

signal touche

@export var vitesse := 190.0
@export var duree_invincible := 1.2

var _invincible := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	position = Iso.project(position)
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or Transition.occupe:
		return
	var saisie := Input.get_vector("gauche", "droite", "haut", "bas")
	var direction := Vector2(saisie.x, saisie.y * 0.5).normalized()
	velocity = direction * vitesse * saisie.length()
	move_and_slide()
	_invincible = maxf(0.0, _invincible - delta)
	# Blink while invincible
	visible = _invincible <= 0.0 or int(_invincible * 12.0) % 2 == 0


func toucher() -> void:
	if _invincible > 0.0:
		return
	_invincible = duree_invincible
	touche.emit()


func _draw() -> void:
	if $Sprite.texture != null:
		return
	draw_rect(Rect2(-9, -30, 18, 30), Color("76B729"))
	draw_circle(Vector2(0, -36), 11.0, Color("76B729"))
