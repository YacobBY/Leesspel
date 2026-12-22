// SPDX-License-Identifier: GPL-3.0-or-later
// Kleurt dieren en losse dingen precies zoals avond.png gebakken is: maal `tint` plus een beetje paars, warm dicht bij een lichtje,
// en wat zelf licht geeft (Palet.GLOEI) blijft helder. Dezelfde som staat in gereedschap/kunst/kern/plekbouw.gd (_avondkleur en
// _verlicht): verander ze samen. avondlicht.gd vult alles in; zonder lichtjes blijft alleen de tint over.
shader_type canvas_item;

uniform vec3 tint = vec3(0.5, 0.59, 0.86);
uniform int aantal = 0;
uniform vec4 lichtjes[16];                 // x, y, straal in kunstpixels van de plek
uniform vec3 warmte[16];                   // hun kleur
uniform vec2 nul = vec2(0.0);              // waar pixel (0, 0) van de plek op het doek staat
uniform float schaal = 1.0;                // eenheden per kunstpixel
uniform bool gloeit = false;               // lampen en ramen: hun kleuren blijven helder. Niet voor dieren en planten, dat is toeval
// Een ding met een eigen avondplaat, waarin bijvoorbeeld de raampjes branden. Wat op een ander beeldje nog hetzelfde is als op het
// eerste, komt uit die avondplaat: zo gaat het licht niet uit zodra het ding beweegt.
uniform bool eigen = false;
uniform ivec4 dag;                         // x, y, breed, hoog van het eerste beeldje in dezelfde atlas
uniform ivec4 nacht;
uniform ivec2 dag_schuif;
uniform ivec2 nacht_schuif;

const vec3 BIJ = vec3(10.0, 8.0, 24.0) / 255.0;
const vec3 GLOEI[12] = {
	vec3(255.0, 237.0, 179.0), vec3(247.0, 228.0, 165.0), vec3(209.0, 188.0, 150.0), vec3(255.0, 235.0, 170.0),
	vec3(255.0, 215.0, 135.0), vec3(247.0, 204.0, 118.0), vec3(209.0, 168.0, 107.0), vec3(255.0, 210.0, 122.0),
	vec3(255.0, 182.0, 101.0), vec3(247.0, 169.0, 81.0), vec3(209.0, 139.0, 74.0), vec3(255.0, 174.0, 84.0)};

varying vec2 plaats;                       // in de pixels van de plek
varying vec2 los;                          // vanaf het voetpunt
varying vec4 meng;

void vertex() {
	plaats = ((MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy - nul) / schaal;
	los = VERTEX;
	meng = COLOR;
}

vec3 verlicht(vec3 c, vec3 warm) {
	vec3 l = c * mix(vec3(1.0, 0.90, 0.72), warm, 0.4);
	if (warm.r <= warm.g) return l;
	float blauw = clamp((c.b - c.r) * 5.0, 0.0, 1.0) * clamp(1.0 - (c.g - c.b) * 6.0, 0.0, 1.0);
	l.r = min(1.0, mix(l.r, max(l.r, l.g * 1.12), blauw));
	return l;
}

void fragment() {
	vec4 k = texture(TEXTURE, UV);
	if (k.a < 0.01) discard;
	vec3 c = k.rgb;
	vec3 uit = c * tint + BIJ;
	bool klaar = false;
	if (eigen) {
		ivec2 p = ivec2(floor(los)) - dag_schuif;
		ivec2 q = ivec2(floor(los)) - nacht_schuif;
		if (p.x >= 0 && p.y >= 0 && p.x < dag.z && p.y < dag.w && q.x >= 0 && q.y >= 0 && q.x < nacht.z && q.y < nacht.w) {
			vec4 a = texelFetch(TEXTURE, dag.xy + p, 0);
			vec4 n = texelFetch(TEXTURE, nacht.xy + q, 0);
			if (a.a > 0.5 && n.a > 0.5 && distance(a.rgb, c) < 0.02) {
				uit = n.rgb;
				klaar = true;
			}
		}
	}
	for (int i = 0; i < 12 && gloeit && !klaar; i++) {
		vec3 af = abs(c * 255.0 - GLOEI[i]);
		if (max(af.r, max(af.g, af.b)) < 2.6) {
			uit = c;
			klaar = true;
		}
	}
	if (!klaar) {
		vec2 p = floor(plaats);
		float t = 0.0;
		vec3 warm = vec3(1.0);
		for (int i = 0; i < aantal && k.a > 0.95; i++) {      // niet op damp, of op het donker als iemand het licht uitdoet
			float dicht = 1.0 - length((p - lichtjes[i].xy) * vec2(1.0, 1.3)) / lichtjes[i].z;
			if (dicht > t) {
				t = dicht;
				warm = warmte[i];
			}
		}
		if (t > 0.0) {
			t = ceil(t * 5.0 + mod(p.x + p.y, 2.0) * 0.34) / 5.0;
			uit = mix(uit, verlicht(c, warm), min(0.95, 0.1 + t));
		}
	}
	COLOR = vec4(uit, k.a) * meng;
}
