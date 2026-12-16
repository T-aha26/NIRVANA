@tool
extends Area2D
## Pressure plate: when the player walks on it, it fires its projectiles once.
## Visible in the editor only.

@export var taille := Vector2(675, 40):
	set(value):
		taille = value
		queue_redraw()
@export var projectiles: Array[NodePath] = []
@export var delai := 0.0

var _utilise := false


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	position = Iso.project(position)
	var forme := ConvexPolygonShape2D.new()
	forme.points = Iso.diamond(Rect2(-taille / 2.0, taille))
	$Forme.shape = forme
	body_entered.connect(_on_body_entered)


func _on_body_entered(corps: Node2D) -> void:
	if _utilise or not corps.has_method("toucher"):
		return
	_utilise = true
	if delai > 0.0:
		await get_tree().create_timer(delai, false).timeout
	for chemin in projectiles:
		var projectile := get_node_or_null(chemin)
		if projectile:
			projectile.lancer()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	draw_rect(Rect2(-taille / 2.0, taille), Color(1.0, 0.8, 0.0, 0.45))
	draw_string(ThemeDB.fallback_font, Vector2(-60, 10), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
