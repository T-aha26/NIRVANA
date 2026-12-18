extends CanvasLayer
## Changement de scene avec fondu (autoload 'Transition').
## Usage : Transition.aller_vers("res://scenes/lieu_1_marche.tscn")

## Vrai pendant le fondu : le joueur ne peut pas bouger.
var occupe := false

## Shake settings (in pixels and seconds).
const FORCE_SECOUSSE := 14.0
const DUREE_SECOUSSE := 0.25

var _rideau: ColorRect


func _ready() -> void:
	layer = 100
	_rideau = ColorRect.new()
	_rideau.color = Color.BLACK
	_rideau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rideau)
	_rideau.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rideau.modulate.a = 0.0


func aller_vers(chemin: String, duree: float = 1.0) -> void:
	if occupe:
		return
	occupe = true
	# Slow at first, then the screen goes dark all at once
	var fermeture := create_tween()
	fermeture.tween_property(_rideau, "modulate:a", 1.0, duree) \
			.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	# The shake starts when the fade speeds up
	get_tree().create_timer(duree * 0.7).timeout.connect(_secouer)
	await fermeture.finished

	var erreur := get_tree().change_scene_to_file(chemin)
	if erreur != OK:
		push_error("Scene introuvable : " + chemin)
	await get_tree().process_frame
	await get_tree().process_frame

	var ouverture := create_tween()
	ouverture.tween_property(_rideau, "modulate:a", 0.0, 0.3)
	await ouverture.finished
	occupe = false


# Small camera shake that fades out. Without a camera, the whole view moves.
func _secouer() -> void:
	var camera := get_viewport().get_camera_2d()
	var base := camera.offset if camera else Vector2.ZERO
	var temps := 0.0
	while temps < DUREE_SECOUSSE:
		var force := FORCE_SECOUSSE * (1.0 - temps / DUREE_SECOUSSE)
		var decalage := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * force
		if is_instance_valid(camera):
			camera.offset = base + decalage
		else:
			get_viewport().canvas_transform = Transform2D(0.0, decalage)
		await get_tree().process_frame
		temps += get_process_delta_time()
	if is_instance_valid(camera):
		camera.offset = base
	else:
		get_viewport().canvas_transform = Transform2D.IDENTITY
