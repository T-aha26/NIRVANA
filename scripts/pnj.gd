class_name Pnj
extends Interactif
## Personnage non joueur. Une pression sur E lance son dialogue.
##
## dialogue_id    : dialogue joue par defaut (identifiant dans dialogues.json)
## dialogue_apres : dialogue joue quand le drapeau 'drapeau_apres' est pose
##                  (par exemple apres la reussite d'un minijeu)

@export var nom_affiche := "PNJ"
@export var dialogue_id := ""
@export var dialogue_apres := ""
@export var drapeau_apres := ""
@export var couleur := Color("E4572E")
@export var dessin_par_defaut := true   # décocher si le PNJ a un AnimatedSprite2D
@export var hauteur_texte := 68.0       # hauteur du nom au-dessus des pieds


func interagir() -> void:
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	if id != "":
		await Dialogue.jouer(id)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, 22, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	if dessin_par_defaut:
		draw_rect(Rect2(-13, -34, 26, 34), couleur.darkened(0.2))
		draw_circle(Vector2(0, -42), 19, couleur)
		draw_circle(Vector2(-6, -46), 3, Color("222E76"))
		draw_circle(Vector2(6, -46), 3, Color("222E76"))
	_dessiner_texte(nom_affiche, Vector2(0, -hauteur_texte))
	_dessiner_invite(-(hauteur_texte + 28.0))
