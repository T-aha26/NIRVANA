class_name LumierePixel
extends RefCounted
## Fabrique une texture de lumiere "pixel" : des anneaux nets au lieu d'un degrade lisse.

static var _cache := {}


static func creer(taille: int = 64, niveaux: int = 5) -> ImageTexture:
	var cle := Vector2i(taille, niveaux)
	if _cache.has(cle):
		return _cache[cle] as ImageTexture
	var img := Image.create(taille, taille, false, Image.FORMAT_RGBA8)
	var centre := (taille - 1) / 2.0
	var n := float(niveaux)
	for x in taille:
		for y in taille:
			var d := Vector2(x - centre, y - centre).length() / centre
			var v := 0.0
			if d < 1.0:
				v = minf(floorf((1.0 - d) * n), n - 1.0) / (n - 1.0)
			img.set_pixel(x, y, Color(v, v, v, 1.0))
	var tex := ImageTexture.create_from_image(img)
	_cache[cle] = tex
	return tex
