// SPDX-License-Identifier: GPL-3.0-or-later
// Het poollicht: drie gordijnen van groen naar roze die langzaam golven, in hele kunstpixels en in trapjes. `lucht` zegt per kolom hoe ver de lucht van
// boven doorloopt; daaronder (dak, berg, boom) blijft het weg.
shader_type canvas_item;

uniform sampler2D lucht : filter_nearest, repeat_disable;     // rood = hoogte / 255
uniform vec2 maat = vec2(270.0, 160.0);
uniform float tijd = 0.0;
uniform float sterk = 1.0;

const vec3 GROEN = vec3(0.47, 0.96, 0.66);
const vec3 BLAUW = vec3(0.36, 0.78, 0.86);
const vec3 ROZE = vec3(0.95, 0.47, 0.76);

void fragment() {
	vec2 p = floor(UV * maat);
	if (p.y >= floor(texture(lucht, vec2(UV.x, 0.5)).r * 255.0 + 0.5)) discard;
	vec4 uit = vec4(0.0);
	for (int i = 0; i < 3; i++) {
		float f = float(i);
		float x = p.x * 0.021 * (1.0 + f * 0.35) + f * 2.4;
		float zoom = 34.0 + f * 9.0 + sin(x + tijd * (0.23 + f * 0.07)) * 13.0 + sin(x * 2.7 - tijd * 0.41) * 5.0;      // de onderrand
		float hoog = 27.0 + sin(x * 1.3 + tijd * 0.31 + f) * 9.0;
		float t = (zoom + 24.0 - p.y) / hoog;                 // 0 = onderaan, 1 = boven
		if (t < 0.0 || t > 1.0) continue;
		float plooi = 0.62 + 0.38 * sin(p.x * 0.33 + sin(p.x * 0.07 + tijd * 0.5) * 3.0 + tijd * (0.9 - f * 0.2) + f * 1.7);
		float a = smoothstep(0.0, 0.14, t) * (1.0 - t) * plooi;
		a = floor(a * 6.0 + mod(p.x + p.y, 2.0) * 0.5) / 6.0;
		a *= 0.95 - f * 0.2;
		uit = vec4(mix(uit.rgb, mix(mix(GROEN, BLAUW, smoothstep(0.25, 0.5, t)), ROZE, smoothstep(0.42, 0.75, t)), uit.a > 0.0 ? a : 1.0), max(uit.a, a));
	}
	COLOR = vec4(uit.rgb, uit.a * sterk);
}
