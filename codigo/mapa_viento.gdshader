// La parte de arriba de flores, arbustos, copas y palmeras se mece con el viento
shader_type canvas_item;

uniform float fila = 16.0;    // filas del tile (desde arriba) que se mueven
uniform float fuerza = 1.0;   // píxeles de balanceo

varying vec2 mundo;
varying vec4 tinte;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	tinte = COLOR;
}

void fragment() {
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	vec2 local = mod(pixel, 32.0);
	// Cada planta va a su ritmo según dónde está
	vec2 casilla = floor((mundo - local) / 32.0 + 0.5);
	float fase = casilla.x * 0.9 + casilla.y * 0.5;
	float viento = sin(TIME * 1.8 + fase) + 0.4 * sin(TIME * 3.1 + fase * 1.7);
	float paso = local.y < fila ? round(viento * fuerza) : 0.0;

	if (local.x - paso < 0.0 || local.x - paso >= 32.0) {
		COLOR = vec4(0.0);
	} else {
		COLOR = texture(TEXTURE, (pixel - vec2(paso, 0.0)) * TEXTURE_PIXEL_SIZE) * tinte;
	}
}
