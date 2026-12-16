class_name Iso
extends RefCounted
## Isometric helpers. Scenes keep their flat 1280 x 720 coordinates,
## and these functions convert them to screen coordinates.

const SCALE := 0.6
const ORIGIN := Vector2(472, 80)


## Converts a direction or a size (no origin).
static func offset(v: Vector2) -> Vector2:
	return Vector2(v.x - v.y, (v.x + v.y) * 0.5) * SCALE


## Converts a position.
static func project(p: Vector2) -> Vector2:
	return ORIGIN + offset(p)


## Returns the 4 corners of a flat rectangle, seen in isometric view.
static func diamond(rect: Rect2) -> PackedVector2Array:
	var a := rect.position
	var b := rect.end
	return PackedVector2Array([offset(a), offset(Vector2(b.x, a.y)),
			offset(b), offset(Vector2(a.x, b.y))])
