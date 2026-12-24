// SPDX-License-Identifier: GPL-3.0-or-later
// Kleurt dieren en losse dingen precies zoals avond.png gebakken is: maal `tint` plus een beetje paars, warm dicht bij een lichtje,
// en wat zelf licht geeft (Palet.GLOEI) blijft helder. Dezelfde som staat in gereedschap/kunst/kern/plekbouw.gd (_avondkleur en
// _verlicht): verander ze samen. avondlicht.gd vult alles in; zonder lichtjes blijft alleen de tint over.
// Aflevering 2 en verder gebruiken er drie dingen bij, die elk uit staan zolang niemand ze zet: de kleur van blad en bloesem (`blad`), een nacht die
// donkerder is dan de avond (`dieper`), en een lampje dat meeloopt (`lampjes`). Dan gaat ook de grote plaat van de plek hier doorheen (`gebakken`).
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
uniform vec3 bij = vec3(0.0392157, 0.0313725, 0.0941176);
uniform bool heeft_blad = false;
uniform sampler2D blad : filter_nearest;   // even groot als de plaat; dicht waar blad of bloesem zit
uniform vec3 rij[14];                      // zeven kleuren van licht naar donker, en de zeven van hiervoor
uniform bool verft = false;                // doet de nieuwe rij mee, en die van hiervoor? Zo niet: zoals het gebakken is
uniform bool verfde = false;
uniform float golf = 100000.0;             // links van deze pixel de nieuwe kleur, rechts de vorige
uniform bool gebakken = false;             // het licht zit al in deze plaat (avond.png, of de avondplaat van een ding)
uniform bool heeft_dag = false;
uniform sampler2D dagplaat : filter_nearest;     // dezelfde plaat overdag, voor waar toch opnieuw gerekend moet worden; is die er niet, dan terugrekenen
uniform vec3 dieper = vec3(1.0);           // zoveel donkerder dan de avond, behalve bij een lichtje
uniform int lampen = 0;
uniform vec4 lampjes[10];                  // x, y, straal; ze lopen met iemand mee, of horen bij een ding (`lampje` in zijn gegevens)
uniform float sterk = 1.0;                 // 0 = gewoon de plaat; om zacht te wisselen
uniform float rol = -1000.0;               // de zon komt op en zijn licht rolt over de plek, van linksboven naar rechtsonder: tot hier is het dag

const vec3 GLOEI[14] = {                   // de laatste twee: de maan in de lucht (plekbouw.gd, _zon), die in de nacht niet dof mag worden
	vec3(255.0, 237.0, 179.0), vec3(247.0, 228.0, 165.0), vec3(209.0, 188.0, 150.0), vec3(255.0, 235.0, 170.0),
	vec3(255.0, 215.0, 135.0), vec3(247.0, 204.0, 118.0), vec3(209.0, 168.0, 107.0), vec3(255.0, 210.0, 122.0),
	vec3(255.0, 182.0, 101.0), vec3(247.0, 169.0, 81.0), vec3(209.0, 139.0, 74.0), vec3(255.0, 174.0, 84.0),
	vec3(255.0, 243.0, 207.0), vec3(239.0, 224.0, 196.0)};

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

vec3 geverfd(vec3 c, int van) {
	float t = (0.90 - dot(c, vec3(0.30, 0.59, 0.11))) / 0.54 * 6.0;
	return rij[van + clamp(int(floor(t + 0.5)), 0, 6)];
}

float dicht_bij(vec2 p, vec3 l) {
	return 1.0 - length((p - l.xy) * vec2(1.0, 1.3)) / l.z;
}

void fragment() {
	vec4 k = texture(TEXTURE, UV);
	if (k.a < 0.01) discard;
	vec3 c = !gebakken ? k.rgb : heeft_dag ? texture(dagplaat, UV).rgb : clamp((k.rgb - bij) / tint, 0.0, 1.0);
	vec2 p = floor(plaats);
	bool anders = false;
	if (heeft_blad && texture(blad, UV).a > 0.5) {
		bool nieuw = p.x + mod(p.y * 7.0, 13.0) < golf;      // de rand van de golf rafelt
		anders = nieuw ? verft : verfde;
		if (anders) c = geverfd(c, nieuw ? 0 : 7);
	}
	vec3 uit = c * tint + bij;
	bool klaar = false;
	if (gebakken && !anders) {
		uit = k.rgb;
		klaar = true;
	}
	if (eigen && !anders) {
		ivec2 d = ivec2(floor(los)) - dag_schuif;
		ivec2 q = ivec2(floor(los)) - nacht_schuif;
		if (d.x >= 0 && d.y >= 0 && d.x < dag.z && d.y < dag.w && q.x >= 0 && q.y >= 0 && q.x < nacht.z && q.y < nacht.w) {
			vec4 a = texelFetch(TEXTURE, dag.xy + d, 0);
			vec4 n = texelFetch(TEXTURE, nacht.xy + q, 0);
			if (a.a > 0.5 && n.a > 0.5 && distance(a.rgb, c) < 0.02) {
				uit = n.rgb;
				klaar = true;
			}
		}
	}
	bool donker = dieper.b < 1.0;
	bool gloei = false;
	vec3 zelf = klaar ? uit : c;
	for (int i = 0; i < 14 && gloeit && (!klaar || donker) && !gloei; i++) {
		vec3 af = abs(zelf * 255.0 - GLOEI[i]);
		if (max(af.r, max(af.g, af.b)) < 2.6) {
			uit = zelf;
			gloei = true;
		}
	}
	if ((!klaar || donker) && !gloei) {
		float t = 0.0;
		vec3 warm = vec3(1.0);
		for (int i = 0; i < aantal && k.a > 0.95; i++) {      // niet op damp, of op het donker als iemand het licht uitdoet
			float dicht = dicht_bij(p, lichtjes[i].xyz);
			if (dicht > t) {
				t = dicht;
				warm = warmte[i];
			}
		}
		if (t > 0.0) {
			t = ceil(t * 5.0 + mod(p.x + p.y, 2.0) * 0.34) / 5.0;
			if (!klaar) uit = mix(uit, verlicht(c, warm), min(0.95, 0.1 + t));
		}
		uit *= mix(dieper, vec3(1.0), min(1.0, t * 1.4));
	}
	for (int i = 0; i < lampen; i++) {
		float t = dicht_bij(p, lampjes[i].xyz);
		if (t > 0.0) uit = mix(uit, max(uit, verlicht(c, vec3(1.0, 0.82, 0.48))), min(0.9, ceil(t * 6.0 + mod(p.x + p.y, 2.0) * 0.34) / 5.0));
	}
	uit = mix(k.rgb, uit, sterk);
	if (rol > -999.0) {
		float af = rol - p.x - p.y * 0.5;                    // zo ver is het licht hier al voorbij, in pixels
		float dag_ = floor(clamp(af / 46.0, 0.0, 1.0) * 5.0 + mod(p.x + p.y, 2.0) * 0.5) / 5.0;
		vec3 goud = min(vec3(1.0), c * vec3(1.30, 1.10, 0.80) + vec3(0.05, 0.03, 0.0));      // de voorste rand is van goud
		uit = mix(uit, mix(goud, c, clamp((af - 40.0) / 90.0, 0.0, 1.0)), min(1.0, dag_));
	}
	COLOR = vec4(uit, k.a) * meng;
}
