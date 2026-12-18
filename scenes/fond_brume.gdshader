shader_type canvas_item;

uniform vec4 couleur_fond : source_color = vec4(0.03, 0.03, 0.04, 1.0);
uniform vec4 couleur_ruban : source_color = vec4(0.85, 0.88, 0.95, 1.0);
uniform float vitesse = 0.04;
uniform float echelle = 1.2;
uniform float nb_rubans = 7.0;
uniform float intensite = 0.5;
uniform float taille_pixel = 4.0;
uniform float niveaux = 5.0;
uniform float fps = 12.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float bruit(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * bruit(p);
		p *= 2.0;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	// Découpe l'écran en gros pixels
	vec2 grille = vec2(1280.0, 720.0) / taille_pixel;
	vec2 uv = floor(UV * grille) / grille;
	vec2 p = uv;
	p.x *= 1.7778;

	// Animation par paliers (comme une animation en pixel art)
	float t = floor(TIME * fps) / fps * vitesse;

	vec2 q = vec2(fbm(p * echelle + vec2(t, 0.0)),
	              fbm(p * echelle + vec2(5.2, 1.3 - t)));
	float champ = fbm(p * echelle + 2.0 * q + vec2(0.0, t));

	float bande = abs(fract(champ * nb_rubans) - 0.5);
	float trait = smoothstep(0.42, 0.5, bande);
	float halo = smoothstep(0.25, 0.5, bande) * 0.25;
	float brume = smoothstep(0.3, 0.8, champ) * 0.10;

	float lumiere = clamp((trait * 0.8 + halo) * intensite + brume, 0.0, 1.0);
	// Réduit le nombre de nuances de gris
	lumiere = floor(lumiere * niveaux + 0.5) / niveaux;

	float vignette = 1.0 - smoothstep(0.2, 0.9, length(uv - vec2(0.5)));

	COLOR = vec4(mix(couleur_fond.rgb, couleur_ruban.rgb, lumiere * vignette), 1.0);
}